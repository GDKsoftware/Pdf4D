# Pdf4D.FMX.Painter

Source: [src/FMX/Pdf4D.FMX.Painter.pas](../../../src/FMX/Pdf4D.FMX.Painter.pas) · Package: `Pdf4D.FMX`

Holds the FMX implementations of the viewer painter and image: the bridge between the framework-independent viewer core and an FMX canvas. The page view and thumbnails use them; you need them only to draw viewer output on a canvas of your own.

## Types

| Type | Kind |
|---|---|
| [IPdfFmxImageSource](#ipdffmximagesource) | interface |
| [TPdfFmxImage](#tpdffmximage) | class |
| [TPdfFmxPainter](#tpdffmxpainter) | class |

## IPdfFmxImageSource

`interface` · [Pdf4D.FMX.Painter.pas:20](../../../src/FMX/Pdf4D.FMX.Painter.pas#L20)

```delphi
IPdfFmxImageSource = interface
```

Gives the painter access to the FMX bitmap behind an image of this unit. `TPdfFmxImage` implements it; `TPdfFmxPainter.DrawImage` skips any image that does not.

### Methods

#### IPdfFmxImageSource.Bitmap

```delphi
function Bitmap: FMX.Graphics.TBitmap;
```

[Pdf4D.FMX.Painter.pas:22](../../../src/FMX/Pdf4D.FMX.Painter.pas#L22)

Returns the FMX bitmap that holds the pixels of the image. The image owns the bitmap; do not free it.

## TPdfFmxImage

`class` · [Pdf4D.FMX.Painter.pas:26](../../../src/FMX/Pdf4D.FMX.Painter.pas#L26)

```delphi
TPdfFmxImage = class(TInterfacedObject, IPdfViewImage, IPdfFmxImageSource)
```

An `IPdfViewImage` in the format of FMX: a platform bitmap with premultiplied alpha that holds a copy of the pixels of a `TPdfBitmap`. It is reference counted and frees its bitmap when the last reference goes.

### Constructors

#### TPdfFmxImage.Create

```delphi
constructor Create(const Bitmap: TPdfBitmap);
```

[Pdf4D.FMX.Painter.pas:37](../../../src/FMX/Pdf4D.FMX.Painter.pas#L37)

Creates a platform bitmap of the same size as `Bitmap` and copies its pixels into it; colours and premultiplied alpha keep their value. Raises `EInvalidOpException` when the bitmap cannot be mapped for writing, and passes on the exceptions of `CopyPixels`.

### Destructors

#### TPdfFmxImage.Destroy

```delphi
destructor Destroy; override;
```

[Pdf4D.FMX.Painter.pas:38](../../../src/FMX/Pdf4D.FMX.Painter.pas#L38)

Frees the FMX bitmap that the image owns.

### Methods

#### TPdfFmxImage.CopyPixels

```delphi
class procedure CopyPixels(const Source: TPdfBitmap; const Target: TBitmapData); static;
```

[Pdf4D.FMX.Painter.pas:42](../../../src/FMX/Pdf4D.FMX.Painter.pas#L42)

Writes the pixels of `Source` row by row into the memory that `Target` describes, swapping red and blue for a BGRA target; both formats keep premultiplied alpha. Raises `ENotSupportedException` for a pixel format other than RGBA or BGRA and `EArgumentException` when `Target` is smaller than `Source`.

#### TPdfFmxImage.Width

```delphi
function Width: Integer;
```

[Pdf4D.FMX.Painter.pas:44](../../../src/FMX/Pdf4D.FMX.Painter.pas#L44)

Returns the width of the bitmap in pixels.

#### TPdfFmxImage.Height

```delphi
function Height: Integer;
```

[Pdf4D.FMX.Painter.pas:45](../../../src/FMX/Pdf4D.FMX.Painter.pas#L45)

Returns the height of the bitmap in pixels.

### Properties

#### TPdfFmxImage.Bitmap

```delphi
property Bitmap: FMX.Graphics.TBitmap read GetBitmap;
```

[Pdf4D.FMX.Painter.pas:48](../../../src/FMX/Pdf4D.FMX.Painter.pas#L48)

The FMX bitmap that holds the pixels. The image owns it; it lives as long as the image.

## TPdfFmxPainter

`class` · [Pdf4D.FMX.Painter.pas:52](../../../src/FMX/Pdf4D.FMX.Painter.pas#L52)

```delphi
TPdfFmxPainter = class(TInterfacedObject, IPdfViewPainter)
```

An `IPdfViewPainter` that paints on an FMX canvas. The viewer works in device pixels and the canvas in logical units, so every coordinate and stroke width is divided by the scale; rectangles and images snap to whole device pixels so neighbouring tiles touch without a seam.

### Constructors

#### TPdfFmxPainter.Create

```delphi
constructor Create(const Canvas: TCanvas; const Scale: Single; const Font: TFont); overload;
constructor Create(const Canvas: TCanvas; const Scale: Single; const Font: TFont; const Origin: TPointF); overload;
```

[Pdf4D.FMX.Painter.pas:72](../../../src/FMX/Pdf4D.FMX.Painter.pas#L72), [Pdf4D.FMX.Painter.pas:75](../../../src/FMX/Pdf4D.FMX.Painter.pas#L75)

Creates a painter for `Canvas`. `Scale` is device pixels per logical unit and must be positive, else `EArgumentOutOfRangeException` is raised; `Origin` is where the canvas origin lies on the screen in device pixels (zero in the first overload). The canvas and the font must outlive the painter.

### Methods

#### TPdfFmxPainter.FillRect

```delphi
procedure FillRect(const Rect: TRectF; const Color: TAlphaColor);
```

[Pdf4D.FMX.Painter.pas:77](../../../src/FMX/Pdf4D.FMX.Painter.pas#L77)

Fills `Rect`, given in device pixels, with a solid `Color`. The edges are rounded to whole device pixels on the screen.

#### TPdfFmxPainter.DrawImage

```delphi
procedure DrawImage(const Image: IPdfViewImage; const Source: TRect; const Dest: TRectF);
```

[Pdf4D.FMX.Painter.pas:78](../../../src/FMX/Pdf4D.FMX.Painter.pas#L78)

Draws the `Source` part of `Image` into `Dest`, given in device pixels with edges rounded to whole device pixels. Does nothing when the image is not a `TPdfFmxImage` source, `Source` is empty, or the target has no size; an unscaled image is copied without filtering.

#### TPdfFmxPainter.FillPolygon

```delphi
procedure FillPolygon(const Points: TArray<TPointF>; const Color: TAlphaColor);
```

[Pdf4D.FMX.Painter.pas:79](../../../src/FMX/Pdf4D.FMX.Painter.pas#L79)

Fills the polygon through `Points` (device pixels) with a solid `Color`. Does nothing with fewer than 3 points.

#### TPdfFmxPainter.FramePolygon

```delphi
procedure FramePolygon(const Points: TArray<TPointF>; const Color: TAlphaColor; const Width: Single);
```

[Pdf4D.FMX.Painter.pas:80](../../../src/FMX/Pdf4D.FMX.Painter.pas#L80)

Draws the outline of the closed polygon through `Points` with `Color` and a mitred stroke of `Width` device pixels. Does nothing with fewer than 2 points.

#### TPdfFmxPainter.FillEllipse

```delphi
procedure FillEllipse(const Rect: TRectF; const Color: TAlphaColor);
```

[Pdf4D.FMX.Painter.pas:81](../../../src/FMX/Pdf4D.FMX.Painter.pas#L81)

Fills the ellipse inside `Rect`, given in device pixels, with a solid `Color`. The rectangle is not snapped to whole pixels.

#### TPdfFmxPainter.FrameEllipse

```delphi
procedure FrameEllipse(const Rect: TRectF; const Color: TAlphaColor; const Width: Single);
```

[Pdf4D.FMX.Painter.pas:82](../../../src/FMX/Pdf4D.FMX.Painter.pas#L82)

Draws the outline of the ellipse inside `Rect` with `Color` and a stroke of `Width` device pixels. The rectangle is not snapped to whole pixels.

#### TPdfFmxPainter.DrawText

```delphi
procedure DrawText(const Text: string; const Rect: TRectF; const Color: TAlphaColor);
```

[Pdf4D.FMX.Painter.pas:83](../../../src/FMX/Pdf4D.FMX.Painter.pas#L83)

Draws `Text` on one line, centred in `Rect` (device pixels), in `Color` and the font given to the constructor, trimmed by character when it does not fit. Does nothing for an empty string; without a font the default font of the text layout is used.
