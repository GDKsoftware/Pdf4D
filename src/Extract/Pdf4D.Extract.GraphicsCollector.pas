// Copyright 2026 GDK Software
// Licensed under the Apache License, Version 2.0; see the LICENSE file.
// Contains code derived from Apache PDFBox, Copyright The Apache Software Foundation; see the NOTICE file.
// Port of: pdfbox/src/main/java/org/apache/pdfbox/examples/util/PrintImageLocations.java (3.0.8), the idea of collecting image places
// with a subclass of PDFGraphicsStreamEngine
unit Pdf4D.Extract.GraphicsCollector;

{$EXCESSPRECISION OFF}

interface

uses
  System.Types,
  System.SysUtils,
  System.Generics.Collections,
  Pdf4D.Content.Operator,
  Pdf4D.Cos.Base,
  Pdf4D.Cos.ObjectKey,
  Pdf4D.Extract.Content.Interfaces,
  Pdf4D.Extract.Images.Interfaces,
  Pdf4D.Extract.PageSpace,
  Pdf4D.Graphics.Image,
  Pdf4D.Render.Device.Interfaces,
  Pdf4D.Model.Page,
  Pdf4D.Render.GraphicsEngine,
  Pdf4D.Render.Operators.Image;

type
  TPdfXObjectKeyState = record
    HasKey: Boolean;
    Key: TCosObjectKey;
  end;

  // The limit of one kind of finding on a page. The first finding over the limit is the one to log; after it the walk has no more
  // work for that kind.
  TPdfCollectCap = record
    Limit: Integer;
    IsFull: Boolean;
    // True after Admits refused the first time
    IsFirstRefusal: Boolean;

    // Whether one more finding fits when Count are held
    function Admits(const Count: Integer): Boolean;
  end;

  {$SCOPEDENUMS ON}
  TPdfPathItemKind = (Segment, Rectangle);
  {$SCOPEDENUMS OFF}

  // A straight segment (P0 to P1) or a rectangle (the corners P0..P3 in the order of the re operator), after the CTM
  TPdfPathItem = record
    Kind: TPdfPathItemKind;
    P0, P1, P2, P3: TPointF;
  end;

  // Internal. Walks the content of a page (forms included, annotation appearances not) and records what it draws, in page
  // coordinates: image placements and, when asked, the lines and rectangles. Nothing is painted and no image is decoded to find
  // them. Text is ignored, and so is everything inside a Type 3 glyph, because only the page drawer runs glyph procedures.
  TPdfGraphicsCollector = class(TPdfGraphicsEngine)
  public
    const
      NoDecode = -1;
      DecodeAll = -2;
      DefaultMaxImagesPerPage = Pdf4D.Extract.Images.Interfaces.DefaultMaxImagesPerPage;
      DefaultMaxShapesPerPage = Pdf4D.Extract.Content.Interfaces.DefaultMaxShapesPerPage;
      // A filled rectangle with a smaller side up to this many points is a rule: a line
      MaxRuleThickness = 1.5;

  private
    FPageIndex: Integer;
    FSpace: TPdfPageSpace;
    FImages: TList<TPdfImageInfo>;
    FHasXObjectKey: Boolean;
    FXObjectKey: TCosObjectKey;
    FCollectImages: Boolean;
    FCollectShapes: Boolean;
    FDecodeIndex: Integer;
    FMaxImagePixels: Int64;
    FData: TList<TPdfImageData>;
    // The data of the XObjects decoded in this walk, so that a reused image is decoded once. Keyed by object number and generation.
    FDataOfObject: TDictionary<string, TPdfImageData>;
    FImageCap: TPdfCollectCap;
    FShapeCap: TPdfCollectCap;
    FLogsLimits: Boolean;
    FHasSkippedShape: Boolean;
    FShapes: TList<TPdfContentShape>;
    // The path under construction, after the CTM. It is kept only when shapes are collected.
    FPath: TList<TPdfPathItem>;
    FHasCurrentPoint: Boolean;
    FCurrentPoint: TPointF;
    FSubpathStart: TPointF;
    FPathHasCurve: Boolean;

    function IsDecoded(const Index: Integer): Boolean;
    function DataOf(const Image: TPDImage; const Info: TPdfImageInfo): TPdfImageData;
    class function EncodedFilterOf(const Image: TPDImage): string; static;
    class function ErrorOf(const Image: TPDImage; const Fallback: string): string; static;
    function BuildEncodedData(const Image: TPDImage; const Info: TPdfImageInfo; const Filter: string; const Bytes: TBytes): TPdfImageData;
    function BuildPngData(const Image: TPDImage; const Info: TPdfImageInfo): TPdfImageData;
    function BuildData(const Image: TPDImage; const Info: TPdfImageInfo): TPdfImageData;
    class function SpelledOut(const FilterName: string): string; static;
    class procedure DescribeColorSpace(const Image: TPDImage; var Info: TPdfImageInfo); static;
    function DescribeImage(const Image: TPDImage): TPdfImageInfo;
    function TryPlace(var Info: TPdfImageInfo): Boolean;
    procedure WarnAboutLimit(const Cap: TPdfCollectCap; const What: string);
    procedure SetMaxImagePixels(const Value: Int64);
    function GetMaxImages: Integer;
    procedure SetMaxImages(const Value: Integer);
    function GetMaxShapes: Integer;
    procedure SetMaxShapes(const Value: Integer);
    procedure AddPathItem(const Item: TPdfPathItem);
    procedure ResetPath;
    procedure PaintPath(const IsStroked, IsFilled: Boolean);
    class function IsFiniteShape(const Shape: TPdfContentShape): Boolean; static;
    function TryAddShape(const Shape: TPdfContentShape): Boolean;
    function TryAddSegment(const Item: TPdfPathItem; const IsStroked: Boolean): Boolean;
    function TryAddRectangle(const Item: TPdfPathItem; const IsStroked, IsFilled: Boolean): Boolean;
    function TryAddRule(const Item: TPdfPathItem; const IsStroked: Boolean): Boolean;
    function LineShape(const From, To_: TPointF; const IsStroked, IsFilled: Boolean; const LineWidth: Single): TPdfContentShape;
    // The line width of the graphics state in points, which the CTM scales
    function StrokeWidth: Single;
    function IsWorkDone: Boolean;
    class function Distance(const From, To_: TPointF): Single; static;
    class function MiddleOf(const First, Second: TPointF): TPointF; static;

  protected
    procedure PrepareEngineForPage(const Page: TPDPage); override;
    // A single image is wanted and has been found: the rest of the page is not walked
    function StopRequested: Boolean; override;

  public
    constructor Create(const PageIndex: Integer);
    destructor Destroy; override;

    // The Do operator tells which indirect object the XObject that it draws is; ClearXObjectKey follows when it is drawn
    procedure NoteXObjectKey(const Key: TCosObjectKey);
    procedure ClearXObjectKey;
    // The key that is noted now, if any
    function XObjectKey: TPdfXObjectKeyState;
    procedure RestoreXObjectKey(const State: TPdfXObjectKeyState);

    // The placements found, in the order of drawing
    function Images: TArray<TPdfImageInfo>;
    // The data of the placements, aligned with Images. Only the placements that DecodeIndex selects have data; the others have
    // Format None and no error.
    function Data: TArray<TPdfImageData>;
    // The shapes found, in the order of drawing, in page coordinates
    function Shapes: TArray<TPdfContentShape>;

    procedure DrawImage(const Image: TPDImage); override;
    procedure AppendRectangle(const P0, P1, P2, P3: TPointF); override;
    procedure Clip(const FillRule: TPdfFillRule); override;
    procedure MoveTo(const X, Y: Single); override;
    procedure LineTo(const X, Y: Single); override;
    procedure CurveTo(const X1, Y1, X2, Y2, X3, Y3: Single); override;
    function TryGetCurrentPoint(out Point: TPointF): Boolean; override;
    procedure ClosePath; override;
    procedure EndPath; override;
    procedure StrokePath; override;
    procedure FillPath(const FillRule: TPdfFillRule); override;
    procedure FillAndStrokePath(const FillRule: TPdfFillRule); override;
    procedure ShadingFill(const ShadingName: string); override;

    property CollectImages: Boolean read FCollectImages write FCollectImages;
    // Lines and rectangles: stroked straight segments, filled or stroked rectangles; a path with a curve is dropped as a whole
    property CollectShapes: Boolean read FCollectShapes write FCollectShapes;
    // NoDecode (-1): nothing is decoded; >= 0: the placement with this index is decoded; DecodeAll (-2): all placements are decoded
    property DecodeIndex: Integer read FDecodeIndex write FDecodeIndex;
    // The limit of decoded pixels, as in TPdfRenderOptions: an image over it is read every Nth pixel; 0 or less is the default
    property MaxImagePixels: Int64 read FMaxImagePixels write SetMaxImagePixels;
    // The most placements that are listed; the next ones are dropped, with one log line for the page; 0 or less is the default
    property MaxImages: Integer read GetMaxImages write SetMaxImages;
    // The most shapes that are listed; the next ones are dropped, with one log line for the page; 0 or less is the default
    property MaxShapes: Integer read GetMaxShapes write SetMaxShapes;
    // False for a walk that repeats an earlier one, so that the log has the limit line of the page once
    property LogsLimits: Boolean read FLogsLimits write FLogsLimits;
  end;

