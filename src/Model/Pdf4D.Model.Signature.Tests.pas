// Copyright 2026 GDK Software
// Licensed under the Apache License, Version 2.0; see the LICENSE file.
unit Pdf4D.Model.Signature.Tests;

interface

uses
  System.SysUtils,
  DUnitX.TestFramework,
  Pdf4D.Model.Signature,
  Pdf4D.Model.Tests.Support,
  Pdf4D.Tests.PdfBuilder;

type
  [TestFixture]
  [Category('Core')]
  TSignatureTests = class
  private
    FDocuments: TModelTestDocuments;

    function NewFormBuilder(const Fields: string): TTestPdfBuilder;
    // The signature of the first signature field that has one
    function OpenSignature(const Builder: TTestPdfBuilder): TPDSignature;
    // A document whose only field is signed with a dictionary that has these entries
    function SignatureWith(const Entries: string): TPDSignature;

  public
    [Setup]
    procedure Setup;

    [TearDown]
    procedure TearDown;

    [Test]
    procedure TestTextEntries;

    [Test]
    procedure TestFilterMayBeAString;

    [Test]
    procedure TestMissingEntriesGiveEmptyValues;

    [Test]
    procedure TestSignDateWithTimeZone;

    [Test]
    procedure TestSignDateThatIsNoDateIsAbsent;

    [Test]
    procedure TestContentsAreTheBytesOfTheString;

    [Test]
    procedure TestByteRangeValues;

    [Test]
    procedure TestByteRangeItemThatIsNoDirectNumberGivesMinusOneAndIsLogged;

    [Test]
    procedure TestByteRangeThatIsNoArrayIsEmptyAndLogged;

    [Test]
    [TestCase('Whole file', '0 10 20 30,50,True')]
    [TestCase('Shorter file', '0 10 20 30,49,False')]
    [TestCase('Longer file', '0 10 20 30,51,False')]
    [TestCase('Two pairs adjacent', '0 10 10 40,50,True')]
    [TestCase('One pair', '0 50,50,True')]
    [TestCase('Three pairs', '0 10 20 10 40 10,50,True')]
    [TestCase('Not from the start', '1 9 20 30,50,False')]
    [TestCase('Overlapping', '0 30 20 30,50,False')]
    [TestCase('Negative length', '0 10 70 -20,50,False')]
    [TestCase('Odd count', '0 10 20,50,False')]
    [TestCase('Empty', ',0,False')]
    [TestCase('Overflow', '0 10 20 9223372036854775807,50,False')]
    procedure TestCoversFile(const ByteRange: string; const FileLength: Int64; const Expected: Boolean);

    [Test]
    procedure TestOddByteRangeIsLogged;

    [Test]
    procedure TestSignatureDictionariesFollowTheFieldTree;

    [Test]
    procedure TestValueIsTheOwnValueOfTheField;

    [Test]
    procedure TestValueThatIsNoDictionaryIsLogged;

    [Test]
    procedure TestNoFormGivesNoSignatureFields;
  end;

implementation

uses
  Pdf4D.Model.Field;

{ TSignatureTests }

procedure TSignatureTests.Setup;
begin
  FDocuments := TModelTestDocuments.Create;
end;

procedure TSignatureTests.TearDown;
begin
  FDocuments.Free;
end;

function TSignatureTests.NewFormBuilder(const Fields: string): TTestPdfBuilder;
begin
  Result := TModelTestDocuments.NewBuilderWithPages(1, '/AcroForm 3 0 R');
  try
    Result.AddObject(3, Format('<< /Fields [%s] /SigFlags 3 >>', [Fields]));
  except
    Result.Free;
    raise;
  end;
end;

function TSignatureTests.OpenSignature(const Builder: TTestPdfBuilder): TPDSignature;
begin
  const Signatures = FDocuments.Open(Builder).GetSignatureDictionaries;
  Assert.AreEqual<Integer>(1, Length(Signatures));
  Result := Signatures[0];
end;

function TSignatureTests.SignatureWith(const Entries: string): TPDSignature;
begin
  const Builder = NewFormBuilder('4 0 R');
  try
    Builder.AddObject(4, Format('<< /T (sig) /FT /Sig /V << /Type /Sig %s >> >>', [Entries]));
    Result := OpenSignature(Builder);
  finally
    Builder.Free;
  end;
end;

