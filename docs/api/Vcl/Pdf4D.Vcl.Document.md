# Pdf4D.Vcl.Document

Source: [src/Vcl/Pdf4D.Vcl.Document.pas](../../../src/Vcl/Pdf4D.Vcl.Document.pas) · Package: `Pdf4D.Vcl`

Holds `TPdf4DDocument`, the document component that the VCL views link to. Drop one on a form, set its `FileName`, and point the page view, thumbnails, outline and search bar at it.

## Types

| Type | Kind |
|---|---|
| [TPdf4DDocument](#tpdf4ddocument) | class |

## TPdf4DDocument

`class` · [Pdf4D.Vcl.Document.pas:15](../../../src/Vcl/Pdf4D.Vcl.Document.pas#L15)

```delphi
TPdf4DDocument = class(TPdf4DCustomDocument)
```

The VCL document component: `TPdf4DCustomDocument` with its properties and events published for the form designer. `IgnorePermissions` defaults to False and `PageTextCacheCount` to `DefaultPageTextCacheCount` (64). The form owns it; views that link to it let go of it when it is freed.

### Inherited members made visible

`FileName`, `Password`, `Backend`, `IgnorePermissions`, `PageTextCacheCount`, `OnOpened`, `OnOpenError`, `OnClosed`, `OnLog`.