implementation

uses
  System.Math,
  Pdf4D.Common.Defines,
  Pdf4D.Content.GraphicsState,
  Pdf4D.Content.StreamEngine,
  Pdf4D.Common.Matrix,
  Pdf4D.Common.Quad,
  Pdf4D.Cos.Dictionary,
  Pdf4D.Cos.Names,
  Pdf4D.Cos.PdfObject,
  Pdf4D.Cos.Name,
  Pdf4D.Extract.Png,
  Pdf4D.Filter.Factory,
  Pdf4D.Render.Bitmap,
  Pdf4D.Render.Options;

type
  // Do: finds the indirect object of the image before the engine draws it, which is where its stable key comes from
  TCollectingDrawObjectOperator = class(TDrawObjectGraphicsOperator)
  public
    procedure Process(const Operator: TContentOperator; const Operands: TArray<TCosBase>); override;
  end;

  // An operator that does nothing. The walk of the collector has no use for glyphs: with the text operators out, no font is loaded and no width
  // is read for it, and nothing is logged about fonts. The shapes and images that it collects do not depend on the text.
  TSkippedTextOperator = class(TOperatorProcessorBase)
  private
    FOperatorName: string;

  public
    constructor Create(const OperatorName: string);

    function Name: string; override;
    procedure Process(const Operator: TContentOperator; const Operands: TArray<TCosBase>); override;
  end;

