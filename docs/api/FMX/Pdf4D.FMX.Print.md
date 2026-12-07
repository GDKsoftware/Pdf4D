# Pdf4D.FMX.Print

Source: [src/FMX/Pdf4D.FMX.Print.pas](../../../src/FMX/Pdf4D.FMX.Print.pas) · Package: `Pdf4D.FMX`

Holds the FMX print target that sends rendered pages to a printer of `FMX.Printer`, and the routine that draws a band of a page on an FMX canvas. `TPdf4DPrintDialog` uses them; call them directly only to print without the dialog.

## Types

| Type | Kind |
|---|---|
| [TPdfFmxBandDrawer](#tpdffmxbanddrawer) | class |
| [TPdfFmxPrinterTarget](#tpdffmxprintertarget) | class |

## TPdfFmxBandDrawer

`class` · [Pdf4D.FMX.Print.pas:19](../../../src/FMX/Pdf4D.FMX.Print.pas#L19)

```delphi
TPdfFmxBandDrawer = class
```

A static helper that draws a band of a rendered page on an FMX canvas that works in pixels. Every FMX print target puts pixels on paper through it; it is never instantiated.

### Methods

#### TPdfFmxBandDrawer.Draw

```delphi
class procedure Draw(const Canvas: TCanvas; const Band: TPdfBitmap; const Dest, Clip: TRect); static;
```

[Pdf4D.FMX.Print.pas:23](../../../src/FMX/Pdf4D.FMX.Print.pas#L23)

Stretches `Band` over `Dest` on `Canvas` and draws nothing outside `Clip`, inside its own `BeginScene`/`EndScene`. The premultiplied band is put on white paper; an empty `Dest` or one outside `Clip` draws nothing. Raises `EInvalidOpException` when the scene cannot begin.

## TPdfFmxPrinterTarget

`class` · [Pdf4D.FMX.Print.pas:28](../../../src/FMX/Pdf4D.FMX.Print.pas#L28)

```delphi
TPdfFmxPrinterTarget = class(TInterfacedObject, IPdfPrintTarget)
```

An `IPdfPrintTarget` that prints on a `TPrinter` of `FMX.Printer`; the printable area is the page of the printer. It is reference counted and changes the printer only by printing on it and, when none is set, by choosing a resolution.

### Constructors

#### TPdfFmxPrinterTarget.Create

```delphi
constructor Create(const Printer: TPrinter);
```

[Pdf4D.FMX.Print.pas:39](../../../src/FMX/Pdf4D.FMX.Print.pas#L39)

Creates a target for `Printer`, which the caller keeps owning. Raises `EArgumentNilException` when `Printer` is nil; an active printer without a resolution gets the one nearest to 300 dpi.

### Methods

#### TPdfFmxPrinterTarget.PrintableSize

```delphi
function PrintableSize: TSize;
```

[Pdf4D.FMX.Print.pas:42](../../../src/FMX/Pdf4D.FMX.Print.pas#L42)

Returns the size of a printer page in printer pixels. Raises `EPrinter` when there is no printer.

#### TPdfFmxPrinterTarget.Dpi

```delphi
function Dpi: TPointF;
```

[Pdf4D.FMX.Print.pas:44](../../../src/FMX/Pdf4D.FMX.Print.pas#L44)

Returns the horizontal and vertical resolution of the active printer in dots per inch. Raises `EPrinter` when the printer has no resolution.

#### TPdfFmxPrinterTarget.BeginDocument

```delphi
procedure BeginDocument(const Title: string; const Copies: Integer);
```

[Pdf4D.FMX.Print.pas:45](../../../src/FMX/Pdf4D.FMX.Print.pas#L45)

Sets the title and number of copies on the printer and starts the print job, which also begins the first page. The driver makes the copies; a driver that cannot ignores them and prints one.

#### TPdfFmxPrinterTarget.BeginPage

```delphi
procedure BeginPage;
```

[Pdf4D.FMX.Print.pas:47](../../../src/FMX/Pdf4D.FMX.Print.pas#L47)

Starts a new printer page from the second call on; the first call only counts, because `BeginDocument` has begun the first page.

#### TPdfFmxPrinterTarget.DrawBand

```delphi
procedure DrawBand(const Band: TPdfBitmap; const Dest: TRect);
```

[Pdf4D.FMX.Print.pas:48](../../../src/FMX/Pdf4D.FMX.Print.pas#L48)

Draws `Band` stretched over `Dest`, in printer pixels, on the printer canvas, clipped to the printer page.

#### TPdfFmxPrinterTarget.EndDocument

```delphi
procedure EndDocument;
```

[Pdf4D.FMX.Print.pas:49](../../../src/FMX/Pdf4D.FMX.Print.pas#L49)

Ends the print job and sends it to the printer.

#### TPdfFmxPrinterTarget.AbortDocument

```delphi
procedure AbortDocument;
```

[Pdf4D.FMX.Print.pas:50](../../../src/FMX/Pdf4D.FMX.Print.pas#L50)

Aborts the print job on the printer.
