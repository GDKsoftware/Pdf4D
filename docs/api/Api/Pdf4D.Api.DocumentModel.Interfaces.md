# Pdf4D.Api.DocumentModel.Interfaces

Source: [src/Api/Pdf4D.Api.DocumentModel.Interfaces.pas](../../../src/Api/Pdf4D.Api.DocumentModel.Interfaces.pas) · Package: `Pdf4D`

Declares `IPdfDocumentModel` and `IPdfPageModel`, which give access to the model layer behind a document or a page. You need it only for code that goes beyond the public interfaces, such as the renderer or image extraction.

## Types

| Type | Kind |
|---|---|
| [IPdfDocumentModel](#ipdfdocumentmodel) | interface |
| [IPdfPageModel](#ipdfpagemodel) | interface |

## IPdfDocumentModel

`interface` · [Pdf4D.Api.DocumentModel.Interfaces.pas:16](../../../src/Api/Pdf4D.Api.DocumentModel.Interfaces.pas#L16)

```delphi
IPdfDocumentModel = interface
```

Gives the model-layer document behind an `IPdfDocument`. A document implements it next to `IPdfDocument`; ask for it with `Supports`. It is reference counted like the document.

### Methods

#### IPdfDocumentModel.ModelDocument

```delphi
function ModelDocument: TPDDocument;
```

[Pdf4D.Api.DocumentModel.Interfaces.pas:19](../../../src/Api/Pdf4D.Api.DocumentModel.Interfaces.pas#L19)

Returns the document of the model layer. It is valid as long as the `IPdfDocument`, or a page of it, is alive; do not free it.

#### IPdfDocumentModel.ExtractPositioned

```delphi
function ExtractPositioned(const Options: TPdfTextOptions): TPdfPositionedText;
```

[Pdf4D.Api.DocumentModel.Interfaces.pas:22](../../../src/Api/Pdf4D.Api.DocumentModel.Interfaces.pas#L22)

Returns the positioned text of the pages that `Options` selects, as `ExtractTextWithPositions` reads it, but as the text layer object itself with glyphs, fonts and paragraph starts. The caller owns the result and must free it.

## IPdfPageModel

`interface` · [Pdf4D.Api.DocumentModel.Interfaces.pas:27](../../../src/Api/Pdf4D.Api.DocumentModel.Interfaces.pas#L27)

```delphi
IPdfPageModel = interface
```

Gives the model-layer page behind an `IPdfPage`. A page implements it next to `IPdfPage`; ask for it with `Supports`.

### Methods

#### IPdfPageModel.ModelPage

```delphi
function ModelPage: TPDPage;
```

[Pdf4D.Api.DocumentModel.Interfaces.pas:30](../../../src/Api/Pdf4D.Api.DocumentModel.Interfaces.pas#L30)

Returns the page of the model layer. It is valid as long as the `IPdfPage` is alive; do not free it.