{ TSkippedTextOperator }

constructor TSkippedTextOperator.Create(const OperatorName: string);
begin
  inherited Create;
  FOperatorName := OperatorName;
end;

function TSkippedTextOperator.Name: string;
begin
  Result := FOperatorName;
end;

procedure TSkippedTextOperator.Process(const Operator: TContentOperator; const Operands: TArray<TCosBase>);
begin
end;

{ TCollectingDrawObjectOperator }

procedure TCollectingDrawObjectOperator.Process(const Operator: TContentOperator; const Operands: TArray<TCosBase>);
begin
  const Collector = (Engine as TPdfGraphicsCollector);
  // A form that is drawn here draws its own images: they must not inherit the key of the form. The key of the outer Do comes back after.
  const Outer = Collector.XObjectKey;
  Collector.ClearXObjectKey;
  const IsName = ((Length(Operands) > 0) and (Operands[0] is TCosName));
  if IsName and Assigned(Engine.Resources.CosObject) then
  begin
    var Entries: TCosDictionary;
    if Engine.Resources.CosObject.TryGetCosDictionary(TCosNames.XObject, Entries) then
    begin
      const Entry = Entries.GetItem(TCosName(Operands[0]).Name);
      if Entry is TCosObject then
      begin
        Collector.NoteXObjectKey(TCosObject(Entry).Key);
      end;
    end;
  end;

  try
    inherited Process(Operator, Operands);
  finally
    Collector.RestoreXObjectKey(Outer);
  end;
end;

{ TPdfCollectCap }

function TPdfCollectCap.Admits(const Count: Integer): Boolean;
begin
  Result := (Count < Limit);
  IsFirstRefusal := ((not Result) and (not IsFull));
  if not Result then
  begin
    IsFull := True;
  end;
end;

{ TPdfGraphicsCollector }

constructor TPdfGraphicsCollector.Create(const PageIndex: Integer);
begin
  inherited Create;
  FPageIndex := PageIndex;
  FImages := TList<TPdfImageInfo>.Create;
  FData := TList<TPdfImageData>.Create;
  FDataOfObject := TDictionary<string, TPdfImageData>.Create;
  FImageCap.Limit := DefaultMaxImagesPerPage;
  FShapeCap.Limit := DefaultMaxShapesPerPage;
  FLogsLimits := True;
  FShapes := TList<TPdfContentShape>.Create;
  FPath := TList<TPdfPathItem>.Create;
  FCollectImages := True;
  FDecodeIndex := NoDecode;
  FMaxImagePixels := DefaultMaxImagePixels;
  AddOperator(TCollectingDrawObjectOperator.Create(Self));
  AddOperator(TSkippedTextOperator.Create(TOperatorNames.SetFontAndSize));
  AddOperator(TSkippedTextOperator.Create(TOperatorNames.ShowText));
  AddOperator(TSkippedTextOperator.Create(TOperatorNames.ShowTextAdjusted));
  AddOperator(TSkippedTextOperator.Create(TOperatorNames.ShowTextLine));
  AddOperator(TSkippedTextOperator.Create(TOperatorNames.ShowTextLineAndSpace));
