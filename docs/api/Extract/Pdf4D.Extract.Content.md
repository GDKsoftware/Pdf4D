# Pdf4D.Extract.Content

Source: [src/Extract/Pdf4D.Extract.Content.pas](../../../src/Extract/Pdf4D.Extract.Content.pas) · Package: `Pdf4D.Extract`

Holds `TPdfContent`, the entry point that opens a content reader on a loaded document. Use it to read the text layout, images, links, form widgets and shapes of pages as data.

## Types

| Type | Kind |
|---|---|
| [TPdfContent](#tpdfcontent) | class |

## TPdfContent

`class` · [Pdf4D.Extract.Content.pas:14](../../../src/Extract/Pdf4D.Extract.Content.pas#L14)

```delphi
TPdfContent = class
```

A static factory for `IPdfContentReader`. It has no state and is not instantiated.

### Methods

#### TPdfContent.Open

```delphi
class function Open(const Document: IPdfDocument; const Options: TPdfContentOptions): IPdfContentReader; static;
```

[Pdf4D.Extract.Content.pas:17](../../../src/Extract/Pdf4D.Extract.Content.pas#L17)

Opens a content reader on `Document` with `Options`; the reader reads the document metadata at once and keeps the document alive. Raises `EArgumentNilException` for a nil document and `EArgumentException` for a document that does not come from this library.
