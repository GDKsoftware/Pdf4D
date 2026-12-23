# Pdf4D.Api.Page.Interfaces

Source: [src/Api/Pdf4D.Api.Page.Interfaces.pas](../../../src/Api/Pdf4D.Api.Page.Interfaces.pas) · Package: `Pdf4D`

Declares `IPdfPage` and the link types `TPdfLink` and `TPdfLinkKind`. Use it to read the boxes, text, text layout and links of one page from `IPdfDocument.Page` or `IPdfDocument.Pages`.

## Types

| Type | Kind |
|---|---|
| [TPdfLinkKind](#tpdflinkkind) | enum |
| [TPdfLink](#tpdflink) | record |
| [IPdfPage](#ipdfpage) | interface |

## TPdfLinkKind

`enum` · [Pdf4D.Api.Page.Interfaces.pas:15](../../../src/Api/Pdf4D.Api.Page.Interfaces.pas#L15)

```delphi
TPdfLinkKind = (&GoTo, Uri, Other);
```

What a link does. `GoTo` jumps to a page of the same document, `Uri` opens a URI, and `Other` stands for every other action, such as GoToR, Launch, JavaScript or a named action.

## TPdfLink

`record` · [Pdf4D.Api.Page.Interfaces.pas:18](../../../src/Api/Pdf4D.Api.Page.Interfaces.pas#L18)

```delphi
TPdfLink = record
```

A link annotation of a page with its place and target, as `IPdfPage.Links` returns it. A plain value record that does not depend on the document.

### Fields

#### TPdfLink.PageIndex

```delphi
PageIndex: Integer;
```

[Pdf4D.Api.Page.Interfaces.pas:20](../../../src/Api/Pdf4D.Api.Page.Interfaces.pas#L20)

The 0-based index of the page that holds the link.

#### TPdfLink.Quads

```delphi
Quads: TArray<TPdfQuad>;
```

[Pdf4D.Api.Page.Interfaces.pas:23](../../../src/Api/Pdf4D.Api.Page.Interfaces.pas#L23)

The areas of the link in PDF user space, like the quads of the text layout: from `/QuadPoints` when they are valid, else one quad from `/Rect`. Each quad starts at the bottom left corner. A link has at most 1,024 quads and the links of a page that have more than one quad at most 100,000 together; a link over one of these limits gets the quad of its `/Rect`, with a line in the log.

#### TPdfLink.Kind

```delphi
Kind: TPdfLinkKind;
```

[Pdf4D.Api.Page.Interfaces.pas:24](../../../src/Api/Pdf4D.Api.Page.Interfaces.pas#L24)

What the link does: jump to a page, open a URI, or another action.

#### TPdfLink.TargetPageIndex

```delphi
TargetPageIndex: Integer;
```

[Pdf4D.Api.Page.Interfaces.pas:26](../../../src/Api/Pdf4D.Api.Page.Interfaces.pas#L26)

The 0-based index of the page that the link jumps to. Only meaningful when `Kind` is `GoTo`.

#### TPdfLink.Uri

```delphi
Uri: string;
```

[Pdf4D.Api.Page.Interfaces.pas:28](../../../src/Api/Pdf4D.Api.Page.Interfaces.pas#L28)

The URI that the link opens. Only meaningful when `Kind` is `Uri`.

## IPdfPage

`interface` · [Pdf4D.Api.Page.Interfaces.pas:32](../../../src/Api/Pdf4D.Api.Page.Interfaces.pas#L32)

```delphi
IPdfPage = interface
```

A page of a document, from `IPdfDocument.Page` or `IPdfDocument.Pages`. The interface is reference counted and keeps its document alive. `Page` and `Pages` create a new object on every call.

### Methods

#### IPdfPage.Index

```delphi
function Index: Integer;
```

[Pdf4D.Api.Page.Interfaces.pas:36](../../../src/Api/Pdf4D.Api.Page.Interfaces.pas#L36)

Returns the 0-based position of the page in the page tree.

#### IPdfPage.Label_

```delphi
function Label_: string;
```

[Pdf4D.Api.Page.Interfaces.pas:38](../../../src/Api/Pdf4D.Api.Page.Interfaces.pas#L38)

Returns the page label, such as `1`, `iv` or `A-3`. Returns an empty string when the document has no `/PageLabels` or the label cannot be made.

#### IPdfPage.MediaBox

```delphi
function MediaBox: TPdfRectangle;
```

[Pdf4D.Api.Page.Interfaces.pas:40](../../../src/Api/Pdf4D.Api.Page.Interfaces.pas#L40)

Returns the media box in PDF user space, inherited from the page tree. Returns US Letter when no page in the tree states one.

#### IPdfPage.CropBox

```delphi
function CropBox: TPdfRectangle;
```

[Pdf4D.Api.Page.Interfaces.pas:41](../../../src/Api/Pdf4D.Api.Page.Interfaces.pas#L41)

Returns the crop box, inherited and clipped to the media box. Returns the media box when there is none.

#### IPdfPage.BleedBox

```delphi
function BleedBox: TPdfRectangle;
```

[Pdf4D.Api.Page.Interfaces.pas:42](../../../src/Api/Pdf4D.Api.Page.Interfaces.pas#L42)

Returns the bleed box of the page itself, not inherited, clipped to the media box. Returns the crop box when there is none.

#### IPdfPage.TrimBox

```delphi
function TrimBox: TPdfRectangle;
```

[Pdf4D.Api.Page.Interfaces.pas:43](../../../src/Api/Pdf4D.Api.Page.Interfaces.pas#L43)

Returns the trim box of the page itself, not inherited, clipped to the media box. Returns the crop box when there is none.

#### IPdfPage.ArtBox

```delphi
function ArtBox: TPdfRectangle;
```

[Pdf4D.Api.Page.Interfaces.pas:44](../../../src/Api/Pdf4D.Api.Page.Interfaces.pas#L44)

Returns the art box of the page itself, not inherited, clipped to the media box. Returns the crop box when there is none.

#### IPdfPage.Rotation

```delphi
function Rotation: Integer;
```

[Pdf4D.Api.Page.Interfaces.pas:45](../../../src/Api/Pdf4D.Api.Page.Interfaces.pas#L45)

Returns the inherited `/Rotate` of the page in degrees: 0, 90, 180 or 270. An angle that is no multiple of 90 gives 0, as in PDFBox.

#### IPdfPage.ExtractText

```delphi
function ExtractText: string;
```

[Pdf4D.Api.Page.Interfaces.pas:48](../../../src/Api/Pdf4D.Api.Page.Interfaces.pas#L48)

Returns the text of this page only, extracted with `TPdfTextOptions.Default`. Raises like `IPdfDocument.ExtractText` and, like it, does not check the permissions.

#### IPdfPage.ExtractTextWithPositions

```delphi
function ExtractTextWithPositions: IPdfPositionedText;
```

[Pdf4D.Api.Page.Interfaces.pas:50](../../../src/Api/Pdf4D.Api.Page.Interfaces.pas#L50)

Returns the text of this page with the place of every character, extracted with `TPdfTextOptions.Default`. The result is a copy that stays valid after the document is released.

#### IPdfPage.TextLayout

```delphi
function TextLayout: IPdfTextLayout; overload;
function TextLayout(const Options: TPdfTextLayoutOptions): IPdfTextLayout; overload;
```

[Pdf4D.Api.Page.Interfaces.pas:52](../../../src/Api/Pdf4D.Api.Page.Interfaces.pas#L52), [Pdf4D.Api.Page.Interfaces.pas:53](../../../src/Api/Pdf4D.Api.Page.Interfaces.pas#L53)

Returns the words, segments and lines of this page, with `TPdfTextLayoutOptions.Default` when no options are given. The text is read with `SortByPosition` set, whatever the order in the file. Raises `EArgumentOutOfRangeException` for a negative or NaN `SegmentGapFactor`.

#### IPdfPage.Links

```delphi
function Links: TArray<TPdfLink>;
```

[Pdf4D.Api.Page.Interfaces.pas:56](../../../src/Api/Pdf4D.Api.Page.Interfaces.pas#L56)

Returns the links of this page in the order of `/Annots`. A broken link (no `/Rect`, no action, or a destination that is no page of the document) is skipped with a line in the log; returns an empty array when the page has no links.

#### IPdfPage.CosObject

```delphi
function CosObject: TCosDictionary;
```

[Pdf4D.Api.Page.Interfaces.pas:60](../../../src/Api/Pdf4D.Api.Page.Interfaces.pas#L60)

Returns the page dictionary of the inner layer. The document owns it; it stays valid only while an interface of the same document is alive.
