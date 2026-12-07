# Pdf4D.FMX.FileNameEditor

Source: [src/FMX/Design/Pdf4D.FMX.FileNameEditor.pas](../../../../src/FMX/Design/Pdf4D.FMX.FileNameEditor.pas) · Package: `dclPdf4D.FMX`

Holds the design-time property editor for the `FileName` of an FMX document. It belongs to the design-time package `dclPdf4D.FMX`; applications do not use it at run time.

## Types

| Type | Kind |
|---|---|
| [TPdf4DFileNameProperty](#tpdf4dfilenameproperty) | class |

## TPdf4DFileNameProperty

`class` · [Pdf4D.FMX.FileNameEditor.pas:15](../../../../src/FMX/Design/Pdf4D.FMX.FileNameEditor.pas#L15)

```delphi
TPdf4DFileNameProperty = class(TStringProperty)
```

The property editor that the IDE shows for `TPdf4DDocument.FileName`: a string with a button that opens a file dialog filtered on PDF files. `Register` installs it; the IDE creates and frees it.

### Methods

#### TPdf4DFileNameProperty.GetAttributes

```delphi
function GetAttributes: TPropertyAttributes; override;
```

[Pdf4D.FMX.FileNameEditor.pas:17](../../../../src/FMX/Design/Pdf4D.FMX.FileNameEditor.pas#L17)

Returns `[paDialog, paRevertable]`, so the Object Inspector shows an ellipsis button and lets the user revert the value.

#### TPdf4DFileNameProperty.Edit

```delphi
procedure Edit; override;
```

[Pdf4D.FMX.FileNameEditor.pas:18](../../../../src/FMX/Design/Pdf4D.FMX.FileNameEditor.pas#L18)

Opens an FMX `TOpenDialog` with the filter `*.pdf` and the current value as the starting file name. When the user confirms, sets the chosen file name as the new value; on cancel the value stays.
