// Copyright 2026 GDK Software
// Licensed under the Apache License, Version 2.0; see the LICENSE file.
unit Pdf4D.Tests.JsonExport.Tests;

interface

uses
  System.SysUtils,
  System.JSON,
  DUnitX.TestFramework,
  Pdf4D.Extract.Content.Interfaces,
  Pdf4D.Extract.Images.Interfaces,
  Pdf4D.Extract.Json;

type
  // Passes everything to the reader of the export and notes the memory in use when two chosen pages are asked for, and how many page
  // models are alive when a page has been read
  TJsonMemoryReader = class(TInterfacedObject, IPdfContentReader)
  private
    class var FFirstPage: Integer;
    class var FLastPage: Integer;
    class var FBytesAtFirstPage: Int64;
    class var FBytesAtLastPage: Int64;
    class var FMostLiveAfterRead: Integer;

  private
    FReader: IPdfContentReader;

    class function BytesInUse: Int64; static;

  public
    constructor Create(const Reader: IPdfContentReader);

    class function Wrap(const Reader: IPdfContentReader): IPdfContentReader; static;
    class procedure Reset(const FirstPage, LastPage: Integer); static;
    class property BytesAtFirstPage: Int64 read FBytesAtFirstPage;
    class property BytesAtLastPage: Int64 read FBytesAtLastPage;
    class property MostLiveAfterRead: Integer read FMostLiveAfterRead;

    function Options: TPdfContentOptions;
    function Document: TPdfDocumentContent;
    function ReadPage(const Index: Integer): TPdfPageContent;
    function GetEnumerator: TPdfPageContentEnumerator;
    function Images(const PageIndex: Integer): IPdfPageImages;
  end;

  // The JSON export of the corpus: the goldens, every file, the memory of a long document and a page with many reused placements
  [TestFixture]
  [Category('Corpus')]
  TJsonExportTests = class
  strict private
    const MemoryPageCount = 2000;
    const FirstMeasuredPage = 100;
    const MaxGrowthInBytes = 5 * 1024 * 1024;
    const MaxWriteInBytes = 1024 * 1024;
    const ReusedPlacements = 3000;
    const ReuseLimitInMilliseconds = 20000;

  strict private
    class function IsRecording: Boolean; static;
    class function GoldenPath(const RelativePath: string): string; static;
    class function GoldenOptions: TPdfJsonOptions; static;
    class function ParsedStrictly(const Bytes: TBytes): TJSONValue; static;
    class function FirstDifference(const Expected, Actual: TJSONValue; const Path: string): string; static;
    class function ObjectDifference(const Expected, Actual: TJSONObject; const Path: string): string; static;
    class function ArrayDifference(const Expected, Actual: TJSONArray; const Path: string): string; static;
    class function Shortened(const Text: string): string; static;
    class function IsKnownUnloadable(const RelativePath: string): Boolean; static;
    // Exports the bytes of a document of PageCount pages with every option on, and checks that the memory in use stays level
    class procedure CheckMemoryStaysLevel(const Bytes: TBytes; const PageCount: Integer); static;
    class procedure RequireCorpus(const RelativePath: string); static;

  public
    // The export of six documents (two invoices, rotated text, links and widgets, an attachment, images with their filters) with the
    // default options and the graphics on, indented, equals tests/golden/json/<name>.json as parsed JSON. A missing golden fails; PDF4D_RECORD_JSON=1 writes them.
    [Test]
    [TestCase('InvoiceEdge', 'generated/invoices/edge-print.pdf')]
    [TestCase('InvoiceSkia', 'generated/invoices/skia-draw.pdf')]
    [TestCase('RotatedText', 'generated/extract/text-rotated.pdf')]
    [TestCase('LinksWidgets', 'generated/extract/links-widgets.pdf')]
    [TestCase('Attachment', 'pdfbox/org/apache/pdfbox/pdfparser/embedded_zip.pdf')]
    [TestCase('ImagesFilters', 'generated/extract/images-filters.pdf')]
    procedure TestGoldenFiles(const RelativePath: string);

    // Every file of the corpus and of generated/extract, with every option on, gives UTF-8 without a byte order mark that parses and
    // that has every page, none of them with an error. The files that cannot be loaded are the known ones.
    [Test]
    [TestCaseProvider('Pdf4DImageCorpus')]
    procedure TestWholeCorpusExportsWithoutError(const RelativePath: string);

    // 2 000 pages: never more than one page model alive, the writes stay small, and the memory in use does not grow between page 100 and
    // the last page (the caches of the document are warm after a first export)
    [Test]
    procedure TestMemoryDoesNotGrowWithPages;

    // 1 000 pages that each have an image, half of them the same one: the same bounds hold with the image data on
    [Test]
    procedure TestMemoryDoesNotGrowWithImagePages;

    // One page that draws the same image 3 000 times: every placement is listed, the data is written once, and it is quick
    [Test]
    procedure TestManyReusedPlacementsWriteTheDataOnce;
  end;