procedure TSignatureTests.TestTextEntries;
begin
  const Signature = SignatureWith('/Filter /Adobe.PPKLite /SubFilter /adbe.pkcs7.detached /Name (Jan Jansen) ' +
                                  '/Reason (Approved) /Location (Hengelo) /ContactInfo (jan@example.com)');

  Assert.AreEqual('Adobe.PPKLite', Signature.Filter);
  Assert.AreEqual('adbe.pkcs7.detached', Signature.SubFilter);
  Assert.AreEqual('Jan Jansen', Signature.Name);
  Assert.AreEqual('Approved', Signature.Reason);
  Assert.AreEqual('Hengelo', Signature.Location);
  Assert.AreEqual('jan@example.com', Signature.ContactInfo);
end;

procedure TSignatureTests.TestFilterMayBeAString;
begin
  const Signature = SignatureWith('/Filter (Adobe.PPKLite) /SubFilter (ETSI.CAdES.detached) /Name /NotAString');

  Assert.AreEqual('Adobe.PPKLite', Signature.Filter);
  Assert.AreEqual('ETSI.CAdES.detached', Signature.SubFilter);
  // getString only takes a string
  Assert.AreEqual('', Signature.Name);
end;

procedure TSignatureTests.TestMissingEntriesGiveEmptyValues;
begin
  const Signature = SignatureWith('');

  Assert.AreEqual('', Signature.Filter);
  Assert.AreEqual('', Signature.Reason);
  Assert.AreEqual<Integer>(0, Length(Signature.ByteRange));
  Assert.AreEqual<Integer>(0, Length(Signature.Contents));
  var Value: TDateTime;
  var OffsetMinutes: Integer;
  Assert.IsFalse(Signature.TryGetSignDate(Value, OffsetMinutes));
  Assert.IsFalse(Signature.CoversFile(100));
end;

procedure TSignatureTests.TestSignDateWithTimeZone;
begin
  const Signature = SignatureWith('/M (D:20260304100130+02''00'')');

  var Value: TDateTime;
  var OffsetMinutes: Integer;
  Assert.IsTrue(Signature.TryGetSignDate(Value, OffsetMinutes));
  Assert.AreEqual(EncodeDate(2026, 3, 4) + EncodeTime(10, 1, 30, 0), Value, 1 / (24 * 3600 * 1000));
  Assert.AreEqual<Integer>(120, OffsetMinutes);
end;

procedure TSignatureTests.TestSignDateThatIsNoDateIsAbsent;
begin
  const Signature = SignatureWith('/M (yesterday)');

  var Value: TDateTime;
  var OffsetMinutes: Integer;
  Assert.IsFalse(Signature.TryGetSignDate(Value, OffsetMinutes));
end;

procedure TSignatureTests.TestContentsAreTheBytesOfTheString;
begin
  const Signature = SignatureWith('/Contents <3082000A0B00>');

  const Contents = Signature.Contents;
  Assert.AreEqual<Integer>(6, Length(Contents));
  Assert.AreEqual<Byte>($30, Contents[0]);
  Assert.AreEqual<Byte>($82, Contents[1]);
  Assert.AreEqual<Byte>($00, Contents[5]);
end;

procedure TSignatureTests.TestByteRangeValues;
begin
  const Signature = SignatureWith('/ByteRange [0 840 960 3000000000]');

  const Ranges = Signature.ByteRange;
  Assert.AreEqual<Integer>(4, Length(Ranges));
  Assert.AreEqual<Int64>(0, Ranges[0]);
  Assert.AreEqual<Int64>(840, Ranges[1]);
  Assert.AreEqual<Int64>(960, Ranges[2]);
  Assert.AreEqual<Int64>(3000000000, Ranges[3]);
end;

procedure TSignatureTests.TestByteRangeItemThatIsNoDirectNumberGivesMinusOneAndIsLogged;
begin
  const Builder = NewFormBuilder('4 0 R');
  try
    Builder.AddObject(4, '<< /T (sig) /FT /Sig /V << /ByteRange [0 5 0 R 20 (x)] >> >>');
    Builder.AddObject(5, '10');
    const Ranges = OpenSignature(Builder).ByteRange;

    Assert.AreEqual<Integer>(4, Length(Ranges));
    Assert.AreEqual<Int64>(-1, Ranges[1]);
    Assert.AreEqual<Int64>(20, Ranges[2]);
    Assert.AreEqual<Int64>(-1, Ranges[3]);
    Assert.IsTrue(FDocuments.HasLogLine('holds no number at position 1'));
  finally
    Builder.Free;
  end;
end;

procedure TSignatureTests.TestByteRangeThatIsNoArrayIsEmptyAndLogged;
begin
  const Signature = SignatureWith('/ByteRange (0 10 20 30)');

  Assert.AreEqual<Integer>(0, Length(Signature.ByteRange));
  Assert.IsFalse(Signature.CoversFile(50));
  Assert.IsTrue(FDocuments.HasLogLine('/ByteRange of a signature is no array'));
