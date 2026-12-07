# Pdf4D.FMX.Registration

Source: [src/FMX/Design/Pdf4D.FMX.Registration.pas](../../../../src/FMX/Design/Pdf4D.FMX.Registration.pas) · Package: `dclPdf4D.FMX`

Holds the registration of the FMX components and actions in the IDE. It belongs to the design-time package `dclPdf4D.FMX`; applications do not use it.

## Routines

### Register

```delphi
procedure Register;
```

[Pdf4D.FMX.Registration.pas:11](../../../../src/FMX/Design/Pdf4D.FMX.Registration.pas#L11)

Registers the FMX components on the `Pdf4D` palette page, the thirteen viewer actions in the action list editor, and the file name editor for `TPdf4DDocument.FileName`. It also groups `TPdf4DDocument`, `TPdf4DSkiaBackend` and `TPdf4DPrintDialog` with FMX controls, so they appear in FMX projects only. The IDE calls it when it loads the package.