implementation

uses
  System.Classes,
  System.IOUtils,
  System.Diagnostics,
  System.Generics.Collections,
  System.Math,
  Pdf4D.Api.Document,
  Pdf4D.Api.Document.Interfaces,
  Pdf4D.Common.Defines,
  Pdf4D.Tests.Corpus,
  Pdf4D.Tests.JsonDocuments,
  Pdf4D.Tests.MemoryCheck;

const
  RecordEnvironmentVariable = 'PDF4D_RECORD_JSON';
  GoldenSubFolder = 'json';
  MaxShownLength = 80;
  AverageBlockBytes = 64;
  ImagePageCount = 1000;
  KnownUnloadableFiles: array[0..4] of string = (
    'pdfbox/org/apache/pdfbox/encryption/AES128ExposedMeta.pdf',
    'pdfbox/org/apache/pdfbox/encryption/AES256ExposedMeta.pdf',
    'pdfbox/org/apache/pdfbox/encryption/AESkeylength128.pdf',
    'pdfbox/org/apache/pdfbox/encryption/AESkeylength256.pdf',
    'pdfbox/org/apache/pdfbox/pdfparser/PDFBOX-6041-example.pdf');

{ TJsonMemoryReader }

constructor TJsonMemoryReader.Create(const Reader: IPdfContentReader);
begin
  inherited Create;
  FReader := Reader;
end;

class function TJsonMemoryReader.Wrap(const Reader: IPdfContentReader): IPdfContentReader;
begin
  Result := TJsonMemoryReader.Create(Reader);
end;

class procedure TJsonMemoryReader.Reset(const FirstPage, LastPage: Integer);
begin
  FFirstPage := FirstPage;
  FLastPage := LastPage;
  FBytesAtFirstPage := 0;
  FBytesAtLastPage := 0;
  FMostLiveAfterRead := 0;
end;

class function TJsonMemoryReader.BytesInUse: Int64;
begin
{$IFDEF MSWINDOWS}
  var State: TMemoryManagerState;
  {$WARN SYMBOL_PLATFORM OFF}
  GetMemoryManagerState(State);
  {$WARN SYMBOL_PLATFORM ON}
  Result := State.TotalAllocatedMediumBlockSize + State.TotalAllocatedLargeBlockSize;
  for var SmallType in State.SmallBlockTypeStates do
  begin
    Result := Result + Int64(SmallType.UseableBlockSize) * Int64(SmallType.AllocatedBlockCount);
  end;
{$ELSE}
  // The Linux RTL has no GetMemoryManagerState: the outstanding blocks count for the average size of a block
  Result := Int64(TMemoryCheck.OutstandingBlocks) * AverageBlockBytes;
{$ENDIF}
end;

function TJsonMemoryReader.Options: TPdfContentOptions;
begin
  Result := FReader.Options;
end;

function TJsonMemoryReader.Document: TPdfDocumentContent;
begin
  Result := FReader.Document;
end;

function TJsonMemoryReader.ReadPage(const Index: Integer): TPdfPageContent;
begin
  if Index = FFirstPage then
  begin
    FBytesAtFirstPage := BytesInUse;
  end;
  if Index = FLastPage then
  begin
    FBytesAtLastPage := BytesInUse;
  end;

  Result := FReader.ReadPage(Index);
  FMostLiveAfterRead := Max(FMostLiveAfterRead, TPdfPageContent.LiveCount);
