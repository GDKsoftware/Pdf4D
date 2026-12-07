# Pdf4D.Vcl.FileNameEditor

Source: [src/Vcl/Design/Pdf4D.Vcl.FileNameEditor.pas](../../../../src/Vcl/Design/Pdf4D.Vcl.FileNameEditor.pas) · Package: `dclPdf4D.Vcl`

Holds the design-time property editor for the `FileName` of a document. It belongs to the design-time package `dclPdf4D.Vcl` and is used by the IDE only; an application never needs it.

## Types

| Type | Kind |
|---|---|
| [TPdf4DFileNameProperty](#tpdf4dfilenameproperty) | class |

## TPdf4DFileNameProperty

`class` · [Pdf4D.Vcl.FileNameEditor.pas:15](../../../../src/Vcl/Design/Pdf4D.Vcl.FileNameEditor.pas#L15)

```delphi
TPdf4DFileNameProperty = class(TFileNameProperty)
```

The Object Inspector editor of `TPdf4DDocument.FileName`: the ellipsis button opens a file dialog filtered on `*.pdf` files. `Register` installs it; the IDE creates and frees it.
