# Pdf4D.Api.TextLayout

Source: [src/Api/Pdf4D.Api.TextLayout.pas](../../../src/Api/Pdf4D.Api.TextLayout.pas) · Package: `Pdf4D`

Holds the implementations of `IPdfPositionedText` and `IPdfTextLayout`. Library users work with the interfaces and do not need this unit directly.

## Types

| Type | Kind |
|---|---|
| [TPdfPositionedTextResult](#tpdfpositionedtextresult) | class |
| [TPdfTextLayout](#tpdftextlayout) | class |

## TPdfPositionedTextResult

`class` · [Pdf4D.Api.TextLayout.pas:17](../../../src/Api/Pdf4D.Api.TextLayout.pas#L17)

```delphi
TPdfPositionedTextResult = class(TInterfacedObject, IPdfPositionedText)
```

Implements `IPdfPositionedText`. It owns the positioned text of the text layer, a copy of what was read that keeps no reference to the document.

### Constructors

#### TPdfPositionedTextResult.Create

```delphi
constructor Create(const Positioned: TPdfPositionedText);
```

[Pdf4D.Api.TextLayout.pas:23](../../../src/Api/Pdf4D.Api.TextLayout.pas#L23)

Creates the result and takes ownership of `Positioned`, which is freed with the object.

### Destructors

#### TPdfPositionedTextResult.Destroy

```delphi
destructor Destroy; override;
```

[Pdf4D.Api.TextLayout.pas:24](../../../src/Api/Pdf4D.Api.TextLayout.pas#L24)

Frees the positioned text that the object owns.

### Methods

#### TPdfPositionedTextResult.Text

```delphi
function Text: string;
```

[Pdf4D.Api.TextLayout.pas:26](../../../src/Api/Pdf4D.Api.TextLayout.pas#L26)

Returns the extracted text.

#### TPdfPositionedTextResult.Locate

```delphi
function Locate(const Start, Length: Integer): TArray<TPdfTextFragment>;
```

[Pdf4D.Api.TextLayout.pas:27](../../../src/Api/Pdf4D.Api.TextLayout.pas#L27)

Returns the places of the characters `Start` to `Start + Length - 1` (1-based) as fragments, with `Start` and `Length` of each fragment set to 0. Raises `EArgumentOutOfRangeException` for a range outside the text.

## TPdfTextLayout

`class` · [Pdf4D.Api.TextLayout.pas:30](../../../src/Api/Pdf4D.Api.TextLayout.pas#L30)

```delphi
TPdfTextLayout = class(TInterfacedObject, IPdfTextLayout)
```

Implements `IPdfTextLayout` for one page. It holds its own copy of the words, segments and lines and does not depend on the document.

### Constructors

#### TPdfTextLayout.Create

```delphi
constructor Create(const Layout: TPdfPageLayout; const Text: string);
```

[Pdf4D.Api.TextLayout.pas:45](../../../src/Api/Pdf4D.Api.TextLayout.pas#L45)

Creates the layout from a page layout of the text layer and the text that its ranges refer to.

### Methods

#### TPdfTextLayout.IsInsideQuad

```delphi
class function IsInsideQuad(const Point: TPointF; const Quad: TPdfQuad): Boolean; static;
```

[Pdf4D.Api.TextLayout.pas:48](../../../src/Api/Pdf4D.Api.TextLayout.pas#L48)

True when `Point` lies inside `Quad`, edges included. A quad that is not finite or has no area contains no point.

#### TPdfTextLayout.PageIndex

```delphi
function PageIndex: Integer;
```

[Pdf4D.Api.TextLayout.pas:50](../../../src/Api/Pdf4D.Api.TextLayout.pas#L50)

Returns the 0-based index of the page of the layout.

#### TPdfTextLayout.Text

```delphi
function Text: string;
```

[Pdf4D.Api.TextLayout.pas:51](../../../src/Api/Pdf4D.Api.TextLayout.pas#L51)

Returns the page text that the ranges of the fragments refer to.

#### TPdfTextLayout.Words

```delphi
function Words: TArray<TPdfTextFragment>;
```

[Pdf4D.Api.TextLayout.pas:52](../../../src/Api/Pdf4D.Api.TextLayout.pas#L52)

Returns a deep copy of the words, quads included, so the caller cannot change the layout.

#### TPdfTextLayout.Segments

```delphi
function Segments: TArray<TPdfTextFragment>;
```

[Pdf4D.Api.TextLayout.pas:53](../../../src/Api/Pdf4D.Api.TextLayout.pas#L53)

Returns a deep copy of the segments, quads included.

#### TPdfTextLayout.Lines

```delphi
function Lines: TArray<TPdfTextFragment>;
```

[Pdf4D.Api.TextLayout.pas:54](../../../src/Api/Pdf4D.Api.TextLayout.pas#L54)

Returns a deep copy of the lines, quads included.

#### TPdfTextLayout.TryFindSegmentAt

```delphi
function TryFindSegmentAt(const Point: TPointF; out Fragment: TPdfTextFragment): Boolean;
```

[Pdf4D.Api.TextLayout.pas:55](../../../src/Api/Pdf4D.Api.TextLayout.pas#L55)

Finds the first segment with a quad that contains `Point` and returns a copy of it. Returns False and a default fragment when there is none.

#### TPdfTextLayout.TryFindWordAt

```delphi
function TryFindWordAt(const Point: TPointF; out Fragment: TPdfTextFragment): Boolean;
```

[Pdf4D.Api.TextLayout.pas:56](../../../src/Api/Pdf4D.Api.TextLayout.pas#L56)

Finds the first word with a quad that contains `Point` and returns a copy of it. Returns False and a default fragment when there is none.
