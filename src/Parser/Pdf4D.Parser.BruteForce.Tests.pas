// Copyright 2026 GDK Software
// Licensed under the Apache License, Version 2.0; see the LICENSE file.
unit Pdf4D.Parser.BruteForce.Tests;

interface

uses
  System.SysUtils,
  System.Classes,
  System.Generics.Collections,
  DUnitX.TestFramework,
  Pdf4D.Common.Defines,
  Pdf4D.Cos.Dictionary,
  Pdf4D.Cos.Document,
  Pdf4D.Tests.PdfBuilder;

type
  [TestFixture]
  [Category('Core')]
  TBruteForceParserTests = class
  private
    FDocument: TCosDocument;
    FLogLines: TList<string>;

    function Ascii(const Text: string): TBytes;
    function MinimalBuilder: TTestPdfBuilder;
    function Load(const Data: TBytes): TCosDocument;
    function CutAfterLastEndObj(const Data: TBytes): TBytes;
    function IndexOf(const Data: TBytes; const Text: string): Integer;
    function RootOf(const Document: TCosDocument): TCosDictionary;
    function HasLogLine(const Fragment: string): Boolean;
    function CorruptedFile(const Delta: Int64): TBytes;
    function TruncationSubject(const Style: TXrefStyle): TBytes;
    procedure AssertTruncationsRecoverOrRaise(const Data: TBytes);
    function NestedStrings(const Count: Integer): TBytes;
    function NestedStreamsWithoutLength(const Count: Integer): TBytes;
    function NestedObjectStreams(const Count: Integer): TBytes;
    function InsideOpenStrings(const Data: TBytes; const Count: Integer): TBytes;
    function PaddedFileWithoutXref: TBytes;
    procedure AssertLoadRaisesLimit(const Data: TBytes);

  public
    [Setup]
    procedure Setup;

    [TearDown]
    procedure TearDown;

    [Test]
    procedure TestWrongXrefOffsetsAreRepaired;

    [Test]
    procedure TestXrefOffsetsBeyondTheEndAreReplacedBySearch;

    [Test]
    procedure TestMissingXrefAndTrailer;

    [Test]
    procedure TestInfoDictionaryIsFound;

    [Test]
    procedure TestLastCatalogIsTheRoot;

    [Test]
    procedure TestRootInObjectStreamIsFound;

    [Test]
    procedure TestWrongStartxrefIsFixedToNearestXrefTable;

    [Test]
    procedure TestTruncatedFileRecoversOrRaises;

    [Test]
    procedure TestTruncatedFileWithXrefStreamRecoversOrRaises;

    [Test]
    procedure TestNoCatalogAnywhereRaises;

    [Test]
    procedure TestManyObjectsWithoutXref;

    [Test]
    procedure TestManyObjectStreamMarkersAreScannedOnce;

    [Test]
    procedure TestPageTreeWithManyMissingKidsIsCheckedInOnePass;

    [Test]
    procedure TestObjectLimitIsTheLimitOfXrefStreams;

    [Test]
    procedure TestStringsThatRunIntoEachOtherRaiseTheLimit;

    [Test]
    procedure TestStreamsThatShareOneEndRaiseTheLimit;

    [Test]
    procedure TestObjectStreamsThatShareOneEndRaiseTheLimit;

    [Test]
    procedure TestManyObjectsInsideOpenStringsRaiseTheLimit;

    [Test]
    procedure TestFewObjectsInsideOpenStringsStillLoad;

    [Test]
    procedure TestMarkersWithoutContentAreSkippedWithoutException;

    [Test]
    [TestCase('Garbage follows', 'garbage,False')]
    [TestCase('An object follows', ',True')]
    [TestCase('A number without a generation follows', '4 x,False')]
    procedure TestOnlyGarbageAfterAnEofMarkerEndsTheSearch(const AfterMarker: string; const ExpectsLaterCatalog: Boolean);
  end;

implementation

uses
  Pdf4D.Cos.Names,
  Pdf4D.Cos.ObjectKey,
  Pdf4D.Cos.PdfArray,
  Pdf4D.Parser.BruteForce,
  Pdf4D.Parser.Pdf;

const
  TruncationStep = 7;
  PdfHeaderLine = '%PDF-1.4'#10;
  NestedObjectCount = 2000;
  SearchExceptionLogFragment = 'An exception occurred during brute force';

