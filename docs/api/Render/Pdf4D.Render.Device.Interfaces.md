# Pdf4D.Render.Device.Interfaces

Source: [src/Render/Pdf4D.Render.Device.Interfaces.pas](../../../src/Render/Pdf4D.Render.Device.Interfaces.pas) · Package: `Pdf4D.Render`

Holds the device contract through which the renderer draws: the backend that makes devices, the drawing device with paths, strokes, bitmaps, clips and layers, and the records for paint, stroke and compositing. An application only needs it to pass a backend or to write its own; it plays the role that `Graphics2D` plays for `PageDrawer` in PDFBox.

## Types

| Type | Kind |
|---|---|
| [TPdfFillRule](#tpdffillrule) | enum |
| [TPdfLineCap](#tpdflinecap) | enum |
| [TPdfLineJoin](#tpdflinejoin) | enum |
| [TPdfBlendMode](#tpdfblendmode) | enum |
| [TPdfPaintKind](#tpdfpaintkind) | enum |
| [TPdfTileMode](#tpdftilemode) | enum |
| [TPdfImageFilter](#tpdfimagefilter) | enum |
| [TPdfStrokeStyle](#tpdfstrokestyle) | record |
| [TPdfPaint](#tpdfpaint) | record |
| [TPdfComposite](#tpdfcomposite) | record |
| [IPdfClipPath](#ipdfclippath) | interface |
| [IPdfGraphicsDevice](#ipdfgraphicsdevice) | interface |
| [IPdfRasterDevice](#ipdfrasterdevice) | interface |
| [IPdfRenderBackend](#ipdfrenderbackend) | interface |

## TPdfFillRule

`enum` · [Pdf4D.Render.Device.Interfaces.pas:17](../../../src/Render/Pdf4D.Render.Device.Interfaces.pas#L17)

```delphi
TPdfFillRule = (NonZero, EvenOdd);
```

The rule that decides which points lie inside a path: `NonZero` (the nonzero winding number rule) or `EvenOdd` (the even-odd rule), as in PDF. The enum is scoped.

## TPdfLineCap

`enum` · [Pdf4D.Render.Device.Interfaces.pas:18](../../../src/Render/Pdf4D.Render.Device.Interfaces.pas#L18)

```delphi
TPdfLineCap = (Butt, Round, Square);
```

The shape at the open ends of a stroke: `Butt` ends at the end point, `Round` adds a half circle and `Square` adds a half square of the line width. The enum is scoped.

## TPdfLineJoin

`enum` · [Pdf4D.Render.Device.Interfaces.pas:19](../../../src/Render/Pdf4D.Render.Device.Interfaces.pas#L19)

```delphi
TPdfLineJoin = (Miter, Round, Bevel);
```

The shape where two segments of a stroke meet: `Miter` (a sharp corner, cut off by the miter limit), `Round` or `Bevel`. The enum is scoped.

## TPdfBlendMode

`enum` · [Pdf4D.Render.Device.Interfaces.pas:20](../../../src/Render/Pdf4D.Render.Device.Interfaces.pas#L20)

```delphi
TPdfBlendMode = (Normal, Multiply, Screen, Overlay, Darken, Lighten, ColorDodge, ColorBurn, HardLight, SoftLight, Difference, Exclusion, Hue, Saturation, Color, Luminosity);
```

The blend mode of a draw, with the sixteen blend modes of PDF from `Normal` to `Luminosity`. `Hue`, `Saturation`, `Color` and `Luminosity` are the non-separable modes. The enum is scoped.

## TPdfPaintKind

`enum` · [Pdf4D.Render.Device.Interfaces.pas:22](../../../src/Render/Pdf4D.Render.Device.Interfaces.pas#L22)

```delphi
TPdfPaintKind = (Solid, Bitmap);
```

What a `TPdfPaint` fills with: `Solid` uses one colour, `Bitmap` samples a bitmap. The enum is scoped.

## TPdfTileMode

`enum` · [Pdf4D.Render.Device.Interfaces.pas:24](../../../src/Render/Pdf4D.Render.Device.Interfaces.pas#L24)

```delphi
TPdfTileMode = (Decal, &Repeat);
```

How a bitmap paint treats points outside the bitmap: `Decal` makes them transparent and `Repeat` tiles the bitmap. The enum is scoped; `Repeat` is written `&Repeat` in the declaration because it is a reserved word.

## TPdfImageFilter

`enum` · [Pdf4D.Render.Device.Interfaces.pas:25](../../../src/Render/Pdf4D.Render.Device.Interfaces.pas#L25)

```delphi
TPdfImageFilter = (Nearest, Bilinear, Bicubic);
```

The sampling of a bitmap: `Nearest` takes the nearest pixel, `Bilinear` and `Bicubic` interpolate. The enum is scoped.

## TPdfStrokeStyle

`record` · [Pdf4D.Render.Device.Interfaces.pas:28](../../../src/Render/Pdf4D.Render.Device.Interfaces.pas#L28)

```delphi
TPdfStrokeStyle = record
```

The line style of a stroke for `IPdfGraphicsDevice.StrokePath`. All lengths are in path space, before the transform of the draw. It is a value record.

### Fields

#### TPdfStrokeStyle.Width

```delphi
Width: Single;
```

[Pdf4D.Render.Device.Interfaces.pas:30](../../../src/Render/Pdf4D.Render.Device.Interfaces.pas#L30)

The line width in path space; it must be greater than 0.

#### TPdfStrokeStyle.Cap

```delphi
Cap: TPdfLineCap;
```

[Pdf4D.Render.Device.Interfaces.pas:31](../../../src/Render/Pdf4D.Render.Device.Interfaces.pas#L31)

The shape at the open ends of the stroke.

#### TPdfStrokeStyle.Join

```delphi
Join: TPdfLineJoin;
```

[Pdf4D.Render.Device.Interfaces.pas:32](../../../src/Render/Pdf4D.Render.Device.Interfaces.pas#L32)

The shape where two segments meet.

#### TPdfStrokeStyle.MiterLimit

```delphi
MiterLimit: Single;
```

[Pdf4D.Render.Device.Interfaces.pas:34](../../../src/Render/Pdf4D.Render.Device.Interfaces.pas#L34)

The miter limit of a `Miter` join; it must be at least 1.

#### TPdfStrokeStyle.Dashes

```delphi
Dashes: TArray<Single>;
```

[Pdf4D.Render.Device.Interfaces.pas:36](../../../src/Render/Pdf4D.Render.Device.Interfaces.pas#L36)

The dash pattern in path space: empty for a solid line, otherwise an even number of lengths of at least 0 that are not all 0.

#### TPdfStrokeStyle.DashPhase

```delphi
DashPhase: Single;
```

[Pdf4D.Render.Device.Interfaces.pas:37](../../../src/Render/Pdf4D.Render.Device.Interfaces.pas#L37)

The offset into the dash pattern at which the stroke starts, in path space.

## TPdfPaint

`record` · [Pdf4D.Render.Device.Interfaces.pas:40](../../../src/Render/Pdf4D.Render.Device.Interfaces.pas#L40)

```delphi
TPdfPaint = record
```

What a fill or stroke paints with: one colour or a bitmap with its transform, tile mode and filter. It is a value record that does not own its bitmap; create it with `Solid` or `FromBitmap`.

### Fields

#### TPdfPaint.Kind

```delphi
Kind: TPdfPaintKind;
```

[Pdf4D.Render.Device.Interfaces.pas:41](../../../src/Render/Pdf4D.Render.Device.Interfaces.pas#L41)

Whether the paint uses `Color` or `Bitmap`.

#### TPdfPaint.Color

```delphi
Color: TPdfDeviceColor;
```

[Pdf4D.Render.Device.Interfaces.pas:43](../../../src/Render/Pdf4D.Render.Device.Interfaces.pas#L43)

The colour of a `Solid` paint, in sRGB with straight alpha.

#### TPdfPaint.Bitmap

```delphi
Bitmap: TPdfBitmap;
```

[Pdf4D.Render.Device.Interfaces.pas:45](../../../src/Render/Pdf4D.Render.Device.Interfaces.pas#L45)

The bitmap of a `Bitmap` paint. The paint does not own it, and the device reads it only during the call.

#### TPdfPaint.BitmapToDevice

```delphi
BitmapToDevice: TPdfMatrix;
```

[Pdf4D.Render.Device.Interfaces.pas:47](../../../src/Render/Pdf4D.Render.Device.Interfaces.pas#L47)

The transform from bitmap pixel space (origin top left, y down) to device pixels, for a `Bitmap` paint.

#### TPdfPaint.TileMode

```delphi
TileMode: TPdfTileMode;
```

[Pdf4D.Render.Device.Interfaces.pas:48](../../../src/Render/Pdf4D.Render.Device.Interfaces.pas#L48)

How a `Bitmap` paint treats points outside the bitmap.

#### TPdfPaint.Filter

```delphi
Filter: TPdfImageFilter;
```

[Pdf4D.Render.Device.Interfaces.pas:49](../../../src/Render/Pdf4D.Render.Device.Interfaces.pas#L49)

The sampling of a `Bitmap` paint.

### Methods

#### TPdfPaint.Solid

```delphi
class function Solid(const Color: TPdfDeviceColor): TPdfPaint; static;
```

[Pdf4D.Render.Device.Interfaces.pas:51](../../../src/Render/Pdf4D.Render.Device.Interfaces.pas#L51)

Returns a solid paint of `Color`, with an identity `BitmapToDevice` and no bitmap.

#### TPdfPaint.FromBitmap

```delphi
class function FromBitmap(const Bitmap: TPdfBitmap; const BitmapToDevice: TPdfMatrix; const TileMode: TPdfTileMode; const Filter: TPdfImageFilter): TPdfPaint; static;
```

[Pdf4D.Render.Device.Interfaces.pas:52](../../../src/Render/Pdf4D.Render.Device.Interfaces.pas#L52)

Returns a bitmap paint of `Bitmap` with its transform to device pixels, tile mode and filter. The paint does not own `Bitmap`, which must live until the draw is done.

## TPdfComposite

`record` · [Pdf4D.Render.Device.Interfaces.pas:56](../../../src/Render/Pdf4D.Render.Device.Interfaces.pas#L56)

```delphi
TPdfComposite = record
```

How a draw is put onto the device: constant alpha, blend mode, soft mask and anti-aliasing. It is a value record that does not own its soft mask; `Default` gives the plain case.

### Fields

#### TPdfComposite.Alpha

```delphi
Alpha: Single;
```

[Pdf4D.Render.Device.Interfaces.pas:58](../../../src/Render/Pdf4D.Render.Device.Interfaces.pas#L58)

The constant alpha of the draw, from 0 to 1.

#### TPdfComposite.BlendMode

```delphi
BlendMode: TPdfBlendMode;
```

[Pdf4D.Render.Device.Interfaces.pas:59](../../../src/Render/Pdf4D.Render.Device.Interfaces.pas#L59)

The blend mode of the draw.

#### TPdfComposite.SoftMask

```delphi
SoftMask: TPdfAlphaMask;
```

[Pdf4D.Render.Device.Interfaces.pas:61](../../../src/Render/Pdf4D.Render.Device.Interfaces.pas#L61)

A soft mask in device pixels that the draw goes through, or nil for none. The composite does not own it.

#### TPdfComposite.AntiAlias

```delphi
AntiAlias: Boolean;
```

[Pdf4D.Render.Device.Interfaces.pas:62](../../../src/Render/Pdf4D.Render.Device.Interfaces.pas#L62)

True when the edges of the draw are anti-aliased.

### Methods

#### TPdfComposite.Default

```delphi
class function Default: TPdfComposite; static;
```

[Pdf4D.Render.Device.Interfaces.pas:65](../../../src/Render/Pdf4D.Render.Device.Interfaces.pas#L65)

Returns alpha 1, blend mode `Normal`, no soft mask and anti-aliasing on.

## IPdfClipPath

`interface` · [Pdf4D.Render.Device.Interfaces.pas:69](../../../src/Render/Pdf4D.Render.Device.Interfaces.pas#L69)

```delphi
IPdfClipPath = interface
```

An immutable clip: the intersection of this path and all its parents. Graphics states share it, and a device compares clips by identity. It is reference counted.

### Methods

#### IPdfClipPath.Parent

```delphi
function Parent: IPdfClipPath;
```

[Pdf4D.Render.Device.Interfaces.pas:72](../../../src/Render/Pdf4D.Render.Device.Interfaces.pas#L72)

Returns the clip that this one narrows, or nil for the first path of the chain.

#### IPdfClipPath.Path

```delphi
function Path: TPdfPath;
```

[Pdf4D.Render.Device.Interfaces.pas:74](../../../src/Render/Pdf4D.Render.Device.Interfaces.pas#L74)

Returns the path of this link of the chain. The clip owns it; the caller must not free it.

#### IPdfClipPath.Transform

```delphi
function Transform: TPdfMatrix;
```

[Pdf4D.Render.Device.Interfaces.pas:76](../../../src/Render/Pdf4D.Render.Device.Interfaces.pas#L76)

Returns the transform from path space to device pixels.

#### IPdfClipPath.FillRule

```delphi
function FillRule: TPdfFillRule;
```

[Pdf4D.Render.Device.Interfaces.pas:77](../../../src/Render/Pdf4D.Render.Device.Interfaces.pas#L77)

Returns the fill rule that decides which points of `Path` are inside.

#### IPdfClipPath.Depth

```delphi
function Depth: Integer;
```

[Pdf4D.Render.Device.Interfaces.pas:79](../../../src/Render/Pdf4D.Render.Device.Interfaces.pas#L79)

Returns the number of paths in the chain, this one included: 1 for the first path.

#### IPdfClipPath.Bounds

```delphi
function Bounds: TRectF;
```

[Pdf4D.Render.Device.Interfaces.pas:82](../../../src/Render/Pdf4D.Render.Device.Interfaces.pas#L82)

Returns the device bounds of the intersection of the chain. Each path is cut with the bounds of all paths before it, so a chain of rectangles gives the exact intersection and another shape a larger area.

## IPdfGraphicsDevice

`interface` · [Pdf4D.Render.Device.Interfaces.pas:88](../../../src/Render/Pdf4D.Render.Device.Interfaces.pas#L88)

```delphi
IPdfGraphicsDevice = interface
```

The drawing surface of the renderer, with what `PageDrawer` needs of `Graphics2D`. All geometry comes with its own transform to device pixels. A backend creates it, and it is reference counted.

### Methods

#### IPdfGraphicsDevice.Width

```delphi
function Width: Integer;
```

[Pdf4D.Render.Device.Interfaces.pas:90](../../../src/Render/Pdf4D.Render.Device.Interfaces.pas#L90)

Returns the width of the device in pixels.

#### IPdfGraphicsDevice.Height

```delphi
function Height: Integer;
```

[Pdf4D.Render.Device.Interfaces.pas:91](../../../src/Render/Pdf4D.Render.Device.Interfaces.pas#L91)

Returns the height of the device in pixels.

#### IPdfGraphicsDevice.SetClip

```delphi
procedure SetClip(const Clip: IPdfClipPath);
```

[Pdf4D.Render.Device.Interfaces.pas:93](../../../src/Render/Pdf4D.Render.Device.Interfaces.pas#L93)

Clips the following operations to `Clip`, or removes the clip for nil. Clipping is not anti-aliased, like Java2D.

#### IPdfGraphicsDevice.FillPath

```delphi
procedure FillPath(const Path: TPdfPath; const Transform: TPdfMatrix; const FillRule: TPdfFillRule; const Paint: TPdfPaint; const Composite: TPdfComposite);
```

[Pdf4D.Render.Device.Interfaces.pas:94](../../../src/Render/Pdf4D.Render.Device.Interfaces.pas#L94)

Fills `Path`, transformed by `Transform` to device pixels, with `Paint` by the rule `FillRule`, put on the device as `Composite` says. The native backend raises `EPdfLimitExceededException` for a path over its limits before it changes a pixel.

#### IPdfGraphicsDevice.StrokePath

```delphi
procedure StrokePath(const Path: TPdfPath; const Transform: TPdfMatrix; const Stroke: TPdfStrokeStyle; const Paint: TPdfPaint; const Composite: TPdfComposite);
```

[Pdf4D.Render.Device.Interfaces.pas:97](../../../src/Render/Pdf4D.Render.Device.Interfaces.pas#L97)

Strokes `Path` with `Stroke` and `Paint`, put on the device as `Composite` says. The stroke is built in path space and then transformed by `Transform`, like Java2D with a transform.

#### IPdfGraphicsDevice.DrawBitmap

```delphi
procedure DrawBitmap(const Bitmap: TPdfBitmap; const BitmapToDevice: TPdfMatrix; const Filter: TPdfImageFilter; const Composite: TPdfComposite);
```

[Pdf4D.Render.Device.Interfaces.pas:100](../../../src/Render/Pdf4D.Render.Device.Interfaces.pas#L100)

Draws `Bitmap` through `BitmapToDevice` with the sampling `Filter`. Pixel (i, j) of the bitmap covers [i, i + 1] x [j, j + 1] in bitmap space. The device does not take ownership of `Bitmap`.

#### IPdfGraphicsDevice.Clear

```delphi
procedure Clear(const Color: TPdfDeviceColor);
```

[Pdf4D.Render.Device.Interfaces.pas:103](../../../src/Render/Pdf4D.Render.Device.Interfaces.pas#L103)

Sets every pixel to `Color`; the clip does not apply.

#### IPdfGraphicsDevice.CreateLayer

```delphi
function CreateLayer(const Width, Height: Integer): IPdfRasterDevice;
```

[Pdf4D.Render.Device.Interfaces.pas:105](../../../src/Render/Pdf4D.Render.Device.Interfaces.pas#L105)

Returns a new transparent offscreen device of the same backend and of `Width` by `Height` pixels. The renderer uses it for transparency groups, soft masks and pattern cells.

#### IPdfGraphicsDevice.TryReadPixels

```delphi
function TryReadPixels(const Area: TRect; out Bitmap: TPdfBitmap): Boolean;
```

[Pdf4D.Render.Device.Interfaces.pas:107](../../../src/Render/Pdf4D.Render.Device.Interfaces.pas#L107)

Returns in `Bitmap` a copy of the pixels in `Area`, clipped to the device; the caller owns it. Returns False, with `Bitmap` nil, for a device without pixels (a vector backend) or an area outside the device.

## IPdfRasterDevice

`interface` · [Pdf4D.Render.Device.Interfaces.pas:110](../../../src/Render/Pdf4D.Render.Device.Interfaces.pas#L110)

```delphi
IPdfRasterDevice = interface(IPdfGraphicsDevice)
```

A graphics device that draws into pixels, so its result can be copied as a bitmap. `IPdfRenderBackend.CreateRasterDevice` and `CreateLayer` return it; it is reference counted.

### Methods

#### IPdfRasterDevice.ToBitmap

```delphi
function ToBitmap: TPdfBitmap;
```

[Pdf4D.Render.Device.Interfaces.pas:113](../../../src/Render/Pdf4D.Render.Device.Interfaces.pas#L113)

Returns a copy of all pixels of the device as a new bitmap. The caller owns it and must free it.

## IPdfRenderBackend

`interface` · [Pdf4D.Render.Device.Interfaces.pas:116](../../../src/Render/Pdf4D.Render.Device.Interfaces.pas#L116)

```delphi
IPdfRenderBackend = interface
```

A factory for raster devices: the Skia backend (`TPdfSkiaBackend`) or the native backend (`TPdfNativeBackend`). The application creates one and passes it to the renderer; it is reference counted.

### Methods

#### IPdfRenderBackend.Name

```delphi
function Name: string;
```

[Pdf4D.Render.Device.Interfaces.pas:119](../../../src/Render/Pdf4D.Render.Device.Interfaces.pas#L119)

Returns the name of the backend: `'Skia'` or `'Native'` for the two backends of Pdf4D.

#### IPdfRenderBackend.CreateRasterDevice

```delphi
function CreateRasterDevice(const Width, Height: Integer): IPdfRasterDevice;
```

[Pdf4D.Render.Device.Interfaces.pas:121](../../../src/Render/Pdf4D.Render.Device.Interfaces.pas#L121)

Returns a new raster device of `Width` by `Height` pixels. Raises `EArgumentOutOfRangeException` when `Width` or `Height` is below 1 or `Width * Height` is over `MaxBitmapPixels`.
