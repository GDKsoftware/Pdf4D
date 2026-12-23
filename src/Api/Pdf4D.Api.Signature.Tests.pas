// Copyright 2026 GDK Software
// Licensed under the Apache License, Version 2.0; see the LICENSE file.
unit Pdf4D.Api.Signature.Tests;

interface

uses
  System.SysUtils,
  System.Classes,
  System.Generics.Collections,
  DUnitX.TestFramework,
  Pdf4D.Api.Document.Interfaces,
  Pdf4D.Tests.PdfBuilder;

type
  [TestFixture]
  [Category('Core')]
  TApiSignatureTests = class
  private
    FStreams: TObjectList<TStream>;
    FLogLines: TList<string>;

    function Load(const Data: TBytes): IPdfDocument;
    function LoadBuilder(const Builder: TTestPdfBuilder): IPdfDocument;
    function HasLogLine(const Fragment: string): Boolean;
    // A document with one page and a form whose /Fields are the given references; the objects 3 to 9 are free, except 3 (the form)
    class function NewFormBuilder(const Fields: string): TTestPdfBuilder; static;
    // The file of a document whose one signature field has SignedEntries and a /ByteRange placeholder
    class function UnsignedFile: TBytes; static;
    // That file with the /ByteRange set to the two ranges around the /Contents of the signature
    class function SignedFile: TBytes; static;

  public
    [Setup]
    procedure Setup;

    [TearDown]
    procedure TearDown;

    [Test]
    procedure TestNoFormGivesNoSignatures;

    [Test]
    procedure TestUnsignedSignatureFieldIsNotSigned;

    [Test]
    procedure TestSignedFieldGivesItsSignature;

    [Test]
    procedure TestSignedFieldAfterUnsignedFieldIsFound;

    [Test]
    procedure TestValueAsIndirectReference;

    [Test]
    procedure TestWidgetMergedWithTheField;

    [Test]
    procedure TestNestedFieldsInFieldOrder;

    [Test]
    procedure TestOtherFieldKindsHaveNoSignature;

    [Test]
    procedure TestEncryptedDocumentKeepsTheContentsRaw;

    [Test]
    procedure TestSignatureInObjectStreamWithXrefStream;

    [Test]
    procedure TestByteRangeToTheEndCoversTheWholeDocument;

    [Test]
    procedure TestIncrementalUpdateAfterSigningIsNotCovered;

    [Test]
    procedure TestGapThatHoldsMoreThanTheContentsIsNotCovered;

    [Test]
    procedure TestMoreThanTwoRangesAreNotCovered;

    [Test]
    procedure TestMalformedByteRangeIsLoggedNotRaised;

    [Test]
    procedure TestValueThatIsNoDictionaryIsLoggedNotRaised;

    [Test]
    procedure TestSignatureOutlivesTheDocumentReference;
  end;

implementation

uses
  Pdf4D.Api.Document,
  Pdf4D.Api.Field.Interfaces,
  Pdf4D.Api.Signature.Interfaces,
  Pdf4D.Common.Defines,
  Pdf4D.Encryption.Exemptions.Tests,
  Pdf4D.Model.Field,
  Pdf4D.Model.Signature.Tests,
  Pdf4D.Model.Tests.Support;

const
  ContentsText = '<30820100A0>';
  LastLengthPlaceholder = '9999999999';
  SignedEntries = '/Type /Sig /Filter /Adobe.PPKLite /SubFilter /adbe.pkcs7.detached /Name (Jan Jansen) /Reason (Approved) ' +
                  '/Location (Hengelo) /ContactInfo (jan@example.com) /M (D:20260304100130+01''00'') /Contents ' + ContentsText;
  DocumentIdValue: array[0..15] of Byte = ($0F, $1E, $2D, $3C, $4B, $5A, $69, $78, $87, $96, $A5, $B4, $C3, $D2, $E1, $F0);
  RawContents = 'RAW-CMS-BYTES';
  ReasonText = 'Encrypted reason';

{ TApiSignatureTests }

procedure TApiSignatureTests.Setup;
begin
  FStreams := TObjectList<TStream>.Create(True);
  FLogLines := TList<string>.Create;
end;

procedure TApiSignatureTests.TearDown;
begin
  FStreams.Free;
  FLogLines.Free;
end;

function TApiSignatureTests.Load(const Data: TBytes): IPdfDocument;
begin
  var Options := TPdfLoadOptions.Default;
  Options.OnLog :=
    procedure(const Level: TPdfLogLevel; const Message: string)
    begin
      FLogLines.Add(Message);
    end;

  const Stream = TBytesStream.Create(Data);
  FStreams.Add(Stream);
  Result := TPdfDocument.Load(Stream, Options);