{ TBruteForceParserTests }

procedure TBruteForceParserTests.Setup;
begin
  FLogLines := TList<string>.Create;
end;

procedure TBruteForceParserTests.TearDown;
begin
  FreeAndNil(FDocument);
  FLogLines.Free;
end;

function TBruteForceParserTests.Ascii(const Text: string): TBytes;
begin
  Result := TEncoding.ASCII.GetBytes(Text);
end;

function TBruteForceParserTests.MinimalBuilder: TTestPdfBuilder;
begin
  Result := TTestPdfBuilder.Create;
  try
    Result.AddObject(1, '<< /Type /Catalog /Pages 2 0 R >>');
    Result.AddObject(2, '<< /Type /Pages /Kids [3 0 R] /Count 1 >>');
    Result.AddObject(3, '<< /Type /Page /Parent 2 0 R >>');
    Result.SetRoot(1);
  except
    Result.Free;
    raise;
  end;
end;

function TBruteForceParserTests.Load(const Data: TBytes): TCosDocument;
begin
  var Options := TPdfLoadOptions.Default;
  Options.OnLog :=
    procedure(const Level: TPdfLogLevel; const Message: string)
    begin
      FLogLines.Add(Message);
    end;
  Result := TPdfParser.Parse(TBytesStream.Create(Data), True, Options);
end;

// The offset of the last place where Text is
function TBruteForceParserTests.IndexOf(const Data: TBytes; const Text: string): Integer;
begin
  const Pattern = Ascii(Text);
  Result := -1;
  for var Start := 0 to Length(Data) - Length(Pattern) do
  begin
    if CompareMem(@Data[Start], @Pattern[0], Length(Pattern)) then
    begin
      Result := Start;
    end;
  end;
end;

function TBruteForceParserTests.CutAfterLastEndObj(const Data: TBytes): TBytes;
begin
  const Position = IndexOf(Data, 'endobj');
  Assert.IsTrue(Position > 0, 'the file has an endobj');
  Result := Copy(Data, 0, Position + Length('endobj') + 1);
end;

function TBruteForceParserTests.RootOf(const Document: TCosDocument): TCosDictionary;
begin
  Assert.IsTrue(Document.Trailer.TryGetCosDictionary(TCosNames.Root, Result), 'the trailer has a /Root');
end;

function TBruteForceParserTests.HasLogLine(const Fragment: string): Boolean;
begin
  Result := False;
  for var Line in FLogLines do
  begin
    if Line.Contains(Fragment) then
    begin
      Exit(True);
    end;
  end;
end;

function TBruteForceParserTests.CorruptedFile(const Delta: Int64): TBytes;
begin
  const Builder = MinimalBuilder;
  try
    for var Number := 1 to 3 do
    begin
      Builder.CorruptOffset(Number, Delta);
    end;
    Result := Builder.Build(TXrefStyle.Table);
  finally
    Builder.Free;
  end;
end;

procedure TBruteForceParserTests.TestWrongXrefOffsetsAreRepaired;
begin
  FDocument := Load(CorruptedFile(3));

  const Root = RootOf(FDocument);
  Assert.AreEqual(TCosNames.Catalog, Root.GetNameAsString(TCosNames.Type_, ''));
  var Pages: TCosDictionary;
  Assert.IsTrue(Root.TryGetCosDictionary(TCosNames.Pages, Pages));
  Assert.AreEqual<Integer>(1, Pages.GetInt(TCosNames.Count, 0));
  // PDFBox logs this repair at debug level only, so the log has no warning to look for
end;

procedure TBruteForceParserTests.TestXrefOffsetsBeyondTheEndAreReplacedBySearch;
begin
  FDocument := Load(CorruptedFile(100000));

  const Root = RootOf(FDocument);
  Assert.AreEqual(TCosNames.Catalog, Root.GetNameAsString(TCosNames.Type_, ''));
  var Pages: TCosDictionary;
  Assert.IsTrue(Root.TryGetCosDictionary(TCosNames.Pages, Pages));
  Assert.IsTrue(HasLogLine('Replaced read xref table with the results of a brute force search'));
end;

