# Pdf4D.Viewer.Print

Source: [src/Viewer/Pdf4D.Viewer.Print.pas](../../../src/Viewer/Pdf4D.Viewer.Print.pas) · Package: `Pdf4D.Viewer`

Holds the framework-independent printing of the viewer: the print settings, the planner that fits a page on the paper in bands, the target interface for a printer, and the print job. The VCL and FMX print dialogs build on it; a user needs it to print from code or to print to a target of their own.

## Types

| Type | Kind |
|---|---|
| [TPdfPrintScale](#tpdfprintscale) | enum |
| [TPdfPrintRangeKind](#tpdfprintrangekind) | enum |
| [TPdfPrintStatus](#tpdfprintstatus) | enum |
| [TPdfPrintSettings](#tpdfprintsettings) | record |
| [TPdfPrintPagePlan](#tpdfprintpageplan) | record |
| [TPdfPrintPlanner](#tpdfprintplanner) | class |
| [IPdfPrintTarget](#ipdfprinttarget) | interface |
| [TPdfPrintProgressEvent](#tpdfprintprogressevent) | reference |
| [TPdfPrintDoneEvent](#tpdfprintdoneevent) | reference |
| [TPdfPrintLogEvent](#tpdfprintlogevent) | reference |
| [TPdfPrintJob](#tpdfprintjob) | class |

## TPdfPrintScale

`enum` · [Pdf4D.Viewer.Print.pas:23](../../../src/Viewer/Pdf4D.Viewer.Print.pas#L23)

```delphi
TPdfPrintScale = (ActualSize, Fit);
```

How a page is sized on the paper: `ActualSize` prints it at its size in points, `Fit` scales it to fit the printable area.

## TPdfPrintRangeKind

`enum` · [Pdf4D.Viewer.Print.pas:24](../../../src/Viewer/Pdf4D.Viewer.Print.pas#L24)

```delphi
TPdfPrintRangeKind = (All, Current, Pages);
```

Which pages are printed: `All` pages, the `Current` page of the document, or the `Pages` from `FromPage` to `ToPage`.

## TPdfPrintStatus

`enum` · [Pdf4D.Viewer.Print.pas:25](../../../src/Viewer/Pdf4D.Viewer.Print.pas#L25)

```delphi
TPdfPrintStatus = (Completed, Cancelled, Failed);
```

How a print job ended: `Completed`, `Cancelled` by `Cancel`, or `Failed` with an error message.

## TPdfPrintSettings

`record` · [Pdf4D.Viewer.Print.pas:28](../../../src/Viewer/Pdf4D.Viewer.Print.pas#L28)

```delphi
TPdfPrintSettings = record
```

The choices of one print: the range, the size on the paper, the copies, the resolution limit and the title. Start from `Default` and change what is needed.

### Fields

#### TPdfPrintSettings.RangeKind

```delphi
RangeKind: TPdfPrintRangeKind;
```

[Pdf4D.Viewer.Print.pas:29](../../../src/Viewer/Pdf4D.Viewer.Print.pas#L29)

Which pages are printed.

#### TPdfPrintSettings.FromPage,ToPage

```delphi
FromPage, ToPage: Integer;
```

[Pdf4D.Viewer.Print.pas:31](../../../src/Viewer/Pdf4D.Viewer.Print.pas#L31)

The first and last page to print, 1-based and inclusive. Used only when `RangeKind` is `Pages`.

#### TPdfPrintSettings.Scale

```delphi
Scale: TPdfPrintScale;
```

[Pdf4D.Viewer.Print.pas:32](../../../src/Viewer/Pdf4D.Viewer.Print.pas#L32)

Whether a page is printed at actual size or fitted to the paper.

#### TPdfPrintSettings.Copies

```delphi
Copies: Integer;
```

[Pdf4D.Viewer.Print.pas:33](../../../src/Viewer/Pdf4D.Viewer.Print.pas#L33)

The number of copies, passed to the target in `BeginDocument`. A print job raises `EArgumentOutOfRangeException` for less than 1.

#### TPdfPrintSettings.MaxDpi

```delphi
MaxDpi: Integer;
```

[Pdf4D.Viewer.Print.pas:34](../../../src/Viewer/Pdf4D.Viewer.Print.pas#L34)

The highest resolution in dots per inch at which a page is rendered. When the printer resolution is higher, each rendered pixel covers a whole number of printer pixels.

#### TPdfPrintSettings.Title

```delphi
Title: string;
```

[Pdf4D.Viewer.Print.pas:35](../../../src/Viewer/Pdf4D.Viewer.Print.pas#L35)

The title of the print document, passed to the target in `BeginDocument`.

### Methods

#### TPdfPrintSettings.Default

```delphi
class function Default: TPdfPrintSettings; static;
```

[Pdf4D.Viewer.Print.pas:38](../../../src/Viewer/Pdf4D.Viewer.Print.pas#L38)

Returns the default settings: all pages, `Fit`, 1 copy, `DefaultMaxPrintDpi` and no title.

#### TPdfPrintSettings.PageIndexes

```delphi
function PageIndexes(const PageCount, CurrentPage: Integer): TArray<Integer>;
```

[Pdf4D.Viewer.Print.pas:40](../../../src/Viewer/Pdf4D.Viewer.Print.pas#L40)

Returns the 0-based indexes of the pages to print, for a document of `PageCount` pages whose current page is `CurrentPage`. Raises `EArgumentOutOfRangeException` for an empty range or one outside 1..`PageCount`.

## TPdfPrintPagePlan

`record` · [Pdf4D.Viewer.Print.pas:43](../../../src/Viewer/Pdf4D.Viewer.Print.pas#L43)

```delphi
TPdfPrintPagePlan = record
```

How one page is printed: its rotation, render scale, place on the paper and bands. `TPdfPrintPlanner.PlanPage` makes it.

### Fields

#### TPdfPrintPagePlan.PageIndex

```delphi
PageIndex: Integer;
```

[Pdf4D.Viewer.Print.pas:44](../../../src/Viewer/Pdf4D.Viewer.Print.pas#L44)

The 0-based index of the page.

#### TPdfPrintPagePlan.ViewRotation

```delphi
ViewRotation: Integer;
```

[Pdf4D.Viewer.Print.pas:46](../../../src/Viewer/Pdf4D.Viewer.Print.pas#L46)

The extra rotation of the page in degrees: 90 when the page and paper orientation differ, else 0.

#### TPdfPrintPagePlan.RenderScale

```delphi
RenderScale: Single;
```

[Pdf4D.Viewer.Print.pas:47](../../../src/Viewer/Pdf4D.Viewer.Print.pas#L47)

The render scale of the page, in pixels per point.

#### TPdfPrintPagePlan.RenderSize

```delphi
RenderSize: TSize;
```

[Pdf4D.Viewer.Print.pas:49](../../../src/Viewer/Pdf4D.Viewer.Print.pas#L49)

The size in pixels of the whole page rendered at `RenderScale`.

#### TPdfPrintPagePlan.Dest

```delphi
Dest: TRect;
```

[Pdf4D.Viewer.Print.pas:51](../../../src/Viewer/Pdf4D.Viewer.Print.pas#L51)

The part of the page on the paper, in printer pixels inside the printable area, centred.

#### TPdfPrintPagePlan.FullDest

```delphi
FullDest: TRect;
```

[Pdf4D.Viewer.Print.pas:55](../../../src/Viewer/Pdf4D.Viewer.Print.pas#L55)

Where the whole page lands in printer pixels, centred and not clipped; for `ActualSize` on smaller paper it lies partly outside the printable area. Its height is a whole multiple of `RenderSize.cy`, so every band lands on whole printer rows with the same stretch.

#### TPdfPrintPagePlan.Bands

```delphi
Bands: TArray<TRect>;
```

[Pdf4D.Viewer.Print.pas:58](../../../src/Viewer/Pdf4D.Viewer.Print.pas#L58)

The bands of the render, top to bottom, that together cover `RenderSize` exactly. Each band has as many full-width rows as fit in `MaxBandPixels`, but at least one row, so a band can be larger than that limit.

## TPdfPrintPlanner

`class` · [Pdf4D.Viewer.Print.pas:61](../../../src/Viewer/Pdf4D.Viewer.Print.pas#L61)

```delphi
TPdfPrintPlanner = class
```

Computes how a page is printed: its orientation, scale, place on the paper and bands. Has only class methods.

### Methods

#### TPdfPrintPlanner.PlanPage

```delphi
class function PlanPage(const Page: TPdfPageInfo; const PageIndex: Integer; const PrintableSize: TSize; const PrinterDpi: TPointF; const Settings: TPdfPrintSettings; const MaxBandPixels: Int64): TPdfPrintPagePlan; static;
```

[Pdf4D.Viewer.Print.pas:76](../../../src/Viewer/Pdf4D.Viewer.Print.pas#L76)

Returns the plan for printing `Page` on a printable area of `PrintableSize` printer pixels at `PrinterDpi`. Turns the page to the orientation of the paper and caps the render at `Settings.MaxDpi`. Raises `EArgumentOutOfRangeException` for an empty printable area, a page without size, or a DPI, `MaxDpi` or `MaxBandPixels` that is not above zero.

#### TPdfPrintPlanner.BandDest

```delphi
class function BandDest(const Plan: TPdfPrintPagePlan; const Band: TRect): TRect; static;
```

[Pdf4D.Viewer.Print.pas:79](../../../src/Viewer/Pdf4D.Viewer.Print.pas#L79)

Returns the printer pixels of one band: its share of `Plan.FullDest`.

#### TPdfPrintPlanner.RenderRegion

```delphi
class function RenderRegion(const Plan: TPdfPrintPagePlan; const Band: TRect): TRect; static;
```

[Pdf4D.Viewer.Print.pas:82](../../../src/Viewer/Pdf4D.Viewer.Print.pas#L82)

Returns what is rendered for a band: the band plus `BandOverlapRows` rows above and below it, within the page. The renderer smooths shapes at the edge of a render differently, so the band takes its rows from a render that goes beyond them.

#### TPdfPrintPlanner.CropToBand

```delphi
class function CropToBand(const Render: TPdfBitmap; const Region, Band: TRect): TPdfBitmap; static;
```

[Pdf4D.Viewer.Print.pas:84](../../../src/Viewer/Pdf4D.Viewer.Print.pas#L84)

Returns the rows of `Band` cut out of the render of `Region`, as a new bitmap that the caller owns. Raises `EArgumentOutOfRangeException` when the band does not lie in the render.

## IPdfPrintTarget

`interface` · [Pdf4D.Viewer.Print.pas:87](../../../src/Viewer/Pdf4D.Viewer.Print.pas#L87)

```delphi
IPdfPrintTarget = interface
```

What a print job prints to, such as a printer. `TPdfVclPrinterTarget` and `TPdfFmxPrinterTarget` implement it for the printer of each framework; implement it to print elsewhere. Reference counted.

### Methods

#### IPdfPrintTarget.PrintableSize

```delphi
function PrintableSize: TSize;
```

[Pdf4D.Viewer.Print.pas:90](../../../src/Viewer/Pdf4D.Viewer.Print.pas#L90)

Returns the size of the printable area in printer pixels.

#### IPdfPrintTarget.Dpi

```delphi
function Dpi: TPointF;
```

[Pdf4D.Viewer.Print.pas:91](../../../src/Viewer/Pdf4D.Viewer.Print.pas#L91)

Returns the resolution of the printer in dots per inch, horizontal and vertical.

#### IPdfPrintTarget.BeginDocument

```delphi
procedure BeginDocument(const Title: string; const Copies: Integer);
```

[Pdf4D.Viewer.Print.pas:92](../../../src/Viewer/Pdf4D.Viewer.Print.pas#L92)

Starts the print document with its title and number of copies. The job calls it once in `Start`; an exception fails the job.

#### IPdfPrintTarget.BeginPage

```delphi
procedure BeginPage;
```

[Pdf4D.Viewer.Print.pas:94](../../../src/Viewer/Pdf4D.Viewer.Print.pas#L94)

Starts a page; the job calls it before every page.

#### IPdfPrintTarget.DrawBand

```delphi
procedure DrawBand(const Band: TPdfBitmap; const Dest: TRect);
```

[Pdf4D.Viewer.Print.pas:96](../../../src/Viewer/Pdf4D.Viewer.Print.pas#L96)

Draws a band of the page at `Dest` in printer pixels. The band bitmap is valid during the call only; `Dest` may reach outside the printable area, which the target clips.

#### IPdfPrintTarget.EndDocument

```delphi
procedure EndDocument;
```

[Pdf4D.Viewer.Print.pas:97](../../../src/Viewer/Pdf4D.Viewer.Print.pas#L97)

Ends the print document after the last page.

#### IPdfPrintTarget.AbortDocument

```delphi
procedure AbortDocument;
```

[Pdf4D.Viewer.Print.pas:98](../../../src/Viewer/Pdf4D.Viewer.Print.pas#L98)

Aborts the print document. The job calls it when it is cancelled, fails or is destroyed while it runs, after `BeginDocument` succeeded.

## TPdfPrintProgressEvent

`reference` · [Pdf4D.Viewer.Print.pas:101](../../../src/Viewer/Pdf4D.Viewer.Print.pas#L101)

```delphi
TPdfPrintProgressEvent = reference to procedure(const Printed, Total: Integer);
```

Called by a print job after each page, with the number of pages printed and the total.

## TPdfPrintDoneEvent

`reference` · [Pdf4D.Viewer.Print.pas:102](../../../src/Viewer/Pdf4D.Viewer.Print.pas#L102)

```delphi
TPdfPrintDoneEvent = reference to procedure(const Status: TPdfPrintStatus; const ErrorMessage: string);
```

Called once when a print job ends, with its status and, for a failure, the error message.

## TPdfPrintLogEvent

`reference` · [Pdf4D.Viewer.Print.pas:103](../../../src/Viewer/Pdf4D.Viewer.Print.pas#L103)

```delphi
TPdfPrintLogEvent = reference to procedure(const Message: string);
```

Receives a message of a print job that has no `OnDone` to report to.

## TPdfPrintJob

`class` · [Pdf4D.Viewer.Print.pas:109](../../../src/Viewer/Pdf4D.Viewer.Print.pas#L109)

```delphi
TPdfPrintJob = class
```

Prints a range of pages of an open document to a target, one band at a time: it asks the session for a band with priority `Print`, draws it in the callback and then asks for the next, so at most one band is in memory. UI thread only. Do not free the job inside `OnProgress` or `OnDone`, because it still runs code after the callback returns; free it afterwards, for instance from a queued call.

### Constructors

#### TPdfPrintJob.Create

```delphi
constructor Create(const Document: TPdf4DCustomDocument; const Target: IPdfPrintTarget; const Settings: TPdfPrintSettings);
```

[Pdf4D.Viewer.Print.pas:153](../../../src/Viewer/Pdf4D.Viewer.Print.pas#L153)

Creates a job for `Document`, `Target` and `Settings` and follows the document. Raises `EArgumentNilException` without a document or target, `EInvalidOpException` when `Document.CanPrint` is False, and `EArgumentOutOfRangeException` for an invalid range or fewer than 1 copy.

### Destructors

#### TPdfPrintJob.Destroy

```delphi
destructor Destroy; override;
```

[Pdf4D.Viewer.Print.pas:155](../../../src/Viewer/Pdf4D.Viewer.Print.pas#L155)

Frees the job. A running job is aborted without a callback; a failure of `AbortDocument` goes to `OnLog`.

### Methods

#### TPdfPrintJob.Start

```delphi
procedure Start(const OnProgress: TPdfPrintProgressEvent; const OnDone: TPdfPrintDoneEvent);
```

[Pdf4D.Viewer.Print.pas:159](../../../src/Viewer/Pdf4D.Viewer.Print.pas#L159)

Begins the document on the target and starts printing; the work goes on through session callbacks after it returns. A failure of the target or session ends the job at once, so `OnDone` may come before `Start` returns. Raises `EInvalidOpException` when the job was started already.

#### TPdfPrintJob.Cancel

```delphi
procedure Cancel;
```

[Pdf4D.Viewer.Print.pas:161](../../../src/Viewer/Pdf4D.Viewer.Print.pas#L161)

Stops a running job: cancels the pending band, aborts the document and calls `OnDone` with `Cancelled`. Does nothing when the job is not running.

#### TPdfPrintJob.IsRunning

```delphi
function IsRunning: Boolean;
```

[Pdf4D.Viewer.Print.pas:162](../../../src/Viewer/Pdf4D.Viewer.Print.pas#L162)

Returns True from `Start` until the job completed, failed or was cancelled.

### Properties

#### TPdfPrintJob.MaxBandPixels

```delphi
property MaxBandPixels: Int64 read FMaxBandPixels write FMaxBandPixels;
```

[Pdf4D.Viewer.Print.pas:165](../../../src/Viewer/Pdf4D.Viewer.Print.pas#L165)

The most pixels of one band render; `DefaultMaxBandPixels` by default. Set it before `Start`.

#### TPdfPrintJob.OnLog

```delphi
property OnLog: TPdfPrintLogEvent read FOnLog write FOnLog;
```

[Pdf4D.Viewer.Print.pas:167](../../../src/Viewer/Pdf4D.Viewer.Print.pas#L167)

Receives a failure that has no `OnDone` to report to: a failed `AbortDocument` when the job is destroyed while it runs.

## Constants

### BandOverlapRows

```delphi
BandOverlapRows = 1;
```

[Pdf4D.Viewer.Print.pas:19](../../../src/Viewer/Pdf4D.Viewer.Print.pas#L19)

The rows that the render of a band reaches beyond the band on either side, so that its edges are smoothed like the rest of the page.
