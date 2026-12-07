# Pdf4D.Api.TextLayout.Interfaces

Source: [src/Api/Pdf4D.Api.TextLayout.Interfaces.pas](../../../src/Api/Pdf4D.Api.TextLayout.Interfaces.pas) · Package: `Pdf4D`

Declares the types for text with positions: `IPdfPositionedText`, `IPdfTextLayout` and the `TPdfTextFragment` record. Use it to find where text lies on a page, for search highlighting, selection or hover.

## Types

| Type | Kind |
|---|---|
| [TPdfQuad](#tpdfquad) | alias |
| [TPdfTextLayoutOptions](#tpdftextlayoutoptions) | alias |
| [TPdfTextFragment](#tpdftextfragment) | record |
| [IPdfPositionedText](#ipdfpositionedtext) | interface |
| [IPdfTextLayout](#ipdftextlayout) | interface |

## TPdfQuad

`alias` · [Pdf4D.Api.TextLayout.Interfaces.pas:13](../../../src/Api/Pdf4D.Api.TextLayout.Interfaces.pas#L13)

```delphi
TPdfQuad = Pdf4D.Common.Quad.TPdfQuad;
```

Alias of `Pdf4D.Common.Quad.TPdfQuad`: four corners in PDF user space, counterclockwise from the start of the baseline (start-bottom, end-bottom, end-top, start-top). Unlike a rectangle it follows rotated and mirrored text.

## TPdfTextLayoutOptions

`alias` · [Pdf4D.Api.TextLayout.Interfaces.pas:14](../../../src/Api/Pdf4D.Api.TextLayout.Interfaces.pas#L14)

```delphi
TPdfTextLayoutOptions = Pdf4D.Text.Layout.TPdfLayoutOptions;
```

Alias of `Pdf4D.Text.Layout.TPdfLayoutOptions`, the settings of `IPdfPage.TextLayout`. `SegmentGapFactor` (default 2.0) ends a segment at a gap wider than that many space widths; `BreakAfterColon` (default True) ends a segment after a word that ends on a colon. Start from `Default`.

## TPdfTextFragment

`record` · [Pdf4D.Api.TextLayout.Interfaces.pas:18](../../../src/Api/Pdf4D.Api.TextLayout.Interfaces.pas#L18)

```delphi
TPdfTextFragment = record
```

A piece of text with its place on a page: a word, segment or line of a layout, or a result of `Locate`. Coordinates are in PDF user space, absolute (the lower left corner of the crop box is added) and not rotated by `/Rotate`.

### Fields

#### TPdfTextFragment.PageIndex

```delphi
PageIndex: Integer;
```

[Pdf4D.Api.TextLayout.Interfaces.pas:19](../../../src/Api/Pdf4D.Api.TextLayout.Interfaces.pas#L19)

The 0-based index of the page that holds the fragment.

#### TPdfTextFragment.Text

```delphi
Text: string;
```

[Pdf4D.Api.TextLayout.Interfaces.pas:20](../../../src/Api/Pdf4D.Api.TextLayout.Interfaces.pas#L20)

The text of the fragment.

#### TPdfTextFragment.Quads

```delphi
Quads: TArray<TPdfQuad>;
```

[Pdf4D.Api.TextLayout.Interfaces.pas:21](../../../src/Api/Pdf4D.Api.TextLayout.Interfaces.pas#L21)

The places of the fragment on the page in PDF user space. A word, segment or line of a layout has one quad; a `Locate` result has one quad per line.

#### TPdfTextFragment.Start,Length

```delphi
Start, Length: Integer;
```

[Pdf4D.Api.TextLayout.Interfaces.pas:24](../../../src/Api/Pdf4D.Api.TextLayout.Interfaces.pas#L24)

The 1-based start and the length of the fragment in the text it came from, in UTF-16 code units; for a layout fragment that is `IPdfTextLayout.Text`. Both are 0 for a result of `Locate`.

## IPdfPositionedText

`interface` · [Pdf4D.Api.TextLayout.Interfaces.pas:29](../../../src/Api/Pdf4D.Api.TextLayout.Interfaces.pas#L29)

```delphi
IPdfPositionedText = interface
```

The text of a document or a page with the place of every character, from `ExtractTextWithPositions`. The interface is reference counted; the result is a copy that does not depend on the document and stays valid after it is released.

### Methods

#### IPdfPositionedText.Text

```delphi
function Text: string;
```

[Pdf4D.Api.TextLayout.Interfaces.pas:33](../../../src/Api/Pdf4D.Api.TextLayout.Interfaces.pas#L33)

Returns the same text as `ExtractText` gives with the same options.

#### IPdfPositionedText.Locate

```delphi
function Locate(const Start, Length: Integer): TArray<TPdfTextFragment>;
```

[Pdf4D.Api.TextLayout.Interfaces.pas:36](../../../src/Api/Pdf4D.Api.TextLayout.Interfaces.pas#L36)

Returns the places of the characters `Start` to `Start + Length - 1` (1-based), one fragment per page and one quad per line. Raises `EArgumentOutOfRangeException` when `Start` < 1, `Length` < 0 or the range ends after the text.

## IPdfTextLayout

`interface` · [Pdf4D.Api.TextLayout.Interfaces.pas:40](../../../src/Api/Pdf4D.Api.TextLayout.Interfaces.pas#L40)

```delphi
IPdfTextLayout = interface
```

The words, segments and lines of one page in reading order, from `IPdfPage.TextLayout`. A word holds no white space, a segment is a run of words on one line, and a line holds all words of one text line. The layout is a copy and does not depend on the document.

### Methods

#### IPdfTextLayout.PageIndex

```delphi
function PageIndex: Integer;
```

[Pdf4D.Api.TextLayout.Interfaces.pas:43](../../../src/Api/Pdf4D.Api.TextLayout.Interfaces.pas#L43)

Returns the 0-based index of the page of the layout.

#### IPdfTextLayout.Text

```delphi
function Text: string;
```

[Pdf4D.Api.TextLayout.Interfaces.pas:45](../../../src/Api/Pdf4D.Api.TextLayout.Interfaces.pas#L45)

Returns the text of the page, read with `SortByPosition` set, that `Start` and `Length` of the words, segments and lines refer to.

#### IPdfTextLayout.Words

```delphi
function Words: TArray<TPdfTextFragment>;
```

[Pdf4D.Api.TextLayout.Interfaces.pas:46](../../../src/Api/Pdf4D.Api.TextLayout.Interfaces.pas#L46)

Returns a copy of the words of the page in reading order. A word is a run of characters without white space.

#### IPdfTextLayout.Segments

```delphi
function Segments: TArray<TPdfTextFragment>;
```

[Pdf4D.Api.TextLayout.Interfaces.pas:47](../../../src/Api/Pdf4D.Api.TextLayout.Interfaces.pas#L47)

Returns a copy of the segments of the page in reading order. A segment ends at the end of a line, at a gap wider than the segment gap factor allows, and after a word that ends on a colon when `BreakAfterColon` is set.

#### IPdfTextLayout.Lines

```delphi
function Lines: TArray<TPdfTextFragment>;
```

[Pdf4D.Api.TextLayout.Interfaces.pas:48](../../../src/Api/Pdf4D.Api.TextLayout.Interfaces.pas#L48)

Returns a copy of the lines of the page in reading order.

#### IPdfTextLayout.TryFindSegmentAt

```delphi
function TryFindSegmentAt(const Point: TPointF; out Fragment: TPdfTextFragment): Boolean;
```

[Pdf4D.Api.TextLayout.Interfaces.pas:50](../../../src/Api/Pdf4D.Api.TextLayout.Interfaces.pas#L50)

Finds the first segment whose quad contains `Point`, given in PDF user space, edges included. Returns False when no segment contains it; meant for hover.

#### IPdfTextLayout.TryFindWordAt

```delphi
function TryFindWordAt(const Point: TPointF; out Fragment: TPdfTextFragment): Boolean;
```

[Pdf4D.Api.TextLayout.Interfaces.pas:51](../../../src/Api/Pdf4D.Api.TextLayout.Interfaces.pas#L51)

Finds the first word whose quad contains `Point`, given in PDF user space, edges included. Returns False when no word contains it.