end;

function TApiSignatureTests.LoadBuilder(const Builder: TTestPdfBuilder): IPdfDocument;
begin
  Result := Load(Builder.Build(TXrefStyle.Table));
end;

function TApiSignatureTests.HasLogLine(const Fragment: string): Boolean;
begin
  Result := False;
  for var Line in FLogLines do
  begin
    Result := (Result or Line.Contains(Fragment));
  end;
end;

class function TApiSignatureTests.NewFormBuilder(const Fields: string): TTestPdfBuilder;
begin
  Result := TModelTestDocuments.NewBuilderWithPages(1, '/AcroForm 3 0 R');
  try
    Result.AddObject(3, Format('<< /Fields [%s] /SigFlags 3 >>', [Fields]));
  except
    Result.Free;
    raise;
  end;
end;

class function TApiSignatureTests.UnsignedFile: TBytes;
begin
  const Builder = NewFormBuilder('4 0 R');
  try
    Builder.AddObject(4, Format('<< /T (Approval) /FT /Sig /V << %s /ByteRange %s >> >>', [SignedEntries, TSignatureTestFile.ByteRangePlaceholder]));
    Result := Builder.Build(TXrefStyle.Table);
  finally
    Builder.Free;
  end;
end;

class function TApiSignatureTests.SignedFile: TBytes;
begin
  Result := TSignatureTestFile.SignedAround(UnsignedFile, ContentsText);
end;

procedure TApiSignatureTests.TestNoFormGivesNoSignatures;
begin
  const Builder = TModelTestDocuments.NewBuilderWithPages(1, '');
  try
    const Document = LoadBuilder(Builder);

    Assert.AreEqual<Integer>(0, Length(Document.Signatures));
    Assert.IsFalse(Document.HasSignature);
    Assert.AreEqual<Integer>(0, Length(Document.Fields));
  finally
    Builder.Free;
  end;
end;

procedure TApiSignatureTests.TestUnsignedSignatureFieldIsNotSigned;
begin
  const Builder = NewFormBuilder('4 0 R');
  try
    Builder.AddObject(4, '<< /T (Approval) /FT /Sig /Subtype /Widget /Rect [0 0 100 50] /P 10 0 R >>');
    const Document = LoadBuilder(Builder);

    Assert.AreEqual<Integer>(0, Length(Document.Signatures));
    Assert.IsFalse(Document.HasSignature);
    Assert.AreEqual(TPdfFieldKind.Signature, Document.Fields[0].Kind);
    Assert.IsNull(Document.Fields[0].Signature);
  finally
    Builder.Free;
  end;
end;

procedure TApiSignatureTests.TestSignedFieldGivesItsSignature;
begin
  const Builder = NewFormBuilder('4 0 R');
  try
    Builder.AddObject(4, Format('<< /T (Approval) /FT /Sig /V << %s /ByteRange [0 10 20 30] >> >>', [SignedEntries]));
    const Document = LoadBuilder(Builder);

    const Signatures = Document.Signatures;
    Assert.AreEqual<Integer>(1, Length(Signatures));
    Assert.IsTrue(Document.HasSignature);
    const Signature = Signatures[0];
    Assert.AreEqual('Jan Jansen', Signature.Name);
    Assert.AreEqual('Approved', Signature.Reason);
    Assert.AreEqual('Hengelo', Signature.Location);
    Assert.AreEqual('jan@example.com', Signature.ContactInfo);
    Assert.AreEqual('Adobe.PPKLite', Signature.Filter);
    Assert.AreEqual('adbe.pkcs7.detached', Signature.SubFilter);
    Assert.IsTrue(Signature.HasSignDate);
    Assert.AreEqual(EncodeDate(2026, 3, 4) + EncodeTime(10, 1, 30, 0), Signature.SignDate, 1 / (24 * 3600 * 1000));
    Assert.AreEqual<Integer>(60, Signature.SignDateOffsetMinutes);
    Assert.AreEqual<Integer>(4, Length(Signature.ByteRange));
    Assert.AreEqual<Int64>(30, Signature.ByteRange[3]);
    Assert.AreEqual<Integer>(5, Length(Signature.Contents));
    Assert.AreEqual<Byte>($A0, Signature.Contents[4]);
    // The file is longer than 50 bytes
    Assert.IsFalse(Signature.CoversWholeDocument);
    Assert.IsNotNull(Document.Fields[0].Signature);
    Assert.AreEqual('Jan Jansen', Document.Fields[0].Signature.Name);
  finally
    Builder.Free;
  end;
end;

