# Pdf4D.Vcl.Registration

Source: [src/Vcl/Design/Pdf4D.Vcl.Registration.pas](../../../../src/Vcl/Design/Pdf4D.Vcl.Registration.pas) · Package: `dclPdf4D.Vcl`

Registers the VCL components, actions and property editors of Pdf4D with the IDE. It belongs to the design-time package `dclPdf4D.Vcl`; an application never uses it.

## Routines

### Register

```delphi
procedure Register;
```

[Pdf4D.Vcl.Registration.pas:11](../../../../src/Vcl/Design/Pdf4D.Vcl.Registration.pas#L11)

Puts the components on the `Pdf4D` palette page, registers the 13 viewer actions under the `Pdf4D` category and installs `TPdf4DFileNameProperty` for `TPdf4DDocument.FileName`. It groups the document, the Skia backend and the print dialog with VCL controls, so that they appear in VCL projects only. The IDE calls it when it loads the package.