end;

destructor TPdfGraphicsCollector.Destroy;
begin
  FPath.Free;
  FShapes.Free;
  FDataOfObject.Free;
  FData.Free;
  FImages.Free;
  inherited;
end;

procedure TPdfGraphicsCollector.PrepareEngineForPage(const Page: TPDPage);
begin
  inherited;
  FSpace := TPdfPageSpace.Create(Page.CropBox, Page.Rotation);
end;

procedure TPdfGraphicsCollector.NoteXObjectKey(const Key: TCosObjectKey);
begin
  FXObjectKey := Key;
  FHasXObjectKey := True;
end;

procedure TPdfGraphicsCollector.ClearXObjectKey;
begin
  FHasXObjectKey := False;
end;

function TPdfGraphicsCollector.XObjectKey: TPdfXObjectKeyState;
begin
  Result.HasKey := FHasXObjectKey;
  Result.Key := FXObjectKey;
end;

procedure TPdfGraphicsCollector.RestoreXObjectKey(const State: TPdfXObjectKeyState);
begin
  FHasXObjectKey := State.HasKey;
  FXObjectKey := State.Key;
end;

function TPdfGraphicsCollector.Images: TArray<TPdfImageInfo>;
begin
  Result := FImages.ToArray;
end;

function TPdfGraphicsCollector.Data: TArray<TPdfImageData>;
begin
  Result := FData.ToArray;
end;

function TPdfGraphicsCollector.Shapes: TArray<TPdfContentShape>;
begin
  Result := FShapes.ToArray;
end;

function TPdfGraphicsCollector.GetMaxImages: Integer;
begin
  Result := FImageCap.Limit;
end;

// A value of 0 or less is the default: a record that was not filled in does not list nothing
procedure TPdfGraphicsCollector.SetMaxImages(const Value: Integer);
begin
  FImageCap.Limit := IfThen(Value > 0, Value, DefaultMaxImagesPerPage);
end;

function TPdfGraphicsCollector.GetMaxShapes: Integer;
begin
  Result := FShapeCap.Limit;
end;

procedure TPdfGraphicsCollector.SetMaxShapes(const Value: Integer);
begin
  FShapeCap.Limit := IfThen(Value > 0, Value, DefaultMaxShapesPerPage);
end;

procedure TPdfGraphicsCollector.SetMaxImagePixels(const Value: Int64);
begin
  FMaxImagePixels := IfThen(Value > 0, Value, DefaultMaxImagePixels);
end;

// Every kind that is collected has reached its limit: the rest of the page cannot add anything
function TPdfGraphicsCollector.IsWorkDone: Boolean;
begin
  const IsImagesDone = ((not FCollectImages) or FImageCap.IsFull);
  const IsShapesDone = ((not FCollectShapes) or FShapeCap.IsFull);
  Result := ((FCollectImages or FCollectShapes) and IsImagesDone and IsShapesDone);
end;

function TPdfGraphicsCollector.StopRequested: Boolean;
begin
  const IsImageFound = ((FDecodeIndex >= 0) and (FImages.Count > FDecodeIndex));
  Result := (IsImageFound or IsWorkDone);
end;

procedure TPdfGraphicsCollector.WarnAboutLimit(const Cap: TPdfCollectCap; const What: string);
begin
  if FLogsLimits and Cap.IsFirstRefusal then
  begin
    LogWarning('The page has more than %d %s: the others are not listed', [Cap.Limit, What]);
  end;
end;

function TPdfGraphicsCollector.IsDecoded(const Index: Integer): Boolean;
begin
  Result := ((FDecodeIndex = DecodeAll) or (FDecodeIndex = Index));
end;

