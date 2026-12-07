# Pdf4D.Model.Rectangle

Source: [src/Model/Pdf4D.Model.Rectangle.pas](../../../src/Model/Pdf4D.Model.Rectangle.pas) · Package: `Pdf4D`

Holds `TPdfRectangle`, a rectangle in PDF user space, ported from the read side of `PDRectangle` of PDFBox. A user meets it in the page boxes of `IPdfPage` (`MediaBox`, `CropBox` and the others).

## Types

| Type | Kind |
|---|---|
| [TPdfRectangle](#tpdfrectangle) | record |

## TPdfRectangle

`record` · [Pdf4D.Model.Rectangle.pas:14](../../../src/Model/Pdf4D.Model.Rectangle.pas#L14)

```delphi
TPdfRectangle = record
```

A rectangle in PDF user space, given by its lower left and upper right corners in points (1/72 inch). It is a value record without ownership.

### Fields

#### TPdfRectangle.LowerLeftX

```delphi
LowerLeftX: Single;
```

[Pdf4D.Model.Rectangle.pas:15](../../../src/Model/Pdf4D.Model.Rectangle.pas#L15)

The x coordinate of the lower left corner, in points.

#### TPdfRectangle.LowerLeftY

```delphi
LowerLeftY: Single;
```

[Pdf4D.Model.Rectangle.pas:16](../../../src/Model/Pdf4D.Model.Rectangle.pas#L16)

The y coordinate of the lower left corner, in points.

#### TPdfRectangle.UpperRightX

```delphi
UpperRightX: Single;
```

[Pdf4D.Model.Rectangle.pas:17](../../../src/Model/Pdf4D.Model.Rectangle.pas#L17)

The x coordinate of the upper right corner, in points.

#### TPdfRectangle.UpperRightY

```delphi
UpperRightY: Single;
```

[Pdf4D.Model.Rectangle.pas:18](../../../src/Model/Pdf4D.Model.Rectangle.pas#L18)

The y coordinate of the upper right corner, in points.

### Methods

#### TPdfRectangle.Letter

```delphi
class function Letter: TPdfRectangle; static;
```

[Pdf4D.Model.Rectangle.pas:21](../../../src/Model/Pdf4D.Model.Rectangle.pas#L21)

Returns US Letter, 612 by 792 points with its lower left corner at the origin: the default media box of a page.

#### TPdfRectangle.FromCosArray

```delphi
class function FromCosArray(const Value: TCosArray): TPdfRectangle; static;
```

[Pdf4D.Model.Rectangle.pas:25](../../../src/Model/Pdf4D.Model.Rectangle.pas#L25)

Returns the rectangle of a PDF array, as the `PDRectangle(COSArray)` constructor of PDFBox does. Missing values are 0, extra values are ignored, a value beyond the `Integer` range is replaced by the limit, and the corners are put in order so that the lower left one comes first.

#### TPdfRectangle.ClipTo

```delphi
function ClipTo(const Bounds: TPdfRectangle): TPdfRectangle;
```

[Pdf4D.Model.Rectangle.pas:29](../../../src/Model/Pdf4D.Model.Rectangle.pas#L29)

Returns the intersection of this rectangle with `Bounds`, as `PDPage.clipToMediaBox` of PDFBox does. A rectangle that does not overlap `Bounds` gives a result whose upper right corner lies before its lower left one.

#### TPdfRectangle.Width

```delphi
function Width: Single;
```

[Pdf4D.Model.Rectangle.pas:31](../../../src/Model/Pdf4D.Model.Rectangle.pas#L31)

Returns `UpperRightX - LowerLeftX`, in points.

#### TPdfRectangle.Height

```delphi
function Height: Single;
```

[Pdf4D.Model.Rectangle.pas:32](../../../src/Model/Pdf4D.Model.Rectangle.pas#L32)

Returns `UpperRightY - LowerLeftY`, in points.
