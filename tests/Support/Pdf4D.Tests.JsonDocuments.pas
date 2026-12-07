// Copyright 2026 GDK Software
// Licensed under the Apache License, Version 2.0; see the LICENSE file.
unit Pdf4D.Tests.JsonDocuments;

interface

uses
  System.SysUtils,
  System.Classes,
  Pdf4D.Common.Defines,
  Pdf4D.Extract.Json,
  Pdf4D.Tests.PdfBuilder;

type
  // Writes nothing down: it counts the bytes, keeps the largest single write and the most page models that were alive at a write
  TJsonDiscardStream = class(TStream)
  private
    FPosition: Int64;
    FTotalBytes: Int64;
    FLargestWrite: Integer;
    FMostLivePages: Integer;

  public
    function Read(var Buffer; Count: Longint): Longint; override;
    function Write(const Buffer; Count: Longint): Longint; override;
    function Seek(const Offset: Int64; Origin: TSeekOrigin): Int64; override;

    property TotalBytes: Int64 read FTotalBytes;
    property LargestWrite: Integer read FLargestWrite;
    property MostLivePages: Integer read FMostLivePages;
  end;

  // Exports a document that is given as bytes
  TJsonExportRun = record
  strict private
    class function TextOf(const Bytes: TBytes; const Options: TPdfJsonOptions; const LoadOptions: TPdfLoadOptions): string; static;

  public
    // Every option on: text down to the words, fonts, quads, images with their data, graphics, attachment data and XMP
    class function AllOptions: TPdfJsonOptions; static;
    // The JSON of the document, with the options; the document is loaded with Password
    class function Text(const Bytes: TBytes; const Options: TPdfJsonOptions; const Password: string = ''): string; overload; static;
    // The same, with a limit for the size of a decoded stream
    class function Text(const Bytes: TBytes; const Options: TPdfJsonOptions; const MaxDecodedStreamSize: Int64): string; overload; static;
    // Loads the bytes and writes them with AllOptions; the output must be one valid JSON value, or the probe raises. For the fuzz
    class procedure Probe(const Bytes: TBytes; const Password: string); static;
  end;

  // Documents that the tests of the JSON export build, as bytes
  TJsonDocuments = record
  strict private
    const Font = '<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>';
    const GridColumns = 50;
    const GridStep = 10;
    const ObjectStreamNumber = 20;
    // The filler of the object stream that holds an object that cannot be read: with a limit of decoded stream size below this, the object stream
    // is over the limit, and reading an object of it raises an EPdfLimitExceededException
    const FillerSize = 8000;
    class procedure AddUnreadableObject(const Builder: TTestPdfBuilder; const Number: Integer); static;

  public
    // Count pages of 200 x 200, each with two lines of text
    class function Pages(const Count: Integer): TBytes; static;
    // Count pages of 200 x 200 that each draw a 4 x 4 image: the pages with an even index the same one, the others one of their own
    class function ImagePages(const Count: Integer): TBytes; static;
    // One page that draws the same 4 x 4 image Placements times
    class function ReusedImage(const Placements: Integer): TBytes; static;
    // One page with an outline whose only item is its own first child and its own next item
    class function CyclicOutline: TBytes; static;
    // One page of LineCount lines of WordsPerLine words, and LinkCount links; every link covers one whole line
    class function LinksOverWords(const LineCount, WordsPerLine, LinkCount: Integer): TBytes; static;
    // One page with Count small filled rectangles
    class function Rectangles(const Count: Integer): TBytes; static;
    // One page and Count embedded files, each with a name of its own
    class function Attachments(const Count: Integer): TBytes; static;
    // One page with a /Metadata stream with a filter that does not exist
    class function DamagedXmp: TBytes; static;
    // Two pages with text; a field whose second kid is an object that cannot be read (export it with a stream size limit below 8000 bytes)
    class function FormWithDamagedKid: TBytes; static;
    // Two pages with text; a field without /P on the first, and an /Annots entry of the second page that cannot be read (export it with a
    // stream size limit below 8000 bytes)
    class function FormWithDamagedAnnotationsOnALaterPage: TBytes; static;
  end;

implementation

uses
  System.Math,
  System.JSON,
  Pdf4D.Api.Document,
  Pdf4D.Api.Document.Interfaces,
  Pdf4D.Extract.Content.Interfaces;

const
  TwoLines = 'BT /F1 12 Tf 20 100 Td (Second) Tj ET BT /F1 12 Tf 20 150 Td (First) Tj ET';

{ TJsonDiscardStream }

