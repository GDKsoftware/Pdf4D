# Pdf4D.Common.Quad

Source: [src/Common/Pdf4D.Common.Quad.pas](../../../src/Common/Pdf4D.Common.Quad.pas) · Package: `Pdf4D`

Holds `TPdfQuad`, the four corners of a piece of text in PDF user space. A user meets it in the text layout and search results of the API (`Pdf4D.Api.TextLayout.Interfaces` also exposes it under the same name) and needs it to mark or hit-test words.

## Types

| Type | Kind |
|---|---|
| [TPdfQuad](#tpdfquad) | record |

## TPdfQuad

`record` · [Pdf4D.Common.Quad.pas:15](../../../src/Common/Pdf4D.Common.Quad.pas#L15)

```delphi
TPdfQuad = record
```

Four corners in PDF user space, counterclockwise from the start of the baseline. Unlike a rectangle it follows rotated and mirrored text. It is a value record without ownership.

### Fields

#### TPdfQuad.P1,P2,P3,P4

```delphi
P1, P2, P3, P4: TPointF;
```

[Pdf4D.Common.Quad.pas:30](../../../src/Common/Pdf4D.Common.Quad.pas#L30)

The corners in PDF user space: `P1` is start-bottom, `P2` end-bottom, `P3` end-top and `P4` start-top. `P1` to `P2` is the baseline.

### Methods

#### TPdfQuad.Create

```delphi
class function Create(const P1, P2, P3, P4: TPointF): TPdfQuad; static;
```

[Pdf4D.Common.Quad.pas:32](../../../src/Common/Pdf4D.Common.Quad.pas#L32)

Returns a quad with the corners `P1` to `P4`.

#### TPdfQuad.Bounds

```delphi
function Bounds: TRectF;
```

[Pdf4D.Common.Quad.pas:35](../../../src/Common/Pdf4D.Common.Quad.pas#L35)

Returns the axis-aligned rectangle around the four corners, with `Left <= Right` and `Top <= Bottom`, where `Top` holds the smallest y. In PDF user space that is the lower edge.

#### TPdfQuad.IsFinite

```delphi
function IsFinite: Boolean;
```

[Pdf4D.Common.Quad.pas:36](../../../src/Common/Pdf4D.Common.Quad.pas#L36)

Returns True when no coordinate of the four corners is NaN or infinite.

#### TPdfQuad.BaselineLength

```delphi
function BaselineLength: Single;
```

[Pdf4D.Common.Quad.pas:38](../../../src/Common/Pdf4D.Common.Quad.pas#L38)

Returns the length of the baseline from `P1` to `P2`, in user space units. Returns 0 when the length is not finite.

#### TPdfQuad.GapBefore

```delphi
function GapBefore(const Other: TPdfQuad): Single;
```

[Pdf4D.Common.Quad.pas:41](../../../src/Common/Pdf4D.Common.Quad.pas#L41)

Returns how far `Other` lies before this quad along its baseline: the distance from the end of `Other` to the start of this quad. It is positive when `Other` lies wholly before, zero or negative when they touch or overlap, and 0 without a usable baseline or for a result that is not finite.

#### TPdfQuad.Extend

```delphi
function Extend(const Other: TPdfQuad): TPdfQuad;
```

[Pdf4D.Common.Quad.pas:45](../../../src/Common/Pdf4D.Common.Quad.pas#L45)

Returns the union of two quads of the same line, in whatever order they lie: along the baseline from the earliest start to the latest end, and across it from the lowest bottom to the highest top of both. Returns this quad unchanged when the result is not finite.