// The last filter of the image when it is a JPEG, JPEG 2000 or JBIG2 filter, in its canonical name; empty otherwise. An image
// with filters after such a filter is read as pixels, as the renderer reads it.
class function TPdfGraphicsCollector.EncodedFilterOf(const Image: TPDImage): string;
begin
  Result := '';
  const Chain = Image.FilterChain;
  if Length(Chain) = 0 then
  begin
    Exit;
  end;

  const CanonicalName = TFilterFactory.CanonicalName(Chain[High(Chain)]);
  const IsEncoded = ((CanonicalName = TCosNames.DCTDecode) or (CanonicalName = TCosNames.JPXDecode) or (CanonicalName = TCosNames.JBIG2Decode));
  if IsEncoded then
  begin
    Result := CanonicalName;
  end;
end;

class function TPdfGraphicsCollector.ErrorOf(const Image: TPDImage; const Fallback: string): string;
begin
  Result := Image.LastError;
  if Result = '' then
  begin
    Result := Fallback;
  end;
end;

function TPdfGraphicsCollector.BuildEncodedData(const Image: TPDImage; const Info: TPdfImageInfo; const Filter: string; const Bytes: TBytes): TPdfImageData;
begin
  Result := Default(TPdfImageData);
  Result.Bytes := Bytes;
  Result.Width := Info.PixelWidth;
  Result.Height := Info.PixelHeight;
  if Filter = TCosNames.DCTDecode then
  begin
    Result.Format := TPdfImageDataFormat.Jpeg;
    Result.MimeType := 'image/jpeg';
  end
  else
  begin
    Result.Format := TPdfImageDataFormat.Raw;
    Result.MimeType := 'application/octet-stream';
    Result.RawFilter := Filter;
  end;
end;

// The image as the renderer reads it (colour managed to sRGB, with its mask) as an RGB or RGBA PNG with straight alpha. The pixels are
// read with straight alpha, so a nearly transparent pixel keeps its colour.
function TPdfGraphicsCollector.BuildPngData(const Image: TPDImage; const Info: TPdfImageInfo): TPdfImageData;
begin
  Result := Default(TPdfImageData);
  Result.Format := TPdfImageDataFormat.None;

  var Bitmap: TPdfBitmap := nil;
  var IsRead: Boolean;
  if Image.IsStencil then
  begin
    IsRead := Image.TryGetStencilMask(FMaxImagePixels, Bitmap);
  end
  else
  begin
    IsRead := Image.TryGetStraightImage(FMaxImagePixels, Bitmap);
  end;

  if not IsRead then
  begin
    Result.Error := ErrorOf(Image, 'The image cannot be decoded');
    Exit;
  end;

  try
    Result.Bytes := TPdfPngEncoder.EncodeStraightBitmap(Bitmap);
    Result.Format := TPdfImageDataFormat.Png;
    Result.MimeType := 'image/png';
    Result.Width := Bitmap.Width;
    Result.Height := Bitmap.Height;
    Result.Downscaled := ((Bitmap.Width <> Info.PixelWidth) or (Bitmap.Height <> Info.PixelHeight));
  finally
    Bitmap.Free;
  end;
end;

// Every failure of one image becomes the error of its data; the other images and the page go on
function TPdfGraphicsCollector.BuildData(const Image: TPDImage; const Info: TPdfImageInfo): TPdfImageData;
begin
  try
    if EncodedFilterOf(Image) <> '' then
    begin
      var Bytes: TBytes;
      var Filter: string;
      if Image.TryGetEncodedData(Bytes, Filter) then
      begin
        Exit(BuildEncodedData(Image, Info, Filter, Bytes));
      end;
      Result := Default(TPdfImageData);
      Result.Format := TPdfImageDataFormat.None;
      Result.Error := ErrorOf(Image, 'The data of the image cannot be read');
      Exit;
    end;

    Result := BuildPngData(Image, Info);
  except
    on Failure: Exception do
    begin
      if TPdfFailure.IsFatal(Failure) then
      begin
        raise;
      end;
      Result := Default(TPdfImageData);
      Result.Format := TPdfImageDataFormat.None;
      Result.Error := Failure.Message;
    end;
  end;
end;

// The data of a placement; the placements of one XObject share the result of the first, which is decoded only once
function TPdfGraphicsCollector.DataOf(const Image: TPDImage; const Info: TPdfImageInfo): TPdfImageData;
begin
  const IsCacheable = ((not Info.IsInline) and FHasXObjectKey);
  var CacheKey := '';
  if IsCacheable then
  begin
    CacheKey := Format('%d %d', [FXObjectKey.Number, FXObjectKey.Generation]);
    if FDataOfObject.TryGetValue(CacheKey, Result) then
    begin
      Exit;
    end;
  end;

  Result := BuildData(Image, Info);
  if IsCacheable then
  begin
    FDataOfObject.Add(CacheKey, Result);
  end;
