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
  // Fills in the /ByteRange of a test file, as a signer does once the place of the signature value is known
  TSignatureTestFile = record
  public
    // Stands in a file for the /ByteRange that is filled in afterwards; it keeps the length of the file
    const ByteRangePlaceholder = '[0000000000 0000000000 0000000000 0000000000]';

    // The file with its one placeholder replaced by the four values
    class function WithByteRange(const Data: TBytes; const Offset1, Length1, Offset2, Length2: Int64): TBytes; static;
    // The file with its one placeholder replaced by this text, which is as long as the placeholder
    class function WithByteRangeText(const Data: TBytes; const ByteRangeText: string): TBytes; static;
    // The file with its one placeholder replaced by the two ranges around its one GapText, the text of a string
    class function SignedAround(const Data: TBytes; const GapText: string): TBytes; static;
    // Where the one GapText of the file starts
    class function OffsetOf(const Data: TBytes; const GapText: string): Int64; static;
  end;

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
    // The file of a document whose only field is signed with these entries and a /ByteRange placeholder
    function FileWithSignature(const Entries: string): TBytes;
    function OpenSignatureOf(const Data: TBytes): TPDSignature;
    function CoversItsFile(const Signature: TPDSignature): Boolean;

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
    [TestCase('The gap is the contents', '0,0,0,0,True')]
    [TestCase('Not from the start', '1,-1,0,0,False')]
    [TestCase('Gap starts one byte early', '0,-1,0,0,False')]
    [TestCase('Gap starts one byte late', '0,1,0,0,False')]
    [TestCase('Gap ends one byte late', '0,0,1,-1,False')]
    [TestCase('Gap ends one byte early', '0,0,-1,1,False')]
    [TestCase('Ends before the end of the file', '0,0,0,-1,False')]
    [TestCase('Ends behind the end of the file', '0,0,0,1,False')]
    procedure TestCoversFileOnlyForTheExactGapAroundTheContents(const Offset1Delta, Length1Delta, Offset2Delta, Length2Delta: Integer; const Expected: Boolean);

    [Test]
    [TestCase('One pair', '0 50')]
    [TestCase('Three pairs', '0 10 20 10 40 10')]
    [TestCase('Odd count', '0 10 20')]
    [TestCase('Empty', '')]
    [TestCase('Negative length', '0 10 70 -20')]
    [TestCase('Second range before the first', '0 30 20 30')]
    [TestCase('Overflow', '0 10 20 9223372036854775807')]
    [TestCase('Lowest offset', '0 10 -9223372036854775808 30')]
    procedure TestMalformedByteRangeDoesNotCoverTheFile(const ByteRange: string);

    [Test]
    [TestCase('First offset', '0')]
    [TestCase('First length', '1')]
    [TestCase('Second offset', '2')]
    [TestCase('Second length', '3')]
    procedure TestByteRangeValueWrittenAsARealDoesNotCoverTheFile(const RealIndex: Integer);

    [Test]
    procedure TestGapOverOtherObjectsDoesNotCoverTheFile;

    [Test]
    procedure TestGapAroundAnotherStringDoesNotCoverTheFile;

    [Test]
    [TestCase('White space between the digits', '<30 82 01 00A0>,True')]
    [TestCase('Lower case digits', '<30820100a0>,True')]
    [TestCase('Odd number of digits', '<30820100A>,True')]
    [TestCase('As much white space as digits', '<3 0 8 2 0 1 0 0 A 0 >,True')]
    [TestCase('More white space than digits', '<3 0 8 2 0 1 0 0 A 0  >,False')]
    [TestCase('A byte that is no digit', '<30820100A0zz>,False')]
    [TestCase('Literal string', '(signed),False')]
    procedure TestCoversFileForContentsWrittenAs(const ContentsText: string; const Expected: Boolean);

    [Test]
    procedure TestSignatureWithoutContentsDoesNotCoverTheFile;

    [Test]
    procedure TestCoversFileKeepsThePositionOfTheSource;

    [Test]
    procedure TestDocumentGivesTheAnswerOfTheSignature;

    [Test]
    procedure TestDocumentWorksOutTheCoverageOnceForEachDictionary;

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

const
  SampleContentsText = '<30820100A0>';

{ TSignatureTestFile }

class function TSignatureTestFile.OffsetOf(const Data: TBytes; const GapText: string): Int64;
begin
  const Pattern = TEncoding.ASCII.GetBytes(GapText);
  Result := -1;
  var MatchCount := 0;
  for var Start := 0 to Length(Data) - Length(Pattern) do
  begin
    if CompareMem(@Data[Start], @Pattern[0], Length(Pattern)) then
    begin
      Result := Start;
      Inc(MatchCount);
    end;
  end;
  Assert.AreEqual<Integer>(1, MatchCount, 'The file has the text of the gap once');