procedure TApiSignatureTests.TestSignedFieldAfterUnsignedFieldIsFound;
begin
  const Builder = NewFormBuilder('4 0 R 5 0 R');
  try
    const SignedField = Format('<< /T (Approval) /FT /Sig /V << %s >> >>', [SignedEntries]);
    Builder.AddObject(4, '<< /T (Witness) /FT /Sig >>');
    Builder.AddObject(5, SignedField);
    const Document = LoadBuilder(Builder);
    const Signatures = Document.Signatures;

    Assert.IsTrue(Document.HasSignature);
    Assert.AreEqual<Integer>(1, Length(Signatures));
  finally
    Builder.Free;
  end;
end;

procedure TApiSignatureTests.TestValueAsIndirectReference;
begin
  const Builder = NewFormBuilder('4 0 R');
  try
    Builder.AddObject(4, '<< /T (Approval) /FT /Sig /V 5 0 R >>');
    Builder.AddObject(5, Format('<< %s >>', [SignedEntries]));
    const Document = LoadBuilder(Builder);

    Assert.AreEqual<Integer>(1, Length(Document.Signatures));
    Assert.AreEqual('Approved', Document.Signatures[0].Reason);
    Assert.AreEqual('Approved', Document.Fields[0].Signature.Reason);
  finally
    Builder.Free;
  end;
end;

procedure TApiSignatureTests.TestWidgetMergedWithTheField;
begin
  const Builder = NewFormBuilder('4 0 R');
  try
    Builder.AddObject(1, '<< /Type /Catalog /Pages 2 0 R /AcroForm 3 0 R >>');
    Builder.AddObject(10, '<< /Type /Page /Parent 2 0 R /Annots [4 0 R] >>');
    Builder.AddObject(4, '<< /Type /Annot /Subtype /Widget /Rect [0 0 0 0] /F 132 /P 10 0 R /T (Signature1) /FT /Sig /V 5 0 R >>');
    Builder.AddObject(5, Format('<< %s >>', [SignedEntries]));
    const Document = LoadBuilder(Builder);

    Assert.AreEqual<Integer>(1, Length(Document.Signatures));
    Assert.AreEqual('Signature1', Document.Fields[0].Name);
    Assert.AreEqual('Jan Jansen', Document.Fields[0].Signature.Name);
  finally
    Builder.Free;
  end;
end;

procedure TApiSignatureTests.TestNestedFieldsInFieldOrder;
begin
  const Builder = NewFormBuilder('4 0 R 8 0 R');
  try
    // form: first (signed), name (text), second (unsigned), group.third (signed with two widgets); last (signed)
    Builder.AddObject(4, '<< /T (form) /Kids [5 0 R 6 0 R 7 0 R 9 0 R] >>');
    Builder.AddObject(5, '<< /T (first) /FT /Sig /Parent 4 0 R /V << /Name (First) >> >>');
    Builder.AddObject(6, '<< /T (name) /FT /Tx /Parent 4 0 R /V (text) >>');
    Builder.AddObject(7, '<< /T (second) /FT /Sig /Parent 4 0 R >>');
    Builder.AddObject(9, '<< /T (group) /Parent 4 0 R /Kids [20 0 R] >>');
    Builder.AddObject(20, '<< /T (third) /FT /Sig /Parent 9 0 R /V << /Name (Third) >> /Kids [21 0 R 22 0 R] >>');
    Builder.AddObject(21, '<< /Subtype /Widget /Parent 20 0 R /Rect [0 0 10 10] >>');
    Builder.AddObject(22, '<< /Subtype /Widget /Parent 20 0 R /Rect [0 20 10 30] >>');
    Builder.AddObject(8, '<< /T (last) /FT /Sig /V << /Name (Last) >> >>');
    const Document = LoadBuilder(Builder);

    const Signatures = Document.Signatures;
    Assert.AreEqual<Integer>(3, Length(Signatures));
    Assert.AreEqual('First', Signatures[0].Name);
    Assert.AreEqual('Third', Signatures[1].Name);
    Assert.AreEqual('Last', Signatures[2].Name);

    const Form = Document.Fields[0];
    Assert.AreEqual('First', Form.Children[0].Signature.Name);
    Assert.IsNull(Form.Children[2].Signature);
    const Third = Form.Children[3].Children[0];
    Assert.AreEqual('form.group.third', Third.FullyQualifiedName);
    Assert.AreEqual('Third', Third.Signature.Name);
  finally
    Builder.Free;
  end;
end;

