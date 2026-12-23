# Pdf4D.Api.DocumentHandle

Source: [src/Api/Pdf4D.Api.DocumentHandle.pas](../../../src/Api/Pdf4D.Api.DocumentHandle.pas) · Package: `Pdf4D`

Holds the document handle that every API object shares to keep a loaded document alive. It is internal plumbing; library users work with `IPdfDocument` and do not need this unit.

## Types

| Type | Kind |
|---|---|
| [IPdfDocumentHandle](#ipdfdocumenthandle) | interface |
| [TPdfDocumentHandle](#tpdfdocumenthandle) | class |

## IPdfDocumentHandle

`interface` · [Pdf4D.Api.DocumentHandle.pas:28](../../../src/Api/Pdf4D.Api.DocumentHandle.pas#L28)

```delphi
IPdfDocumentHandle = interface
```

The shared owner of a loaded document. Every API object (document, page, bookmark, field, signature, attachment) holds a reference, so the document is freed when the last of them is released; the handle never holds an API object, so there is no cycle.

### Methods

#### IPdfDocumentHandle.Document

```delphi
function Document: TPDDocument;
```

[Pdf4D.Api.DocumentHandle.pas:31](../../../src/Api/Pdf4D.Api.DocumentHandle.pas#L31)

Returns the document of the model layer. The handle owns it; do not free it.

#### IPdfDocumentHandle.Log

```delphi
function Log: TPdfLog;
```

[Pdf4D.Api.DocumentHandle.pas:32](../../../src/Api/Pdf4D.Api.DocumentHandle.pas#L32)

Returns the log of the document, where recoverable problems are reported.

#### IPdfDocumentHandle.PageLabel

```delphi
function PageLabel(const Index: Integer): string;
```

[Pdf4D.Api.DocumentHandle.pas:33](../../../src/Api/Pdf4D.Api.DocumentHandle.pas#L33)

Returns the page label of the page at the 0-based `Index`. Returns an empty string when the document has no page labels, the labels cannot be built, or `Index` is outside them.

#### IPdfDocumentHandle.WriteText

```delphi
procedure WriteText(const Writer: TTextWriter; const Options: TPdfTextOptions);
```

[Pdf4D.Api.DocumentHandle.pas:34](../../../src/Api/Pdf4D.Api.DocumentHandle.pas#L34)

Extracts the text of the document with `Options` and writes it to `Writer`. See `IPdfDocument.WriteText` for the exceptions.

#### IPdfDocumentHandle.ExtractPositioned

```delphi
function ExtractPositioned(const Options: TPdfTextOptions): TPdfPositionedText;
```

[Pdf4D.Api.DocumentHandle.pas:36](../../../src/Api/Pdf4D.Api.DocumentHandle.pas#L36)

Extracts the text of the document with the place of every character. The caller owns the result.

#### IPdfDocumentHandle.ReadLinks

```delphi
function ReadLinks(const Page: TPDPage; const PageIndex: Integer): TArray<TPdfLink>;
```

[Pdf4D.Api.DocumentHandle.pas:38](../../../src/Api/Pdf4D.Api.DocumentHandle.pas#L38)

Returns the links of `Page`, whose 0-based position in the page tree is `PageIndex`; see `IPdfPage.Links`. Raises an `EPdfException` descendant for a failure of the input.

## TPdfDocumentHandle

`class` · [Pdf4D.Api.DocumentHandle.pas:42](../../../src/Api/Pdf4D.Api.DocumentHandle.pas#L42)

```delphi
TPdfDocumentHandle = class(TInterfacedObject, IPdfDocumentHandle)
```

Implements `IPdfDocumentHandle`. It owns the model document and, when the document was loaded from a file, the file stream; both are freed with the handle. Page labels are built once, on first use.

### Constructors

#### TPdfDocumentHandle.Create

```delphi
constructor Create(const Document: TPDDocument; const OwnedStream: TStream);
```

[Pdf4D.Api.DocumentHandle.pas:80](../../../src/Api/Pdf4D.Api.DocumentHandle.pas#L80)

Creates the handle and takes ownership of `Document` and `OwnedStream`. `OwnedStream` may be nil, for a stream that the caller owns.

### Destructors

#### TPdfDocumentHandle.Destroy

```delphi
destructor Destroy; override;
```

[Pdf4D.Api.DocumentHandle.pas:81](../../../src/Api/Pdf4D.Api.DocumentHandle.pas#L81)

Frees the document first and then the owned stream.

### Methods

#### TPdfDocumentHandle.Document

```delphi
function Document: TPDDocument;
```

[Pdf4D.Api.DocumentHandle.pas:83](../../../src/Api/Pdf4D.Api.DocumentHandle.pas#L83)

Returns the model document that the handle owns.

#### TPdfDocumentHandle.Log

```delphi
function Log: TPdfLog;
```

[Pdf4D.Api.DocumentHandle.pas:84](../../../src/Api/Pdf4D.Api.DocumentHandle.pas#L84)

Returns the log of the COS document.

#### TPdfDocumentHandle.PageLabel

```delphi
function PageLabel(const Index: Integer): string;
```

[Pdf4D.Api.DocumentHandle.pas:85](../../../src/Api/Pdf4D.Api.DocumentHandle.pas#L85)

Returns the label of the page at the 0-based `Index`, building all labels on the first call. Returns an empty string without labels or for an `Index` outside them; an `EPdfException` while building the labels is logged and gives no labels.

#### TPdfDocumentHandle.WriteText

```delphi
procedure WriteText(const Writer: TTextWriter; const Options: TPdfTextOptions);
```

[Pdf4D.Api.DocumentHandle.pas:86](../../../src/Api/Pdf4D.Api.DocumentHandle.pas#L86)

Writes the extracted text through a `TPdfGuardedWriter` to `Writer`. Raises `EArgumentNilException` for a nil `Writer`, re-raises an exception of `Writer` as it was, and turns input failures such as `EOutOfMemory` into `EPdfParseException`.

#### TPdfDocumentHandle.ExtractPositioned

```delphi
function ExtractPositioned(const Options: TPdfTextOptions): TPdfPositionedText;
```

[Pdf4D.Api.DocumentHandle.pas:87](../../../src/Api/Pdf4D.Api.DocumentHandle.pas#L87)

Returns the positioned text for `Options`; the caller owns the result. Input failures that are no `EPdfException` are raised as `EPdfParseException`. Raises `EArgumentException` for a bookmark in `Options` that does not belong to this document.

#### TPdfDocumentHandle.ReadLinks

```delphi
function ReadLinks(const Page: TPDPage; const PageIndex: Integer): TArray<TPdfLink>;
```

[Pdf4D.Api.DocumentHandle.pas:88](../../../src/Api/Pdf4D.Api.DocumentHandle.pas#L88)

Returns the `/Link` annotations of `Page` that point to a page of the document, a URI or another action. Skipped links are logged; input failures that are no `EPdfException` are raised as `EPdfParseException`. The quads of a link and of the page are limited, see `TPdfLink.Quads`.