end;

class function TSignatureTestFile.WithByteRange(const Data: TBytes; const Offset1, Length1, Offset2, Length2: Int64): TBytes;
begin
  Result := WithByteRangeText(Data, Format('[%.10d %.10d %.10d %.10d]', [Offset1, Length1, Offset2, Length2]));
end;

class function TSignatureTestFile.WithByteRangeText(const Data: TBytes; const ByteRangeText: string): TBytes;
begin
  const Position = OffsetOf(Data, ByteRangePlaceholder);
  const ByteRange = TEncoding.ASCII.GetBytes(ByteRangeText);
  Assert.AreEqual<Integer>(ByteRangePlaceholder.Length, Length(ByteRange), 'The values keep the length of the file');
  Result := Copy(Data);
  Move(ByteRange[0], Result[Position], Length(ByteRange));
end;

class function TSignatureTestFile.SignedAround(const Data: TBytes; const GapText: string): TBytes;
begin
  const GapStart = OffsetOf(Data, GapText);
  const GapEnd = GapStart + GapText.Length;
  Result := WithByteRange(Data, 0, GapStart, GapEnd, Length(Data) - GapEnd);
end;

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

function TSignatureTests.FileWithSignature(const Entries: string): TBytes;
begin
  const Builder = NewFormBuilder('4 0 R');
  try
    Builder.AddObject(4, Format('<< /T (sig) /FT /Sig /V << /Type /Sig %s /ByteRange %s >> >>', [Entries, TSignatureTestFile.ByteRangePlaceholder]));
    Result := Builder.Build(TXrefStyle.Table);
  finally
    Builder.Free;
  end;
end;

function TSignatureTests.OpenSignatureOf(const Data: TBytes): TPDSignature;
begin
  const Signatures = FDocuments.OpenBytes(Data).GetSignatureDictionaries;
  Assert.AreEqual<Integer>(1, Length(Signatures));
  Result := Signatures[0];
end;

function TSignatureTests.CoversItsFile(const Signature: TPDSignature): Boolean;
begin
  Result := Signature.CoversFile(FDocuments.Document.CosDocument.Source);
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
  Assert.IsFalse(CoversItsFile(Signature));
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
  Assert.IsFalse(CoversItsFile(Signature));
  Assert.IsTrue(FDocuments.HasLogLine('/ByteRange of a signature is no array'));
end;

procedure TSignatureTests.TestCoversFileOnlyForTheExactGapAroundTheContents(const Offset1Delta, Length1Delta, Offset2Delta, Length2Delta: Integer; const Expected: Boolean);
begin
  const Unsigned = FileWithSignature(Format('/Contents %s', [SampleContentsText]));
  const GapStart = TSignatureTestFile.OffsetOf(Unsigned, SampleContentsText);
  const GapEnd = GapStart + SampleContentsText.Length;
  const Data = TSignatureTestFile.WithByteRange(Unsigned,
                                                Offset1Delta,
                                                GapStart + Length1Delta,
                                                GapEnd + Offset2Delta,
                                                Length(Unsigned) - GapEnd + Length2Delta);

  const Actual = CoversItsFile(OpenSignatureOf(Data));

  Assert.AreEqual(Expected, Actual);
end;

procedure TSignatureTests.TestMalformedByteRangeDoesNotCoverTheFile(const ByteRange: string);
begin
  const Signature = SignatureWith(Format('/Contents %s /ByteRange [%s]', [SampleContentsText, ByteRange]));

  Assert.IsFalse(CoversItsFile(Signature));
end;

// The exact ranges around the contents, with one of the four values written with a decimal point
procedure TSignatureTests.TestByteRangeValueWrittenAsARealDoesNotCoverTheFile(const RealIndex: Integer);
begin
  const Unsigned = FileWithSignature(Format('/Contents %s', [SampleContentsText]));
  const GapStart = TSignatureTestFile.OffsetOf(Unsigned, SampleContentsText);
  const GapEnd = GapStart + SampleContentsText.Length;
  const Values: TArray<Int64> = [0, GapStart, GapEnd, Length(Unsigned) - GapEnd];
  var Texts: TArray<string>;
  SetLength(Texts, Length(Values));
  for var Index := 0 to High(Values) do
  begin
    if Index = RealIndex then
    begin
      Texts[Index] := Format('%.8d.0', [Values[Index]]);
    end
    else
    begin
      Texts[Index] := Format('%.10d', [Values[Index]]);
    end;
  end;
  const Data = TSignatureTestFile.WithByteRangeText(Unsigned, Format('[%s]', [string.Join(' ', Texts)]));
  const Signature = OpenSignatureOf(Data);
  Assert.AreEqual<Int64>(GapStart, Signature.ByteRange[1], 'the value is read as the same number');

  Assert.IsFalse(CoversItsFile(Signature));
