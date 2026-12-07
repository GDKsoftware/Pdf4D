# Pdf4D.Extract.PageSpace

Source: [src/Extract/Pdf4D.Extract.PageSpace.pas](../../../src/Extract/Pdf4D.Extract.PageSpace.pas) · Package: `Pdf4D.Extract`

Holds `TPdfPageSpace`, the coordinate system of the content model: points, origin at the upper left of the shown page, y downwards. The content reader uses it to convert from PDF user space.

## Types

| Type | Kind |
|---|---|
| [TPdfPageSpace](#tpdfpagespace) | record |

## TPdfPageSpace

`record` · [Pdf4D.Extract.PageSpace.pas:18](../../../src/Extract/Pdf4D.Extract.PageSpace.pas#L18)

```delphi
TPdfPageSpace = record
```

Page coordinates as the page is shown: points, origin at the upper left of the CropBox, /Rotate applied, y downwards. It equals the page transform of the renderer at scale 1 and is a plain value.

### Methods

#### TPdfPageSpace.Create

```delphi
class function Create(const CropBox: TPdfRectangle; const Rotation: Integer): TPdfPageSpace; static;
```

[Pdf4D.Extract.PageSpace.pas:26](../../../src/Extract/Pdf4D.Extract.PageSpace.pas#L26)

Returns the page space of a page with `CropBox` and `Rotation`. `Rotation` is a multiple of 90, negative values and values beyond 360 included; any other value counts as 0.

#### TPdfPageSpace.Width

```delphi
function Width: Single;
```

[Pdf4D.Extract.PageSpace.pas:29](../../../src/Extract/Pdf4D.Extract.PageSpace.pas#L29)

Returns the width in points of the shown page; width and height swap at 90 and 270 degrees.

#### TPdfPageSpace.Height

```delphi
function Height: Single;
```

[Pdf4D.Extract.PageSpace.pas:30](../../../src/Extract/Pdf4D.Extract.PageSpace.pas#L30)

Returns the height in points of the shown page; width and height swap at 90 and 270 degrees.

#### TPdfPageSpace.ToPage

```delphi
function ToPage(const UserPoint: TPointF): TPointF;
```

[Pdf4D.Extract.PageSpace.pas:32](../../../src/Extract/Pdf4D.Extract.PageSpace.pas#L32)

Converts a point in PDF user space (absolute, origin at the lower left) to page coordinates.

#### TPdfPageSpace.BoundsOf

```delphi
function BoundsOf(const Quad: TPdfQuad): TRectF; overload;
function BoundsOf(const Points: array of TPointF): TRectF; overload;
```

[Pdf4D.Extract.PageSpace.pas:34](../../../src/Extract/Pdf4D.Extract.PageSpace.pas#L34), [Pdf4D.Extract.PageSpace.pas:35](../../../src/Extract/Pdf4D.Extract.PageSpace.pas#L35)

Returns the axis-aligned bounds in page coordinates of a quad or of points given in user space, with `Left <= Right` and `Top <= Bottom`. An empty array of points gives a box of zeros.

#### TPdfPageSpace.IsFinite

```delphi
class function IsFinite(const Box: TRectF): Boolean; static;
```

[Pdf4D.Extract.PageSpace.pas:37](../../../src/Extract/Pdf4D.Extract.PageSpace.pas#L37)

Returns False when an edge of `Box` is NaN or infinite. The content model leaves out anything whose box is not finite.