end;

procedure TSignatureTests.TestCoversFile(const ByteRange: string; const FileLength: Int64; const Expected: Boolean);
begin
  const Signature = SignatureWith(Format('/ByteRange [%s]', [ByteRange]));

  Assert.AreEqual<Boolean>(Expected, Signature.CoversFile(FileLength));
end;

procedure TSignatureTests.TestOddByteRangeIsLogged;
begin
  const Signature = SignatureWith('/ByteRange [0 10 20]');

  Assert.IsFalse(Signature.CoversFile(20));
  Assert.IsTrue(FDocuments.HasLogLine('has 3 values'));
end;

procedure TSignatureTests.TestSignatureDictionariesFollowTheFieldTree;
begin
  const Builder = NewFormBuilder('4 0 R 9 0 R');
  try
    // form: a (signed, indirect /V), b (text), c (unsigned), inner.d (signed, widget merged with the field); e (signed)
    Builder.AddObject(4, '<< /T (form) /Kids [5 0 R 6 0 R 7 0 R 8 0 R] >>');
    Builder.AddObject(5, '<< /T (a) /FT /Sig /Parent 4 0 R /V 20 0 R >>');
    Builder.AddObject(6, '<< /T (b) /FT /Tx /Parent 4 0 R /V (text) >>');
    Builder.AddObject(7, '<< /T (c) /FT /Sig /Parent 4 0 R >>');
    Builder.AddObject(8, '<< /T (inner) /Parent 4 0 R /Kids [21 0 R] >>');
    Builder.AddObject(21, '<< /T (d) /FT /Sig /Parent 8 0 R /Subtype /Widget /Rect [0 0 10 10] /P 10 0 R /V << /Name (D) >> >>');
    Builder.AddObject(9, '<< /T (e) /FT /Sig /V << /Name (E) >> >>');
    Builder.AddObject(20, '<< /Type /Sig /Name (A) >>');
    const Document = FDocuments.Open(Builder);

    const Fields = Document.GetSignatureFields;
    Assert.AreEqual<Integer>(4, Length(Fields));
    Assert.AreEqual('form.a', Fields[0].FullyQualifiedName);
    Assert.AreEqual('form.c', Fields[1].FullyQualifiedName);
    Assert.AreEqual('form.inner.d', Fields[2].FullyQualifiedName);
    Assert.AreEqual('e', Fields[3].FullyQualifiedName);

    const Signatures = Document.GetSignatureDictionaries;
    Assert.AreEqual<Integer>(3, Length(Signatures));
    Assert.AreEqual('A', Signatures[0].Name);
    Assert.AreEqual('D', Signatures[1].Name);
    Assert.AreEqual('E', Signatures[2].Name);
  finally
    Builder.Free;
  end;
end;

procedure TSignatureTests.TestValueIsTheOwnValueOfTheField;
begin
  const Builder = NewFormBuilder('4 0 R');
  try
    // getCOSDictionary(V) on the field itself: the /V of the parent is not inherited
    Builder.AddObject(4, '<< /T (parent) /V << /Name (P) >> /Kids [5 0 R] >>');
    Builder.AddObject(5, '<< /T (child) /FT /Sig /Parent 4 0 R >>');
    const Document = FDocuments.Open(Builder);

    Assert.AreEqual<Integer>(1, Length(Document.GetSignatureFields));
    Assert.AreEqual<Integer>(0, Length(Document.GetSignatureDictionaries));
  finally
    Builder.Free;
  end;
end;

procedure TSignatureTests.TestValueThatIsNoDictionaryIsLogged;
begin
  const Builder = NewFormBuilder('4 0 R');
  try
    Builder.AddObject(4, '<< /T (sig) /FT /Sig /V (signed) >>');
    const Document = FDocuments.Open(Builder);

    Assert.AreEqual<Integer>(0, Length(Document.GetSignatureDictionaries));
    var Signature: TPDSignature;
    Assert.IsFalse(Document.GetSignatureFields[0].TryGetSignature(Signature));
    Assert.IsNull(Signature);
    Assert.IsTrue(FDocuments.HasLogLine('/V of signature field ''sig'' is no dictionary'));
  finally
    Builder.Free;
  end;
end;

procedure TSignatureTests.TestNoFormGivesNoSignatureFields;
begin
  const Builder = TModelTestDocuments.NewBuilderWithPages(1, '');
  try
    const Document = FDocuments.Open(Builder);

    Assert.AreEqual<Integer>(0, Length(Document.GetSignatureFields));
    Assert.AreEqual<Integer>(0, Length(Document.GetSignatureDictionaries));
  finally
    Builder.Free;
  end;
end;

end.