end;

// Two ranges that start at offset 0 and end at the end of the file, with every object of the file in the gap
procedure TSignatureTests.TestGapOverOtherObjectsDoesNotCoverTheFile;
begin
  const EdgeLength = 10;
  const Unsigned = FileWithSignature(Format('/Contents %s', [SampleContentsText]));
  const Data = TSignatureTestFile.WithByteRange(Unsigned, 0, EdgeLength, Length(Unsigned) - EdgeLength, EdgeLength);

  Assert.IsFalse(CoversItsFile(OpenSignatureOf(Data)));
end;

procedure TSignatureTests.TestGapAroundAnotherStringDoesNotCoverTheFile;
begin
  const OtherText = '<FFFFFFFFFF>';
  const Unsigned = FileWithSignature(Format('/Contents %s /Other %s', [SampleContentsText, OtherText]));
  const Data = TSignatureTestFile.SignedAround(Unsigned, OtherText);

  Assert.IsFalse(CoversItsFile(OpenSignatureOf(Data)));
end;

procedure TSignatureTests.TestCoversFileForContentsWrittenAs(const ContentsText: string; const Expected: Boolean);
begin
  const Unsigned = FileWithSignature(Format('/Contents %s', [ContentsText]));
  const Data = TSignatureTestFile.SignedAround(Unsigned, ContentsText);
  const Signature = OpenSignatureOf(Data);
  Assert.IsTrue(Length(Signature.Contents) > 0, 'the parser reads the contents');

  const Actual = CoversItsFile(Signature);

  Assert.AreEqual(Expected, Actual);
end;

procedure TSignatureTests.TestSignatureWithoutContentsDoesNotCoverTheFile;
begin
  const OtherText = '<30820100A0>';
  const Unsigned = FileWithSignature(Format('/Other %s', [OtherText]));
  const Data = TSignatureTestFile.SignedAround(Unsigned, OtherText);

  Assert.IsFalse(CoversItsFile(OpenSignatureOf(Data)));
end;

procedure TSignatureTests.TestCoversFileKeepsThePositionOfTheSource;
begin
  const PositionBefore = 7;
  const Unsigned = FileWithSignature(Format('/Contents %s', [SampleContentsText]));
  const Signature = OpenSignatureOf(TSignatureTestFile.SignedAround(Unsigned, SampleContentsText));
  const Source = FDocuments.Document.CosDocument.Source;
  Source.Seek(PositionBefore);

  const Actual = Signature.CoversFile(Source);

  Assert.IsTrue(Actual);
  Assert.AreEqual<Int64>(PositionBefore, Source.GetPosition);
end;

procedure TSignatureTests.TestDocumentGivesTheAnswerOfTheSignature;
begin
  const Unsigned = FileWithSignature(Format('/Contents %s', [SampleContentsText]));
  const Signature = OpenSignatureOf(TSignatureTestFile.SignedAround(Unsigned, SampleContentsText));

  Assert.IsTrue(FDocuments.Document.SignatureCoversFile(Signature));
  Assert.IsTrue(FDocuments.Document.SignatureCoversFile(Signature), 'the second call gives the same answer');
end;

// Two fields share one /V. Its /ByteRange is logged each time the coverage is worked out.
procedure TSignatureTests.TestDocumentWorksOutTheCoverageOnceForEachDictionary;
begin
  const LogFragment = 'has 3 values';
  const Builder = NewFormBuilder('4 0 R 5 0 R');
  try
    Builder.AddObject(4, '<< /T (first) /FT /Sig /V 6 0 R >>');
    Builder.AddObject(5, '<< /T (second) /FT /Sig /V 6 0 R >>');
    Builder.AddObject(6, '<< /Type /Sig /ByteRange [0 10 20] >>');
    const Document = FDocuments.Open(Builder);
    const Signatures = Document.GetSignatureDictionaries;
    Assert.AreEqual<Integer>(2, Length(Signatures));

    for var Signature in Signatures do
    begin
      Assert.IsFalse(Document.SignatureCoversFile(Signature));
      Assert.IsFalse(Document.SignatureCoversFile(Signature));
    end;

    var LoggedCount := 0;
    for var Line in FDocuments.LogLines do
    begin
      if Line.Contains(LogFragment) then
      begin
        Inc(LoggedCount);
      end;
    end;
    Assert.AreEqual<Integer>(1, LoggedCount);
  finally
    Builder.Free;
  end;
end;

procedure TSignatureTests.TestOddByteRangeIsLogged;
begin
  const Signature = SignatureWith('/ByteRange [0 10 20]');

  Assert.IsFalse(CoversItsFile(Signature));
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