end;

class function TPdfGraphicsCollector.SpelledOut(const FilterName: string): string;
begin
  Result := FilterName;
  if (FilterName = 'Fl') then
  begin
    Result := 'FlateDecode';
  end
  else if FilterName = 'AHx' then
  begin
    Result := 'ASCIIHexDecode';
  end
  else if FilterName = 'A85' then
  begin
    Result := 'ASCII85Decode';
  end
  else if FilterName = 'LZW' then
  begin
    Result := 'LZWDecode';
  end
  else if FilterName = 'RL' then
  begin
    Result := 'RunLengthDecode';
  end
  else if FilterName = 'CCF' then
  begin
    Result := 'CCITTFaxDecode';
  end
  else if FilterName = 'DCT' then
  begin
    Result := 'DCTDecode';
  end;
end;

// The colour space is made from its dictionary entry, which does not read any pixel. An image whose space cannot be made (none, or
// a damaged profile) is listed without it.
class procedure TPdfGraphicsCollector.DescribeColorSpace(const Image: TPDImage; var Info: TPdfImageInfo);
begin
  Info.ColorSpace := '';
  Info.ComponentCount := 0;
  if Image.IsStencil then
  begin
    Info.ComponentCount := 1;
    Exit;
  end;

  try
    const Space = Image.ColorSpace;
    Info.ColorSpace := Space.Name;
    Info.ComponentCount := Space.NumberOfComponents;
  except
    on Failure: Exception do
    begin
      if TPdfFailure.IsFatal(Failure) then
      begin
        raise;
      end;
    end;
  end;
end;

function TPdfGraphicsCollector.DescribeImage(const Image: TPDImage): TPdfImageInfo;
begin
  Result := Default(TPdfImageInfo);
  Result.PageIndex := FPageIndex;
  Result.Index := FImages.Count;
  Result.PixelWidth := Image.Width;
  Result.PixelHeight := Image.Height;
  Result.BitsPerComponent := Image.BitsPerComponent;
  Result.IsStencil := Image.IsStencil;
  Result.HasMask := Image.HasMaskOrSMask;
  Result.IsInline := (Image is TPDInlineImage);
  DescribeColorSpace(Image, Result);

  for var FilterName in Image.FilterChain do
  begin
    Result.Filters := Result.Filters + [SpelledOut(FilterName)];
  end;

  if (not Result.IsInline) and FHasXObjectKey then
  begin
    Result.ObjectNumber := Integer(FXObjectKey.Number);
    Result.Generation := FXObjectKey.Generation;
  end;
end;

// The unit square through the CTM, in page coordinates. False when a corner or the box in page coordinates is not a finite number.
function TPdfGraphicsCollector.TryPlace(var Info: TPdfImageInfo): Boolean;
begin
  var Corner0, Corner1, Corner2, Corner3: TPointF;
  Result := (TryTransformPoint(0, 0, Corner0) and TryTransformPoint(1, 0, Corner1) and TryTransformPoint(1, 1, Corner2) and
             TryTransformPoint(0, 1, Corner3));
  if not Result then
  begin
    Exit;
  end;

  Info.Matrix := GraphicsState.CurrentTransformationMatrix;
  Info.Box := FSpace.BoundsOf(TPdfQuad.Create(Corner0, Corner1, Corner2, Corner3));
  Result := TPdfPageSpace.IsFinite(Info.Box);
end;

procedure TPdfGraphicsCollector.DrawImage(const Image: TPDImage);
begin
  if not FCollectImages then
  begin
    Exit;
  end;

  if not FImageCap.Admits(FImages.Count) then
  begin
    WarnAboutLimit(FImageCap, 'images');
    Exit;
  end;

  var Info := DescribeImage(Image);
  if not TryPlace(Info) then
  begin
    LogWarning('An image is skipped: its place is not a finite number', []);
    Exit;
  end;
  FImages.Add(Info);
  if IsDecoded(Info.Index) then
  begin
    FData.Add(DataOf(Image, Info));
  end
  else
  begin
    // Default() would leave Format at its first member, Jpeg
    var NotDecoded := Default(TPdfImageData);
    NotDecoded.Format := TPdfImageDataFormat.None;
    FData.Add(NotDecoded);
  end;
end;

procedure TPdfGraphicsCollector.AddPathItem(const Item: TPdfPathItem);
begin
  // One item more than the limit is enough to see that the limit is passed, whatever the path holds beyond that
  const HasRoom = (FPath.Count <= FShapeCap.Limit);
  if FCollectShapes and HasRoom then
  begin
    FPath.Add(Item);
  end;
