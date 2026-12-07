# Pdf4D.Render.PageTransform

Source: [src/Render/Pdf4D.Render.PageTransform.pas](../../../src/Render/Pdf4D.Render.PageTransform.pas) · Package: `Pdf4D.Render`

Holds `TPdfPageTransform`, the pixel size of a rendered page and the matrix from PDF user space to its pixels. A user needs it to place a render, or to convert a mouse position on a rendered page back to a point of the page.

## Types

| Type | Kind |
|---|---|
| [TPdfPageTransform](#tpdfpagetransform) | record |

## TPdfPageTransform

`record` · [Pdf4D.Render.PageTransform.pas:19](../../../src/Render/Pdf4D.Render.PageTransform.pas#L19)

```delphi
TPdfPageTransform = record
```

The geometry of a rendered page as `PDFRenderer.renderImage` and `PageDrawer.drawPage` of PDFBox use it: the size in pixels and the matrix from page space to device pixels. `IPdfRenderer.PageTransform` returns it; it is a value record.

### Fields

#### TPdfPageTransform.Size

```delphi
Size: TSize;
```

[Pdf4D.Render.PageTransform.pas:21](../../../src/Render/Pdf4D.Render.PageTransform.pas#L21)

The pixels of the whole page: `Max(Floor(points * Scale), 1)` per side, with width and height swapped at 90 and 270 degrees. A side larger than the range of `Integer` is clamped to `High(Integer)`.

#### TPdfPageTransform.PageToDevice

```delphi
PageToDevice: TPdfMatrix;
```

[Pdf4D.Render.PageTransform.pas:23](../../../src/Render/Pdf4D.Render.PageTransform.pas#L23)

The matrix from page user space (points, origin at the lower left, no rotation, absolute coordinates) to pixels of the whole page (origin at the top left, y down). It applies the crop box offset, the flip, the rotation and the scale, in that order.

#### TPdfPageTransform.TranslationResidualX

```delphi
TranslationResidualX: Double;
```

[Pdf4D.Render.PageTransform.pas:26](../../../src/Render/Pdf4D.Render.PageTransform.pas#L26)

What the `Single` translation of `PageToDevice` lacks in x of the `Double` value that PDFBox computes: the translation plus this residual is that value, as far as it is finite. Zero when the `Single` holds the value.

#### TPdfPageTransform.TranslationResidualY

```delphi
TranslationResidualY: Double;
```

[Pdf4D.Render.PageTransform.pas:27](../../../src/Render/Pdf4D.Render.PageTransform.pas#L27)

What the `Single` translation of `PageToDevice` lacks in y of the `Double` value that PDFBox computes: the translation plus this residual is that value, as far as it is finite. Zero when the `Single` holds the value.

### Methods

#### TPdfPageTransform.Create

```delphi
class function Create(const CropBox: TPdfRectangle; const Rotation: Integer; const Scale: Single): TPdfPageTransform; static;
```

[Pdf4D.Render.PageTransform.pas:31](../../../src/Render/Pdf4D.Render.PageTransform.pas#L31)

Returns the geometry of a page with `CropBox` in points, `Rotation` in degrees clockwise and `Scale` in pixels per point. `Rotation` may be any multiple of 90, negative values and values beyond 360 included; anything else raises `EArgumentException`. A huge scale gives the largest size, and the matrix stays finite.

#### TPdfPageTransform.DeviceToPage

```delphi
function DeviceToPage(const Point: TPointF): TPointF;
```

[Pdf4D.Render.PageTransform.pas:34](../../../src/Render/Pdf4D.Render.PageTransform.pas#L34)

Returns the point in page user space of a position in device pixels, through the inverse of `PageToDevice`. A matrix that cannot be inverted gives `Point` unchanged.
