// Copyright 2026 GDK Software
// Licensed under the Apache License, Version 2.0; see the LICENSE file.
unit Pdf4D.Extract.Json.Tests;

{$EXCESSPRECISION OFF}

interface

uses
  System.Classes,
  System.SysUtils,
  System.JSON,
  System.Generics.Collections,
  DUnitX.TestFramework,
  Pdf4D.Api.Document.Interfaces,
  Pdf4D.Extract.Content.Interfaces,
  Pdf4D.Extract.Images.Interfaces,
  Pdf4D.Extract.Json,
  Pdf4D.Extract.Json.Text,
  Pdf4D.Tests.PdfBuilder;

type
  // Records how many page models live at every write, so that a test sees that the export holds one page at a time
  TPdfJsonCountingStream = class(TStream)
  private
    FContent: TBytesStream;
    FWriteCount: Integer;
    FLargestWrite: Integer;
    FMostLivePages: Integer;

    procedure CountWrite(const Count: Integer);

  public
    constructor Create;
    destructor Destroy; override;

    function Read(var Buffer; Count: Longint): Longint; override;
    function Write(const Buffer; Count: Longint): Longint; override;
    function Seek(const Offset: Int64; Origin: TSeekOrigin): Int64; override;

    function Text: string;

    property WriteCount: Integer read FWriteCount;
    property LargestWrite: Integer read FLargestWrite;
    property MostLivePages: Integer read FMostLivePages;
  end;

  // Takes the bytes of a stream until Limit is reached; the write that passes it fails, as a disk that is full does
  TPdfJsonLimitedStream = class(TStream)
  private
    FContent: TBytesStream;
    FLimit: Int64;

  public
    constructor Create(const Limit: Int64);
    destructor Destroy; override;

    function Read(var Buffer; Count: Longint): Longint; override;
    function Write(const Buffer; Count: Longint): Longint; override;
    function Seek(const Offset: Int64; Origin: TSeekOrigin): Int64; override;

    function Text: string;
  end;

  TPdfJsonFailure = (None, UnreadablePage, UnreadableImageData, UnreadableImageDataOfFirstPage, WrongNumberOfImages, UnexpectedError);

  // Passes everything to the reader of the export, except what the failure names
  TPdfJsonFailingReader = class(TInterfacedObject, IPdfContentReader)
  private
    class var FFailure: TPdfJsonFailure;
    class var FObservedStream: TStream;
    class var FSizesAtRead: TArray<Int64>;
    class var FImageWalks: Integer;

  private
    FReader: IPdfContentReader;

  public
    constructor Create(const Reader: IPdfContentReader);

    class function Wrap(const Reader: IPdfContentReader): IPdfContentReader; static;
    class procedure Observe(const Stream: TStream); static;
    class procedure Reset; static;
    class property Failure: TPdfJsonFailure read FFailure write FFailure;
    // The size of the observed stream every time a page was asked for
    class property SizesAtRead: TArray<Int64> read FSizesAtRead;
    // How often the images of a page were asked for
    class property ImageWalks: Integer read FImageWalks;

    function Options: TPdfContentOptions;
    function Document: TPdfDocumentContent;
    function ReadPage(const Index: Integer): TPdfPageContent;
    function GetEnumerator: TPdfPageContentEnumerator;
    function Images(const PageIndex: Integer): IPdfPageImages;
  end;

  // The data of a page with one placement too few
  TPdfJsonShortImages = class(TInterfacedObject, IPdfPageImages)
  private
    FImages: IPdfPageImages;

  public
    constructor Create(const Images: IPdfPageImages);

    function Images: TArray<TPdfImageInfo>;
    function GetData(const Index: Integer): TPdfImageData;
    function GetAllData: TArray<TPdfImageData>;
  end;

  [TestFixture]
  [Category('Core')]
  TPdfJsonExporterTests = class
  private
    const Tolerance = 0.0001;
    const ReuseFile = 'generated/extract/images-reuse.pdf';
    const RotatedFile = 'generated/extract/images-rotated.pdf';
    const UndecodableFile = 'generated/extract/images-undecodable.pdf';
    const FiltersFile = 'generated/extract/images-filters.pdf';
    const LinksFile = 'generated/extract/links-widgets.pdf';
    const OutlineFile = 'pdfbox/org/apache/pdfbox/pdmodel/with_outline.pdf';
    const AttachmentFile = 'pdfbox/org/apache/pdfbox/pdfparser/embedded_zip.pdf';
    const XmpText = '<x:xmpmeta>12345</x:xmpmeta>';
    const Font = '<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>';

  private
    // The streams of the built documents; a document reads its stream until it is released
    FStreams: TObjectList<TStream>;
    FDocument: IPdfDocument;
    FRoot: TJSONValue;

    // Two pages: page 0 is 200 x 200 with the lines "Second" and "First"; page 1 has a CropBox of 100 x 200 at (10, 20) and /Rotate 90.
    // The catalog has an outline, a form, an attachment of "<a/>", XMP metadata and page labels, and the file has an Info dictionary.
    function BuiltDocument: IPdfDocument;
    function LoadBuilder(const Builder: TTestPdfBuilder): IPdfDocument;
    // A document of Count pages, each with a line of text
    function PagesDocument(const Count: Integer): IPdfDocument;
    // One empty page and nothing else
    function EmptyDocument: IPdfDocument;
    // One page whose font maps the codes A to E to a lone surrogate, NUL, a tab, a quotation mark and a backslash
    function StrangeTextDocument: IPdfDocument;
    function CorpusDocument(const RelativePath: string): IPdfDocument;
    // A document whose file has this Info dictionary
    function InfoDocument(const Info: string): IPdfDocument;
    // Count pages that each draw the XObject 5 0 R (4 x 4, gray, ASCIIHexDecode) with the matrix 30 10 20 40 50 60; the last page also holds an inline image
    function ImagePagesDocument(const Count: Integer; const WithInline: Boolean): IPdfDocument;
    // One page, and a file whose catalog has this XMP stream
    function XmpDocument(const Xmp: TBytes): IPdfDocument;
    // One page, and one attached file with this content
    function AttachmentDocument(const Data: TBytes): IPdfDocument;
    function XmpOf(const Xmp: TBytes): string;
    function Parsed(const Json: string): TJSONObject;
    function ExportOf(const Document: IPdfDocument; const Options: TPdfJsonOptions): TJSONObject;
    function DocumentOf(const Root: TJSONObject): TJSONObject;
    function PagesOf(const Root: TJSONObject): TJSONArray;
    function PageOf(const Root: TJSONObject; const Position: Integer): TJSONObject;
    function ImagesOf(const Page: TJSONObject): TJSONArray;
    class function StringOf(const Parent: TJSONObject; const Name: string): string; static;
    class function NumberOf(const Parent: TJSONObject; const Name: string): Double; static;
    class function HasMember(const Parent: TJSONObject; const Name: string): Boolean; static;
    class function RoundedToTwoDecimals(const Value: Double): Double; static;
    class function WithoutLoneSurrogates(const Text: string): string; static;
    class function BytesOfOutput(const Document: IPdfDocument; out Bytes: TBytes): Boolean; static;
    procedure CheckPageImagesAreDataFree(const Root: TJSONObject);
    function ImagesOfPage(const Root: TJSONObject; const Position: Integer): TJSONArray;
    function ArrayOf(const Parent: TJSONObject; const Name: string): TArray<Double>;
    function SamplePath(const Name: string): string;
    procedure WriteSample(const Name: string; const Document: IPdfDocument; const Options: TPdfJsonOptions);

  public
    [Setup]
    procedure Setup;

    [TearDown]
    procedure TearDown;

    [Test]
    procedure TestSchemaVersionIsFirst;

    [Test]
    procedure TestOptionsAreEchoed;

    [Test]
    procedure TestTextDetailNamesAreWritten;

    [Test]
    procedure TestPageCountAndPagesArray;

    [Test]
    procedure TestBoxesRoundedToTwoDecimals;

    [Test]
    procedure TestOptionalPartsAreOmitted;

    [Test]
    procedure TestImageDataOnlyWhenAsked;

    [Test]
    procedure TestImageDataIsWrittenOncePerObject;

    [Test]
    procedure TestImageDataErrorIsWrittenAndExportContinues;

    [Test]
    procedure TestAttachmentDataBase64;

    [Test]
    procedure TestXmpAsString;

    [Test]
    procedure TestEmptyPageIsValidJson;

    [Test]
    procedure TestControlAndSurrogateCharactersAreEscaped;

    [Test]
    procedure TestLoneSurrogatesBecomeReplacementCharacters;

    [Test]
    procedure TestNumbersAreRoundedAndNeverNotANumber;

    [Test]
    procedure TestDatesCarryTheirOffset;

    [Test]
    procedure TestUtf8WithoutBom;

    [Test]
    procedure TestStringOverloadEqualsStreamOverload;

    [Test]
    procedure TestStreamIsWrittenPerPage;

    [Test]
    procedure TestStreamIsWrittenPerPageAndNotPerToken;

    [Test]
    procedure TestWriteErrorOfTheStreamReachesTheCaller;

    [Test]
    procedure TestUnexpectedErrorLeavesAnIncompleteDocument;

    [Test]
    procedure TestIndentedOutputHasTheSameContent;

    [Test]
    procedure TestDocumentPartsAreWritten;

    [Test]
    procedure TestHugeCoordinatesGiveValidJson;

    [Test]
    procedure TestPageThatCannotBeReadGivesAnErrorAndExportContinues;

    [Test]
    procedure TestImageDataThatCannotBeReadGivesDataErrors;

    [Test]
    procedure TestLineBreaksAreLineFeedsOnEveryPlatform;

    [Test]
    procedure TestImagesKnownFromAnEarlierPageAreNotDecodedAgain;

    [Test]
    procedure TestInlineImagesAreDecodedOnEveryPage;

    [Test]
    procedure TestImageDataOfAFailedFirstPlacementIsWrittenWithALaterOne;

    [Test]
    procedure TestImageValuesAreWritten;

    [Test]
    procedure TestQuadsAreWrittenInTheOrderOfTheModel;

    [Test]
    procedure TestNegativePageRangeIsWrittenAsOpen;

    [Test]
    procedure TestInfoWithoutContentIsLeftOut;

    [Test]
    procedure TestLoneSurrogatesInTheInfoAreReplaced;

    [Test]
    procedure TestLargeAttachmentDataIsWrittenInChunks;

    [Test]
    procedure TestXmpWithAByteOrderMarkIsDecoded;

    [Test]
    procedure TestWriteSamplesForSchemaValidation;
  end;