function TJsonDiscardStream.Read(var Buffer; Count: Longint): Longint;
begin
  Result := 0;
end;

function TJsonDiscardStream.Write(const Buffer; Count: Longint): Longint;
begin
  FMostLivePages := Max(FMostLivePages, TPdfPageContent.LiveCount);
  FLargestWrite := Max(FLargestWrite, Count);
  Inc(FPosition, Count);
  FTotalBytes := Max(FTotalBytes, FPosition);
  Result := Count;
end;

function TJsonDiscardStream.Seek(const Offset: Int64; Origin: TSeekOrigin): Int64;
begin
  case Origin of
    soBeginning : FPosition := Offset;
    soCurrent   : FPosition := FPosition + Offset;
    soEnd       : FPosition := FTotalBytes + Offset;
  end;
  Result := FPosition;
end;

{ TJsonExportRun }

class function TJsonExportRun.AllOptions: TPdfJsonOptions;
begin
  Result := TPdfJsonOptions.Default;
  Result.Content.IncludeQuads := True;
  Result.Content.IncludeGraphics := True;
  Result.IncludeImageData := True;
  Result.IncludeAttachmentData := True;
  Result.IncludeXmp := True;
end;

class function TJsonExportRun.Text(const Bytes: TBytes; const Options: TPdfJsonOptions; const MaxDecodedStreamSize: Int64): string;
begin
  var LoadOptions := TPdfLoadOptions.Default;
  LoadOptions.MaxDecodedStreamSize := MaxDecodedStreamSize;
  Result := TextOf(Bytes, Options, LoadOptions);
end;

class function TJsonExportRun.Text(const Bytes: TBytes; const Options: TPdfJsonOptions; const Password: string): string;
begin
  var LoadOptions := TPdfLoadOptions.Default;
  LoadOptions.Password := Password;
  Result := TextOf(Bytes, Options, LoadOptions);
end;

class function TJsonExportRun.TextOf(const Bytes: TBytes; const Options: TPdfJsonOptions; const LoadOptions: TPdfLoadOptions): string;
begin
  const Stream = TBytesStream.Create(Bytes);
  var Document: IPdfDocument := nil;
  try
    Document := TPdfDocument.Load(Stream, LoadOptions);
    Result := TPdfJsonExporter.Export(Document, Options);
  finally
    Document := nil;
    Stream.Free;
  end;
end;

class procedure TJsonExportRun.Probe(const Bytes: TBytes; const Password: string);
begin
  var LoadOptions := TPdfLoadOptions.Default;
  LoadOptions.Password := Password;
  const Stream = TBytesStream.Create(Bytes);
  const Sink = TBytesStream.Create;
  var Document: IPdfDocument := nil;
  try
    Document := TPdfDocument.Load(Stream, LoadOptions);
    TPdfJsonExporter.Export(Document, Sink, AllOptions);
    const Parsed = TJSONObject.ParseJSONValue(TEncoding.UTF8.GetString(Sink.Bytes, 0, Sink.Size), True, True);
    try
      if not (Parsed is TJSONObject) then
      begin
        raise EInvalidOperation.Create('The export is not a valid JSON object');
      end;
    finally
      Parsed.Free;
    end;
  finally
    Document := nil;
    Sink.Free;
    Stream.Free;
  end;
end;

{ TJsonDocuments }

class procedure TJsonDocuments.AddUnreadableObject(const Builder: TTestPdfBuilder; const Number: Integer);
begin
  Builder.AddCompressedObject(Number, '<< /Type /Annot /Subtype /Widget /Rect [10 10 50 30] >>', ObjectStreamNumber);
  Builder.AddCompressedObject(Number + 1, '(' + StringOfChar('x', FillerSize) + ')', ObjectStreamNumber);
end;

class function TJsonDocuments.Pages(const Count: Integer): TBytes;
begin
  const Builder = TTestPdfBuilder.Create;
  try
    const Kids = TStringBuilder.Create;
    try
      for var Index := 0 to Count - 1 do
      begin
        const PageNumber = 10 + Index * 2;
        Kids.Append(Format('%d 0 R ', [PageNumber]));
        Builder.AddObject(PageNumber, Format('<< /Type /Page /Parent 2 0 R /MediaBox [0 0 200 200] /Resources << /Font << /F1 %s >> >> /Contents %d 0 R >>',
                                             [Font, PageNumber + 1]));
        Builder.AddStreamObject(PageNumber + 1, '', TEncoding.ASCII.GetBytes(TwoLines));
      end;
      Builder.AddObject(2, Format('<< /Type /Pages /Kids [%s] /Count %d >>', [Kids.ToString, Count]));
    finally
      Kids.Free;
    end;
    Builder.AddObject(1, '<< /Type /Catalog /Pages 2 0 R >>');
    Builder.SetRoot(1);
    Result := Builder.Build(TXrefStyle.Table);
  finally
    Builder.Free;
  end;