procedure TApiSignatureTests.TestOtherFieldKindsHaveNoSignature;
begin
  const Builder = NewFormBuilder('4 0 R 5 0 R');
  try
    // A /V dictionary on a field of another kind is no signature
    Builder.AddObject(4, '<< /T (text) /FT /Tx /V << /Name (Not a signature) >> >>');
    Builder.AddObject(5, '<< /T (box) /FT /Btn /V /Yes >>');
    const Document = LoadBuilder(Builder);

    Assert.AreEqual<Integer>(0, Length(Document.Signatures));
    Assert.IsFalse(Document.HasSignature);
    Assert.IsNull(Document.Fields[0].Signature);
    Assert.IsNull(Document.Fields[1].Signature);
  finally
    Builder.Free;
  end;
end;

procedure TApiSignatureTests.TestEncryptedDocumentKeepsTheContentsRaw;
begin
  var DocumentId: TBytes;
  SetLength(DocumentId, Length(DocumentIdValue));
  Move(DocumentIdValue[0], DocumentId[0], Length(DocumentIdValue));

  const Encryption = TTestRc4Encryption.Create(DocumentId);
  try
    const Builder = NewFormBuilder('4 0 R');
    try
      Builder.AddObject(4, '<< /T (Approval) /FT /Sig /V 5 0 R >>');
      // The security handler leaves /Contents of a /Type /Sig dictionary as it is and decrypts the other strings
      Builder.AddObject(5, Format('<< /Type /Sig /Filter /Adobe.PPKLite /Contents %s /Reason %s /ByteRange [0 10 20 30] >>',
                                  [Encryption.HexString(5, RawContents, False), Encryption.HexString(5, ReasonText, True)]));
      Builder.AddObject(6, Encryption.EncryptionDictionary(1, ''));
      const IdHex = TTestRc4Encryption.Hex(DocumentId);
      Builder.TrailerExtra := Format('/Encrypt 6 0 R /ID [<%s> <%s>]', [IdHex, IdHex]);
      const Document = LoadBuilder(Builder);

      Assert.IsTrue(Document.IsEncrypted);
      Assert.AreEqual<Integer>(1, Length(Document.Signatures));
      const Signature = Document.Signatures[0];
      Assert.AreEqual(ReasonText, Signature.Reason);
      Assert.AreEqual(TTestRc4Encryption.Hex(TTestRc4Encryption.Ascii(RawContents)), TTestRc4Encryption.Hex(Signature.Contents));
    finally
      Builder.Free;
    end;
  finally
    Encryption.Free;
  end;
end;

procedure TApiSignatureTests.TestSignatureInObjectStreamWithXrefStream;
begin
  const Builder = NewFormBuilder('4 0 R');
  try
    Builder.AddCompressedObject(4, '<< /T (Approval) /FT /Sig /V 5 0 R >>', 7);
    Builder.AddCompressedObject(5, Format('<< %s /ByteRange [0 10 20 30] >>', [SignedEntries]), 7);
    const Document = Load(Builder.Build(TXrefStyle.Stream));

    Assert.AreEqual<Integer>(1, Length(Document.Signatures));
    Assert.AreEqual('Jan Jansen', Document.Signatures[0].Name);
    Assert.AreEqual<Integer>(5, Length(Document.Signatures[0].Contents));
  finally
    Builder.Free;
  end;
end;

procedure TApiSignatureTests.TestByteRangeToTheEndCoversTheWholeDocument;
begin
  const Data = SignedFile;
  const Document = Load(Data);

  const Signature = Document.Signatures[0];
  Assert.AreEqual<Int64>(Length(Data), Signature.ByteRange[2] + Signature.ByteRange[3]);
  Assert.IsTrue(Signature.CoversWholeDocument);
end;

procedure TApiSignatureTests.TestIncrementalUpdateAfterSigningIsNotCovered;
begin
  const Signed = SignedFile;

  const Update = TTestPdfBuilder.Create;
  try
    Update.AddObject(3, '<< /Fields [4 0 R 30 0 R] /SigFlags 3 >>');
    Update.AddObject(30, '<< /T (added) /FT /Tx /V (after signing) >>');
    Update.SetRoot(1);
    Update.MinimumSize := 31;
    const Updated = Update.AppendIncrementalUpdate(Signed, TXrefStyle.Table);
    const Document = Load(Updated);

    Assert.AreEqual<Integer>(2, Length(Document.Fields));
    Assert.AreEqual<Integer>(1, Length(Document.Signatures));
    Assert.AreEqual<Int64>(Length(Signed), Document.Signatures[0].ByteRange[2] + Document.Signatures[0].ByteRange[3]);
    Assert.IsFalse(Document.Signatures[0].CoversWholeDocument);
  finally
    Update.Free;
  end;
end;