implementation

uses
  System.Math,
  System.StrUtils,
  System.IOUtils,
  System.NetEncoding,
  System.RegularExpressions,
  Pdf4D.Api.Document,
  Pdf4D.Api.TextOptions,
  Pdf4D.Common.Defines,
  Pdf4D.Common.Utf8,
  Pdf4D.Extract.Content,
  Pdf4D.Tests.Corpus;

const
  LineContent = 'BT /F1 12 Tf 20 100 Td (Second) Tj ET BT /F1 12 Tf 20 150 Td (First) Tj ET';
  // The Info dictionary of BuiltDocument: a title with an e acute and a euro sign, a date with an offset and a key of its own
  InfoDictionary = '<< /Title <FEFF00E920AC> /Author (Anna) /CreationDate (D:20260102030405+01''00'') /Trapped /False /Custom (Yes) >>';
  CMapText = '/CIDInit /ProcSet findresource begin 12 dict begin begincmap /CMapName /Adobe-Identity-UCS def /CMapType 2 def ' +
             '1 begincodespacerange <00> <FF> endcodespacerange ' +
             '5 beginbfchar <41> <D800> <42> <0000> <43> <0009> <44> <0022> <45> <005C> endbfchar ' +
             'endcmap CMapName currentdict /CMap defineresource pop end end';

{ TPdfJsonCountingStream }

constructor TPdfJsonCountingStream.Create;
begin
  inherited Create;
  FContent := TBytesStream.Create;
end;

destructor TPdfJsonCountingStream.Destroy;
begin
  FContent.Free;
  inherited;
end;

procedure TPdfJsonCountingStream.CountWrite(const Count: Integer);
begin
  Inc(FWriteCount);
  FLargestWrite := Max(FLargestWrite, Count);
  FMostLivePages := Max(FMostLivePages, TPdfPageContent.LiveCount);
end;

function TPdfJsonCountingStream.Read(var Buffer; Count: Longint): Longint;
begin
  Result := FContent.Read(Buffer, Count);
end;

function TPdfJsonCountingStream.Write(const Buffer; Count: Longint): Longint;
begin
  CountWrite(Count);
  Result := FContent.Write(Buffer, Count);
end;

function TPdfJsonCountingStream.Text: string;
begin
  Result := TEncoding.UTF8.GetString(FContent.Bytes, 0, FContent.Size);
end;

function TPdfJsonCountingStream.Seek(const Offset: Int64; Origin: TSeekOrigin): Int64;
begin
  Result := FContent.Seek(Offset, Origin);
end;

{ TPdfJsonLimitedStream }

constructor TPdfJsonLimitedStream.Create(const Limit: Int64);
begin
  inherited Create;
  FContent := TBytesStream.Create;
  FLimit := Limit;
end;

destructor TPdfJsonLimitedStream.Destroy;
begin
  FContent.Free;
  inherited;
end;

function TPdfJsonLimitedStream.Read(var Buffer; Count: Longint): Longint;
begin
  Result := FContent.Read(Buffer, Count);
end;

function TPdfJsonLimitedStream.Write(const Buffer; Count: Longint): Longint;
begin
  if FContent.Position + Count > FLimit then
  begin
    raise EWriteError.Create('The disk is full');
  end;
  Result := FContent.Write(Buffer, Count);
end;

function TPdfJsonLimitedStream.Seek(const Offset: Int64; Origin: TSeekOrigin): Int64;
begin
  Result := FContent.Seek(Offset, Origin);
end;

function TPdfJsonLimitedStream.Text: string;
begin
  Result := TEncoding.UTF8.GetString(FContent.Bytes, 0, FContent.Size);
end;

{ TPdfJsonFailingReader }

constructor TPdfJsonFailingReader.Create(const Reader: IPdfContentReader);
begin
  inherited Create;
  FReader := Reader;
end;

class function TPdfJsonFailingReader.Wrap(const Reader: IPdfContentReader): IPdfContentReader;
begin
  Result := TPdfJsonFailingReader.Create(Reader);
end;

class procedure TPdfJsonFailingReader.Observe(const Stream: TStream);
begin
  FObservedStream := Stream;
  FSizesAtRead := nil;
end;

class procedure TPdfJsonFailingReader.Reset;
begin
  FFailure := TPdfJsonFailure.None;
  FObservedStream := nil;
  FSizesAtRead := nil;
  FImageWalks := 0;
end;

function TPdfJsonFailingReader.Options: TPdfContentOptions;
begin
  Result := FReader.Options;
end;

function TPdfJsonFailingReader.Document: TPdfDocumentContent;
begin
  Result := FReader.Document;
end;

function TPdfJsonFailingReader.ReadPage(const Index: Integer): TPdfPageContent;
begin
  const IsDamaged = ((FFailure = TPdfJsonFailure.UnreadablePage) and (Index = 1));
  if IsDamaged then
  begin
    raise EPdfParseException.Create('The annotations of the page are damaged');
  end;
  const IsUnexpected = ((FFailure = TPdfJsonFailure.UnexpectedError) and (Index = 2));
  if IsUnexpected then
  begin
    raise EInvalidOperation.Create('An error that is not a Pdf4D one');
  end;
  if Assigned(FObservedStream) then
  begin
    FSizesAtRead := FSizesAtRead + [FObservedStream.Size];
  end;
  Result := FReader.ReadPage(Index);
end;

function TPdfJsonFailingReader.GetEnumerator: TPdfPageContentEnumerator;
begin
  Result := FReader.GetEnumerator;
end;

function TPdfJsonFailingReader.Images(const PageIndex: Integer): IPdfPageImages;
begin
  Inc(FImageWalks);
  const MustFail = ((FFailure = TPdfJsonFailure.UnreadableImageData) or ((FFailure = TPdfJsonFailure.UnreadableImageDataOfFirstPage) and (PageIndex = 0)));
  if MustFail then
  begin
    raise EPdfParseException.Create('The images cannot be read');
  end;

  if FFailure = TPdfJsonFailure.WrongNumberOfImages then
  begin
    Result := TPdfJsonShortImages.Create(FReader.Images(PageIndex));
  end
  else
  begin
    Result := FReader.Images(PageIndex);
  end;
end;

{ TPdfJsonShortImages }

constructor TPdfJsonShortImages.Create(const Images: IPdfPageImages);
begin
  inherited Create;
  FImages := Images;
end;

function TPdfJsonShortImages.Images: TArray<TPdfImageInfo>;
begin
  Result := FImages.Images;
end;

function TPdfJsonShortImages.GetData(const Index: Integer): TPdfImageData;
begin
  Result := FImages.GetData(Index);
end;

function TPdfJsonShortImages.GetAllData: TArray<TPdfImageData>;
begin
  Result := Copy(FImages.GetAllData, 0, Length(FImages.Images) - 1);
end;

{ TPdfJsonExporterTests }

procedure TPdfJsonExporterTests.Setup;
begin
  FStreams := TObjectList<TStream>.Create;
end;

procedure TPdfJsonExporterTests.TearDown;
begin
  TPdfJsonExporter.ReaderHook := nil;
  TPdfJsonFailingReader.Reset;
  FRoot.Free;
  FRoot := nil;
  FDocument := nil;
  FStreams.Free;
end;

function TPdfJsonExporterTests.LoadBuilder(const Builder: TTestPdfBuilder): IPdfDocument;
begin
  const Stream = TBytesStream.Create(Builder.Build(TXrefStyle.Table));
  FStreams.Add(Stream);
  FDocument := TPdfDocument.Load(Stream, TPdfLoadOptions.Default);
  Result := FDocument;
end;

function TPdfJsonExporterTests.BuiltDocument: IPdfDocument;
begin
  const Builder = TTestPdfBuilder.Create;
  try
    Builder.AddObject(1, '<< /Type /Catalog /Pages 2 0 R /Outlines 5 0 R /AcroForm << /Fields [8 0 R 9 0 R] >> ' +
                         '/Names << /EmbeddedFiles << /Names [(a.xml) 11 0 R] >> >> /Metadata 13 0 R ' +
                         '/PageLabels << /Nums [0 << /S /r >>] >> >>');
    Builder.AddObject(2, '<< /Type /Pages /Kids [3 0 R 4 0 R] /Count 2 >>');
    Builder.AddObject(3, Format('<< /Type /Page /Parent 2 0 R /MediaBox [0 0 200 200] /Resources << /Font << /F1 %s >> >> /Contents 6 0 R >>', [Font]));
    Builder.AddObject(4, '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 300 300] /CropBox [10 20 110 220] /Rotate 90 /Resources << >> >>');
    Builder.AddObject(5, '<< /Type /Outlines /First 7 0 R /Last 7 0 R /Count 2 >>');
    Builder.AddStreamObject(6, '', TEncoding.ASCII.GetBytes(LineContent));
    Builder.AddObject(7, '<< /Title (Chapter) /Parent 5 0 R /Dest [4 0 R /Fit] /First 10 0 R /Last 10 0 R /Count 1 >>');
    Builder.AddObject(8, '<< /T (form) /Kids [12 0 R] >>');
    Builder.AddObject(9, '<< /FT /Btn /T (agree) /V /Yes >>');
    Builder.AddObject(10, '<< /Title (Section) /Parent 7 0 R /Dest [3 0 R /Fit] >>');
    Builder.AddObject(11, '<< /Type /Filespec /F (a.xml) /UF (a.xml) /Desc (An invoice) /EF << /F 14 0 R >> >>');
    Builder.AddObject(12, '<< /FT /Tx /T (name) /V (Anna) /Parent 8 0 R >>');
    Builder.AddStreamObject(13, '/Type /Metadata /Subtype /XML', TEncoding.ASCII.GetBytes(XmpText));
    Builder.AddStreamObject(14, '/Type /EmbeddedFile /Subtype /text#2Fxml /Params << /Size 4 >>', TEncoding.ASCII.GetBytes('<a/>'));
    Builder.AddObject(15, InfoDictionary);
    Builder.SetRoot(1);
    Builder.TrailerExtra := '/Info 15 0 R';
    Result := LoadBuilder(Builder);
  finally
    Builder.Free;
  end;