end;

class function TJsonDocuments.ImagePages(const Count: Integer): TBytes;
const
  SharedImage = 5;
  ObjectsPerPage = 3;
  FirstPageObject = 10;
  ImageSize = 16;
begin
  const Builder = TTestPdfBuilder.Create;
  try
    const Kids = TStringBuilder.Create;
    try
      for var Index := 0 to Count - 1 do
      begin
        const PageNumber = FirstPageObject + Index * ObjectsPerPage;
        const IsShared = (Index mod 2 = 0);
        const ImageNumber = IfThen(IsShared, SharedImage, PageNumber + 2);
        Kids.Append(Format('%d 0 R ', [PageNumber]));
        Builder.AddObject(PageNumber, Format('<< /Type /Page /Parent 2 0 R /MediaBox [0 0 200 200] /Resources << /XObject << /Im1 %d 0 R >> >> /Contents %d 0 R >>',
                                             [ImageNumber, PageNumber + 1]));
        Builder.AddStreamObject(PageNumber + 1, '', TEncoding.ASCII.GetBytes('q 100 0 0 100 10 10 cm /Im1 Do Q'));
        if not IsShared then
        begin
          var Pixels: TBytes;
          SetLength(Pixels, ImageSize);
          for var Pixel := 0 to ImageSize - 1 do
          begin
            Pixels[Pixel] := Byte(Index + Pixel);
          end;
          Builder.AddStreamObject(ImageNumber, '/Type /XObject /Subtype /Image /Width 4 /Height 4 /ColorSpace /DeviceGray /BitsPerComponent 8', Pixels);
        end;
      end;
      Builder.AddObject(2, Format('<< /Type /Pages /Kids [%s] /Count %d >>', [Kids.ToString, Count]));
    finally
      Kids.Free;
    end;
    Builder.AddStreamObject(SharedImage, '/Type /XObject /Subtype /Image /Width 4 /Height 4 /ColorSpace /DeviceGray /BitsPerComponent 8',
                            TEncoding.ASCII.GetBytes('0123456789ABCDEF'));
    Builder.AddObject(1, '<< /Type /Catalog /Pages 2 0 R >>');
    Builder.SetRoot(1);
    Result := Builder.Build(TXrefStyle.Table);
  finally
    Builder.Free;
  end;
end;

