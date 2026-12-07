# Pdf4D.Vcl.Print

Source: [src/Vcl/Pdf4D.Vcl.Print.pas](../../../src/Vcl/Pdf4D.Vcl.Print.pas) · Package: `Pdf4D.Vcl`

Holds the VCL print target that a `TPdfPrintJob` prints through, and the routine that puts a rendered band on a device context. Use `TPdfVclPrinterTarget` when printing from code without `TPdf4DPrintDialog`.

## Types

| Type | Kind |
|---|---|
| [TPdfVclBandDrawer](#tpdfvclbanddrawer) | class |
| [TPdfVclPrinterTarget](#tpdfvclprintertarget) | class |

## TPdfVclBandDrawer

`class` · [Pdf4D.Vcl.Print.pas:19](../../../src/Vcl/Pdf4D.Vcl.Print.pas#L19)

```delphi
TPdfVclBandDrawer = class
```

A static helper that draws a rendered band of a page on a Windows device context. Every VCL print target uses it; it is never instantiated.

### Methods

#### TPdfVclBandDrawer.Draw

```delphi
class procedure Draw(const DC: HDC; const Band: TPdfBitmap; const Dest, Clip: TRect); static;
```

[Pdf4D.Vcl.Print.pas:23](../../../src/Vcl/Pdf4D.Vcl.Print.pas#L23)

Stretches `Band` over `Dest` on `DC` with halftone scaling and draws nothing outside `Clip`; an empty `Dest` or one outside `Clip` draws nothing. The premultiplied band is composed on white. Raises `EInvalidOpException` when `StretchDIBits` draws no lines.

## TPdfVclPrinterTarget

`class` · [Pdf4D.Vcl.Print.pas:28](../../../src/Vcl/Pdf4D.Vcl.Print.pas#L28)

```delphi
TPdfVclPrinterTarget = class(TInterfacedObject, IPdfPrintTarget)
```

An `IPdfPrintTarget` that prints on a `TPrinter` of `Vcl.Printers`, with the page of the printer as the printable area. It is reference counted; the caller keeps ownership of the printer, which the target changes only by printing on it (title and copies included).

### Constructors

#### TPdfVclPrinterTarget.Create

```delphi
constructor Create(const Printer: TPrinter);
```

[Pdf4D.Vcl.Print.pas:34](../../../src/Vcl/Pdf4D.Vcl.Print.pas#L34)

Creates the target for `Printer`, usually `Vcl.Printers.Printer`. Raises `EArgumentNilException` when `Printer` is nil. The target does not own the printer.

### Methods

#### TPdfVclPrinterTarget.PrintableSize

```delphi
function PrintableSize: TSize;
```

[Pdf4D.Vcl.Print.pas:37](../../../src/Vcl/Pdf4D.Vcl.Print.pas#L37)

Returns the size of the printer page in printer pixels (`PageWidth`, `PageHeight`). Raises `EPrinter` when there is no printer.

#### TPdfVclPrinterTarget.Dpi

```delphi
function Dpi: TPointF;
```

[Pdf4D.Vcl.Print.pas:39](../../../src/Vcl/Pdf4D.Vcl.Print.pas#L39)

Returns the horizontal and vertical resolution of the printer device in dots per inch, from `LOGPIXELSX` and `LOGPIXELSY`.

#### TPdfVclPrinterTarget.BeginDocument

```delphi
procedure BeginDocument(const Title: string; const Copies: Integer);
```

[Pdf4D.Vcl.Print.pas:40](../../../src/Vcl/Pdf4D.Vcl.Print.pas#L40)

Sets the title and the number of copies of the printer and starts the print job. The copies are made by the printer driver; a driver that does not support copies prints one.

#### TPdfVclPrinterTarget.BeginPage

```delphi
procedure BeginPage;
```

[Pdf4D.Vcl.Print.pas:42](../../../src/Vcl/Pdf4D.Vcl.Print.pas#L42)

Starts a page. The first page is already begun by `BeginDocument`; from the second call on it calls `NewPage` on the printer.

#### TPdfVclPrinterTarget.DrawBand

```delphi
procedure DrawBand(const Band: TPdfBitmap; const Dest: TRect);
```

[Pdf4D.Vcl.Print.pas:43](../../../src/Vcl/Pdf4D.Vcl.Print.pas#L43)

Draws `Band` stretched over `Dest`, in printer pixels, on the canvas of the printer, clipped to the printer page. `Dest` may reach outside the page.

#### TPdfVclPrinterTarget.EndDocument

```delphi
procedure EndDocument;
```

[Pdf4D.Vcl.Print.pas:44](../../../src/Vcl/Pdf4D.Vcl.Print.pas#L44)

Ends the print job through `TPrinter.EndDoc`, which hands the pages to the printer.

#### TPdfVclPrinterTarget.AbortDocument

```delphi
procedure AbortDocument;
```

[Pdf4D.Vcl.Print.pas:45](../../../src/Vcl/Pdf4D.Vcl.Print.pas#L45)

Aborts the print job through `TPrinter.Abort`, so that the pages sent so far are not printed.
