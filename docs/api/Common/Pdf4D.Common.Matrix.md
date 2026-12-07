# Pdf4D.Common.Matrix

Source: [src/Common/Pdf4D.Common.Matrix.pas](../../../src/Common/Pdf4D.Common.Matrix.pas) · Package: `Pdf4D`

Holds `TPdfMatrix`, the affine transform of PDF, and `TPdfVector`, a 2D vector, as ports of `Matrix` and `Vector` of PDFBox. A user meets them in page transforms and text positions, and needs them to convert between PDF user space and device or text space.

## Types

| Type | Kind |
|---|---|
| [TPdfVector](#tpdfvector) | record |
| [TPdfMatrix](#tpdfmatrix) | record |

## TPdfVector

`record` · [Pdf4D.Common.Matrix.pas:19](../../../src/Common/Pdf4D.Common.Matrix.pas#L19)

```delphi
TPdfVector = record
```

A 2D vector of two `Single` values, a port of `Vector` of PDFBox. It is a value record without ownership.

### Fields

#### TPdfVector.X

```delphi
X: Single;
```

[Pdf4D.Common.Matrix.pas:20](../../../src/Common/Pdf4D.Common.Matrix.pas#L20)

The horizontal component.

#### TPdfVector.Y

```delphi
Y: Single;
```

[Pdf4D.Common.Matrix.pas:21](../../../src/Common/Pdf4D.Common.Matrix.pas#L21)

The vertical component.

### Methods

#### TPdfVector.Create

```delphi
class function Create(const X, Y: Single): TPdfVector; static;
```

[Pdf4D.Common.Matrix.pas:23](../../../src/Common/Pdf4D.Common.Matrix.pas#L23)

Returns a vector with the components `X` and `Y`.

#### TPdfVector.Scale

```delphi
function Scale(const S: Single): TPdfVector;
```

[Pdf4D.Common.Matrix.pas:25](../../../src/Common/Pdf4D.Common.Matrix.pas#L25)

Returns the vector with both components multiplied by `S`. A floating point overflow raises `EPdfParseException`.

## TPdfMatrix

`record` · [Pdf4D.Common.Matrix.pas:30](../../../src/Common/Pdf4D.Common.Matrix.pas#L30)

```delphi
TPdfMatrix = record
```

An affine 3x3 matrix in the layout of PDFBox: `[a b 0; c d 0; e f 1]`, kept as nine `Single` values row by row. It is a value record, so a copy shares nothing; `Default(TPdfMatrix)` is all zeros, not the identity.

### Methods

#### TPdfMatrix.Create

```delphi
class function Create(const A, B, C, D, E, F: Single): TPdfMatrix; static;
```

[Pdf4D.Common.Matrix.pas:41](../../../src/Common/Pdf4D.Common.Matrix.pas#L41)

Returns the matrix `[A B 0; C D 0; E F 1]`, in the order of the six operands of the `cm` operator.

#### TPdfMatrix.Identity

```delphi
class function Identity: TPdfMatrix; static;
```

[Pdf4D.Common.Matrix.pas:42](../../../src/Common/Pdf4D.Common.Matrix.pas#L42)

Returns the identity matrix.

#### TPdfMatrix.FromCosArray

```delphi
class function FromCosArray(const Value: TCosArray): TPdfMatrix; static;
```

[Pdf4D.Common.Matrix.pas:44](../../../src/Common/Pdf4D.Common.Matrix.pas#L44)

Returns the matrix from the first six numbers of a PDF array, as `Matrix.createMatrix` of PDFBox does. A nil array, fewer than six items or an item that is no number gives the identity.

#### TPdfMatrix.GetTranslateInstance

```delphi
class function GetTranslateInstance(const X, Y: Single): TPdfMatrix; static;
```

[Pdf4D.Common.Matrix.pas:45](../../../src/Common/Pdf4D.Common.Matrix.pas#L45)

Returns a matrix that moves a point by `X` and `Y`.

#### TPdfMatrix.GetScaleInstance

```delphi
class function GetScaleInstance(const X, Y: Single): TPdfMatrix; static;
```

[Pdf4D.Common.Matrix.pas:46](../../../src/Common/Pdf4D.Common.Matrix.pas#L46)

Returns a matrix that scales a point by `X` horizontally and `Y` vertically.

#### TPdfMatrix.Concatenate

```delphi
class function Concatenate(const A, B: TPdfMatrix): TPdfMatrix; static;
```

[Pdf4D.Common.Matrix.pas:48](../../../src/Common/Pdf4D.Common.Matrix.pas#L48)

Returns the product in which a point goes through `B` first and then through `A`, as `Matrix.concatenate(a, b)` of PDFBox. Raises `EPdfParseException` when a value becomes infinite or NaN.

#### TPdfMatrix.GetValue

```delphi
function GetValue(const Row, Column: Integer): Single;
```

[Pdf4D.Common.Matrix.pas:51](../../../src/Common/Pdf4D.Common.Matrix.pas#L51)

Returns the value at `Row` and `Column`, both 0-based from 0 to 2. A position outside the matrix raises `EArgumentOutOfRangeException`.

#### TPdfMatrix.SetValue

```delphi
procedure SetValue(const Row, Column: Integer; const Value: Single);
```

[Pdf4D.Common.Matrix.pas:52](../../../src/Common/Pdf4D.Common.Matrix.pas#L52)

Sets the value at `Row` and `Column`, both 0-based from 0 to 2. A position outside the matrix raises `EArgumentOutOfRangeException`.

#### TPdfMatrix.IsEqual

```delphi
function IsEqual(const Other: TPdfMatrix): Boolean;
```

[Pdf4D.Common.Matrix.pas:53](../../../src/Common/Pdf4D.Common.Matrix.pas#L53)

Returns True when all nine values are equal to those of `Other`.

#### TPdfMatrix.Multiply

```delphi
function Multiply(const Other: TPdfMatrix): TPdfMatrix;
```

[Pdf4D.Common.Matrix.pas:57](../../../src/Common/Pdf4D.Common.Matrix.pas#L57)

Returns the product of this matrix and `Other`, in which a point goes through this matrix first and then through `Other`. Raises `EPdfParseException` when a value becomes infinite or NaN.

#### TPdfMatrix.ConcatenateWith

```delphi
procedure ConcatenateWith(const Other: TPdfMatrix);
```

[Pdf4D.Common.Matrix.pas:60](../../../src/Common/Pdf4D.Common.Matrix.pas#L60)

Replaces this matrix with `Other` times this matrix, so a point goes through `Other` first and then through the old matrix, as the `cm` operator does with the current transformation matrix. Raises `EPdfParseException` when a value becomes infinite or NaN; the matrix is then unchanged.

#### TPdfMatrix.Translate

```delphi
procedure Translate(const Tx, Ty: Single);
```

[Pdf4D.Common.Matrix.pas:61](../../../src/Common/Pdf4D.Common.Matrix.pas#L61)

Applies a translation by `Tx` and `Ty` in front of this matrix, so a point is moved first and then goes through the old matrix. Raises `EPdfParseException` when a value becomes infinite or NaN; the matrix is then unchanged.

#### TPdfMatrix.Scale

```delphi
procedure Scale(const Sx, Sy: Single);
```

[Pdf4D.Common.Matrix.pas:62](../../../src/Common/Pdf4D.Common.Matrix.pas#L62)

Applies a scale by `Sx` and `Sy` in front of this matrix, so a point is scaled first and then goes through the old matrix. Raises `EPdfParseException` when a value becomes infinite or NaN; the matrix is then unchanged.

#### TPdfMatrix.TryScaleWidthToTextSpace

```delphi
function TryScaleWidthToTextSpace(const Width: Single; out Scaled: Single): Boolean;
```

[Pdf4D.Common.Matrix.pas:66](../../../src/Common/Pdf4D.Common.Matrix.pas#L66)

Scales the width of a glyph to thousandths of text space with this font matrix: `Width` times 1000 times the horizontal scale, plus the horizontal translation, computed in `Double`. Returns False, with `Scaled` 0, when the result is no finite `Single`.

#### TPdfMatrix.TransformPoint

```delphi
function TransformPoint(const X, Y: Single): TPointF;
```

[Pdf4D.Common.Matrix.pas:68](../../../src/Common/Pdf4D.Common.Matrix.pas#L68)

Returns the point (`X`, `Y`) transformed by this matrix. A floating point overflow raises `EPdfParseException`.

#### TPdfMatrix.Transform

```delphi
function Transform(const V: TPdfVector): TPdfVector;
```

[Pdf4D.Common.Matrix.pas:69](../../../src/Common/Pdf4D.Common.Matrix.pas#L69)

Returns the vector `V` transformed by this matrix, translation included. A floating point overflow raises `EPdfParseException`.

#### TPdfMatrix.ScaleX

```delphi
function ScaleX: Single;
```

[Pdf4D.Common.Matrix.pas:71](../../../src/Common/Pdf4D.Common.Matrix.pas#L71)

The value `a` (row 0, column 0).

#### TPdfMatrix.ScaleY

```delphi
function ScaleY: Single;
```

[Pdf4D.Common.Matrix.pas:72](../../../src/Common/Pdf4D.Common.Matrix.pas#L72)

The value `d` (row 1, column 1).

#### TPdfMatrix.ShearX

```delphi
function ShearX: Single;
```

[Pdf4D.Common.Matrix.pas:73](../../../src/Common/Pdf4D.Common.Matrix.pas#L73)

The value `c` (row 1, column 0).

#### TPdfMatrix.ShearY

```delphi
function ShearY: Single;
```

[Pdf4D.Common.Matrix.pas:74](../../../src/Common/Pdf4D.Common.Matrix.pas#L74)

The value `b` (row 0, column 1).

#### TPdfMatrix.TranslateX

```delphi
function TranslateX: Single;
```

[Pdf4D.Common.Matrix.pas:75](../../../src/Common/Pdf4D.Common.Matrix.pas#L75)

The value `e` (row 2, column 0), the horizontal translation.

#### TPdfMatrix.TranslateY

```delphi
function TranslateY: Single;
```

[Pdf4D.Common.Matrix.pas:76](../../../src/Common/Pdf4D.Common.Matrix.pas#L76)

The value `f` (row 2, column 1), the vertical translation.

#### TPdfMatrix.ScalingFactorX

```delphi
function ScalingFactorX: Single;
```

[Pdf4D.Common.Matrix.pas:77](../../../src/Common/Pdf4D.Common.Matrix.pas#L77)

Returns the horizontal scaling factor: the length of (`a`, `b`) when `b` is not positive zero, and `a` itself otherwise (which can be negative). Follows `Matrix.getScalingFactorX` of PDFBox.

#### TPdfMatrix.ScalingFactorY

```delphi
function ScalingFactorY: Single;
```

[Pdf4D.Common.Matrix.pas:78](../../../src/Common/Pdf4D.Common.Matrix.pas#L78)

Returns the vertical scaling factor: the length of (`c`, `d`) when `c` is not positive zero, and `d` itself otherwise (which can be negative). Follows `Matrix.getScalingFactorY` of PDFBox.