end;

function TJsonMemoryReader.GetEnumerator: TPdfPageContentEnumerator;
begin
  Result := FReader.GetEnumerator;
end;

function TJsonMemoryReader.Images(const PageIndex: Integer): IPdfPageImages;
begin
  Result := FReader.Images(PageIndex);
end;

{ TJsonExportTests }

class function TJsonExportTests.IsRecording: Boolean;
begin
  Result := (GetEnvironmentVariable(RecordEnvironmentVariable) = '1');
end;

class function TJsonExportTests.GoldenPath(const RelativePath: string): string;
begin
  Result := TPath.Combine(TPath.Combine(TCorpus.GoldenFolder, GoldenSubFolder), TCorpus.GoldenName(RelativePath) + '.json');
end;

class function TJsonExportTests.GoldenOptions: TPdfJsonOptions;
begin
  Result := TPdfJsonOptions.Default;
  Result.Content.IncludeGraphics := True;
  Result.Indented := True;
end;

class procedure TJsonExportTests.RequireCorpus(const RelativePath: string);
begin
  if RelativePath = '' then
  begin
    Assert.Fail('The corpus was not found: set PDF4D_CORPUS or run the test program below the tests folder');
  end;
end;

// UTF-8 that is not valid, or a byte order mark, fails here; the parser itself accepts neither a bad value nor trailing text
class function TJsonExportTests.ParsedStrictly(const Bytes: TBytes): TJSONValue;
begin
  Assert.IsTrue((Length(Bytes) > 0) and (Bytes[0] = Ord('{')), 'The file starts with an opening brace and has no byte order mark');
  const Text = TEncoding.UTF8.GetString(Bytes);
  // Bytes that are not UTF-8 became U+FFFD, so they do not come back
  Assert.IsTrue(Length(TEncoding.UTF8.GetBytes(Text)) = Length(Bytes), 'The file is valid UTF-8');
  Result := TJSONObject.ParseJSONValue(Text, True, True);
  Assert.IsNotNull(Result, 'The export is valid JSON');
end;

class function TJsonExportTests.Shortened(const Text: string): string;
begin
  if Length(Text) > MaxShownLength then
  begin
    Result := Copy(Text, 1, MaxShownLength) + '...';
  end
  else
  begin
    Result := Text;
  end;
end;

// The files of the corpus that cannot be loaded: four are encrypted with a certificate, and one has no root object
class function TJsonExportTests.IsKnownUnloadable(const RelativePath: string): Boolean;
begin
  Result := False;
  for var Known in KnownUnloadableFiles do
  begin
    if RelativePath = Known then
    begin
      Exit(True);
    end;
  end;
end;

class function TJsonExportTests.ObjectDifference(const Expected, Actual: TJSONObject; const Path: string): string;
begin
  for var Pair in Expected do
  begin
    const Name = Pair.JsonString.Value;
    const Other = Actual.GetValue(Name);
    if Other = nil then
    begin
      Exit(Format('%s/%s is missing', [Path, Name]));
    end;

    const Difference = FirstDifference(Pair.JsonValue, Other, Path + '/' + Name);
    if Difference <> '' then
    begin
      Exit(Difference);
    end;
  end;

  for var Pair in Actual do
  begin
    if Expected.GetValue(Pair.JsonString.Value) = nil then
    begin
      Exit(Format('%s/%s is new', [Path, Pair.JsonString.Value]));
    end;
  end;
  Result := '';
end;

class function TJsonExportTests.ArrayDifference(const Expected, Actual: TJSONArray; const Path: string): string;
begin
  if Expected.Count <> Actual.Count then
  begin
    Exit(Format('%s has %d items instead of %d', [Path, Actual.Count, Expected.Count]));
  end;

  for var Index := 0 to Expected.Count - 1 do
  begin
    const Difference = FirstDifference(Expected.Items[Index], Actual.Items[Index], Format('%s[%d]', [Path, Index]));
    if Difference <> '' then
    begin
      Exit(Difference);
    end;
  end;
  Result := '';
end;

