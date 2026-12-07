# Pdf4D.Viewer.ViewTransform

Source: [src/Viewer/Pdf4D.Viewer.ViewTransform.pas](../../../src/Viewer/Pdf4D.Viewer.ViewTransform.pas) · Package: `Pdf4D.Viewer`

Holds the transform between PDF user space and the screen pixels of one page. Views and their controllers use it to place selections, overlays, links and mouse positions exactly on what the renderer draws.

## Types

| Type | Kind |
|---|---|
| [TPdfViewTransform](#tpdfviewtransform) | record |

## TPdfViewTransform

`record` · [Pdf4D.Viewer.ViewTransform.pas:18](../../../src/Viewer/Pdf4D.Viewer.ViewTransform.pas#L18)

```delphi
TPdfViewTransform = record
```

The transform from PDF user space to the pixels of one page on the screen, for a given zoom, view rotation and screen resolution. It wraps the page transform of the renderer for the same scale and rotation, so what the viewer computes lies exactly on what the renderer draws. A value type, made with `Create`.

### Methods

#### TPdfViewTransform.ValidateArguments

```delphi
class procedure ValidateArguments(const ViewRotation: Integer; const Zoom, PixelsPerInch: Single); static;
```

[Pdf4D.Viewer.ViewTransform.pas:28](../../../src/Viewer/Pdf4D.Viewer.ViewTransform.pas#L28)

Runs the checks of `Create` without making a transform. Raises `EArgumentException` when `ViewRotation` is not 0, 90, 180 or 270, or when `Zoom` or `PixelsPerInch` is not a finite number above zero.

#### TPdfViewTransform.Create

```delphi
class function Create(const Page: TPdfPageInfo; const ViewRotation: Integer; const Zoom, PixelsPerInch: Single): TPdfViewTransform; static;
```

[Pdf4D.Viewer.ViewTransform.pas:30](../../../src/Viewer/Pdf4D.Viewer.ViewTransform.pas#L30)

Returns the transform of `Page` at `Zoom` and `PixelsPerInch`, turned by `ViewRotation` on top of the page's own rotation. Raises `EArgumentException` for a rotation that is not 0, 90, 180 or 270, or a zoom or resolution that is not above zero.

#### TPdfViewTransform.Scale

```delphi
function Scale: Single;
```

[Pdf4D.Viewer.ViewTransform.pas:33](../../../src/Viewer/Pdf4D.Viewer.ViewTransform.pas#L33)

Returns the render scale, `Zoom * PixelsPerInch / 72`: pixels per point.

#### TPdfViewTransform.ViewRotation

```delphi
function ViewRotation: Integer;
```

[Pdf4D.Viewer.ViewTransform.pas:35](../../../src/Viewer/Pdf4D.Viewer.ViewTransform.pas#L35)

Returns the view rotation in degrees, which the renderer takes as its `ExtraRotation`.

#### TPdfViewTransform.Size

```delphi
function Size: TSize;
```

[Pdf4D.Viewer.ViewTransform.pas:37](../../../src/Viewer/Pdf4D.Viewer.ViewTransform.pas#L37)

Returns the size of the whole page in pixels at this scale and rotation.

#### TPdfViewTransform.PageToView

```delphi
function PageToView(const Point: TPointF): TPointF;
```

[Pdf4D.Viewer.ViewTransform.pas:39](../../../src/Viewer/Pdf4D.Viewer.ViewTransform.pas#L39)

Converts a point in PDF user space to view pixels of this page, with the origin at the top left. A point far outside the page is clamped to plus or minus 4.0E9 pixels; NaN stays NaN.

#### TPdfViewTransform.ViewToPage

```delphi
function ViewToPage(const Point: TPointF): TPointF;
```

[Pdf4D.Viewer.ViewTransform.pas:40](../../../src/Viewer/Pdf4D.Viewer.ViewTransform.pas#L40)

Converts a point in view pixels of this page (origin at the top left) back to PDF user space.

#### TPdfViewTransform.QuadToView

```delphi
function QuadToView(const Quad: TPdfQuad): TArray<TPointF>;
```

[Pdf4D.Viewer.ViewTransform.pas:42](../../../src/Viewer/Pdf4D.Viewer.ViewTransform.pas#L42)

Returns the four corners of `Quad` in view pixels, in the order `P1` to `P4`.