procedure TBruteForceParserTests.TestMissingXrefAndTrailer;
begin
  const Builder = MinimalBuilder;
  try
    FDocument := Load(CutAfterLastEndObj(Builder.Build(TXrefStyle.Table)));
  finally
    Builder.Free;
  end;

  const Root = RootOf(FDocument);
  Assert.AreEqual(TCosNames.Catalog, Root.GetNameAsString(TCosNames.Type_, ''));
  Assert.AreEqual<Int64>(3, FDocument.HighestXRefObjectNumber);
  Assert.IsTrue(FDocument.XrefTable.ContainsKey(TCosObjectKey.Make(2, 0)));
end;

procedure TBruteForceParserTests.TestInfoDictionaryIsFound;
begin
  const Builder = MinimalBuilder;
  try
    Builder.AddObject(4, '<< /Producer (Pdf4D) /Title (Test) >>');
    FDocument := Load(CutAfterLastEndObj(Builder.Build(TXrefStyle.Table)));
  finally
    Builder.Free;
  end;

  var Info: TCosDictionary;
  Assert.IsTrue(FDocument.Trailer.TryGetCosDictionary(TCosNames.Info, Info), 'the trailer has an /Info');
  Assert.IsTrue(Info.ContainsKey(TCosNames.Producer));
end;

procedure TBruteForceParserTests.TestLastCatalogIsTheRoot;
begin
  const Builder = MinimalBuilder;
  try
    Builder.AddObject(4, '<< /Type /Catalog /Pages 2 0 R /Lang (nl) >>');
    FDocument := Load(CutAfterLastEndObj(Builder.Build(TXrefStyle.Table)));
  finally
    Builder.Free;
  end;

  Assert.IsTrue(RootOf(FDocument).ContainsKey(TCosNames.Lang), 'the catalog with the bigger offset wins');
end;

procedure TBruteForceParserTests.TestRootInObjectStreamIsFound;
begin
  const Builder = TTestPdfBuilder.Create;
  try
    Builder.AddObject(3, '<< /Type /Page /Parent 2 0 R >>');
    Builder.AddCompressedObject(1, '<< /Type /Catalog /Pages 2 0 R >>', 4);
    Builder.AddCompressedObject(2, '<< /Type /Pages /Kids [3 0 R] /Count 1 >>', 4);
    Builder.SetRoot(1);
    FDocument := Load(CutAfterLastEndObj(Builder.Build(TXrefStyle.Stream)));
  finally
    Builder.Free;
  end;

  const Root = RootOf(FDocument);
  Assert.AreEqual(TCosNames.Catalog, Root.GetNameAsString(TCosNames.Type_, ''));
  var Pages: TCosDictionary;
  Assert.IsTrue(Root.TryGetCosDictionary(TCosNames.Pages, Pages));
end;