class function TJsonExportTests.FirstDifference(const Expected, Actual: TJSONValue; const Path: string): string;
begin
  Result := '';
  if Expected.ClassType <> Actual.ClassType then
  begin
    Result := Format('%s is a %s instead of a %s', [Path, Actual.ClassName, Expected.ClassName]);
  end
  else if Expected is TJSONObject then
  begin
    Result := ObjectDifference(TJSONObject(Expected), TJSONObject(Actual), Path);
  end
  else if Expected is TJSONArray then
  begin
    Result := ArrayDifference(TJSONArray(Expected), TJSONArray(Actual), Path);
  end
  else if Expected is TJSONNumber then
  begin
    if TJSONNumber(Expected).AsDouble <> TJSONNumber(Actual).AsDouble then
    begin
      Result := Format('%s is %s instead of %s', [Path, Actual.Value, Expected.Value]);
    end;
  end
  else if Expected is TJSONBool then
  begin
    if TJSONBool(Expected).AsBoolean <> TJSONBool(Actual).AsBoolean then
    begin
      Result := Format('%s is %s instead of %s', [Path, Actual.Value, Expected.Value]);
    end;
  end
  else if Expected is TJSONString then
  begin
    // A text has line feeds as line breaks on every platform, so a carriage return fails here
    if Expected.Value <> Actual.Value then
    begin
      Result := Format('%s is "%s" instead of "%s"', [Path, Shortened(Actual.Value), Shortened(Expected.Value)]);
    end;
  end;
end;

procedure TJsonExportTests.TestGoldenFiles(const RelativePath: string);
begin
  RequireCorpus(RelativePath);

  const Actual = TJsonExportRun.Text(TFile.ReadAllBytes(TCorpus.PdfPath(RelativePath)), GoldenOptions, TCorpus.PasswordFor(RelativePath));
  const Path = GoldenPath(RelativePath);
  if IsRecording then
  begin
    TDirectory.CreateDirectory(TPath.GetDirectoryName(Path));
    TFile.WriteAllBytes(Path, TEncoding.UTF8.GetBytes(Actual));
    Exit;
  end;

  if not TFile.Exists(Path) then
  begin
    Assert.Fail(Format('The golden %s is missing; write it with %s=1 and read it before it is committed', [Path, RecordEnvironmentVariable]));
  end;

  const ExpectedValue = TJSONObject.ParseJSONValue(TFile.ReadAllText(Path, TEncoding.UTF8), True, True);
  const ActualValue = TJSONObject.ParseJSONValue(Actual, True, True);
  try
    Assert.IsNotNull(ExpectedValue, 'The golden is valid JSON');
    Assert.IsNotNull(ActualValue, 'The export is valid JSON');
    const Difference = FirstDifference(ExpectedValue, ActualValue, '');
    if Difference <> '' then
    begin
      Assert.Fail(Format('%s differs from its golden: %s', [RelativePath, Difference]));
    end;
  finally
    ActualValue.Free;
    ExpectedValue.Free;
  end;
end;

procedure TJsonExportTests.TestWholeCorpusExportsWithoutError(const RelativePath: string);
begin
  RequireCorpus(RelativePath);

  var LoadOptions := TPdfLoadOptions.Default;
  LoadOptions.Password := TCorpus.PasswordFor(RelativePath);
  var Document: IPdfDocument := nil;
  try
    Document := TPdfDocument.Load(TCorpus.PdfPath(RelativePath), LoadOptions);
  except
    on Failure: EPdfException do
    begin
      // A file that cannot be opened has nothing to export; a file that could be opened before is a regression
      Assert.IsTrue(IsKnownUnloadable(RelativePath), Format('%s cannot be loaded: %s', [RelativePath, Failure.Message]));
      Exit;
    end;
  end;

  const Output = TBytesStream.Create;
  try
    TPdfJsonExporter.Export(Document, Output, TJsonExportRun.AllOptions);
    const Root = ParsedStrictly(Copy(Output.Bytes, 0, Output.Size));
    try
      Assert.IsTrue(Root is TJSONObject, RelativePath + ': the root is an object');
      const Pages = TJSONObject(Root).GetValue('pages') as TJSONArray;
      Assert.IsNotNull(Pages, RelativePath + ': pages');
      Assert.AreEqual(Document.PageCount, Pages.Count, RelativePath + ': one entry per page');
      for var PageValue in Pages do
      begin
        const Error = (PageValue as TJSONObject).GetValue('error');
        if Assigned(Error) then
        begin
          Assert.Fail(Format('%s: a page could not be read: %s', [RelativePath, Shortened(Error.Value)]));
        end;
      end;
    finally
      Root.Free;
    end;
  finally
    Output.Free;
  end;
