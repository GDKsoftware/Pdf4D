# Pdf4D.FMX.PrintDialog

Source: [src/FMX/Pdf4D.FMX.PrintDialog.pas](../../../src/FMX/Pdf4D.FMX.PrintDialog.pas) · Package: `Pdf4D.FMX`

Holds the FMX print dialog component, the form it shows, and the progress window of a print job. Drop `TPdf4DPrintDialog` on a form to let the user print a document on a printer of `FMX.Printer`.

## Types

| Type | Kind |
|---|---|
| [TPdfPrintFailedEvent](#tpdfprintfailedevent) | procedural |
| [TPdf4DPrintDialogForm](#tpdf4dprintdialogform) | class |
| [TPdf4DPrintProgressForm](#tpdf4dprintprogressform) | class |
| [TPdf4DPrintDialog](#tpdf4dprintdialog) | class |

## TPdfPrintFailedEvent

`procedural` · [Pdf4D.FMX.PrintDialog.pas:27](../../../src/FMX/Pdf4D.FMX.PrintDialog.pas#L27)

```delphi
TPdfPrintFailedEvent = procedure(Sender: TObject; const ErrorMessage: string) of object;
```

The type of `TPdf4DPrintDialog.OnPrintFailed`. `Sender` is the print dialog; `ErrorMessage` describes why the print job failed.

## TPdf4DPrintDialogForm

`class` · [Pdf4D.FMX.PrintDialog.pas:31](../../../src/FMX/Pdf4D.FMX.PrintDialog.pas#L31)

```delphi
TPdf4DPrintDialogForm = class(TForm)
```

The form of the print dialog, built in code without an .fmx file, with a printer list, page range, scale, copies and OK and Cancel. `TPdf4DPrintDialog.Execute` creates it, shows it modally and frees it; positions and sizes are in logical units.

### Fields

#### TPdf4DPrintDialogForm.ComboBoxPrinter

```delphi
ComboBoxPrinter: TComboBox;
```

[Pdf4D.FMX.PrintDialog.pas:53](../../../src/FMX/Pdf4D.FMX.PrintDialog.pas#L53)

The list of installed printers, with the active printer selected. It is empty and disabled when the machine has no printer; the form owns it.

#### TPdf4DPrintDialogForm.ButtonProperties

```delphi
ButtonProperties: TButton;
```

[Pdf4D.FMX.PrintDialog.pas:54](../../../src/FMX/Pdf4D.FMX.PrintDialog.pas#L54)

The button that makes the chosen printer active and opens the printer setup dialog of the platform, then reloads the printer list. It is hidden on a platform without a dialog service and disabled without printers.

#### TPdf4DPrintDialogForm.RadioButtonAll

```delphi
RadioButtonAll: TRadioButton;
```

[Pdf4D.FMX.PrintDialog.pas:55](../../../src/FMX/Pdf4D.FMX.PrintDialog.pas#L55)

The radio button that chooses to print all pages; checked when the form is created.

#### TPdf4DPrintDialogForm.RadioButtonCurrent

```delphi
RadioButtonCurrent: TRadioButton;
```

[Pdf4D.FMX.PrintDialog.pas:56](../../../src/FMX/Pdf4D.FMX.PrintDialog.pas#L56)

The radio button that chooses to print the current page; its text shows the 1-based number of that page.

#### TPdf4DPrintDialogForm.RadioButtonPages

```delphi
RadioButtonPages: TRadioButton;
```

[Pdf4D.FMX.PrintDialog.pas:57](../../../src/FMX/Pdf4D.FMX.PrintDialog.pas#L57)

The radio button that chooses to print the range in `EditFromPage` and `EditToPage`. Those edits are enabled only while it is checked.

#### TPdf4DPrintDialogForm.EditFromPage

```delphi
EditFromPage: TEdit;
```

[Pdf4D.FMX.PrintDialog.pas:58](../../../src/FMX/Pdf4D.FMX.PrintDialog.pas#L58)

The 1-based first page of the range; it accepts digits only. The form owns it.

#### TPdf4DPrintDialogForm.EditToPage

```delphi
EditToPage: TEdit;
```

[Pdf4D.FMX.PrintDialog.pas:59](../../../src/FMX/Pdf4D.FMX.PrintDialog.pas#L59)

The 1-based last page of the range, inclusive; it accepts digits only. The form owns it.

#### TPdf4DPrintDialogForm.RadioButtonFit

```delphi
RadioButtonFit: TRadioButton;
```

[Pdf4D.FMX.PrintDialog.pas:60](../../../src/FMX/Pdf4D.FMX.PrintDialog.pas#L60)

The radio button that scales each page to fit the paper; checked when the form is created.

#### TPdf4DPrintDialogForm.RadioButtonActualSize

```delphi
RadioButtonActualSize: TRadioButton;
```

[Pdf4D.FMX.PrintDialog.pas:61](../../../src/FMX/Pdf4D.FMX.PrintDialog.pas#L61)

The radio button that prints each page at its real size.

#### TPdf4DPrintDialogForm.EditCopies

```delphi
EditCopies: TSpinBox;
```

[Pdf4D.FMX.PrintDialog.pas:63](../../../src/FMX/Pdf4D.FMX.PrintDialog.pas#L63)

The spin box with the number of copies, an integer from 1 to `MaxPrintCopies`; 1 when the form is created.

#### TPdf4DPrintDialogForm.ButtonOk

```delphi
ButtonOk: TButton;
```

[Pdf4D.FMX.PrintDialog.pas:64](../../../src/FMX/Pdf4D.FMX.PrintDialog.pas#L64)

The default button that closes the form with `mrOk`. It is enabled only while `IsInputValid` is True.

#### TPdf4DPrintDialogForm.ButtonCancel

```delphi
ButtonCancel: TButton;
```

[Pdf4D.FMX.PrintDialog.pas:65](../../../src/FMX/Pdf4D.FMX.PrintDialog.pas#L65)

The cancel button that closes the form with `mrCancel`.

### Constructors

#### TPdf4DPrintDialogForm.CreateFor

```delphi
constructor CreateFor(const PageCount, CurrentPage: Integer);
```

[Pdf4D.FMX.PrintDialog.pas:68](../../../src/FMX/Pdf4D.FMX.PrintDialog.pas#L68)

Creates the form for a document of `PageCount` pages whose current page is `CurrentPage`, 0-based. It fills the printer list and selects all pages, fit to paper and 1 copy.

### Methods

#### TPdf4DPrintDialogForm.Load

```delphi
procedure Load(const Settings: TPdfPrintSettings);
```

[Pdf4D.FMX.PrintDialog.pas:70](../../../src/FMX/Pdf4D.FMX.PrintDialog.pas#L70)

Shows `Settings` on the form: the range kind, the page range, the scale and the copies. The printer, `MaxDpi` and `Title` are not on the form.

#### TPdf4DPrintDialogForm.ReadSettings

```delphi
function ReadSettings: TPdfPrintSettings;
```

[Pdf4D.FMX.PrintDialog.pas:72](../../../src/FMX/Pdf4D.FMX.PrintDialog.pas#L72)

Returns the choice of the user as print settings: range kind, page range, scale and copies. `MaxDpi` and `Title` keep their defaults; a page field that is not a number keeps the default 1.

#### TPdf4DPrintDialogForm.IsInputValid

```delphi
function IsInputValid: Boolean;
```

[Pdf4D.FMX.PrintDialog.pas:74](../../../src/FMX/Pdf4D.FMX.PrintDialog.pas#L74)

Returns True when the copies are within 1 to `MaxPrintCopies` and, for a page range, both page fields are numbers with 1 <= from <= to <= the page count.

#### TPdf4DPrintDialogForm.UpdateState

```delphi
procedure UpdateState;
```

[Pdf4D.FMX.PrintDialog.pas:76](../../../src/FMX/Pdf4D.FMX.PrintDialog.pas#L76)

Enables the page range edits when a page range is chosen, and OK when `IsInputValid` is True. Every change of input calls it.

#### TPdf4DPrintDialogForm.ApplyPrinter

```delphi
procedure ApplyPrinter;
```

[Pdf4D.FMX.PrintDialog.pas:78](../../../src/FMX/Pdf4D.FMX.PrintDialog.pas#L78)

Makes the printer chosen in `ComboBoxPrinter` the active printer of `FMX.Printer`. Does nothing when none is chosen or it is active already.

## TPdf4DPrintProgressForm

`class` · [Pdf4D.FMX.PrintDialog.pas:82](../../../src/FMX/Pdf4D.FMX.PrintDialog.pas#L82)

```delphi
TPdf4DPrintProgressForm = class(TForm)
```

The window that shows the progress of a print job and lets the user cancel it. `TPdf4DPrintDialog` creates and shows it when `ShowProgress` is True and frees it when the job is over.

### Fields

#### TPdf4DPrintProgressForm.LabelStatus

```delphi
LabelStatus: TLabel;
```

[Pdf4D.FMX.PrintDialog.pas:91](../../../src/FMX/Pdf4D.FMX.PrintDialog.pas#L91)

The label with the state of the job, such as the page being printed out of the total.

#### TPdf4DPrintProgressForm.ProgressBar

```delphi
ProgressBar: TProgressBar;
```

[Pdf4D.FMX.PrintDialog.pas:92](../../../src/FMX/Pdf4D.FMX.PrintDialog.pas#L92)

The progress bar of the job: its maximum is the number of pages and its value the pages printed.

#### TPdf4DPrintProgressForm.ButtonCancel

```delphi
ButtonCancel: TButton;
```

[Pdf4D.FMX.PrintDialog.pas:93](../../../src/FMX/Pdf4D.FMX.PrintDialog.pas#L93)

The button that asks to cancel the job; it is disabled after the first click. Closing the window with its close button does the same.

### Constructors

#### TPdf4DPrintProgressForm.CreateFor

```delphi
constructor CreateFor(const OnCancel: TNotifyEvent);
```

[Pdf4D.FMX.PrintDialog.pas:95](../../../src/FMX/Pdf4D.FMX.PrintDialog.pas#L95)

Creates the progress window without an owner. `OnCancel` is called when the user clicks Cancel or tries to close the window.

### Methods

#### TPdf4DPrintProgressForm.SetProgress

```delphi
procedure SetProgress(const Printed, Total: Integer);
```

[Pdf4D.FMX.PrintDialog.pas:97](../../../src/FMX/Pdf4D.FMX.PrintDialog.pas#L97)

Shows that `Printed` of `Total` pages are done, in the bar and as the number of the page being printed.

#### TPdf4DPrintProgressForm.Dismiss

```delphi
procedure Dismiss;
```

[Pdf4D.FMX.PrintDialog.pas:99](../../../src/FMX/Pdf4D.FMX.PrintDialog.pas#L99)

Hides the window, drops the cancel handler and frees the window later from the queue of the main thread. Safe to call inside one of its own events.

## TPdf4DPrintDialog

`class` · [Pdf4D.FMX.PrintDialog.pas:108](../../../src/FMX/Pdf4D.FMX.PrintDialog.pas#L108)

```delphi
TPdf4DPrintDialog = class(TComponent)
```

A non-visual component that asks the user what to print and prints a document with an optional progress window. The print job runs on and reports through `OnPrinted` or `OnPrintFailed`; use it on the UI thread only.

### Constructors

#### TPdf4DPrintDialog.Create

```delphi
constructor Create(Owner: TComponent); override;
```

[Pdf4D.FMX.PrintDialog.pas:150](../../../src/FMX/Pdf4D.FMX.PrintDialog.pas#L150)

Creates the dialog with default settings: all pages, fit to paper, 1 copy, 300 dpi at most, `ShowProgress` True, and `MaxBandPixels` at `DefaultMaxBandPixels`.

### Destructors

#### TPdf4DPrintDialog.Destroy

```delphi
destructor Destroy; override;
```

[Pdf4D.FMX.PrintDialog.pas:152](../../../src/FMX/Pdf4D.FMX.PrintDialog.pas#L152)

Cancels a running job without a callback, frees the progress window and frees the dialog.

### Methods

#### TPdf4DPrintDialog.Execute

```delphi
function Execute: Boolean;
```

[Pdf4D.FMX.PrintDialog.pas:156](../../../src/FMX/Pdf4D.FMX.PrintDialog.pas#L156)

Shows the dialog form modally and, when the user confirms, makes the chosen printer active, stores the choice in `Settings` and starts `Print`. Returns True when the user confirmed. Raises `EInvalidOpException` before the form is shown without a document, while a job runs, or when the document may not be printed.

#### TPdf4DPrintDialog.Print

```delphi
procedure Print(const Settings: TPdfPrintSettings);
```

[Pdf4D.FMX.PrintDialog.pas:159](../../../src/FMX/Pdf4D.FMX.PrintDialog.pas#L159)

Starts printing with `Settings` without the dialog and returns at once; an empty title becomes the file name of the document. `OnPrinted` or `OnPrintFailed` comes when the job is over, and a cancelled job gives neither. Raises `EInvalidOpException` without a document, while a job runs, or when the document may not be printed.

#### TPdf4DPrintDialog.IsPrinting

```delphi
function IsPrinting: Boolean;
```

[Pdf4D.FMX.PrintDialog.pas:160](../../../src/FMX/Pdf4D.FMX.PrintDialog.pas#L160)

Returns True while a print job runs.

### Properties

#### TPdf4DPrintDialog.Settings

```delphi
property Settings: TPdfPrintSettings read FSettings write FSettings;
```

[Pdf4D.FMX.PrintDialog.pas:167](../../../src/FMX/Pdf4D.FMX.PrintDialog.pas#L167)

The print settings: range, scale, copies, maximum resolution and title. `Execute` writes the choice of the user into it; the published properties read and write its fields.

#### TPdf4DPrintDialog.MaxBandPixels

```delphi
property MaxBandPixels: Int64 read FMaxBandPixels write FMaxBandPixels;
```

[Pdf4D.FMX.PrintDialog.pas:169](../../../src/FMX/Pdf4D.FMX.PrintDialog.pas#L169)

The largest number of pixels of one render of a band of a page; `DefaultMaxBandPixels` (8 Mi pixels) by default. It limits the memory a print job uses.

#### TPdf4DPrintDialog.ProgressForm

```delphi
property ProgressForm: TPdf4DPrintProgressForm read FProgressForm;
```

[Pdf4D.FMX.PrintDialog.pas:171](../../../src/FMX/Pdf4D.FMX.PrintDialog.pas#L171)

The progress window of the running job; nil when there is none. The dialog owns it.

#### TPdf4DPrintDialog.FreeWhenDone

```delphi
property FreeWhenDone: Boolean read FIsFreeWhenDone write FIsFreeWhenDone;
```

[Pdf4D.FMX.PrintDialog.pas:173](../../../src/FMX/Pdf4D.FMX.PrintDialog.pas#L173)

True when the dialog frees itself after the running job is over and its events have run; False by default. Use it for a dialog that nobody else holds.

#### TPdf4DPrintDialog.Document

```delphi
property Document: TPdf4DCustomDocument read FDocument write SetDocument;
```

[Pdf4D.FMX.PrintDialog.pas:176](../../../src/FMX/Pdf4D.FMX.PrintDialog.pas#L176)

The document to print; nil by default, which makes `Execute` and `Print` raise. When the document is freed the property becomes nil.

#### TPdf4DPrintDialog.RangeKind

```delphi
property RangeKind: TPdfPrintRangeKind read GetRangeKind write SetRangeKind default TPdfPrintRangeKind.All;
```

[Pdf4D.FMX.PrintDialog.pas:177](../../../src/FMX/Pdf4D.FMX.PrintDialog.pas#L177)

Which pages to print: `All`, the `Current` page, or the `Pages` range in `Settings`. `All` by default.

#### TPdf4DPrintDialog.Scale

```delphi
property Scale: TPdfPrintScale read GetScale write SetScale default TPdfPrintScale.Fit;
```

[Pdf4D.FMX.PrintDialog.pas:178](../../../src/FMX/Pdf4D.FMX.PrintDialog.pas#L178)

`Fit` scales each page to the paper, `ActualSize` prints it at its real size. `Fit` by default.

#### TPdf4DPrintDialog.Copies

```delphi
property Copies: Integer read GetCopies write SetCopies default 1;
```

[Pdf4D.FMX.PrintDialog.pas:179](../../../src/FMX/Pdf4D.FMX.PrintDialog.pas#L179)

The number of copies, made by the printer driver; 1 by default. A driver that cannot make copies prints one.

#### TPdf4DPrintDialog.MaxDpi

```delphi
property MaxDpi: Integer read GetMaxDpi write SetMaxDpi default DefaultMaxPrintDpi;
```

[Pdf4D.FMX.PrintDialog.pas:180](../../../src/FMX/Pdf4D.FMX.PrintDialog.pas#L180)

The highest resolution, in dots per inch, at which pages are rendered for the printer; `DefaultMaxPrintDpi` (300) by default.

#### TPdf4DPrintDialog.ShowProgress

```delphi
property ShowProgress: Boolean read FShowProgress write FShowProgress default True;
```

[Pdf4D.FMX.PrintDialog.pas:181](../../../src/FMX/Pdf4D.FMX.PrintDialog.pas#L181)

True when a progress window with a Cancel button is shown while a job runs; True by default. It also allows a message box for a failure when `OnPrintFailed` is not assigned.

#### TPdf4DPrintDialog.OnPrinted

```delphi
property OnPrinted: TNotifyEvent read FOnPrinted write FOnPrinted;
```

[Pdf4D.FMX.PrintDialog.pas:182](../../../src/FMX/Pdf4D.FMX.PrintDialog.pas#L182)

Occurs when a print job completed. It does not occur for a cancelled or failed job.

#### TPdf4DPrintDialog.OnPrintFailed

```delphi
property OnPrintFailed: TPdfPrintFailedEvent read FOnPrintFailed write FOnPrintFailed;
```

[Pdf4D.FMX.PrintDialog.pas:183](../../../src/FMX/Pdf4D.FMX.PrintDialog.pas#L183)

Occurs when a print job failed, with the error message. Without a handler, a message box shows the error when `ShowProgress` is True.

## Constants

```delphi
MaxPrintCopies = 999;
```

[Pdf4D.FMX.PrintDialog.pas:24](../../../src/FMX/Pdf4D.FMX.PrintDialog.pas#L24)

The highest number of copies the print dialog form accepts: 999.
