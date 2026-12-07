# Pdf4D.FMX.Document

Source: [src/FMX/Pdf4D.FMX.Document.pas](../../../src/FMX/Pdf4D.FMX.Document.pas) · Package: `Pdf4D.FMX`

Holds the FMX document component that you drop on a form. Add it when an FMX application opens a PDF file through the viewer components; the page view, thumbnails, outline, search bar and toolbar all link to it.

## Types

| Type | Kind |
|---|---|
| [TPdf4DDocument](#tpdf4ddocument) | class |

## TPdf4DDocument

`class` · [Pdf4D.FMX.Document.pas:15](../../../src/FMX/Pdf4D.FMX.Document.pas#L15)

```delphi
TPdf4DDocument = class(TPdf4DCustomDocument)
```

The non-visual document component for the FMX form designer. It publishes the properties and events of `TPdf4DCustomDocument` and adds no behaviour of its own; `IgnorePermissions` defaults to False and `PageTextCacheCount` to `DefaultPageTextCacheCount`.

### Inherited members made visible

`FileName`, `Password`, `Backend`, `IgnorePermissions`, `PageTextCacheCount`, `OnOpened`, `OnOpenError`, `OnClosed`, `OnLog`.