end;

procedure TJsonExportTests.TestMemoryDoesNotGrowWithPages;
begin
  CheckMemoryStaysLevel(TJsonDocuments.Pages(MemoryPageCount), MemoryPageCount);
end;

procedure TJsonExportTests.TestMemoryDoesNotGrowWithImagePages;
begin
  CheckMemoryStaysLevel(TJsonDocuments.ImagePages(ImagePageCount), ImagePageCount);
end;

class procedure TJsonExportTests.CheckMemoryStaysLevel(const Bytes: TBytes; const PageCount: Integer);
begin
  const Stream = TBytesStream.Create(Bytes);
  var Document: IPdfDocument := nil;
  try
    Document := TPdfDocument.Load(Stream, TPdfLoadOptions.Default);
    Assert.AreEqual(PageCount, Document.PageCount);

    const Warm = TJsonDiscardStream.Create;
    try
      TPdfJsonExporter.Export(Document, Warm, TJsonExportRun.AllOptions);
    finally
      Warm.Free;
    end;

    const Measured = TJsonDiscardStream.Create;
    TJsonMemoryReader.Reset(FirstMeasuredPage, PageCount - 1);
    TPdfJsonExporter.ReaderHook := TJsonMemoryReader.Wrap;
    try
      TPdfJsonExporter.Export(Document, Measured, TJsonExportRun.AllOptions);

      Assert.IsTrue(Measured.TotalBytes > PageCount, 'Every page was written');
      Assert.IsTrue(Measured.MostLivePages <= 1, Format('%d page models were alive at a write', [Measured.MostLivePages]));
      Assert.IsTrue(TJsonMemoryReader.MostLiveAfterRead <= 1, Format('%d page models were alive after a read', [TJsonMemoryReader.MostLiveAfterRead]));
      Assert.IsTrue(Measured.LargestWrite <= MaxWriteInBytes, Format('The writer wrote %d bytes at once', [Measured.LargestWrite]));
      Assert.IsTrue(TJsonMemoryReader.BytesAtFirstPage > 0, 'The memory was measured at the first page');
      const Growth = TJsonMemoryReader.BytesAtLastPage - TJsonMemoryReader.BytesAtFirstPage;
      Assert.IsTrue(Growth < MaxGrowthInBytes, Format('The memory in use grew by %d bytes between page %d and the last page', [Growth, FirstMeasuredPage]));
    finally
      TPdfJsonExporter.ReaderHook := nil;
      Measured.Free;
    end;
  finally
    Document := nil;
    Stream.Free;
  end;
end;

procedure TJsonExportTests.TestManyReusedPlacementsWriteTheDataOnce;
begin
  const Watch = TStopwatch.StartNew;
  const Text = TJsonExportRun.Text(TJsonDocuments.ReusedImage(ReusedPlacements), TJsonExportRun.AllOptions);
  Assert.IsTrue(Watch.ElapsedMilliseconds < ReuseLimitInMilliseconds, Format('The export took %d ms', [Watch.ElapsedMilliseconds]));

  const Root = TJSONObject.ParseJSONValue(Text, True, True);
  try
    Assert.IsNotNull(Root, 'The export is valid JSON');
    const Page = ((TJSONObject(Root).GetValue('pages') as TJSONArray).Items[0]) as TJSONObject;
    const Images = Page.GetValue('images') as TJSONArray;
    Assert.AreEqual(ReusedPlacements, Images.Count, 'Every placement is listed');

    var WithData := 0;
    for var ImageValue in Images do
    begin
      if (ImageValue as TJSONObject).GetValue('data') <> nil then
      begin
        Inc(WithData);
      end;
    end;
    Assert.AreEqual(1, WithData, 'The data of the image is written once');
  finally
    Root.Free;
  end;
end;

end.