end;

function TPdfJsonExporterTests.PagesDocument(const Count: Integer): IPdfDocument;
begin
  const Builder = TTestPdfBuilder.Create;
  try
    var Kids := '';
    for var Index := 0 to Count - 1 do
    begin
      const PageNumber = 10 + Index * 2;
      Kids := Kids + Format('%d 0 R ', [PageNumber]);
      Builder.AddObject(PageNumber, Format('<< /Type /Page /Parent 2 0 R /MediaBox [0 0 200 200] /Resources << /Font << /F1 %s >> >> /Contents %d 0 R >>',
                                           [Font, PageNumber + 1]));
      Builder.AddStreamObject(PageNumber + 1, '', TEncoding.ASCII.GetBytes(LineContent));
    end;
    Builder.AddObject(1, '<< /Type /Catalog /Pages 2 0 R >>');
    Builder.AddObject(2, Format('<< /Type /Pages /Kids [%s] /Count %d >>', [Kids, Count]));
    Builder.SetRoot(1);
    Result := LoadBuilder(Builder);
  finally
    Builder.Free;
  end;
end;

function TPdfJsonExporterTests.EmptyDocument: IPdfDocument;
begin
  const Builder = TTestPdfBuilder.Create;
  try
    Builder.AddObject(1, '<< /Type /Catalog /Pages 2 0 R >>');
    Builder.AddObject(2, '<< /Type /Pages /Kids [3 0 R] /Count 1 >>');
    Builder.AddObject(3, '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 200 100] /Resources << >> >>');
    Builder.SetRoot(1);
    Result := LoadBuilder(Builder);
  finally
    Builder.Free;
  end;
end;

function TPdfJsonExporterTests.StrangeTextDocument: IPdfDocument;
begin
  const Builder = TTestPdfBuilder.Create;
  try
    Builder.AddObject(1, '<< /Type /Catalog /Pages 2 0 R >>');
    Builder.AddObject(2, '<< /Type /Pages /Kids [3 0 R] /Count 1 >>');
    Builder.AddObject(3, '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 200 200] /Resources << /Font << /F1 5 0 R >> >> /Contents 4 0 R >>');
    Builder.AddStreamObject(4, '', TEncoding.ASCII.GetBytes('BT /F1 12 Tf 20 100 Td (AB) Tj ET BT /F1 12 Tf 20 150 Td (CDE) Tj ET'));
    Builder.AddObject(5, '<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica /ToUnicode 6 0 R >>');
    Builder.AddStreamObject(6, '', TEncoding.ASCII.GetBytes(CMapText));
    Builder.AddObject(7, '<< /Title (Tab\tQuote" Back\\ Nul\000 Bell\007) /Odd#00Key (Tab\tQuote" Back\\ Nul\000) >>');
    Builder.SetRoot(1);
    Builder.TrailerExtra := '/Info 7 0 R';
    Result := LoadBuilder(Builder);
  finally
    Builder.Free;
  end;
end;

function TPdfJsonExporterTests.CorpusDocument(const RelativePath: string): IPdfDocument;
begin
  FDocument := TPdfDocument.Load(TCorpus.PdfPath(RelativePath));
  Result := FDocument;
end;

function TPdfJsonExporterTests.InfoDocument(const Info: string): IPdfDocument;
begin
  const Builder = TTestPdfBuilder.Create;
  try
    Builder.AddObject(1, '<< /Type /Catalog /Pages 2 0 R >>');
    Builder.AddObject(2, '<< /Type /Pages /Kids [3 0 R] /Count 1 >>');
    Builder.AddObject(3, '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 200 100] /Resources << >> >>');
    Builder.AddObject(7, Info);
    Builder.SetRoot(1);
    Builder.TrailerExtra := '/Info 7 0 R';
    Result := LoadBuilder(Builder);
  finally
    Builder.Free;
  end;
end;

function TPdfJsonExporterTests.ImagePagesDocument(const Count: Integer; const WithInline: Boolean): IPdfDocument;
begin
  const Builder = TTestPdfBuilder.Create;
  try
    var Kids := '';
    for var Index := 0 to Count - 1 do
    begin
      const PageNumber = 10 + Index * 2;
      var Content := 'q 30 10 20 40 50 60 cm /Im1 Do Q';
      if WithInline and (Index = Count - 1) then
      begin
        Content := Content + ' q 20 0 0 20 100 100 cm BI /W 2 /H 2 /CS /G /BPC 8 ID abcd EI Q';
      end;
      Kids := Kids + Format('%d 0 R ', [PageNumber]);
      Builder.AddObject(PageNumber, Format('<< /Type /Page /Parent 2 0 R /MediaBox [0 0 200 200] /Resources << /XObject << /Im1 5 0 R >> >> /Contents %d 0 R >>',
                                           [PageNumber + 1]));
      Builder.AddStreamObject(PageNumber + 1, '', TEncoding.ASCII.GetBytes(Content));
    end;
    Builder.AddObject(1, '<< /Type /Catalog /Pages 2 0 R >>');
    Builder.AddObject(2, Format('<< /Type /Pages /Kids [%s] /Count %d >>', [Kids, Count]));
    Builder.AddStreamObject(5, '/Type /XObject /Subtype /Image /Width 4 /Height 4 /ColorSpace /DeviceGray /BitsPerComponent 8 /Filter /ASCIIHexDecode',
                            TEncoding.ASCII.GetBytes('000102030405060708090A0B0C0D0E0F>'));
    Builder.SetRoot(1);
    Result := LoadBuilder(Builder);
  finally
    Builder.Free;
  end;
end;

function TPdfJsonExporterTests.XmpDocument(const Xmp: TBytes): IPdfDocument;
begin
  const Builder = TTestPdfBuilder.Create;
  try
    Builder.AddObject(1, '<< /Type /Catalog /Pages 2 0 R /Metadata 4 0 R >>');
    Builder.AddObject(2, '<< /Type /Pages /Kids [3 0 R] /Count 1 >>');
    Builder.AddObject(3, '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 200 100] /Resources << >> >>');
    Builder.AddStreamObject(4, '/Type /Metadata /Subtype /XML', Xmp);
    Builder.SetRoot(1);
    Result := LoadBuilder(Builder);
  finally
    Builder.Free;
  end;
end;

function TPdfJsonExporterTests.AttachmentDocument(const Data: TBytes): IPdfDocument;
begin
  const Builder = TTestPdfBuilder.Create;
  try
    Builder.AddObject(1, '<< /Type /Catalog /Pages 2 0 R /Names << /EmbeddedFiles << /Names [(a.bin) 11 0 R] >> >> >>');
    Builder.AddObject(2, '<< /Type /Pages /Kids [3 0 R] /Count 1 >>');
    Builder.AddObject(3, '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 200 100] /Resources << >> >>');
    Builder.AddObject(11, '<< /Type /Filespec /F (a.bin) /UF (a.bin) /EF << /F 14 0 R >> >>');
    Builder.AddStreamObject(14, '/Type /EmbeddedFile', Data);
    Builder.SetRoot(1);
    Result := LoadBuilder(Builder);
  finally
    Builder.Free;
  end;
end;

function TPdfJsonExporterTests.XmpOf(const Xmp: TBytes): string;
begin
  var Options := TPdfJsonOptions.Default;
  Options.IncludeXmp := True;
  Result := StringOf(DocumentOf(ExportOf(XmpDocument(Xmp), Options)), 'xmp');
end;

function TPdfJsonExporterTests.ImagesOfPage(const Root: TJSONObject; const Position: Integer): TJSONArray;
begin
  Result := ImagesOf(PageOf(Root, Position));
end;

function TPdfJsonExporterTests.ArrayOf(const Parent: TJSONObject; const Name: string): TArray<Double>;
begin
  const Items = Parent.GetValue(Name) as TJSONArray;
  Assert.IsNotNull(Items, Format('"%s" is an array', [Name]));
  SetLength(Result, Items.Count);
  for var Position := 0 to Items.Count - 1 do
  begin
    Result[Position] := (Items.Items[Position] as TJSONNumber).AsDouble;
  end;
end;

function TPdfJsonExporterTests.Parsed(const Json: string): TJSONObject;
begin
  FreeAndNil(FRoot);
  FRoot := TJSONObject.ParseJSONValue(Json);
  Assert.IsTrue(FRoot is TJSONObject, 'the export is a JSON object');
  Result := TJSONObject(FRoot);
end;

function TPdfJsonExporterTests.ExportOf(const Document: IPdfDocument; const Options: TPdfJsonOptions): TJSONObject;
begin
  Result := Parsed(TPdfJsonExporter.Export(Document, Options));
end;

function TPdfJsonExporterTests.DocumentOf(const Root: TJSONObject): TJSONObject;
begin
  Result := Root.GetValue('document') as TJSONObject;
end;

function TPdfJsonExporterTests.PagesOf(const Root: TJSONObject): TJSONArray;
begin
  Result := Root.GetValue('pages') as TJSONArray;
end;

function TPdfJsonExporterTests.PageOf(const Root: TJSONObject; const Position: Integer): TJSONObject;
begin
  Result := PagesOf(Root).Items[Position] as TJSONObject;
end;

function TPdfJsonExporterTests.ImagesOf(const Page: TJSONObject): TJSONArray;
begin
  Result := Page.GetValue('images') as TJSONArray;
end;

class function TPdfJsonExporterTests.StringOf(const Parent: TJSONObject; const Name: string): string;
begin
  const Value = Parent.GetValue(Name);
  Assert.IsTrue(Value is TJSONString, Format('"%s" is a string', [Name]));
  Result := TJSONString(Value).Value;