// Two ranges from offset 0 to the end of the file do not cover the file when the gap between them holds its objects
procedure TApiSignatureTests.TestGapThatHoldsMoreThanTheContentsIsNotCovered;
begin
  const EdgeLength = 10;
  const Unsigned = UnsignedFile;
  const Data = TSignatureTestFile.WithByteRange(Unsigned, 0, EdgeLength, Length(Unsigned) - EdgeLength, EdgeLength);
  const Document = Load(Data);

  const Signature = Document.Signatures[0];
  Assert.AreEqual<Int64>(Length(Data), Signature.ByteRange[2] + Signature.ByteRange[3]);
  Assert.IsFalse(Signature.CoversWholeDocument);
end;

procedure TApiSignatureTests.TestMoreThanTwoRangesAreNotCovered;
begin
  const Builder = NewFormBuilder('4 0 R');
  try
    Builder.AddObject(4, Format('<< /T (Approval) /FT /Sig /V << %s /ByteRange [0 10 20 10 40 %s] >> >>', [SignedEntries, LastLengthPlaceholder]));
    const Data = Builder.Build(TXrefStyle.Table);
    const LastLength = TEncoding.ASCII.GetBytes(Format('%.10d', [Length(Data) - 40]));
    Move(LastLength[0], Data[TSignatureTestFile.OffsetOf(Data, LastLengthPlaceholder)], Length(LastLength));
    const Document = Load(Data);

    const Ranges = Document.Signatures[0].ByteRange;
    Assert.AreEqual<Integer>(6, Length(Ranges));
    Assert.AreEqual<Int64>(Length(Data), Ranges[4] + Ranges[5], 'the last range ends at the end of the file');
    Assert.IsFalse(Document.Signatures[0].CoversWholeDocument);
  finally
    Builder.Free;
  end;
end;

procedure TApiSignatureTests.TestMalformedByteRangeIsLoggedNotRaised;
begin
  const Builder = NewFormBuilder('4 0 R 5 0 R 6 0 R');
  try
    Builder.AddObject(4, '<< /T (text) /FT /Sig /V << /ByteRange (0 10 20 30) >> >>');
    Builder.AddObject(5, '<< /T (odd) /FT /Sig /V << /ByteRange [0 10 20] >> >>');
    Builder.AddObject(6, '<< /T (names) /FT /Sig /V << /ByteRange [0 /Ten 20 30] >> >>');
    const Document = LoadBuilder(Builder);

    const Signatures = Document.Signatures;
    Assert.AreEqual<Integer>(3, Length(Signatures));
    Assert.AreEqual<Integer>(0, Length(Signatures[0].ByteRange));
    Assert.IsFalse(Signatures[0].CoversWholeDocument);
    Assert.IsTrue(HasLogLine('is no array'));
    Assert.IsFalse(Signatures[1].CoversWholeDocument);
    Assert.IsTrue(HasLogLine('has 3 values'));
    Assert.AreEqual<Int64>(-1, Signatures[2].ByteRange[1]);
    Assert.IsFalse(Signatures[2].CoversWholeDocument);
    Assert.IsTrue(HasLogLine('holds no number'));
  finally
    Builder.Free;
  end;
end;

procedure TApiSignatureTests.TestValueThatIsNoDictionaryIsLoggedNotRaised;
begin
  const Builder = NewFormBuilder('4 0 R 5 0 R');
  try
    Builder.AddObject(4, '<< /T (broken) /FT /Sig /V (signed) >>');
    Builder.AddObject(5, '<< /T (missing) /FT /Sig /V 40 0 R >>');
    const Document = LoadBuilder(Builder);

    Assert.AreEqual<Integer>(0, Length(Document.Signatures));
    Assert.IsFalse(Document.HasSignature);
    Assert.IsNull(Document.Fields[0].Signature);
    Assert.IsNull(Document.Fields[1].Signature);
    Assert.IsTrue(HasLogLine('/V of signature field ''broken'' is no dictionary'));
  finally
    Builder.Free;
  end;
end;

procedure TApiSignatureTests.TestSignatureOutlivesTheDocumentReference;
begin
  const Builder = NewFormBuilder('4 0 R');
  try
    Builder.AddObject(4, Format('<< /T (Approval) /FT /Sig /V << %s >> >>', [SignedEntries]));
    var Signature: IPdfSignature;
    var Document := LoadBuilder(Builder);
    Signature := Document.Signatures[0];
    Document := nil;

    Assert.AreEqual('Approved', Signature.Reason);
    Assert.AreEqual<Integer>(5, Length(Signature.Contents));
  finally
    Builder.Free;
  end;
end;

end.
