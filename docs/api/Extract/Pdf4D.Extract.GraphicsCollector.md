# Pdf4D.Extract.GraphicsCollector

Source: [src/Extract/Pdf4D.Extract.GraphicsCollector.pas](../../../src/Extract/Pdf4D.Extract.GraphicsCollector.pas) · Package: `Pdf4D.Extract`

Internal unit that walks the content of a page to find image placements, straight lines and rectangles, and to decode image data. The content reader and `TPdfImages` use it; a user of the library sees its results in `TPdfPageContent` and `IPdfPageImages`.

## Types

| Type | Kind |
|---|---|
| [TPdfXObjectKeyState](#tpdfxobjectkeystate) | record |
| [TPdfCollectCap](#tpdfcollectcap) | record |
| [TPdfPathItemKind](#tpdfpathitemkind) | enum |
| [TPdfPathItem](#tpdfpathitem) | record |
| [TPdfGraphicsCollector](#tpdfgraphicscollector) | class |

## TPdfXObjectKeyState

`record` · [Pdf4D.Extract.GraphicsCollector.pas:29](../../../src/Extract/Pdf4D.Extract.GraphicsCollector.pas#L29)

```delphi
TPdfXObjectKeyState = record
```

Internal. The object key of the XObject that is drawn now, if any. `TPdfGraphicsCollector.XObjectKey` returns it and `RestoreXObjectKey` sets it back.

### Fields

#### TPdfXObjectKeyState.HasKey

```delphi
HasKey: Boolean;
```

[Pdf4D.Extract.GraphicsCollector.pas:30](../../../src/Extract/Pdf4D.Extract.GraphicsCollector.pas#L30)

True when a key is noted.

#### TPdfXObjectKeyState.Key

```delphi
Key: TCosObjectKey;
```

[Pdf4D.Extract.GraphicsCollector.pas:31](../../../src/Extract/Pdf4D.Extract.GraphicsCollector.pas#L31)

The object number and generation of the XObject; valid only when `HasKey` is True.

## TPdfCollectCap

`record` · [Pdf4D.Extract.GraphicsCollector.pas:36](../../../src/Extract/Pdf4D.Extract.GraphicsCollector.pas#L36)

```delphi
TPdfCollectCap = record
```

Internal. The limit of one kind of finding, images or shapes, on a page. The first finding over the limit is the one to log; after it the walk has no more work for that kind.

### Fields

#### TPdfCollectCap.Limit

```delphi
Limit: Integer;
```

[Pdf4D.Extract.GraphicsCollector.pas:37](../../../src/Extract/Pdf4D.Extract.GraphicsCollector.pas#L37)

The most findings that are held.

#### TPdfCollectCap.IsFull

```delphi
IsFull: Boolean;
```

[Pdf4D.Extract.GraphicsCollector.pas:38](../../../src/Extract/Pdf4D.Extract.GraphicsCollector.pas#L38)

True once `Admits` has refused a finding.

#### TPdfCollectCap.IsFirstRefusal

```delphi
IsFirstRefusal: Boolean;
```

[Pdf4D.Extract.GraphicsCollector.pas:40](../../../src/Extract/Pdf4D.Extract.GraphicsCollector.pas#L40)

True when the last call of `Admits` was its first refusal: the moment to log the limit.

### Methods

#### TPdfCollectCap.Admits

```delphi
function Admits(const Count: Integer): Boolean;
```

[Pdf4D.Extract.GraphicsCollector.pas:43](../../../src/Extract/Pdf4D.Extract.GraphicsCollector.pas#L43)

Returns True when one more finding fits while `Count` are held. A refusal sets `IsFull`, and sets `IsFirstRefusal` only the first time.

## TPdfPathItemKind

`enum` · [Pdf4D.Extract.GraphicsCollector.pas:47](../../../src/Extract/Pdf4D.Extract.GraphicsCollector.pas#L47)

```delphi
TPdfPathItemKind = (Segment, Rectangle);
```

Internal. The kind of a `TPdfPathItem`: `Segment` for a straight segment of `LineTo` or `ClosePath`, `Rectangle` for a rectangle of the `re` operator.

## TPdfPathItem

`record` · [Pdf4D.Extract.GraphicsCollector.pas:51](../../../src/Extract/Pdf4D.Extract.GraphicsCollector.pas#L51)

```delphi
TPdfPathItem = record
```

Internal. A straight segment (`P0` to `P1`) or a rectangle (corners `P0` to `P3` in the order of the `re` operator) of the path under construction, after the CTM.

### Fields

#### TPdfPathItem.Kind

```delphi
Kind: TPdfPathItemKind;
```

[Pdf4D.Extract.GraphicsCollector.pas:52](../../../src/Extract/Pdf4D.Extract.GraphicsCollector.pas#L52)

Whether the item is a segment or a rectangle.

#### TPdfPathItem.P0,P1,P2,P3

```delphi
P0, P1, P2, P3: TPointF;
```

[Pdf4D.Extract.GraphicsCollector.pas:53](../../../src/Extract/Pdf4D.Extract.GraphicsCollector.pas#L53)

The points of the item after the CTM, before they are converted to page coordinates. A segment uses `P0` and `P1` only.

## TPdfGraphicsCollector

`class` · [Pdf4D.Extract.GraphicsCollector.pas:59](../../../src/Extract/Pdf4D.Extract.GraphicsCollector.pas#L59)

```delphi
TPdfGraphicsCollector = class(TPdfGraphicsEngine)
```

Internal. A graphics engine that walks the content of a page (forms included, annotation appearances not) and records image placements and, when asked, lines and rectangles in page coordinates. Nothing is painted, text and Type 3 glyphs are ignored, and the caller owns the collector.

### Constructors

#### TPdfGraphicsCollector.Create

```delphi
constructor Create(const PageIndex: Integer);
```

[Pdf4D.Extract.GraphicsCollector.pas:132](../../../src/Extract/Pdf4D.Extract.GraphicsCollector.pas#L132)

Creates a collector for the page with 0-based `PageIndex`, with images on, shapes off, `DecodeIndex` `NoDecode` and the default limits. The text operators are replaced by ones that do nothing, so no font is loaded.

### Destructors

#### TPdfGraphicsCollector.Destroy

```delphi
destructor Destroy; override;
```

[Pdf4D.Extract.GraphicsCollector.pas:133](../../../src/Extract/Pdf4D.Extract.GraphicsCollector.pas#L133)

Frees the lists of placements, data and shapes and the path under construction.

### Methods

#### TPdfGraphicsCollector.NoteXObjectKey

```delphi
procedure NoteXObjectKey(const Key: TCosObjectKey);
```

[Pdf4D.Extract.GraphicsCollector.pas:136](../../../src/Extract/Pdf4D.Extract.GraphicsCollector.pas#L136)

Notes the object key of the XObject that the `Do` operator is about to draw, so that its placement carries the object number and generation. `ClearXObjectKey` follows when it is drawn.

#### TPdfGraphicsCollector.ClearXObjectKey

```delphi
procedure ClearXObjectKey;
```

[Pdf4D.Extract.GraphicsCollector.pas:137](../../../src/Extract/Pdf4D.Extract.GraphicsCollector.pas#L137)

Forgets the noted XObject key, so that a following image gets no object number.

#### TPdfGraphicsCollector.XObjectKey

```delphi
function XObjectKey: TPdfXObjectKeyState;
```

[Pdf4D.Extract.GraphicsCollector.pas:139](../../../src/Extract/Pdf4D.Extract.GraphicsCollector.pas#L139)

Returns the XObject key that is noted now; `HasKey` is False when there is none.

#### TPdfGraphicsCollector.RestoreXObjectKey

```delphi
procedure RestoreXObjectKey(const State: TPdfXObjectKeyState);
```

[Pdf4D.Extract.GraphicsCollector.pas:140](../../../src/Extract/Pdf4D.Extract.GraphicsCollector.pas#L140)

Sets the noted XObject key back to `State`, as `XObjectKey` returned it before a nested draw.

#### TPdfGraphicsCollector.Images

```delphi
function Images: TArray<TPdfImageInfo>;
```

[Pdf4D.Extract.GraphicsCollector.pas:143](../../../src/Extract/Pdf4D.Extract.GraphicsCollector.pas#L143)

Returns a copy of the placements found, in the order of drawing.

#### TPdfGraphicsCollector.Data

```delphi
function Data: TArray<TPdfImageData>;
```

[Pdf4D.Extract.GraphicsCollector.pas:146](../../../src/Extract/Pdf4D.Extract.GraphicsCollector.pas#L146)

Returns the data of the placements, aligned with `Images`. Only the placements that `DecodeIndex` selects have data; the others are empty records with no bytes and no error.

#### TPdfGraphicsCollector.Shapes

```delphi
function Shapes: TArray<TPdfContentShape>;
```

[Pdf4D.Extract.GraphicsCollector.pas:148](../../../src/Extract/Pdf4D.Extract.GraphicsCollector.pas#L148)

Returns a copy of the shapes found, in the order of drawing, in page coordinates.

#### TPdfGraphicsCollector.DrawImage

```delphi
procedure DrawImage(const Image: TPDImage); override;
```

[Pdf4D.Extract.GraphicsCollector.pas:150](../../../src/Extract/Pdf4D.Extract.GraphicsCollector.pas#L150)

Records a placement of `Image` with its box, matrix and properties when images are collected and the limit is not reached, and adds its data when `DecodeIndex` selects it. A placement whose box is not finite is skipped with a log line.

#### TPdfGraphicsCollector.AppendRectangle

```delphi
procedure AppendRectangle(const P0, P1, P2, P3: TPointF); override;
```

[Pdf4D.Extract.GraphicsCollector.pas:151](../../../src/Extract/Pdf4D.Extract.GraphicsCollector.pas#L151)

Adds the rectangle of the `re` operator, with its corners after the CTM, to the path when shapes are collected. `P0` becomes the current point and the start of the subpath.

#### TPdfGraphicsCollector.Clip

```delphi
procedure Clip(const FillRule: TPdfFillRule); override;
```

[Pdf4D.Extract.GraphicsCollector.pas:152](../../../src/Extract/Pdf4D.Extract.GraphicsCollector.pas#L152)

Does nothing: a clip does not paint. The path is dropped by the `n` that follows it, or painted by the operator that follows it.

#### TPdfGraphicsCollector.MoveTo

```delphi
procedure MoveTo(const X, Y: Single); override;
```

[Pdf4D.Extract.GraphicsCollector.pas:153](../../../src/Extract/Pdf4D.Extract.GraphicsCollector.pas#L153)

Starts a new subpath at (`X`, `Y`) and makes it the current point.

#### TPdfGraphicsCollector.LineTo

```delphi
procedure LineTo(const X, Y: Single); override;
```

[Pdf4D.Extract.GraphicsCollector.pas:154](../../../src/Extract/Pdf4D.Extract.GraphicsCollector.pas#L154)

Adds a straight segment from the current point to (`X`, `Y`) to the path when shapes are collected, and moves the current point there.

#### TPdfGraphicsCollector.CurveTo

```delphi
procedure CurveTo(const X1, Y1, X2, Y2, X3, Y3: Single); override;
```

[Pdf4D.Extract.GraphicsCollector.pas:155](../../../src/Extract/Pdf4D.Extract.GraphicsCollector.pas#L155)

Marks the path as having a curve, so that painting it gives no shapes, and moves the current point to (`X3`, `Y3`).

#### TPdfGraphicsCollector.TryGetCurrentPoint

```delphi
function TryGetCurrentPoint(out Point: TPointF): Boolean; override;
```

[Pdf4D.Extract.GraphicsCollector.pas:156](../../../src/Extract/Pdf4D.Extract.GraphicsCollector.pas#L156)

Returns True and the current point in `Point` when the path has one; False otherwise.

#### TPdfGraphicsCollector.ClosePath

```delphi
procedure ClosePath; override;
```

[Pdf4D.Extract.GraphicsCollector.pas:157](../../../src/Extract/Pdf4D.Extract.GraphicsCollector.pas#L157)

Adds the closing segment back to the start of the subpath when the current point differs from it, and moves the current point there.

#### TPdfGraphicsCollector.EndPath

```delphi
procedure EndPath; override;
```

[Pdf4D.Extract.GraphicsCollector.pas:158](../../../src/Extract/Pdf4D.Extract.GraphicsCollector.pas#L158)

Drops the path without painting it.

#### TPdfGraphicsCollector.StrokePath

```delphi
procedure StrokePath; override;
```

[Pdf4D.Extract.GraphicsCollector.pas:159](../../../src/Extract/Pdf4D.Extract.GraphicsCollector.pas#L159)

Paints the path as stroked: its straight segments become lines and its rectangles stroked rectangles, unless it has a curve. The path is reset afterwards.

#### TPdfGraphicsCollector.FillPath

```delphi
procedure FillPath(const FillRule: TPdfFillRule); override;
```

[Pdf4D.Extract.GraphicsCollector.pas:160](../../../src/Extract/Pdf4D.Extract.GraphicsCollector.pas#L160)

Paints the path as filled: its rectangles become filled rectangles, or lines when thin, and its segments give nothing. The path is reset afterwards.

#### TPdfGraphicsCollector.FillAndStrokePath

```delphi
procedure FillAndStrokePath(const FillRule: TPdfFillRule); override;
```

[Pdf4D.Extract.GraphicsCollector.pas:161](../../../src/Extract/Pdf4D.Extract.GraphicsCollector.pas#L161)

Paints the path as filled and stroked, with the rules of `StrokePath` and `FillPath` together. The path is reset afterwards.

#### TPdfGraphicsCollector.ShadingFill

```delphi
procedure ShadingFill(const ShadingName: string); override;
```

[Pdf4D.Extract.GraphicsCollector.pas:162](../../../src/Extract/Pdf4D.Extract.GraphicsCollector.pas#L162)

Does nothing: a shading fill gives no image and no shape.

### Properties

#### TPdfGraphicsCollector.CollectImages

```delphi
property CollectImages: Boolean read FCollectImages write FCollectImages;
```

[Pdf4D.Extract.GraphicsCollector.pas:164](../../../src/Extract/Pdf4D.Extract.GraphicsCollector.pas#L164)

True to record image placements; True after `Create`.

#### TPdfGraphicsCollector.CollectShapes

```delphi
property CollectShapes: Boolean read FCollectShapes write FCollectShapes;
```

[Pdf4D.Extract.GraphicsCollector.pas:166](../../../src/Extract/Pdf4D.Extract.GraphicsCollector.pas#L166)

True to record lines and rectangles: stroked straight segments and filled or stroked rectangles. A path with a curve is dropped as a whole; False after `Create`.

#### TPdfGraphicsCollector.DecodeIndex

```delphi
property DecodeIndex: Integer read FDecodeIndex write FDecodeIndex;
```

[Pdf4D.Extract.GraphicsCollector.pas:168](../../../src/Extract/Pdf4D.Extract.GraphicsCollector.pas#L168)

Which placements get data: `NoDecode` (-1) for none, an index of 0 or more for that placement only, `DecodeAll` (-2) for all. With an index, the walk stops once that placement is found.

#### TPdfGraphicsCollector.MaxImagePixels

```delphi
property MaxImagePixels: Int64 read FMaxImagePixels write SetMaxImagePixels;
```

[Pdf4D.Extract.GraphicsCollector.pas:170](../../../src/Extract/Pdf4D.Extract.GraphicsCollector.pas#L170)

The limit of decoded pixels of one image, as in `TPdfRenderOptions`: an image over it is read every Nth pixel. Setting 0 or less sets the default.

#### TPdfGraphicsCollector.MaxImages

```delphi
property MaxImages: Integer read GetMaxImages write SetMaxImages;
```

[Pdf4D.Extract.GraphicsCollector.pas:172](../../../src/Extract/Pdf4D.Extract.GraphicsCollector.pas#L172)

The most placements that are listed; later ones are dropped with one log line for the page. Setting 0 or less sets `DefaultMaxImagesPerPage`.

#### TPdfGraphicsCollector.MaxShapes

```delphi
property MaxShapes: Integer read GetMaxShapes write SetMaxShapes;
```

[Pdf4D.Extract.GraphicsCollector.pas:174](../../../src/Extract/Pdf4D.Extract.GraphicsCollector.pas#L174)

The most shapes that are listed; later ones are dropped with one log line for the page. Setting 0 or less sets `DefaultMaxShapesPerPage`.

#### TPdfGraphicsCollector.LogsLimits

```delphi
property LogsLimits: Boolean read FLogsLimits write FLogsLimits;
```

[Pdf4D.Extract.GraphicsCollector.pas:176](../../../src/Extract/Pdf4D.Extract.GraphicsCollector.pas#L176)

True to log the line about a reached limit. False for a walk that repeats an earlier one, so that the log has that line once per page; True after `Create`.