end;

class function TPdfJsonExporterTests.NumberOf(const Parent: TJSONObject; const Name: string): Double;
begin
  const Value = Parent.GetValue(Name);
  Assert.IsTrue(Value is TJSONNumber, Format('"%s" is a number', [Name]));
  Result := TJSONNumber(Value).AsDouble;
end;

class function TPdfJsonExporterTests.HasMember(const Parent: TJSONObject; const Name: string): Boolean;
begin
  Result := Assigned(Parent.GetValue(Name));
end;

class function TPdfJsonExporterTests.RoundedToTwoDecimals(const Value: Double): Double;
begin
  Result := Floor(Value * 100 + 0.5) / 100;
end;

class function TPdfJsonExporterTests.WithoutLoneSurrogates(const Text: string): string;
begin
  Result := Text;
  for var Position := 1 to Length(Result) do
  begin
    const Current = Result[Position];
    const IsHigh = ((Current >= #$D800) and (Current <= #$DBFF) and (Position < Length(Result)) and (Result[Position + 1] >= #$DC00) and (Result[Position + 1] <= #$DFFF));
    const IsLow = ((Current >= #$DC00) and (Current <= #$DFFF) and (Position > 1) and (Result[Position - 1] >= #$D800) and (Result[Position - 1] <= #$DBFF));
    const IsSurrogate = ((Current >= #$D800) and (Current <= #$DFFF));
    if IsSurrogate and not (IsHigh or IsLow) then
    begin
      Result[Position] := #$FFFD;
    end;
  end;
end;

class function TPdfJsonExporterTests.BytesOfOutput(const Document: IPdfDocument; out Bytes: TBytes): Boolean;
begin
  const Stream = TBytesStream.Create;
  try
    TPdfJsonExporter.Export(Document, Stream, TPdfJsonOptions.Default);
    Bytes := Copy(Stream.Bytes, 0, Stream.Size);
    Result := (Length(Bytes) > 0);
  finally
    Stream.Free;
  end;
end;

procedure TPdfJsonExporterTests.CheckPageImagesAreDataFree(const Root: TJSONObject);
begin
  for var PageValue in PagesOf(Root) do
  begin
    const Page = PageValue as TJSONObject;
    if not HasMember(Page, 'images') then
    begin
      Continue;
    end;

    for var ImageValue in ImagesOf(Page) do
    begin
      const Image = ImageValue as TJSONObject;
      Assert.IsFalse(HasMember(Image, 'data'), 'no data without the option');
      Assert.IsFalse(HasMember(Image, 'dataError'), 'no dataError without the option');
    end;
  end;
end;

function TPdfJsonExporterTests.SamplePath(const Name: string): string;
begin
  const Folder = TPath.Combine(TPath.GetTempPath, 'pdf4d-json-samples');
  TDirectory.CreateDirectory(Folder);
  Result := TPath.Combine(Folder, Name + '.json');
end;

procedure TPdfJsonExporterTests.WriteSample(const Name: string; const Document: IPdfDocument; const Options: TPdfJsonOptions);
begin
  const Stream = TFileStream.Create(SamplePath(Name), fmCreate);
  try
    TPdfJsonExporter.Export(Document, Stream, Options);
  finally
    Stream.Free;
  end;
end;

procedure TPdfJsonExporterTests.TestSchemaVersionIsFirst;
begin
  const Text = TPdfJsonExporter.Export(BuiltDocument);

  const Root = Parsed(Text);

  Assert.IsTrue(Text.StartsWith('{"schemaVersion":"1.0","producer":"Pdf4D '), 'schemaVersion is the first property');
  Assert.AreEqual('schemaVersion', Root.Pairs[0].JsonString.Value);
  Assert.AreEqual('1.0', StringOf(Root, 'schemaVersion'));
  Assert.AreEqual('options', Root.Pairs[2].JsonString.Value);
  Assert.AreEqual('document', Root.Pairs[3].JsonString.Value);
  Assert.AreEqual('pages', Root.Pairs[4].JsonString.Value);
end;

procedure TPdfJsonExporterTests.TestOptionsAreEchoed;
begin
  var Options := TPdfJsonOptions.Default;
  Options.Content.TextDetail := TPdfTextDetail.Lines;
  Options.Content.IncludeFonts := False;
  Options.Content.IncludeQuads := True;
  Options.Content.IncludeImages := False;
  Options.Content.IncludeGraphics := True;
  Options.Content.StartPage := 2;
  Options.Content.EndPage := 5;
  Options.IncludeImageData := True;
  Options.IncludeAttachmentData := True;
  Options.IncludeXmp := True;

  const Written = ExportOf(BuiltDocument, Options).GetValue('options') as TJSONObject;

  Assert.AreEqual(10, Written.Count, 'every option is written');
  Assert.AreEqual('lines', StringOf(Written, 'textDetail'));
  Assert.AreEqual('false', Written.GetValue('includeFonts').ToJSON);
  Assert.AreEqual('true', Written.GetValue('includeQuads').ToJSON);
  Assert.AreEqual('false', Written.GetValue('includeImages').ToJSON);
  Assert.AreEqual('true', Written.GetValue('includeImageData').ToJSON);
  Assert.AreEqual('true', Written.GetValue('includeGraphics').ToJSON);
  Assert.AreEqual('true', Written.GetValue('includeAttachmentData').ToJSON);
  Assert.AreEqual('true', Written.GetValue('includeXmp').ToJSON);
  Assert.AreEqual(2.0, NumberOf(Written, 'startPage'), Tolerance, 'the range is written as it was asked for');
  Assert.AreEqual(5.0, NumberOf(Written, 'endPage'), Tolerance);
end;

procedure TPdfJsonExporterTests.TestTextDetailNamesAreWritten;
begin
  var Options := TPdfJsonOptions.Default;
  const Names: TArray<string> = ['none', 'text', 'lines', 'words'];

  for var Detail := Low(TPdfTextDetail) to High(TPdfTextDetail) do
  begin
    Options.Content.TextDetail := Detail;

    const Written = ExportOf(BuiltDocument, Options).GetValue('options') as TJSONObject;

    Assert.AreEqual(Names[Ord(Detail)], StringOf(Written, 'textDetail'));
  end;
end;

procedure TPdfJsonExporterTests.TestPageCountAndPagesArray;
begin
  const Document = BuiltDocument;

  const All = ExportOf(Document, TPdfJsonOptions.Default);

  Assert.AreEqual(2.0, NumberOf(DocumentOf(All), 'pageCount'), Tolerance);
  Assert.AreEqual(2, PagesOf(All).Count);
  Assert.AreEqual(0.0, NumberOf(PageOf(All, 0), 'index'), Tolerance);
  Assert.AreEqual('i', StringOf(PageOf(All, 0), 'label'));
  Assert.AreEqual(200.0, NumberOf(PageOf(All, 0), 'width'), Tolerance);
  Assert.AreEqual(1.0, NumberOf(PageOf(All, 1), 'index'), Tolerance);
  Assert.AreEqual(200.0, NumberOf(PageOf(All, 1), 'width'), Tolerance, 'the CropBox after /Rotate');
  Assert.AreEqual(100.0, NumberOf(PageOf(All, 1), 'height'), Tolerance);
  Assert.AreEqual(90.0, NumberOf(PageOf(All, 1), 'rotation'), Tolerance);

  var Options := TPdfJsonOptions.Default;
  Options.Content.StartPage := 2;
  const Second = ExportOf(Document, Options);

  Assert.AreEqual(2.0, NumberOf(DocumentOf(Second), 'pageCount'), Tolerance, 'the count is of the document, not of the range');
  Assert.AreEqual(1, PagesOf(Second).Count);
  Assert.AreEqual(1.0, NumberOf(PageOf(Second, 0), 'index'), Tolerance);

  Options.Content.StartPage := 3;
  Assert.AreEqual(0, PagesOf(ExportOf(Document, Options)).Count, 'a range past the end selects no page');
end;

procedure TPdfJsonExporterTests.TestBoxesRoundedToTwoDecimals;
begin
  const Document = BuiltDocument;
  const Reader = TPdfContent.Open(Document, TPdfJsonOptions.Default.Content);
  const Model = Reader.ReadPage(0);
  try
    const Text = TPdfJsonExporter.Export(Document);
    const Written = Parsed(Text);
    const Block = ((PageOf(Written, 0).GetValue('blocks') as TJSONArray).Items[0]) as TJSONObject;
    const Box = Block.GetValue('box') as TJSONObject;

    Assert.IsTrue(Length(Model.Blocks) > 0, 'the page has text');
    Assert.AreEqual(RoundedToTwoDecimals(Model.Blocks[0].Box.Left), NumberOf(Box, 'left'), Tolerance);
    Assert.AreEqual(RoundedToTwoDecimals(Model.Blocks[0].Box.Top), NumberOf(Box, 'top'), Tolerance);
    Assert.AreEqual(RoundedToTwoDecimals(Model.Blocks[0].Box.Width), NumberOf(Box, 'width'), Tolerance);
    Assert.AreEqual(RoundedToTwoDecimals(Model.Blocks[0].Box.Height), NumberOf(Box, 'height'), Tolerance);
    Assert.IsFalse(TRegEx.IsMatch(Text, '\d\.\d{3,}'), 'no number has more than 2 decimals');
  finally
    Model.Free;
  end;
end;

procedure TPdfJsonExporterTests.TestOptionalPartsAreOmitted;
begin
  var Options := TPdfJsonOptions.Default;
  Options.Content.TextDetail := TPdfTextDetail.None;
  Options.Content.IncludeImages := False;
  const Text = TPdfJsonExporter.Export(EmptyDocument, Options);

  const Written = Parsed(Text);
  const Page = PageOf(Written, 0);

  Assert.IsFalse(Text.Contains('null'), 'no null anywhere');
  for var Name in ['info', 'xmp', 'outline', 'fields', 'attachments'] do
  begin
    Assert.IsFalse(HasMember(DocumentOf(Written), Name), Format('document has no "%s"', [Name]));
  end;
  for var Name in ['label', 'text', 'fonts', 'blocks', 'images', 'links', 'widgets', 'shapes'] do
  begin
    Assert.IsFalse(HasMember(Page, Name), Format('page has no "%s"', [Name]));
  end;

  Assert.IsFalse(TPdfJsonExporter.Export(BuiltDocument).Contains('null'), 'no null in a full export either');
  Assert.IsFalse(TPdfJsonExporter.Export(CorpusDocument(LinksFile)).Contains('null'), 'no null in a file with links and widgets');
end;

procedure TPdfJsonExporterTests.TestImageDataOnlyWhenAsked;
begin
  CheckPageImagesAreDataFree(ExportOf(CorpusDocument(ReuseFile), TPdfJsonOptions.Default));

  var Options := TPdfJsonOptions.Default;
  Options.IncludeImageData := True;
  const Written = ExportOf(CorpusDocument(ReuseFile), Options);

  var HasData := False;
  var SeenKeys := TList<string>.Create;
  try
    for var ImageValue in ImagesOf(PageOf(Written, 0)) do
    begin
      const Image = ImageValue as TJSONObject;
      var Key := '';
      if HasMember(Image, 'objectKey') then
      begin
        Key := StringOf(Image, 'objectKey');
      end;
      const CarriesData = (Key.IsEmpty or (not SeenKeys.Contains(Key)));
      Assert.AreEqual(CarriesData, HasMember(Image, 'data') or HasMember(Image, 'dataError'), Format('image %s: data on the first placement only', [Key]));
      Assert.IsFalse(HasMember(Image, 'data') and HasMember(Image, 'dataError'), 'data and dataError exclude each other');
      HasData := HasData or HasMember(Image, 'data');
      if not Key.IsEmpty then
      begin
        SeenKeys.Add(Key);
      end;
    end;
    Assert.IsTrue(HasData, 'some image has data');
    Assert.IsTrue(SeenKeys.Count > 1, 'the file places an XObject more than once');
  finally
    SeenKeys.Free;
  end;
end;

procedure TPdfJsonExporterTests.TestImageDataIsWrittenOncePerObject;
begin
  var Options := TPdfJsonOptions.Default;
  Options.IncludeImageData := True;
  const Written = ExportOf(CorpusDocument(RotatedFile), Options);

  var KeysWithData := TList<string>.Create;
  try
    var Placements := 0;
    for var PageValue in PagesOf(Written) do
    begin
      for var ImageValue in ImagesOf(PageValue as TJSONObject) do
      begin
        const Image = ImageValue as TJSONObject;
        Inc(Placements);
        if HasMember(Image, 'data') then
        begin
          const Data = Image.GetValue('data') as TJSONObject;
          KeysWithData.Add(StringOf(Image, 'objectKey'));
          Assert.IsTrue(MatchText(StringOf(Data, 'mimeType'), ['image/jpeg', 'image/png', 'application/octet-stream']), 'a known type');
          Assert.IsTrue(Length(TNetEncoding.Base64.DecodeStringToBytes(StringOf(Data, 'base64'))) > 0, 'the base64 decodes');
        end;
      end;
    end;

    Assert.IsTrue(Placements > KeysWithData.Count, 'an image that sits on several pages has its data once');
    for var Position := 1 to KeysWithData.Count - 1 do
    begin
      Assert.AreNotEqual(KeysWithData[Position - 1], KeysWithData[Position]);
    end;
  finally
    KeysWithData.Free;
  end;
end;

procedure TPdfJsonExporterTests.TestImageDataErrorIsWrittenAndExportContinues;
begin
  var Options := TPdfJsonOptions.Default;
  Options.IncludeImageData := True;

  const Written = ExportOf(CorpusDocument(UndecodableFile), Options);

  const Images = ImagesOf(PageOf(Written, 0));
  Assert.IsTrue(Images.Count > 0, 'the page lists its images');
  var ErrorCount := 0;
  for var ImageValue in Images do
  begin
    const Image = ImageValue as TJSONObject;
    if HasMember(Image, 'dataError') then
    begin
      Inc(ErrorCount);
      Assert.IsFalse(StringOf(Image, 'dataError').IsEmpty, 'the error says why');
      Assert.IsFalse(HasMember(Image, 'data'), 'no data next to the error');
      Assert.IsTrue(HasMember(Image, 'pixelWidth'), 'the metadata is there');
    end;
  end;
  Assert.IsTrue(ErrorCount > 0, 'an image that cannot be decoded gives a dataError');
  Assert.AreEqual(FDocument.PageCount, PagesOf(Written).Count, 'the export reached the end of the pages');
end;

procedure TPdfJsonExporterTests.TestAttachmentDataBase64;
begin
  const Document = BuiltDocument;

  const Without = ExportOf(Document, TPdfJsonOptions.Default);
  const Attachment = ((DocumentOf(Without).GetValue('attachments') as TJSONArray).Items[0]) as TJSONObject;

  Assert.AreEqual('a.xml', StringOf(Attachment, 'fileName'));
  Assert.AreEqual('An invoice', StringOf(Attachment, 'description'));
  Assert.AreEqual(4.0, NumberOf(Attachment, 'size'), Tolerance);
  Assert.AreEqual('text/xml', StringOf(Attachment, 'mimeType'));
  Assert.IsFalse(HasMember(Attachment, 'data'), 'no data without the option');

  var Options := TPdfJsonOptions.Default;
  Options.IncludeAttachmentData := True;
  const With_ = ExportOf(Document, Options);
  const WithData = ((DocumentOf(With_).GetValue('attachments') as TJSONArray).Items[0]) as TJSONObject;

  Assert.AreEqual('PGEvPg==', StringOf(WithData, 'data'));
  Assert.AreEqual('<a/>', TEncoding.ASCII.GetString(TNetEncoding.Base64.DecodeStringToBytes(StringOf(WithData, 'data'))));
end;

procedure TPdfJsonExporterTests.TestXmpAsString;
begin
  const Document = BuiltDocument;
  Assert.IsFalse(HasMember(DocumentOf(ExportOf(Document, TPdfJsonOptions.Default)), 'xmp'), 'no XMP without the option');

  var Options := TPdfJsonOptions.Default;
  Options.IncludeXmp := True;

  Assert.AreEqual(XmpText, StringOf(DocumentOf(ExportOf(Document, Options)), 'xmp'));
end;

procedure TPdfJsonExporterTests.TestEmptyPageIsValidJson;
begin
  const Written = ExportOf(EmptyDocument, TPdfJsonOptions.Default);

  Assert.AreEqual(1, PagesOf(Written).Count);
  const Page = PageOf(Written, 0);
  Assert.AreEqual(200.0, NumberOf(Page, 'width'), Tolerance);
  Assert.AreEqual(100.0, NumberOf(Page, 'height'), Tolerance);
  Assert.AreEqual('', StringOf(Page, 'text'), 'the text of an empty page is an empty string');
  Assert.IsFalse(HasMember(Page, 'blocks'), 'no blocks');
end;

procedure TPdfJsonExporterTests.TestControlAndSurrogateCharactersAreEscaped;
begin
  const Document = StrangeTextDocument;
  const Reader = TPdfContent.Open(Document, TPdfJsonOptions.Default.Content);
  const Model = Reader.ReadPage(0);
  var ModelText: string;
  try
    ModelText := Model.Text;
  finally
    Model.Free;
  end;
  Assert.IsTrue(ModelText.Contains('"') and ModelText.Contains('\') and ModelText.Contains(#0), 'the page text holds a quote, a backslash and a NUL');

  var Bytes: TBytes;
  Assert.IsTrue(BytesOfOutput(Document, Bytes));
  var Decoded: string;
  Assert.IsTrue(TPdfUtf8.TryDecodeStrict(Bytes, Decoded), 'the output is valid UTF-8');
  for var Character in Decoded do
  begin
    Assert.IsTrue(Character >= ' ', 'no control character is written as it is');
  end;

  const Written = Parsed(Decoded);
  Assert.AreEqual(WithoutLoneSurrogates(ModelText).Replace(sLineBreak, #10), StringOf(PageOf(Written, 0), 'text'), 'the lone surrogate became U+FFFD, the rest is kept');
  const Info = DocumentOf(Written).GetValue('info') as TJSONObject;
  Assert.IsTrue(StringOf(Info, 'title').Contains('"'), 'a quote in the title');
  Assert.IsTrue(StringOf(Info, 'title').Contains(#0), 'a NUL in the title');
  Assert.IsTrue(StringOf(Info, 'title').Contains(#7), 'a bell in the title');
  Assert.IsTrue(HasMember(Info.GetValue('custom') as TJSONObject, 'Odd' + #0 + 'Key'), 'a NUL in the name of a key');
end;

procedure TPdfJsonExporterTests.TestLoneSurrogatesBecomeReplacementCharacters;
begin
  const Pair = #$D83D + #$DE00;

  Assert.AreEqual('a' + #$FFFD + 'b', TPdfJsonText.Sanitized('a' + #$D800 + 'b'), 'a high surrogate alone');
  Assert.AreEqual('a' + #$FFFD + 'b', TPdfJsonText.Sanitized('a' + #$DC00 + 'b'), 'a low surrogate alone');
  Assert.AreEqual('a' + #$FFFD, TPdfJsonText.Sanitized('a' + #$DBFF), 'a high surrogate at the end');
  Assert.AreEqual(#$FFFD + #$FFFD, TPdfJsonText.Sanitized(#$DC00 + #$D800), 'a low surrogate before a high one is no pair');
  Assert.AreEqual('x' + Pair + 'y', TPdfJsonText.Sanitized('x' + Pair + 'y'), 'a pair is kept');
  Assert.AreEqual(Pair + #$FFFD, TPdfJsonText.Sanitized(Pair + #$D800), 'a pair and a lone surrogate');
  Assert.AreEqual('', TPdfJsonText.Sanitized(''));

  var Bytes: TBytes;
  Bytes := TEncoding.UTF8.GetBytes(TPdfJsonText.Sanitized('a' + #$D800 + 'b' + #$DC00));
  var Decoded: string;
  Assert.IsTrue(TPdfUtf8.TryDecodeStrict(Bytes, Decoded), 'the sanitised text encodes as UTF-8');
end;

procedure TPdfJsonExporterTests.TestNumbersAreRoundedAndNeverNotANumber;
begin
  Assert.AreEqual('595.28', TPdfJsonText.Number(595.28));
  Assert.AreEqual('1.7', TPdfJsonText.Number(1.7000000476837158));
  Assert.AreEqual('0.13', TPdfJsonText.Number(0.125));
  Assert.AreEqual('-12.35', TPdfJsonText.Number(-12.347));
  Assert.AreEqual('100', TPdfJsonText.Number(100.004));
  Assert.AreEqual('0', TPdfJsonText.Number(0));
  Assert.AreEqual('0', TPdfJsonText.Number(-0.001), 'no negative zero');
  Assert.AreEqual('0', TPdfJsonText.Number(NaN));
  Assert.AreEqual('0', TPdfJsonText.Number(Infinity));
  Assert.AreEqual('0', TPdfJsonText.Number(NegInfinity));
  Assert.IsTrue(TRegEx.IsMatch(TPdfJsonText.Number(3.4E38), '^[0-9.]+E\+?38$'), 'a huge value is still a JSON number');
  Assert.IsTrue(TRegEx.IsMatch(TPdfJsonText.Number(1.0E-30), '^0$'), 'a tiny value rounds to 0');
end;

procedure TPdfJsonExporterTests.TestDatesCarryTheirOffset;
begin
  const WallClock = EncodeDate(2026, 3, 1) + EncodeTime(9, 30, 5, 0);

  Assert.AreEqual('2026-03-01T09:30:05Z', TPdfJsonText.IsoDate(WallClock, 0));
  Assert.AreEqual('2026-03-01T09:30:05+01:00', TPdfJsonText.IsoDate(WallClock, 60));
  Assert.AreEqual('2026-03-01T09:30:05-05:30', TPdfJsonText.IsoDate(WallClock, -330));
  Assert.AreEqual('2026-03-01T09:30:05+23:59', TPdfJsonText.IsoDate(WallClock, 100000), 'an offset out of range is cut');
end;

procedure TPdfJsonExporterTests.TestUtf8WithoutBom;
begin
  var Bytes: TBytes;
  Assert.IsTrue(BytesOfOutput(BuiltDocument, Bytes));

  Assert.AreEqual(Ord('{'), Integer(Bytes[0]), 'no byte order mark');
  var Decoded: string;
  Assert.IsTrue(TPdfUtf8.TryDecodeStrict(Bytes, Decoded), 'valid UTF-8');
  Assert.IsTrue(Decoded.Contains(#$00E9 + #$20AC), 'the title is written as it is');
  var HasEuroBytes := False;
  for var Position := 0 to Length(Bytes) - 3 do
  begin
    HasEuroBytes := HasEuroBytes or ((Bytes[Position] = $E2) and (Bytes[Position + 1] = $82) and (Bytes[Position + 2] = $AC));
  end;
  Assert.IsTrue(HasEuroBytes, 'the euro sign is 3 bytes');
end;

procedure TPdfJsonExporterTests.TestStringOverloadEqualsStreamOverload;
begin
  const Document = BuiltDocument;
  var Options := TPdfJsonOptions.Default;
  Options.IncludeXmp := True;
  Options.IncludeAttachmentData := True;

  const Stream = TBytesStream.Create;
  try
    TPdfJsonExporter.Export(Document, Stream, Options);

    Assert.AreEqual(TEncoding.UTF8.GetString(Stream.Bytes, 0, Stream.Size), TPdfJsonExporter.Export(Document, Options));
  finally
    Stream.Free;
  end;
  Assert.AreEqual(TPdfJsonExporter.Export(Document, TPdfJsonOptions.Default), TPdfJsonExporter.Export(Document), 'the short form uses the default options');
end;

procedure TPdfJsonExporterTests.TestStreamIsWrittenPerPage;
begin
  const PageCount = 5;
  const Stream = TPdfJsonCountingStream.Create;
  try
    TPdfJsonExporter.Export(PagesDocument(PageCount), Stream, TPdfJsonOptions.Default);

    Assert.IsTrue(Stream.WriteCount >= PageCount, Format('the stream was written %d times for %d pages (%d bytes)', [Stream.WriteCount, PageCount, Stream.Size]));
    Assert.IsTrue(Stream.MostLivePages <= 1, Format('%d page models lived at once', [Stream.MostLivePages]));
    Assert.AreEqual(0, TPdfPageContent.LiveCount, 'no page model is left');
  finally
    Stream.Free;
  end;
end;

procedure TPdfJsonExporterTests.TestStreamIsWrittenPerPageAndNotPerToken;
begin
  const PageCount = 5;
  const Stream = TPdfJsonCountingStream.Create;
  try
    TPdfJsonFailingReader.Observe(Stream);
    TPdfJsonExporter.ReaderHook := TPdfJsonFailingReader.Wrap;

    TPdfJsonExporter.Export(PagesDocument(PageCount), Stream, TPdfJsonOptions.Default);

    // One write per page and one for the end; not one per name, colon and value
    Assert.IsTrue(Stream.WriteCount <= PageCount + 2, Format('%d writes for %d pages (%d bytes)', [Stream.WriteCount, PageCount, Stream.Size]));
    const Sizes = TPdfJsonFailingReader.SizesAtRead;
    Assert.AreEqual<Integer>(PageCount, Length(Sizes));
    for var Position := 1 to High(Sizes) do
    begin
      Assert.IsTrue(Sizes[Position] > Sizes[Position - 1], Format('the bytes of page %d had reached the stream when page %d was read', [Position - 1, Position]));
    end;
  finally
    Stream.Free;
  end;
end;

procedure TPdfJsonExporterTests.TestWriteErrorOfTheStreamReachesTheCaller;
begin
  const Document = PagesDocument(5);
  const Stream = TPdfJsonLimitedStream.Create(1500);
  try
    var Raised: string := '';
    try
      TPdfJsonExporter.Export(Document, Stream, TPdfJsonOptions.Default);
    except
      on Failure: EWriteError do
      begin
        Raised := Failure.Message;
      end;
    end;

    Assert.AreEqual('The disk is full', Raised, 'the exception of the stream reaches the caller');
    Assert.IsNull(TJSONObject.ParseJSONValue(Stream.Text), 'what the stream holds is not a complete document');
    Assert.AreEqual(0, TPdfPageContent.LiveCount, 'no page model is left');
  finally
    Stream.Free;
  end;
end;

procedure TPdfJsonExporterTests.TestUnexpectedErrorLeavesAnIncompleteDocument;
begin
  TPdfJsonFailingReader.Failure := TPdfJsonFailure.UnexpectedError;
  TPdfJsonExporter.ReaderHook := TPdfJsonFailingReader.Wrap;
  const Stream = TBytesStream.Create;
  try
    var Raised := False;
    try
      TPdfJsonExporter.Export(PagesDocument(5), Stream, TPdfJsonOptions.Default);
    except
      on EInvalidOperation do
      begin
        Raised := True;
      end;
    end;

    Assert.IsTrue(Raised, 'an error that is not a Pdf4D one reaches the caller');
    const Written = TEncoding.UTF8.GetString(Stream.Bytes, 0, Stream.Size);
    Assert.IsTrue(Written.Contains('"index":1'), 'the pages before the error are there');
    Assert.IsNull(TJSONObject.ParseJSONValue(Written), 'the document is not closed, so it does not parse as a complete one');
    Assert.AreEqual(0, TPdfPageContent.LiveCount, 'no page model is left');
  finally
    Stream.Free;
  end;
end;

procedure TPdfJsonExporterTests.TestIndentedOutputHasTheSameContent;
begin
  const Document = BuiltDocument;
  var Options := TPdfJsonOptions.Default;
  const Compact = TPdfJsonExporter.Export(Document, Options);
  Options.Indented := True;

  const Indented = TPdfJsonExporter.Export(Document, Options);

  Assert.IsTrue(Indented.Contains(#10), 'the indented text has lines');
  Assert.IsFalse(Indented.Contains(#13), 'a line ends with a line feed on every platform');
  Assert.IsFalse(Compact.Contains(#10), 'the compact text has none');
  const CompactForm = Parsed(Compact).ToString;
  Assert.AreEqual(CompactForm, Parsed(Indented).ToString, 'the same content');
end;

procedure TPdfJsonExporterTests.TestDocumentPartsAreWritten;
begin
  const Written = DocumentOf(ExportOf(BuiltDocument, TPdfJsonOptions.Default));

  Assert.AreEqual(1.7, NumberOf(Written, 'version'), Tolerance);
  Assert.AreEqual('false', Written.GetValue('encrypted').ToJSON);
  Assert.AreEqual(10, (Written.GetValue('permissions') as TJSONObject).Count);
  const Info = Written.GetValue('info') as TJSONObject;
  Assert.AreEqual(#$00E9 + #$20AC, StringOf(Info, 'title'));
  Assert.AreEqual('Anna', StringOf(Info, 'author'));
  Assert.AreEqual('2026-01-02T03:04:05+01:00', StringOf(Info, 'creationDate'));
  Assert.IsFalse(HasMember(Info, 'modificationDate'));
  const Custom = Info.GetValue('custom') as TJSONObject;
  Assert.AreEqual('Yes', StringOf(Custom, 'Custom'));
  Assert.IsFalse(HasMember(Custom, 'Title'), 'a standard key is not custom');
  Assert.IsFalse(HasMember(Custom, 'CreationDate'), 'a date is not custom');

  const Outline = Written.GetValue('outline') as TJSONArray;
  Assert.AreEqual('Chapter', StringOf(Outline.Items[0] as TJSONObject, 'title'));
  Assert.AreEqual(1.0, NumberOf(Outline.Items[0] as TJSONObject, 'pageIndex'), Tolerance);
  const Children = (Outline.Items[0] as TJSONObject).GetValue('children') as TJSONArray;
  Assert.AreEqual(0.0, NumberOf(Children.Items[0] as TJSONObject, 'pageIndex'), Tolerance);
  Assert.IsFalse(HasMember(Children.Items[0] as TJSONObject, 'children'), 'a leaf has no children');

  const Fields = Written.GetValue('fields') as TJSONArray;
  const Form = Fields.Items[0] as TJSONObject;
  Assert.AreEqual('form', StringOf(Form, 'name'));
  Assert.AreEqual('nonTerminal', StringOf(Form, 'kind'));
  const Name = (Form.GetValue('children') as TJSONArray).Items[0] as TJSONObject;
  Assert.AreEqual('name', StringOf(Name, 'name'), 'the name is the last part');
  Assert.AreEqual('form.name', StringOf(Name, 'fullName'));
  Assert.AreEqual('text', StringOf(Name, 'kind'));
  Assert.AreEqual('Anna', StringOf(Name, 'value'));
  Assert.AreEqual('checkBox', StringOf(Fields.Items[1] as TJSONObject, 'kind'));
end;

procedure TPdfJsonExporterTests.TestPageThatCannotBeReadGivesAnErrorAndExportContinues;
begin
  TPdfJsonFailingReader.Failure := TPdfJsonFailure.UnreadablePage;
  TPdfJsonExporter.ReaderHook := TPdfJsonFailingReader.Wrap;

  const Text = TPdfJsonExporter.Export(PagesDocument(3));

  const Written = Parsed(Text);
  Assert.AreEqual(3, PagesOf(Written).Count, 'every page has an entry');
  Assert.AreEqual(0.0, NumberOf(PageOf(Written, 0), 'index'), Tolerance);
  Assert.IsTrue(HasMember(PageOf(Written, 0), 'text'), 'the page before the damaged one is complete');
  const Damaged = PageOf(Written, 1);
  Assert.AreEqual(1.0, NumberOf(Damaged, 'index'), Tolerance);
  Assert.IsTrue(StringOf(Damaged, 'error').Contains('The annotations of the page are damaged'), 'the entry says why');
  Assert.IsFalse(HasMember(Damaged, 'text'), 'a damaged page has no content');
  Assert.AreEqual(2.0, NumberOf(PageOf(Written, 2), 'index'), Tolerance);
  Assert.IsTrue(HasMember(PageOf(Written, 2), 'text'), 'the export goes on after the damaged page');
  Assert.IsFalse(HasMember(PageOf(Written, 0), 'error'), 'a page that is read has no error');
  Assert.AreEqual(0, TPdfPageContent.LiveCount, 'no page model is left');
  WriteSample('page-error', FDocument, TPdfJsonOptions.Default);
end;

procedure TPdfJsonExporterTests.TestImageDataThatCannotBeReadGivesDataErrors;
begin
  var Options := TPdfJsonOptions.Default;
  Options.IncludeImageData := True;
  const Failures: TArray<TPdfJsonFailure> = [TPdfJsonFailure.UnreadableImageData, TPdfJsonFailure.WrongNumberOfImages];

  for var Failure in Failures do
  begin
    TPdfJsonFailingReader.Failure := Failure;
    TPdfJsonExporter.ReaderHook := TPdfJsonFailingReader.Wrap;

    const Written = ExportOf(CorpusDocument(ReuseFile), Options);

    var ErrorCount := 0;
    for var ImageValue in ImagesOf(PageOf(Written, 0)) do
    begin
      const Image = ImageValue as TJSONObject;
      Assert.IsFalse(HasMember(Image, 'data'), 'no data when the data cannot be had');
      if HasMember(Image, 'dataError') then
      begin
        Inc(ErrorCount);
      end;
    end;
    Assert.IsTrue(ErrorCount > 0, 'the first placement of an image says that its data failed');
    Assert.AreEqual(2, PagesOf(Written).Count, 'the export reached the last page');
  end;
end;

procedure TPdfJsonExporterTests.TestHugeCoordinatesGiveValidJson;
begin
  const Builder = TTestPdfBuilder.Create;
  try
    Builder.AddObject(1, '<< /Type /Catalog /Pages 2 0 R >>');
    Builder.AddObject(2, '<< /Type /Pages /Kids [3 0 R] /Count 1 >>');
    Builder.AddObject(3, Format('<< /Type /Page /Parent 2 0 R /MediaBox [0 0 3.0e38 1e-30] /Resources << /Font << /F1 %s >> >> /Contents 4 0 R >>', [Font]));
    Builder.AddStreamObject(4, '', TEncoding.ASCII.GetBytes('BT /F1 12 Tf 1e30 -1e30 Td (Far) Tj ET BT /F1 12 Tf 20 150 Td (Near) Tj ET'));
    Builder.SetRoot(1);

    const Text = TPdfJsonExporter.Export(LoadBuilder(Builder));

    Parsed(Text);
    Assert.IsFalse(Text.Contains('NaN') or Text.Contains('Infinity') or Text.Contains('null'), 'no value that is not a JSON number');
    Assert.IsFalse(Text.Contains('-0,') or Text.Contains('-0}') or Text.Contains(':-0.'), 'no negative zero');
  finally
    Builder.Free;
  end;
end;

procedure TPdfJsonExporterTests.TestLineBreaksAreLineFeedsOnEveryPlatform;
begin
  const Document = BuiltDocument;
  var Options := TPdfJsonOptions.Default;
  Options.Content.TextDetail := TPdfTextDetail.Lines;
  const Reader = TPdfContent.Open(Document, Options.Content);
  const Model = Reader.ReadPage(0);
  var ModelText: string;
  try
    ModelText := Model.Text;
  finally
    Model.Free;
  end;
  Assert.IsTrue(ModelText.Contains(sLineBreak), 'the text of the model has line breaks');

  const Written = PageOf(ExportOf(Document, Options), 0);

  Assert.AreEqual(ModelText.Replace(sLineBreak, #10), StringOf(Written, 'text'), 'the line break is a line feed');
  for var BlockValue in Written.GetValue('blocks') as TJSONArray do
  begin
    const Block = BlockValue as TJSONObject;
    Assert.IsFalse(StringOf(Block, 'text').Contains(#13), 'no carriage return in a block');
    for var LineValue in Block.GetValue('lines') as TJSONArray do
    begin
      Assert.IsFalse(StringOf(LineValue as TJSONObject, 'text').Contains(#13), 'no carriage return in a line');
    end;
  end;

  const Info = DocumentOf(ExportOf(InfoDocument('<< /Title (A\rB\r\nC\nD) >>'), TPdfJsonOptions.Default)).GetValue('info') as TJSONObject;
  Assert.AreEqual('A'#10'B'#10'C'#10'D', StringOf(Info, 'title'), 'a lone carriage return and a pair become a line feed in every text value');
end;

procedure TPdfJsonExporterTests.TestImagesKnownFromAnEarlierPageAreNotDecodedAgain;
begin
  var Options := TPdfJsonOptions.Default;
  Options.IncludeImageData := True;
  TPdfJsonExporter.ReaderHook := TPdfJsonFailingReader.Wrap;

  const Written = ExportOf(ImagePagesDocument(3, False), Options);

  Assert.AreEqual(1, TPdfJsonFailingReader.ImageWalks, 'the data of the image was read for the first page only');
  Assert.IsTrue(HasMember(ImagesOfPage(Written, 0).Items[0] as TJSONObject, 'data'), 'the first placement has the data');
  for var Position := 1 to 2 do
  begin
    const Image = ImagesOfPage(Written, Position).Items[0] as TJSONObject;
    Assert.IsFalse(HasMember(Image, 'data') or HasMember(Image, 'dataError'), 'a later placement has none');
    Assert.AreEqual('5 0', StringOf(Image, 'objectKey'));
  end;
end;

procedure TPdfJsonExporterTests.TestInlineImagesAreDecodedOnEveryPage;
begin
  var Options := TPdfJsonOptions.Default;
  Options.IncludeImageData := True;
  TPdfJsonExporter.ReaderHook := TPdfJsonFailingReader.Wrap;

  const Written = ExportOf(ImagePagesDocument(3, True), Options);

  Assert.AreEqual(2, TPdfJsonFailingReader.ImageWalks, 'the first page and the page with the inline image');
  const Images = ImagesOfPage(Written, 2);
  Assert.AreEqual(2, Images.Count);
  Assert.IsFalse(HasMember(Images.Items[0] as TJSONObject, 'data'), 'the XObject was written on the first page');
  const Placed = Images.Items[1] as TJSONObject;
  Assert.AreEqual('true', Placed.GetValue('inline').ToJSON);
  Assert.IsTrue(HasMember(Placed, 'data'), 'an inline image carries its own data');
end;

procedure TPdfJsonExporterTests.TestImageDataOfAFailedFirstPlacementIsWrittenWithALaterOne;
begin
  var Options := TPdfJsonOptions.Default;
  Options.IncludeImageData := True;
  TPdfJsonFailingReader.Failure := TPdfJsonFailure.UnreadableImageDataOfFirstPage;
  TPdfJsonExporter.ReaderHook := TPdfJsonFailingReader.Wrap;

  const Written = ExportOf(ImagePagesDocument(3, False), Options);

  Assert.IsTrue(HasMember(ImagesOfPage(Written, 0).Items[0] as TJSONObject, 'dataError'), 'the first placement says that its data failed');
  Assert.IsTrue(HasMember(ImagesOfPage(Written, 1).Items[0] as TJSONObject, 'data'), 'the next placement carries the data that exists');
  Assert.IsFalse(HasMember(ImagesOfPage(Written, 2).Items[0] as TJSONObject, 'data'), 'and the data is written once');
  Assert.IsFalse(HasMember(ImagesOfPage(Written, 2).Items[0] as TJSONObject, 'dataError'));
end;

procedure TPdfJsonExporterTests.TestImageValuesAreWritten;
begin
  const Written = ExportOf(ImagePagesDocument(1, False), TPdfJsonOptions.Default);

  const Image = ImagesOfPage(Written, 0).Items[0] as TJSONObject;
  Assert.AreEqual(0.0, NumberOf(Image, 'index'), Tolerance);
  const Matrix = ArrayOf(Image, 'matrix');
  Assert.AreEqual<Integer>(6, Length(Matrix), 'a matrix is 6 numbers');
  const ExpectedMatrix: TArray<Double> = [30, 10, 20, 40, 50, 60];
  for var Position := 0 to 5 do
  begin
    Assert.AreEqual(ExpectedMatrix[Position], Matrix[Position], Tolerance, Format('element %d of the matrix (a b c d e f)', [Position]));
  end;
  const Box = Image.GetValue('box') as TJSONObject;
  Assert.AreEqual(50.0, NumberOf(Box, 'left'), Tolerance);
  Assert.AreEqual(90.0, NumberOf(Box, 'top'), Tolerance, 'the top is measured from the upper edge of the page');
  Assert.AreEqual(50.0, NumberOf(Box, 'width'), Tolerance);
  Assert.AreEqual(50.0, NumberOf(Box, 'height'), Tolerance);
  Assert.AreEqual(4.0, NumberOf(Image, 'pixelWidth'), Tolerance);
  Assert.AreEqual(4.0, NumberOf(Image, 'pixelHeight'), Tolerance);
  Assert.AreEqual(8.0, NumberOf(Image, 'bitsPerComponent'), Tolerance);
  Assert.AreEqual(1.0, NumberOf(Image, 'componentCount'), Tolerance);
  Assert.AreEqual('DeviceGray', StringOf(Image, 'colorSpace'));
  const Filters = Image.GetValue('filters') as TJSONArray;
  Assert.AreEqual(1, Filters.Count);
  Assert.AreEqual('ASCIIHexDecode', Filters.Items[0].Value);
  Assert.AreEqual('false', Image.GetValue('stencil').ToJSON);
  Assert.AreEqual('false', Image.GetValue('hasMask').ToJSON);
  Assert.AreEqual('false', Image.GetValue('inline').ToJSON);
  Assert.AreEqual('5 0', StringOf(Image, 'objectKey'));
end;

procedure TPdfJsonExporterTests.TestQuadsAreWrittenInTheOrderOfTheModel;
begin
  const Document = BuiltDocument;
  var Options := TPdfJsonOptions.Default;
  Options.Content.TextDetail := TPdfTextDetail.Words;
  Options.Content.IncludeQuads := True;
  const Reader = TPdfContent.Open(Document, Options.Content);
  const Model = Reader.ReadPage(0);
  try
    const Word = Model.Blocks[0].Lines[0].Segments[0].Words[0];
    Assert.IsTrue(Length(Word.Quads) > 0, 'the word has a quad');
    const Written = PageOf(ExportOf(Document, Options), 0);
    const WrittenBlock = (Written.GetValue('blocks') as TJSONArray).Items[0] as TJSONObject;
    const WrittenLine = (WrittenBlock.GetValue('lines') as TJSONArray).Items[0] as TJSONObject;
    const WrittenSegment = (WrittenLine.GetValue('segments') as TJSONArray).Items[0] as TJSONObject;
    const WrittenWord = (WrittenSegment.GetValue('words') as TJSONArray).Items[0] as TJSONObject;
    const Quads = WrittenWord.GetValue('quads') as TJSONArray;
    Assert.AreEqual<Integer>(Length(Word.Quads), Quads.Count);

    const Quad = Word.Quads[0];
    const Expected: TArray<Single> = [Quad.P1.X, Quad.P1.Y, Quad.P2.X, Quad.P2.Y, Quad.P3.X, Quad.P3.Y, Quad.P4.X, Quad.P4.Y];
    const Numbers = Quads.Items[0] as TJSONArray;
    Assert.AreEqual(8, Numbers.Count, 'a quad is 8 numbers');
    for var Position := 0 to 7 do
    begin
      Assert.AreEqual(RoundedToTwoDecimals(Expected[Position]), (Numbers.Items[Position] as TJSONNumber).AsDouble, Tolerance, Format('coordinate %d of the quad', [Position]));
    end;
  finally
    Model.Free;
  end;
end;

procedure TPdfJsonExporterTests.TestNegativePageRangeIsWrittenAsOpen;
begin
  var Options := TPdfJsonOptions.Default;
  Options.Content.StartPage := -3;
  Options.Content.EndPage := -1;

  const Written = ExportOf(BuiltDocument, Options);

  const Echoed = Written.GetValue('options') as TJSONObject;
  Assert.AreEqual(0.0, NumberOf(Echoed, 'startPage'), Tolerance, 'a negative page is an open end, as 0 is');
  Assert.AreEqual(0.0, NumberOf(Echoed, 'endPage'), Tolerance);
  Assert.AreEqual(2, PagesOf(Written).Count, 'the range is the whole document');
end;

procedure TPdfJsonExporterTests.TestInfoWithoutContentIsLeftOut;
begin
  Assert.IsFalse(HasMember(DocumentOf(ExportOf(InfoDocument('<< /CreationDate (no date) >>'), TPdfJsonOptions.Default)), 'info'), 'a date that cannot be read leaves nothing to write');
  Assert.IsFalse(HasMember(DocumentOf(ExportOf(InfoDocument('<< >>'), TPdfJsonOptions.Default)), 'info'), 'an empty Info dictionary');
  Assert.IsTrue(HasMember(DocumentOf(ExportOf(InfoDocument('<< /Producer (Pdf4D) /CreationDate (no date) >>'), TPdfJsonOptions.Default)), 'info'), 'a text is content');
  Assert.IsTrue(HasMember(DocumentOf(ExportOf(InfoDocument('<< /Custom (Yes) >>'), TPdfJsonOptions.Default)), 'info'), 'a key of its own is content');
end;

procedure TPdfJsonExporterTests.TestLoneSurrogatesInTheInfoAreReplaced;
begin
  var Bytes: TBytes;
  const Document = InfoDocument('<< /Title <FEFF0041D800> /Author <FEFFDC00> /Subject <FEFFD83DDE00> >>');
  Assert.IsTrue(BytesOfOutput(Document, Bytes));

  var Decoded: string;
  Assert.IsTrue(TPdfUtf8.TryDecodeStrict(Bytes, Decoded), 'the output is valid UTF-8');
  const Info = DocumentOf(Parsed(Decoded)).GetValue('info') as TJSONObject;
  Assert.AreEqual('A' + #$FFFD, StringOf(Info, 'title'));
  Assert.AreEqual(#$FFFD, StringOf(Info, 'author'));
  Assert.AreEqual(#$D83D + #$DE00, StringOf(Info, 'subject'), 'a pair is kept');
end;

procedure TPdfJsonExporterTests.TestLargeAttachmentDataIsWrittenInChunks;
begin
  const Size = 1000003;
  var Data: TBytes;
  SetLength(Data, Size);
  for var Position := 0 to Size - 1 do
  begin
    Data[Position] := Byte(Position * 7 + Position div 251);
  end;
  var Options := TPdfJsonOptions.Default;
  Options.IncludeAttachmentData := True;
  const Stream = TPdfJsonCountingStream.Create;
  try
    TPdfJsonExporter.Export(AttachmentDocument(Data), Stream, Options);

    Assert.IsTrue(Stream.LargestWrite <= 100 * 1024, Format('the stream was written %d bytes at once', [Stream.LargestWrite]));
    const Written = Parsed(Stream.Text);
    const Attachment = ((DocumentOf(Written).GetValue('attachments') as TJSONArray).Items[0]) as TJSONObject;
    const Decoded = TNetEncoding.Base64.DecodeStringToBytes(StringOf(Attachment, 'data'));
    Assert.AreEqual<Integer>(Size, Length(Decoded));
    Assert.IsTrue(CompareMem(@Data[0], @Decoded[0], Size), 'the data is as it was');
  finally
    Stream.Free;
  end;

  const Empty = ((DocumentOf(ExportOf(AttachmentDocument(nil), Options)).GetValue('attachments') as TJSONArray).Items[0]) as TJSONObject;
  Assert.AreEqual('', StringOf(Empty, 'data'), 'a file without content has an empty string as data');
end;

procedure TPdfJsonExporterTests.TestXmpWithAByteOrderMarkIsDecoded;
begin
  const Packet = '<x:xmpmeta>' + #$00E9 + #$20AC + '</x:xmpmeta>';

  Assert.AreEqual(Packet, XmpOf(TEncoding.UTF8.GetBytes(Packet)), 'UTF-8');
  Assert.AreEqual(Packet, XmpOf(TEncoding.UTF8.GetPreamble + TEncoding.UTF8.GetBytes(Packet)), 'UTF-8 with a byte order mark');
  Assert.AreEqual(Packet, XmpOf(TEncoding.Unicode.GetPreamble + TEncoding.Unicode.GetBytes(Packet)), 'UTF-16 little endian');
  Assert.AreEqual(Packet, XmpOf(TEncoding.BigEndianUnicode.GetPreamble + TEncoding.BigEndianUnicode.GetBytes(Packet)), 'UTF-16 big endian');
end;

procedure TPdfJsonExporterTests.TestWriteSamplesForSchemaValidation;
begin
  var Full := TPdfJsonOptions.Default;
  Full.Content.IncludeQuads := True;
  Full.Content.IncludeGraphics := True;
  Full.IncludeImageData := True;
  Full.IncludeAttachmentData := True;
  Full.IncludeXmp := True;

  WriteSample('built', BuiltDocument, Full);
  WriteSample('strange-text', StrangeTextDocument, Full);
  WriteSample('links-widgets', CorpusDocument(LinksFile), Full);
  WriteSample('images-filters', CorpusDocument(FiltersFile), Full);
  WriteSample('images-reuse', CorpusDocument(ReuseFile), Full);
  WriteSample('images-undecodable', CorpusDocument(UndecodableFile), Full);
  WriteSample('with-outline', CorpusDocument(OutlineFile), Full);
  WriteSample('embedded-zip', CorpusDocument(AttachmentFile), Full);
  Full.Indented := True;
  WriteSample('built-indented', BuiltDocument, Full);
  Assert.IsTrue(TFile.Exists(SamplePath('built')));
end;

end.