end;

procedure TPdfGraphicsCollector.ResetPath;
begin
  FPath.Clear;
  FPathHasCurve := False;
  FHasCurrentPoint := False;
end;

procedure TPdfGraphicsCollector.AppendRectangle(const P0, P1, P2, P3: TPointF);
begin
  var Item: TPdfPathItem;
  Item.Kind := TPdfPathItemKind.Rectangle;
  Item.P0 := P0;
  Item.P1 := P1;
  Item.P2 := P2;
  Item.P3 := P3;
  AddPathItem(Item);
  FCurrentPoint := P0;
  FSubpathStart := P0;
  FHasCurrentPoint := True;
end;

// A clip does not paint; the path is dropped by the n that follows it, or painted by the operator that follows it
procedure TPdfGraphicsCollector.Clip(const FillRule: TPdfFillRule);
begin
end;

procedure TPdfGraphicsCollector.MoveTo(const X, Y: Single);
begin
  FCurrentPoint := TPointF.Create(X, Y);
  FSubpathStart := FCurrentPoint;
  FHasCurrentPoint := True;
end;

procedure TPdfGraphicsCollector.LineTo(const X, Y: Single);
begin
  var Item: TPdfPathItem;
  Item.Kind := TPdfPathItemKind.Segment;
  Item.P0 := FCurrentPoint;
  Item.P1 := TPointF.Create(X, Y);
  AddPathItem(Item);
  FCurrentPoint := Item.P1;
end;

procedure TPdfGraphicsCollector.CurveTo(const X1, Y1, X2, Y2, X3, Y3: Single);
begin
  FPathHasCurve := True;
  FCurrentPoint := TPointF.Create(X3, Y3);
end;

function TPdfGraphicsCollector.TryGetCurrentPoint(out Point: TPointF): Boolean;
begin
  Point := FCurrentPoint;
  Result := FHasCurrentPoint;
end;

procedure TPdfGraphicsCollector.ClosePath;
begin
  const IsOpen = (FHasCurrentPoint and (FCurrentPoint <> FSubpathStart));
  if IsOpen then
  begin
    var Item: TPdfPathItem;
    Item.Kind := TPdfPathItemKind.Segment;
    Item.P0 := FCurrentPoint;
    Item.P1 := FSubpathStart;
    AddPathItem(Item);
  end;
  FCurrentPoint := FSubpathStart;
end;

procedure TPdfGraphicsCollector.EndPath;
begin
  ResetPath;
end;

class function TPdfGraphicsCollector.Distance(const From, To_: TPointF): Single;
begin
  const DeltaX = To_.X - From.X;
  const DeltaY = To_.Y - From.Y;
  Result := Sqrt(DeltaX * DeltaX + DeltaY * DeltaY);
end;

class function TPdfGraphicsCollector.MiddleOf(const First, Second: TPointF): TPointF;
begin
  Result := TPointF.Create((First.X + Second.X) / 2, (First.Y + Second.Y) / 2);
end;

// A huge scale times a huge width does not fit a Single: the width is the largest number then, never infinity
function TPdfGraphicsCollector.StrokeWidth: Single;
begin
  const Matrix = GraphicsState.CurrentTransformationMatrix;
  const Scale = Sqrt(Abs(Double(Matrix.ScaleX) * Matrix.ScaleY - Double(Matrix.ShearX) * Matrix.ShearY));
  const Width = Double(RenderState.LineWidth) * Scale;
  if IsNan(Width) then
  begin
    Exit(0);
  end;

  Result := Min(Width, MaxSingle);
end;

class function TPdfGraphicsCollector.IsFiniteShape(const Shape: TPdfContentShape): Boolean;
begin
  const Ends = TRectF.Create(Shape.From.X, Shape.From.Y, Shape.To_.X, Shape.To_.Y);
  Result := (TPdfPageSpace.IsFinite(Shape.Box) and TPdfPageSpace.IsFinite(Ends));
end;

// A shape whose box or end points are not finite numbers is left out, as an image is; the walk goes on
function TPdfGraphicsCollector.TryAddShape(const Shape: TPdfContentShape): Boolean;
begin
  if not IsFiniteShape(Shape) then
  begin
    if not FHasSkippedShape then
    begin
      LogWarning('A shape is skipped: its place is not a finite number', []);
      FHasSkippedShape := True;
    end;
    Exit(True);
  end;

  Result := FShapeCap.Admits(FShapes.Count);
  if Result then
  begin
    FShapes.Add(Shape);
  end
  else
  begin
    WarnAboutLimit(FShapeCap, 'shapes');
  end;
