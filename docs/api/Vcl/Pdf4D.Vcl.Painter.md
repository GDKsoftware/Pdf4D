# Pdf4D.Vcl.Painter

Source: [src/Vcl/Pdf4D.Vcl.Painter.pas](../../../src/Vcl/Pdf4D.Vcl.Painter.pas) · Package: `Pdf4D.Vcl`

Holds the VCL implementations of the drawing interfaces of the viewer controllers: an image in GDI format and a painter on a `TCanvas`. Use them when hosting a page view or thumbnails controller in a VCL control of your own.

## Types

| Type | Kind |
|---|---|
| [IPdfVclImageSource](#ipdfvclimagesource) | interface |
| [TPdfVclImage](#tpdfvclimage) | class |
| [TPdfVclPainter](#tpdfvclpainter) | class |

## IPdfVclImageSource

`interface` · [Pdf4D.Vcl.Painter.pas:20](../../../src/Vcl/Pdf4D.Vcl.Painter.pas#L20)

```delphi
IPdfVclImageSource = interface
```

Gives the painter of this unit access to the GDI bitmap behind an `IPdfViewImage`. `TPdfVclPainter.DrawImage` draws only images that support it and skips others.

### Methods

#### IPdfVclImageSource.Bitmap

```delphi
function Bitmap: Vcl.Graphics.TBitmap;
```

[Pdf4D.Vcl.Painter.pas:22](../../../src/Vcl/Pdf4D.Vcl.Painter.pas#L22)

Returns the 32-bit GDI bitmap that holds the pixels of the image. The image owns it; the caller must not free it.

## TPdfVclImage

`class` · [Pdf4D.Vcl.Painter.pas:26](../../../src/Vcl/Pdf4D.Vcl.Painter.pas#L26)

```delphi
TPdfVclImage = class(TInterfacedObject, IPdfViewImage, IPdfVclImageSource)
```

An `IPdfViewImage` that holds a copy of a rendered `TPdfBitmap` as a 32-bit GDI bitmap in BGRA order. It is reference counted; a VCL view creates one in `IPdfViewHost.CreateImage` and the controller keeps it in its cache.

### Constructors

#### TPdfVclImage.Create

```delphi
constructor Create(const Bitmap: TPdfBitmap);
```

[Pdf4D.Vcl.Painter.pas:35](../../../src/Vcl/Pdf4D.Vcl.Painter.pas#L35)

Creates the image as a copy of the pixels of `Bitmap`, with the red and blue bytes swapped into GDI order. `Bitmap` is not kept and stays owned by the caller.

### Destructors

#### TPdfVclImage.Destroy

```delphi
destructor Destroy; override;
```

[Pdf4D.Vcl.Painter.pas:36](../../../src/Vcl/Pdf4D.Vcl.Painter.pas#L36)

Frees the GDI bitmap that the image owns.

### Methods

#### TPdfVclImage.Width

```delphi
function Width: Integer;
```

[Pdf4D.Vcl.Painter.pas:38](../../../src/Vcl/Pdf4D.Vcl.Painter.pas#L38)

Returns the width of the image in pixels.

#### TPdfVclImage.Height

```delphi
function Height: Integer;
```

[Pdf4D.Vcl.Painter.pas:39](../../../src/Vcl/Pdf4D.Vcl.Painter.pas#L39)

Returns the height of the image in pixels.

### Properties

#### TPdfVclImage.Bitmap

```delphi
property Bitmap: Vcl.Graphics.TBitmap read GetBitmap;
```

[Pdf4D.Vcl.Painter.pas:42](../../../src/Vcl/Pdf4D.Vcl.Painter.pas#L42)

The 32-bit GDI bitmap with the pixels of the image. Owned by the image and freed with it.

## TPdfVclPainter

`class` · [Pdf4D.Vcl.Painter.pas:46](../../../src/Vcl/Pdf4D.Vcl.Painter.pas#L46)

```delphi
TPdfVclPainter = class(TInterfacedObject, IPdfViewPainter)
```

An `IPdfViewPainter` that paints in device pixels on a `TCanvas`: images with GDI, shapes with GDI+ so that they are anti-aliased and can be translucent. A view creates one per paint on the UI thread; it starts GDI+ for the process when needed.

### Constructors

#### TPdfVclPainter.Create

```delphi
constructor Create(const Canvas: TCanvas);
```

[Pdf4D.Vcl.Painter.pas:60](../../../src/Vcl/Pdf4D.Vcl.Painter.pas#L60)

Creates a painter on `Canvas` and starts GDI+ once per process. The canvas must outlive the painter, and its device context must keep its clip and transform while the painter lives.

### Destructors

#### TPdfVclPainter.Destroy

```delphi
destructor Destroy; override;
```

[Pdf4D.Vcl.Painter.pas:61](../../../src/Vcl/Pdf4D.Vcl.Painter.pas#L61)

Frees the GDI+ graphics object that the painter made for its shapes.

### Methods

#### TPdfVclPainter.FillRect

```delphi
procedure FillRect(const Rect: TRectF; const Color: TAlphaColor);
```

[Pdf4D.Vcl.Painter.pas:63](../../../src/Vcl/Pdf4D.Vcl.Painter.pas#L63)

Fills `Rect` with `Color`, including its alpha, without anti-aliasing so that neighbouring rectangles show no seams. Coordinates are device pixels.

#### TPdfVclPainter.DrawImage

```delphi
procedure DrawImage(const Image: IPdfViewImage; const Source: TRect; const Dest: TRectF);
```

[Pdf4D.Vcl.Painter.pas:64](../../../src/Vcl/Pdf4D.Vcl.Painter.pas#L64)

Draws the `Source` rectangle of `Image` into `Dest`, with the edges of `Dest` rounded to whole pixels; it stretches with halftone when the sizes differ. Does nothing for an image without `IPdfVclImageSource` or an empty source or target.

#### TPdfVclPainter.FillPolygon

```delphi
procedure FillPolygon(const Points: TArray<TPointF>; const Color: TAlphaColor);
```

[Pdf4D.Vcl.Painter.pas:65](../../../src/Vcl/Pdf4D.Vcl.Painter.pas#L65)

Fills the polygon through `Points` with `Color`, anti-aliased. Does nothing for fewer than 3 points.

#### TPdfVclPainter.FramePolygon

```delphi
procedure FramePolygon(const Points: TArray<TPointF>; const Color: TAlphaColor; const Width: Single);
```

[Pdf4D.Vcl.Painter.pas:66](../../../src/Vcl/Pdf4D.Vcl.Painter.pas#L66)

Draws the closed outline of the polygon through `Points` with a pen of `Width` pixels in `Color`, anti-aliased with mitred joins. Does nothing for fewer than 2 points.

#### TPdfVclPainter.FillEllipse

```delphi
procedure FillEllipse(const Rect: TRectF; const Color: TAlphaColor);
```

[Pdf4D.Vcl.Painter.pas:67](../../../src/Vcl/Pdf4D.Vcl.Painter.pas#L67)

Fills the ellipse that fits in `Rect` with `Color`, anti-aliased.

#### TPdfVclPainter.FrameEllipse

```delphi
procedure FrameEllipse(const Rect: TRectF; const Color: TAlphaColor; const Width: Single);
```

[Pdf4D.Vcl.Painter.pas:68](../../../src/Vcl/Pdf4D.Vcl.Painter.pas#L68)

Draws the outline of the ellipse that fits in `Rect` with a pen of `Width` pixels in `Color`, anti-aliased.

#### TPdfVclPainter.DrawText

```delphi
procedure DrawText(const Text: string; const Rect: TRectF; const Color: TAlphaColor);
```

[Pdf4D.Vcl.Painter.pas:69](../../../src/Vcl/Pdf4D.Vcl.Painter.pas#L69)

Draws `Text` on one line, centred in `Rect` and cut off with an ellipsis, in the current font of the canvas and the color `Color` (its alpha is ignored). Does nothing for empty text.
