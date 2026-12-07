# Pdf4D.Api.Page

Source: [src/Api/Pdf4D.Api.Page.pas](../../../src/Api/Pdf4D.Api.Page.pas) · Package: `Pdf4D`

Holds `TPdfPage`, the implementation of `IPdfPage` and `IPdfPageModel` over the page model. Library users work with `IPdfPage` and do not need this unit directly.

## Types

| Type | Kind |
|---|---|
| [TPdfPage](#tpdfpage) | class |

## TPdfPage

`class` · [Pdf4D.Api.Page.pas:18](../../../src/Api/Pdf4D.Api.Page.pas#L18)

```delphi
TPdfPage = class(TInterfacedObject, IPdfPage, IPdfPageModel)
```

Implements `IPdfPage` and `IPdfPageModel` for one page. It holds the document handle, which keeps the document alive, and does not own the model page. `IPdfDocument.Page` and `IPdfDocument.Pages` create it.

### Constructors

#### TPdfPage.Create

```delphi
constructor Create(const Handle: IPdfDocumentHandle; const Page: TPDPage; const Index: Integer);
```

[Pdf4D.Api.Page.pas:27](../../../src/Api/Pdf4D.Api.Page.pas#L27)

Creates the API object for `Page` at the 0-based position `Index` and keeps a reference to `Handle`. The document keeps owning the model page.

### Methods

#### TPdfPage.Index

```delphi
function Index: Integer;
```

[Pdf4D.Api.Page.pas:29](../../../src/Api/Pdf4D.Api.Page.pas#L29)

Returns the 0-based position of the page in the page tree, as given to the constructor.

#### TPdfPage.Label_

```delphi
function Label_: string;
```

[Pdf4D.Api.Page.pas:30](../../../src/Api/Pdf4D.Api.Page.pas#L30)

Returns the page label from the document handle, or an empty string when there is none.

#### TPdfPage.MediaBox

```delphi
function MediaBox: TPdfRectangle;
```

[Pdf4D.Api.Page.pas:31](../../../src/Api/Pdf4D.Api.Page.pas#L31)

Returns the media box of the model page, inherited, US Letter when there is none.

#### TPdfPage.CropBox

```delphi
function CropBox: TPdfRectangle;
```

[Pdf4D.Api.Page.pas:32](../../../src/Api/Pdf4D.Api.Page.pas#L32)

Returns the crop box, clipped to the media box, or the media box when there is none.

#### TPdfPage.BleedBox

```delphi
function BleedBox: TPdfRectangle;
```

[Pdf4D.Api.Page.pas:33](../../../src/Api/Pdf4D.Api.Page.pas#L33)

Returns the bleed box, clipped to the media box, or the crop box when there is none.

#### TPdfPage.TrimBox

```delphi
function TrimBox: TPdfRectangle;
```

[Pdf4D.Api.Page.pas:34](../../../src/Api/Pdf4D.Api.Page.pas#L34)

Returns the trim box, clipped to the media box, or the crop box when there is none.

#### TPdfPage.ArtBox

```delphi
function ArtBox: TPdfRectangle;
```

[Pdf4D.Api.Page.pas:35](../../../src/Api/Pdf4D.Api.Page.pas#L35)

Returns the art box, clipped to the media box, or the crop box when there is none.

#### TPdfPage.Rotation

```delphi
function Rotation: Integer;
```

[Pdf4D.Api.Page.pas:36](../../../src/Api/Pdf4D.Api.Page.pas#L36)

Returns the rotation in degrees: 0, 90, 180 or 270.

#### TPdfPage.ExtractText

```delphi
function ExtractText: string;
```

[Pdf4D.Api.Page.pas:37](../../../src/Api/Pdf4D.Api.Page.pas#L37)

Returns the text of this page, extracted with the default options and `StartPage` and `EndPage` set to this page.

#### TPdfPage.ExtractTextWithPositions

```delphi
function ExtractTextWithPositions: IPdfPositionedText;
```

[Pdf4D.Api.Page.pas:38](../../../src/Api/Pdf4D.Api.Page.pas#L38)

Returns the positioned text of this page, extracted with the default options limited to this page. The result owns a copy of the text and does not depend on the document.

#### TPdfPage.TextLayout

```delphi
function TextLayout: IPdfTextLayout; overload;
function TextLayout(const Options: TPdfTextLayoutOptions): IPdfTextLayout; overload;
```

[Pdf4D.Api.Page.pas:39](../../../src/Api/Pdf4D.Api.Page.pas#L39), [Pdf4D.Api.Page.pas:40](../../../src/Api/Pdf4D.Api.Page.pas#L40)

Builds the words, segments and lines of this page from text extracted with `SortByPosition` set, using `TPdfTextLayoutOptions.Default` when no options are given. Raises `EArgumentOutOfRangeException` for a negative or NaN `SegmentGapFactor`.

#### TPdfPage.Links

```delphi
function Links: TArray<TPdfLink>;
```

[Pdf4D.Api.Page.pas:41](../../../src/Api/Pdf4D.Api.Page.pas#L41)

Returns the links of this page as the document handle reads them. Broken links are skipped and logged.

#### TPdfPage.CosObject

```delphi
function CosObject: TCosDictionary;
```

[Pdf4D.Api.Page.pas:42](../../../src/Api/Pdf4D.Api.Page.pas#L42)

Returns the page dictionary of the inner layer, valid while the document is alive.

#### TPdfPage.ModelPage

```delphi
function ModelPage: TPDPage;
```

[Pdf4D.Api.Page.pas:43](../../../src/Api/Pdf4D.Api.Page.pas#L43)

Returns the page of the model layer, for `IPdfPageModel`. It is valid as long as this page is alive; do not free it.