class function TJsonDocuments.ReusedImage(const Placements: Integer): TBytes;
begin
  const Content = TStringBuilder.Create;
  const Builder = TTestPdfBuilder.Create;
  try
    for var Index := 0 to Placements - 1 do
    begin
      Content.AppendFormat('q 5 0 0 5 %d %d cm /Im1 Do Q'#10, [(Index mod GridColumns) * GridStep, (Index div GridColumns) * GridStep]);
    end;
    Builder.AddObject(1, '<< /Type /Catalog /Pages 2 0 R >>');
    Builder.AddObject(2, '<< /Type /Pages /Kids [3 0 R] /Count 1 >>');
    Builder.AddObject(3, '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 600 700] /Resources << /XObject << /Im1 5 0 R >> >> /Contents 4 0 R >>');
    Builder.AddStreamObject(4, '', TEncoding.ASCII.GetBytes(Content.ToString));
    Builder.AddStreamObject(5, '/Type /XObject /Subtype /Image /Width 4 /Height 4 /ColorSpace /DeviceGray /BitsPerComponent 8',
                            TEncoding.ASCII.GetBytes('0123456789ABCDEF'));
    Builder.SetRoot(1);
    Result := Builder.Build(TXrefStyle.Table);
  finally
    Builder.Free;
    Content.Free;
  end;
end;

class function TJsonDocuments.CyclicOutline: TBytes;
begin
  const Builder = TTestPdfBuilder.Create;
  try
    Builder.AddObject(1, '<< /Type /Catalog /Pages 2 0 R /Outlines 5 0 R >>');
    Builder.AddObject(2, '<< /Type /Pages /Kids [3 0 R] /Count 1 >>');
    Builder.AddObject(3, Format('<< /Type /Page /Parent 2 0 R /MediaBox [0 0 200 200] /Resources << /Font << /F1 %s >> >> /Contents 4 0 R >>', [Font]));
    Builder.AddStreamObject(4, '', TEncoding.ASCII.GetBytes(TwoLines));
    Builder.AddObject(5, '<< /Type /Outlines /First 6 0 R /Last 6 0 R /Count 2 >>');
    Builder.AddObject(6, '<< /Title (Loop) /Parent 5 0 R /First 6 0 R /Last 6 0 R /Next 6 0 R /Prev 6 0 R /Dest [3 0 R /Fit] >>');
    Builder.SetRoot(1);
    Result := Builder.Build(TXrefStyle.Table);
  finally
    Builder.Free;
  end;
end;

class function TJsonDocuments.LinksOverWords(const LineCount, WordsPerLine, LinkCount: Integer): TBytes;
const
  FirstAnnotation = 10;
  LineHeight = 6;
  TopLine = 690;
begin
  const Content = TStringBuilder.Create;
  const Line = TStringBuilder.Create;
  const Annotations = TStringBuilder.Create;
  const Builder = TTestPdfBuilder.Create;
  try
    for var Word := 1 to WordsPerLine do
    begin
      Line.Append('ab ');
    end;
    for var Index := 0 to LineCount - 1 do
    begin
      Content.AppendFormat('BT /F1 6 Tf 10 %d Td (%s) Tj ET'#10, [TopLine - Index * LineHeight, Line.ToString]);
    end;
    for var Index := 0 to LinkCount - 1 do
    begin
      const Number = FirstAnnotation + Index;
      const LineY = TopLine - (Index mod LineCount) * LineHeight;
      Annotations.Append(Format('%d 0 R ', [Number]));
      Builder.AddObject(Number, Format('<< /Type /Annot /Subtype /Link /Rect [0 %d 600 %d] /A << /S /URI /URI (http://example.com/%d) >> >>',
                                       [LineY - 1, LineY + LineHeight, Index]));
    end;
    Builder.AddObject(1, '<< /Type /Catalog /Pages 2 0 R >>');
    Builder.AddObject(2, '<< /Type /Pages /Kids [3 0 R] /Count 1 >>');
    Builder.AddObject(3, Format('<< /Type /Page /Parent 2 0 R /MediaBox [0 0 600 700] /Resources << /Font << /F1 %s >> >> /Contents 4 0 R /Annots [%s] >>',
                                [Font, Annotations.ToString]));
    Builder.AddStreamObject(4, '', TEncoding.ASCII.GetBytes(Content.ToString));
    Builder.SetRoot(1);
    Result := Builder.Build(TXrefStyle.Table);
  finally
    Builder.Free;
    Annotations.Free;
    Line.Free;
    Content.Free;
  end;
end;

class function TJsonDocuments.Rectangles(const Count: Integer): TBytes;
begin
  const Content = TStringBuilder.Create;
  const Builder = TTestPdfBuilder.Create;
  try
    for var Index := 0 to Count - 1 do
    begin
      Content.AppendFormat('%d %d 5 5 re f'#10, [(Index mod GridColumns) * GridStep, (Index div GridColumns) * GridStep]);
    end;
    Builder.AddObject(1, '<< /Type /Catalog /Pages 2 0 R >>');
    Builder.AddObject(2, '<< /Type /Pages /Kids [3 0 R] /Count 1 >>');
    Builder.AddObject(3, '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 600 700] /Resources << >> /Contents 4 0 R >>');
    Builder.AddStreamObject(4, '', TEncoding.ASCII.GetBytes(Content.ToString));
    Builder.SetRoot(1);
    Result := Builder.Build(TXrefStyle.Table);
  finally
    Builder.Free;
    Content.Free;
  end;
end;

class function TJsonDocuments.Attachments(const Count: Integer): TBytes;
begin
  const Names = TStringBuilder.Create;
  const Builder = TTestPdfBuilder.Create;
  try
    for var Index := 0 to Count - 1 do
    begin
      Names.AppendFormat('(f%d) 5 0 R ', [Index]);
    end;
    Builder.AddObject(1, Format('<< /Type /Catalog /Pages 2 0 R /Names << /EmbeddedFiles << /Names [%s] >> >> >>', [Names.ToString]));
    Builder.AddObject(2, '<< /Type /Pages /Kids [3 0 R] /Count 1 >>');
    Builder.AddObject(3, Format('<< /Type /Page /Parent 2 0 R /MediaBox [0 0 200 200] /Resources << /Font << /F1 %s >> >> /Contents 4 0 R >>', [Font]));
    Builder.AddStreamObject(4, '', TEncoding.ASCII.GetBytes(TwoLines));
    Builder.AddObject(5, '<< /Type /Filespec /F (file.txt) /EF << /F 6 0 R >> >>');
    Builder.AddStreamObject(6, '/Type /EmbeddedFile', TEncoding.ASCII.GetBytes('data'));
    Builder.SetRoot(1);
    Result := Builder.Build(TXrefStyle.Table);
  finally
    Builder.Free;
    Names.Free;
  end;
end;

class function TJsonDocuments.DamagedXmp: TBytes;
begin
  const Builder = TTestPdfBuilder.Create;
  try
    Builder.AddObject(1, '<< /Type /Catalog /Pages 2 0 R /Metadata 5 0 R >>');
    Builder.AddObject(2, '<< /Type /Pages /Kids [3 0 R] /Count 1 >>');
    Builder.AddObject(3, Format('<< /Type /Page /Parent 2 0 R /MediaBox [0 0 200 200] /Resources << /Font << /F1 %s >> >> /Contents 4 0 R >>', [Font]));
    Builder.AddStreamObject(4, '', TEncoding.ASCII.GetBytes(TwoLines));
    Builder.AddStreamObject(5, '/Type /Metadata /Subtype /XML /Filter /NoSuchFilter', TEncoding.ASCII.GetBytes('data'));
    Builder.SetRoot(1);
    Result := Builder.Build(TXrefStyle.Table);
  finally
    Builder.Free;
  end;
end;

class function TJsonDocuments.FormWithDamagedKid: TBytes;
begin
  const Builder = TTestPdfBuilder.Create;
  try
    Builder.AddObject(1, '<< /Type /Catalog /Pages 2 0 R /AcroForm << /Fields [10 0 R] >> >>');
    Builder.AddObject(2, '<< /Type /Pages /Kids [3 0 R 5 0 R] /Count 2 >>');
    Builder.AddObject(3, Format('<< /Type /Page /Parent 2 0 R /MediaBox [0 0 200 200] /Resources << /Font << /F1 %s >> >> /Contents 4 0 R /Annots [11 0 R] >>', [Font]));
    Builder.AddStreamObject(4, '', TEncoding.ASCII.GetBytes(TwoLines));
    Builder.AddObject(5, Format('<< /Type /Page /Parent 2 0 R /MediaBox [0 0 200 200] /Resources << /Font << /F1 %s >> >> /Contents 6 0 R >>', [Font]));
    Builder.AddStreamObject(6, '', TEncoding.ASCII.GetBytes(TwoLines));
    Builder.AddObject(10, '<< /FT /Tx /T (group) /Kids [11 0 R 12 0 R] >>');
    Builder.AddObject(11, '<< /Type /Annot /Subtype /Widget /Parent 10 0 R /P 3 0 R /Rect [10 10 50 30] >>');
    AddUnreadableObject(Builder, 12);
    Builder.SetRoot(1);
    Result := Builder.Build(TXrefStyle.Stream);
  finally
    Builder.Free;
  end;
end;

class function TJsonDocuments.FormWithDamagedAnnotationsOnALaterPage: TBytes;
begin
  const Builder = TTestPdfBuilder.Create;
  try
    Builder.AddObject(1, '<< /Type /Catalog /Pages 2 0 R /AcroForm << /Fields [10 0 R] >> >>');
    Builder.AddObject(2, '<< /Type /Pages /Kids [3 0 R 5 0 R] /Count 2 >>');
    Builder.AddObject(3, Format('<< /Type /Page /Parent 2 0 R /MediaBox [0 0 200 200] /Resources << /Font << /F1 %s >> >> /Contents 4 0 R /Annots [10 0 R] >>', [Font]));
    Builder.AddStreamObject(4, '', TEncoding.ASCII.GetBytes(TwoLines));
    Builder.AddObject(5, Format('<< /Type /Page /Parent 2 0 R /MediaBox [0 0 200 200] /Resources << /Font << /F1 %s >> >> /Contents 6 0 R /Annots [12 0 R] >>', [Font]));
    Builder.AddStreamObject(6, '', TEncoding.ASCII.GetBytes(TwoLines));
    Builder.AddObject(10, '<< /Type /Annot /Subtype /Widget /FT /Tx /T (a) /V (x) /Rect [10 10 50 30] >>');
    AddUnreadableObject(Builder, 12);
    Builder.SetRoot(1);
    Result := Builder.Build(TXrefStyle.Stream);
  finally
    Builder.Free;
  end;
end;

end.