end;

// From and To_ are after the CTM; the shape is in page coordinates
function TPdfGraphicsCollector.LineShape(const From, To_: TPointF; const IsStroked, IsFilled: Boolean; const LineWidth: Single): TPdfContentShape;
begin
  Result := Default(TPdfContentShape);
  Result.Kind := TPdfShapeKind.Line;
  Result.From := FSpace.ToPage(From);
  Result.To_ := FSpace.ToPage(To_);
  Result.Box := TRectF.Create(Min(Result.From.X, Result.To_.X), Min(Result.From.Y, Result.To_.Y), Max(Result.From.X, Result.To_.X),
    Max(Result.From.Y, Result.To_.Y));
  Result.Stroked := IsStroked;
  Result.Filled := IsFilled;
  Result.LineWidth := LineWidth;
end;

// A segment that has a length and is stroked is a line; a filled path that is not a rectangle is no shape
function TPdfGraphicsCollector.TryAddSegment(const Item: TPdfPathItem; const IsStroked: Boolean): Boolean;
begin
  const IsLine = (IsStroked and (Item.P0 <> Item.P1));
  Result := ((not IsLine) or TryAddShape(LineShape(Item.P0, Item.P1, True, False, StrokeWidth)));
end;

// A filled rectangle with a thin side is a rule: a line along its long axis, as wide as its short side
function TPdfGraphicsCollector.TryAddRule(const Item: TPdfPathItem; const IsStroked: Boolean): Boolean;
begin
  const Width = Distance(Item.P0, Item.P1);
  const Height = Distance(Item.P0, Item.P3);
  if Width <= Height then
  begin
    Result := TryAddShape(LineShape(MiddleOf(Item.P0, Item.P1), MiddleOf(Item.P3, Item.P2), IsStroked, True, Width));
  end
  else
  begin
    Result := TryAddShape(LineShape(MiddleOf(Item.P0, Item.P3), MiddleOf(Item.P1, Item.P2), IsStroked, True, Height));
  end;
end;

function TPdfGraphicsCollector.TryAddRectangle(const Item: TPdfPathItem; const IsStroked, IsFilled: Boolean): Boolean;
begin
  const IsRule = (IsFilled and (Min(Distance(Item.P0, Item.P1), Distance(Item.P0, Item.P3)) <= MaxRuleThickness));
  if IsRule then
  begin
    Exit(TryAddRule(Item, IsStroked));
  end;

  var Shape := Default(TPdfContentShape);
  Shape.Kind := TPdfShapeKind.Rectangle;
  Shape.Box := FSpace.BoundsOf([Item.P0, Item.P1, Item.P2, Item.P3]);
  Shape.Stroked := IsStroked;
  Shape.Filled := IsFilled;
  if IsStroked then
  begin
    Shape.LineWidth := StrokeWidth;
  end;
  Result := TryAddShape(Shape);
end;

// The path is painted and is gone after that. A path with a curve gives nothing; once the shape limit is reached the rest of the path
// is not looked at.
procedure TPdfGraphicsCollector.PaintPath(const IsStroked, IsFilled: Boolean);
begin
  try
    if FCollectShapes and (not FPathHasCurve) then
    begin
      for var Item in FPath do
      begin
        var IsAdded: Boolean;
        case Item.Kind of
          TPdfPathItemKind.Segment  : IsAdded := TryAddSegment(Item, IsStroked);
          TPdfPathItemKind.Rectangle: IsAdded := TryAddRectangle(Item, IsStroked, IsFilled);
        else
          raise ENotSupportedException.CreateFmt('Unsupported path item: %d', [Ord(Item.Kind)]);
        end;
        if not IsAdded then
        begin
          Break;
        end;
      end;
    end;
  finally
    ResetPath;
  end;
end;

procedure TPdfGraphicsCollector.StrokePath;
begin
  PaintPath(True, False);
end;

procedure TPdfGraphicsCollector.FillPath(const FillRule: TPdfFillRule);
begin
  PaintPath(False, True);
end;

procedure TPdfGraphicsCollector.FillAndStrokePath(const FillRule: TPdfFillRule);
begin
  PaintPath(True, True);
end;

procedure TPdfGraphicsCollector.ShadingFill(const ShadingName: string);
begin
end;

end.