procedure TBruteForceParserTests.TestWrongStartxrefIsFixedToNearestXrefTable;
begin
  const Builder = MinimalBuilder;
  var Data: TBytes;
  try
    Data := Builder.Build(TXrefStyle.Table);
  finally
    Builder.Free;
  end;

  const XrefOffset = IndexOf(Data, #10'xref'#10) + 1;
  const StartxrefValue = IndexOf(Data, 'startxref'#10) + Length('startxref'#10);
  const Correct = IntToStr(XrefOffset);
  Assert.AreEqual(Correct, TEncoding.ASCII.GetString(Data, StartxrefValue, Length(Correct)));
  const Wrong = Ascii(IntToStr(XrefOffset - 4).PadLeft(Length(Correct), '0'));
  Move(Wrong[0], Data[StartxrefValue], Length(Wrong));

  FDocument := Load(Data);

  Assert.AreEqual<Int64>(XrefOffset, FDocument.StartXref);
  Assert.IsFalse(FDocument.XrefTable.Count = 0);
end;

function TBruteForceParserTests.TruncationSubject(const Style: TXrefStyle): TBytes;
begin
  const Builder = TTestPdfBuilder.Create;
  try
    Builder.AddObject(1, '<< /Type /Catalog /Pages 2 0 R >>');
    Builder.AddObject(2, '<< /Type /Pages /Kids [3 0 R] /Count 1 >>');
    Builder.AddObject(3, '<< /Type /Page /Parent 2 0 R /Contents 4 0 R >>');
    Builder.AddStreamObject(4, '', Ascii('0 0 m 10 10 l S'));
    Builder.AddObject(5, '<< /Producer (Pdf4D) >>');
    if Style <> TXrefStyle.Table then
    begin
      Builder.AddCompressedObject(6, '<< /Kind /Packed >>', 7);
      Builder.AddCompressedObject(8, '42', 7);
    end;
    Builder.TrailerExtra := '/Info 5 0 R';
    Builder.SetRoot(1);
    Result := Builder.Build(Style);
  finally
    Builder.Free;
  end;
end;

procedure TBruteForceParserTests.AssertTruncationsRecoverOrRaise(const Data: TBytes);
begin
  var Loaded := 0;
  var Cut := 0;
  while Cut <= Length(Data) do
  begin
    try
      const Document = Load(Copy(Data, 0, Cut));
      try
        Inc(Loaded);
        for var Key in Document.ObjectKeys do
        begin
          Document.GetObjectFromPool(Key).GetObject;
        end;
      finally
        Document.Free;
      end;
    except
      on EPdfParseException do
      begin
        // The file is cut off: an error of the parser is the answer
      end;
      on Failure: Exception do
      begin
        Assert.Fail(Format('Cut at %d of %d bytes raised %s: %s', [Cut, Length(Data), Failure.ClassName, Failure.Message]));
      end;
    end;
    Inc(Cut, TruncationStep);
  end;
  Assert.IsTrue(Loaded > 0, 'some of the cut files load');
  Assert.IsTrue(Loaded < (Length(Data) div TruncationStep), 'the shortest cut files do not load');
end;

procedure TBruteForceParserTests.TestTruncatedFileRecoversOrRaises;
begin
  AssertTruncationsRecoverOrRaise(TruncationSubject(TXrefStyle.Table));
end;

procedure TBruteForceParserTests.TestTruncatedFileWithXrefStreamRecoversOrRaises;
begin
  AssertTruncationsRecoverOrRaise(TruncationSubject(TXrefStyle.Stream));
end;

procedure TBruteForceParserTests.TestNoCatalogAnywhereRaises;
begin
  const Builder = TTestPdfBuilder.Create;
  var Data: TBytes;
  try
    Builder.AddObject(1, '<< /Type /Pages /Kids [] /Count 0 >>');
    Builder.AddObject(2, '<< /A 1 >>');
    Data := CutAfterLastEndObj(Builder.Build(TXrefStyle.Table));
  finally
    Builder.Free;
  end;

  Assert.WillRaiseWithMessageRegex(
    procedure
    begin
      Load(Data).Free;
    end,
    EPdfParseException,
    'Missing root object specification in trailer');
end;

procedure TBruteForceParserTests.TestManyObjectsWithoutXref;
begin
  const ObjectCount = 5000;
  const Builder = MinimalBuilder;
  try
    for var Number := 4 to ObjectCount do
    begin
      Builder.AddObject(Number, Format('<< /Index %d >>', [Number]));
    end;
    FDocument := Load(CutAfterLastEndObj(Builder.Build(TXrefStyle.Table)));
  finally
    Builder.Free;
  end;

  Assert.AreEqual<Integer>(ObjectCount, FDocument.XrefTable.Count);
  Assert.AreEqual<Int64>(ObjectCount, FDocument.HighestXRefObjectNumber);
end;

procedure TBruteForceParserTests.TestManyObjectStreamMarkersAreScannedOnce;
begin
  const Marker = Ascii('/ObjStm /XRef ');
  var Data: TBytes;
  SetLength(Data, Length(Marker) * 40000);
  for var Position := 0 to 39999 do
  begin
    Move(Marker[0], Data[Position * Length(Marker)], Length(Marker));
  end;

  const Builder = MinimalBuilder;
  try
    Builder.AddStreamObject(4, '', Data);
    FDocument := Load(CutAfterLastEndObj(Builder.Build(TXrefStyle.Table)));
  finally
    Builder.Free;
  end;

  Assert.IsTrue(FDocument.Trailer.ContainsKey(TCosNames.Root));
end;

// After a rebuilt trailer the kids that cannot be loaded are removed from the page tree: with many of them, one by one
// would be quadratic
procedure TBruteForceParserTests.TestPageTreeWithManyMissingKidsIsCheckedInOnePass;
begin
  const MissingCount = 30000;
  const Kids = TStringBuilder.Create;
  const Builder = TTestPdfBuilder.Create;
  try
    Kids.Append('3 0 R');
    for var Number := 100 to 100 + MissingCount - 1 do
    begin
      Kids.Append(Format(' %d 0 R', [Number]));
    end;
    Builder.AddObject(1, '<< /Type /Catalog /Pages 2 0 R >>');
    Builder.AddObject(2, Format('<< /Type /Pages /Kids [%s] /Count 1 >>', [Kids.ToString]));
    Builder.AddObject(3, '<< /Type /Page /Parent 2 0 R >>');
    Builder.SetRoot(1);
    FDocument := Load(CutAfterLastEndObj(Builder.Build(TXrefStyle.Table)));
  finally
    Builder.Free;
    Kids.Free;
  end;

  var Pages: TCosDictionary;
  Assert.IsTrue(RootOf(FDocument).TryGetCosDictionary(TCosNames.Pages, Pages));
  var KidsArray: TCosArray;
  Assert.IsTrue(Pages.TryGetCosArray(TCosNames.Kids, KidsArray));
  Assert.AreEqual<Integer>(1, KidsArray.Count);
  Assert.AreEqual<Integer>(1, Pages.GetInt(TCosNames.Count, 0));
end;

procedure TBruteForceParserTests.TestObjectLimitIsTheLimitOfXrefStreams;
begin
  Assert.AreEqual<Integer>(8388607, TBruteForceParser.MaxFoundObjects);
end;

// Every object opens a string that is never closed, so each one runs on to the end of the file
function TBruteForceParserTests.NestedStrings(const Count: Integer): TBytes;
begin
  const Text = TStringBuilder.Create;
  try
    Text.Append(PdfHeaderLine);
    for var Number := 1 to Count do
    begin
      Text.Append(Format('%d 0 obj(', [Number]));
    end;
    Result := Ascii(Text.ToString);
  finally
    Text.Free;
  end;
end;

// Every object starts a stream without a /Length, and the file has one "endstream": each stream is read up to it
function TBruteForceParserTests.NestedStreamsWithoutLength(const Count: Integer): TBytes;
begin
  const Text = TStringBuilder.Create;
  try
    Text.Append(PdfHeaderLine);
    for var Number := 1 to Count do
    begin
      Text.Append(Format('%d 0 obj<<>>stream'#10, [Number]));
    end;
    Text.Append('endstream endobj'#10);
    Result := Ascii(Text.ToString);
  finally
    Text.Free;
  end;
end;

// Every object is an object stream whose /Length ends at the one "endstream" of the file. The trailer names a catalog
// and an info dictionary, so the object streams are read by the search for object streams only.
function TBruteForceParserTests.NestedObjectStreams(const Count: Integer): TBytes;
const
  // Numbers of four digits and a /Length of seven: every head has the same length
  FirstStreamNumber = 1000;
  StreamHead = '%d 0 obj<</Type/ObjStm/N 0/First 0/Length %.7d>>stream'#10;
begin
  Assert.IsTrue(Count <= 9000, 'the object numbers keep four digits');
  const HeadLength = Format(StreamHead, [FirstStreamNumber, 0]).Length;
  const Text = TStringBuilder.Create;
  try
    Text.Append(PdfHeaderLine);
    Text.Append('1 0 obj<</Type/Catalog/Pages 3 0 R>>endobj'#10);
    Text.Append('2 0 obj<</Producer(Pdf4D)>>endobj'#10);
    Text.Append('3 0 obj<</Type/Pages/Kids[]/Count 0>>endobj'#10);
    for var Index := 0 to Count - 1 do
    begin
      const LengthToTheSharedEnd = (Count - 1 - Index) * HeadLength;
      Text.Append(Format(StreamHead, [FirstStreamNumber + Index, LengthToTheSharedEnd]));
    end;
    Text.Append('endstream endobj'#10'trailer<</Root 1 0 R/Info 2 0 R>>'#10);
    Result := Ascii(Text.ToString);
  finally
    Text.Free;
  end;
end;

// Data with Count objects in front of its first object that each open a string; the strings are closed at the end of
// the file. Every one of them spans the whole file, and the objects of Data lie inside them.
function TBruteForceParserTests.InsideOpenStrings(const Data: TBytes; const Count: Integer): TBytes;
begin
  const Opening = TStringBuilder.Create;
  try
    for var Number := 1 to Count do
    begin
      Opening.Append(Format('%d 0 obj(', [1000 + Number]));
    end;
    const HeaderLength = IndexOf(Data, '1 0 obj');
    Assert.IsTrue(HeaderLength > 0, 'the file starts with a header');
    const Closing = StringOfChar(')', Count) + ' endobj'#10;
    Result := Copy(Data, 0, HeaderLength) + Ascii(Opening.ToString) + Copy(Data, HeaderLength) + Ascii(Closing);
  finally
    Opening.Free;
  end;
end;

function TBruteForceParserTests.PaddedFileWithoutXref: TBytes;
begin
  const Builder = MinimalBuilder;
  try
    Builder.AddObject(4, Format('<< /Padding <%s> >>', [StringOfChar('0', 4000)]));
    Result := CutAfterLastEndObj(Builder.Build(TXrefStyle.Table));
  finally
    Builder.Free;
  end;
end;

procedure TBruteForceParserTests.AssertLoadRaisesLimit(const Data: TBytes);
begin
  Assert.WillRaiseWithMessageRegex(
    procedure
    begin
      Load(Data).Free;
    end,
    EPdfLimitExceededException,
    'The objects read from the file span more than \d+ bytes');
end;

procedure TBruteForceParserTests.TestStringsThatRunIntoEachOtherRaiseTheLimit;
begin
  AssertLoadRaisesLimit(NestedStrings(NestedObjectCount));
end;

procedure TBruteForceParserTests.TestStreamsThatShareOneEndRaiseTheLimit;
begin
  AssertLoadRaisesLimit(NestedStreamsWithoutLength(NestedObjectCount));
end;

procedure TBruteForceParserTests.TestObjectStreamsThatShareOneEndRaiseTheLimit;
begin
  AssertLoadRaisesLimit(NestedObjectStreams(NestedObjectCount));
end;

procedure TBruteForceParserTests.TestManyObjectsInsideOpenStringsRaiseTheLimit;
begin
  AssertLoadRaisesLimit(InsideOpenStrings(PaddedFileWithoutXref, 10));
end;

// Six objects that span the whole file, and the objects of the file itself: seven times the file, which a file that
// holds another file without compression can come to as well
procedure TBruteForceParserTests.TestFewObjectsInsideOpenStringsStillLoad;
begin
  FDocument := Load(InsideOpenStrings(PaddedFileWithoutXref, 6));

  const Root = RootOf(FDocument);
  Assert.AreEqual(TCosNames.Catalog, Root.GetNameAsString(TCosNames.Type_, ''));
  var Pages: TCosDictionary;
  Assert.IsTrue(Root.TryGetCosDictionary(TCosNames.Pages, Pages));
  Assert.AreEqual<Integer>(1, Pages.GetInt(TCosNames.Count, 0));
end;

// A marker with nothing behind it that could be an object or a dictionary is the usual case in a damaged file: it costs
// no exception
procedure TBruteForceParserTests.TestMarkersWithoutContentAreSkippedWithoutException;
begin
  const MarkerCount = 1000;
  const Text = TStringBuilder.Create;
  var Data: TBytes;
  try
    Text.Append(PdfHeaderLine);
    for var Index := 1 to MarkerCount do
    begin
      Text.Append('%%EOF'#10'x trailer x 1 trailer<x'#10);
    end;
    Data := Ascii(Text.ToString);
  finally
    Text.Free;
  end;

  Assert.WillRaise(
    procedure
    begin
      Load(Data).Free;
    end,
    EPdfParseException);
  Assert.IsFalse(HasLogLine(SearchExceptionLogFragment));
end;

// What follows a marker and is not the start of an object or an xref table is not part of the file: a catalog behind
// it is not found. A marker with an object behind it is the end of an earlier revision.
procedure TBruteForceParserTests.TestOnlyGarbageAfterAnEofMarkerEndsTheSearch(const AfterMarker: string; const ExpectsLaterCatalog: Boolean);
begin
  const Builder = MinimalBuilder;
  var Data: TBytes;
  try
    Data := CutAfterLastEndObj(Builder.Build(TXrefStyle.Table));
  finally
    Builder.Free;
  end;
  const LaterCatalog = '4 0 obj'#10'<< /Type /Catalog /Pages 2 0 R /Lang (nl) >>'#10'endobj'#10;
  const Tail = Format('%%%%EOF'#10'%s'#10'%s', [AfterMarker, LaterCatalog]);

  FDocument := Load(Data + Ascii(Tail));

  Assert.AreEqual(ExpectsLaterCatalog, RootOf(FDocument).ContainsKey(TCosNames.Lang));
end;

end.
