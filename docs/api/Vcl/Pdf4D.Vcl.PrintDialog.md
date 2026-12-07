# Pdf4D.Vcl.PrintDialog

Source: [src/Vcl/Pdf4D.Vcl.PrintDialog.pas](../../../src/Vcl/Pdf4D.Vcl.PrintDialog.pas) · Package: `Pdf4D.Vcl`

Holds `TPdf4DPrintDialog`, the component that asks the user what to print and prints a document on a printer, together with its two forms. Use it, or `TPdf4DPrintAction`, to add printing to a VCL viewer.

## Types

| Type | Kind |
|---|---|
| [TPdfPrintFailedEvent](#tpdfprintfailedevent) | procedural |
| [TPdf4DPrintDialogForm](#tpdf4dprintdialogform) | class |
| [TPdf4DPrintProgressForm](#tpdf4dprintprogressform) | class |
| [TPdf4DPrintDialog](#tpdf4dprintdialog) | class |

## TPdfPrintFailedEvent

`procedural` · [Pdf4D.Vcl.PrintDialog.pas:24](../../../src/Vcl/Pdf4D.Vcl.PrintDialog.pas#L24)

```delphi
TPdfPrintFailedEvent = procedure(Sender: TObject; const ErrorMessage: string) of object;
```

The type of `TPdf4DPrintDialog.OnPrintFailed`. `ErrorMessage` describes why the print job failed; `Sender` is the print dialog.

## TPdf4DPrintDialogForm

`class` · [Pdf4D.Vcl.PrintDialog.pas:28](../../../src/Vcl/Pdf4D.Vcl.PrintDialog.pas#L28)

```delphi
TPdf4DPrintDialogForm = class(TForm)
```

The modal form of the print dialog with the printer, page range, scale and copies. It is built in code without a .dfm, in logical pixels that are scaled to the monitor. `TPdf4DPrintDialog.Execute` creates and frees it; the maximum resolution and the title are not on it.

### Fields

#### TPdf4DPrintDialogForm.ComboBoxPrinter

```delphi
ComboBoxPrinter: TComboBox;
```

[Pdf4D.Vcl.PrintDialog.pas:52](../../../src/Vcl/Pdf4D.Vcl.PrintDialog.pas#L52)

The drop-down list of the installed printers, with the current printer selected. Disabled and empty when the machine has no printer.

#### TPdf4DPrintDialogForm.ButtonProperties

```delphi
ButtonProperties: TButton;
```

[Pdf4D.Vcl.PrintDialog.pas:53](../../../src/Vcl/Pdf4D.Vcl.PrintDialog.pas#L53)

The button that opens the Windows printer setup dialog for the chosen printer and then reloads the printer list. Disabled when there is no printer.

#### TPdf4DPrintDialogForm.RadioButtonAll

```delphi
RadioButtonAll: TRadioButton;
```

[Pdf4D.Vcl.PrintDialog.pas:54](../../../src/Vcl/Pdf4D.Vcl.PrintDialog.pas#L54)

The radio button that prints all pages.

#### TPdf4DPrintDialogForm.RadioButtonCurrent

```delphi
RadioButtonCurrent: TRadioButton;
```

[Pdf4D.Vcl.PrintDialog.pas:55](../../../src/Vcl/Pdf4D.Vcl.PrintDialog.pas#L55)

The radio button that prints the current page only; its caption shows the 1-based number of that page.

#### TPdf4DPrintDialogForm.RadioButtonPages

```delphi
RadioButtonPages: TRadioButton;
```

[Pdf4D.Vcl.PrintDialog.pas:56](../../../src/Vcl/Pdf4D.Vcl.PrintDialog.pas#L56)

The radio button that prints the pages from `EditFromPage` to `EditToPage`. Choosing it enables the two edits.

#### TPdf4DPrintDialogForm.EditFromPage

```delphi
EditFromPage: TEdit;
```

[Pdf4D.Vcl.PrintDialog.pas:57](../../../src/Vcl/Pdf4D.Vcl.PrintDialog.pas#L57)

The numeric edit with the 1-based first page of the range. Enabled only while `RadioButtonPages` is checked.

#### TPdf4DPrintDialogForm.EditToPage

```delphi
EditToPage: TEdit;
```

[Pdf4D.Vcl.PrintDialog.pas:58](../../../src/Vcl/Pdf4D.Vcl.PrintDialog.pas#L58)

The numeric edit with the 1-based last page of the range, inclusive. Enabled only while `RadioButtonPages` is checked.

#### TPdf4DPrintDialogForm.RadioButtonFit

```delphi
RadioButtonFit: TRadioButton;
```

[Pdf4D.Vcl.PrintDialog.pas:59](../../../src/Vcl/Pdf4D.Vcl.PrintDialog.pas#L59)

The radio button that scales each page to fit the printable area of the paper. Checked by default.

#### TPdf4DPrintDialogForm.RadioButtonActualSize

```delphi
RadioButtonActualSize: TRadioButton;
```

[Pdf4D.Vcl.PrintDialog.pas:60](../../../src/Vcl/Pdf4D.Vcl.PrintDialog.pas#L60)

The radio button that prints each page at its real size, which can be clipped on smaller paper.

#### TPdf4DPrintDialogForm.EditCopies

```delphi
EditCopies: TEdit;
```

[Pdf4D.Vcl.PrintDialog.pas:61](../../../src/Vcl/Pdf4D.Vcl.PrintDialog.pas#L61)

The numeric edit with the number of copies, 1 to `MaxPrintCopies` (999). It is coupled to `UpDownCopies`.

#### TPdf4DPrintDialogForm.UpDownCopies

```delphi
UpDownCopies: TUpDown;
```

[Pdf4D.Vcl.PrintDialog.pas:62](../../../src/Vcl/Pdf4D.Vcl.PrintDialog.pas#L62)

The up-down control of `EditCopies`, with a range of 1 to `MaxPrintCopies`.

#### TPdf4DPrintDialogForm.ButtonOk

```delphi
ButtonOk: TButton;
```

[Pdf4D.Vcl.PrintDialog.pas:63](../../../src/Vcl/Pdf4D.Vcl.PrintDialog.pas#L63)

The default button that closes the form with `mrOk`. Enabled only while `IsInputValid` is True.

#### TPdf4DPrintDialogForm.ButtonCancel

```delphi
ButtonCancel: TButton;
```

[Pdf4D.Vcl.PrintDialog.pas:64](../../../src/Vcl/Pdf4D.Vcl.PrintDialog.pas#L64)

The cancel button that closes the form with `mrCancel`; Escape presses it.

### Constructors

#### TPdf4DPrintDialogForm.CreateFor

```delphi
constructor CreateFor(const PageCount, CurrentPage: Integer; const PixelsPerInch: Integer = 0);
```

[Pdf4D.Vcl.PrintDialog.pas:68](../../../src/Vcl/Pdf4D.Vcl.PrintDialog.pas#L68)

Creates the form for a document with `PageCount` pages and the 0-based `CurrentPage`, with all pages, fit and 1 copy chosen. `PixelsPerInch` is the resolution of the monitor to scale to; 0 takes that of the active form. The caller owns and frees the form.

### Methods

#### TPdf4DPrintDialogForm.Load

```delphi
procedure Load(const Settings: TPdfPrintSettings);
```

[Pdf4D.Vcl.PrintDialog.pas:70](../../../src/Vcl/Pdf4D.Vcl.PrintDialog.pas#L70)

Puts the range, the pages, the scale and the copies of `Settings` on the form and updates the enabled state. `MaxDpi` and `Title` are not shown.

#### TPdf4DPrintDialogForm.ReadSettings

```delphi
function ReadSettings: TPdfPrintSettings;
```

[Pdf4D.Vcl.PrintDialog.pas:72](../../../src/Vcl/Pdf4D.Vcl.PrintDialog.pas#L72)

Returns the choice of the user as print settings. `MaxDpi` and `Title` keep the defaults of `TPdfPrintSettings.Default`, and a field that does not hold a number keeps its default.

#### TPdf4DPrintDialogForm.IsInputValid

```delphi
function IsInputValid: Boolean;
```

[Pdf4D.Vcl.PrintDialog.pas:74](../../../src/Vcl/Pdf4D.Vcl.PrintDialog.pas#L74)

Returns True when the copies are 1 to `MaxPrintCopies` and, for a page range, the from and to pages are numbers with 1 <= from <= to <= the page count.

#### TPdf4DPrintDialogForm.UpdateState

```delphi
procedure UpdateState;
```

[Pdf4D.Vcl.PrintDialog.pas:76](../../../src/Vcl/Pdf4D.Vcl.PrintDialog.pas#L76)

Enables the page edits while `RadioButtonPages` is checked, and `ButtonOk` while the input is valid.

#### TPdf4DPrintDialogForm.ApplyPrinter

```delphi
procedure ApplyPrinter;
```

[Pdf4D.Vcl.PrintDialog.pas:78](../../../src/Vcl/Pdf4D.Vcl.PrintDialog.pas#L78)

Makes the printer chosen in `ComboBoxPrinter` the current printer of `Vcl.Printers.Printer`. Does nothing when no printer is chosen.

## TPdf4DPrintProgressForm

`class` · [Pdf4D.Vcl.PrintDialog.pas:82](../../../src/Vcl/Pdf4D.Vcl.PrintDialog.pas#L82)

```delphi
TPdf4DPrintProgressForm = class(TForm)
```

The modeless window that shows the progress of a print job and lets the user cancel it. `TPdf4DPrintDialog` creates it when `ShowProgress` is True and closes it when the job is over; closing it with the window button counts as a cancel.

### Fields

#### TPdf4DPrintProgressForm.LabelStatus

```delphi
LabelStatus: TLabel;
```

[Pdf4D.Vcl.PrintDialog.pas:91](../../../src/Vcl/Pdf4D.Vcl.PrintDialog.pas#L91)

The label with the status of the job, such as `Printing page 2 of 5`.

#### TPdf4DPrintProgressForm.ProgressBar

```delphi
ProgressBar: TProgressBar;
```

[Pdf4D.Vcl.PrintDialog.pas:92](../../../src/Vcl/Pdf4D.Vcl.PrintDialog.pas#L92)

The progress bar of the job, from 0 to the number of pages to print.

#### TPdf4DPrintProgressForm.ButtonCancel

```delphi
ButtonCancel: TButton;
```

[Pdf4D.Vcl.PrintDialog.pas:93](../../../src/Vcl/Pdf4D.Vcl.PrintDialog.pas#L93)

The button that asks to cancel the job; it disables itself when clicked.

### Constructors

#### TPdf4DPrintProgressForm.CreateFor

```delphi
constructor CreateFor(const OnCancel: TNotifyEvent; const PixelsPerInch: Integer = 0);
```

[Pdf4D.Vcl.PrintDialog.pas:96](../../../src/Vcl/Pdf4D.Vcl.PrintDialog.pas#L96)

Creates the window; `OnCancel` is called when the user cancels. `PixelsPerInch` is the resolution of the monitor to scale to, as for the print dialog form; 0 takes that of the active form.

### Methods

#### TPdf4DPrintProgressForm.SetProgress

```delphi
procedure SetProgress(const Printed, Total: Integer);
```

[Pdf4D.Vcl.PrintDialog.pas:98](../../../src/Vcl/Pdf4D.Vcl.PrintDialog.pas#L98)

Shows that `Printed` of `Total` pages are done, in the progress bar and in the status label.

#### TPdf4DPrintProgressForm.Dismiss

```delphi
procedure Dismiss;
```

[Pdf4D.Vcl.PrintDialog.pas:100](../../../src/Vcl/Pdf4D.Vcl.PrintDialog.pas#L100)

Closes and releases the window without calling the cancel handler. It is safe to call inside one of the events of the window, because the form is freed later through `Release`.

## TPdf4DPrintDialog

`class` · [Pdf4D.Vcl.PrintDialog.pas:104](../../../src/Vcl/Pdf4D.Vcl.PrintDialog.pas#L104)

```delphi
TPdf4DPrintDialog = class(TComponent)
```

A non-visual component that shows the print dialog for `Document` and prints it on the chosen printer, with a progress window. The job runs in bands without blocking the UI; `OnPrinted` or `OnPrintFailed` tell when it is over. UI thread only.

### Constructors

#### TPdf4DPrintDialog.Create

```delphi
constructor Create(Owner: TComponent); override;
```

[Pdf4D.Vcl.PrintDialog.pas:146](../../../src/Vcl/Pdf4D.Vcl.PrintDialog.pas#L146)

Creates the dialog with the default settings (all pages, fit, 1 copy, `DefaultMaxPrintDpi`), `ShowProgress` True and `MaxBandPixels` `DefaultMaxBandPixels`.

### Destructors

#### TPdf4DPrintDialog.Destroy

```delphi
destructor Destroy; override;
```

[Pdf4D.Vcl.PrintDialog.pas:148](../../../src/Vcl/Pdf4D.Vcl.PrintDialog.pas#L148)

Cancels a running job without calling `OnPrinted` or `OnPrintFailed`, frees the progress window and destroys the dialog.

### Methods

#### TPdf4DPrintDialog.Execute

```delphi
function Execute: Boolean;
```

[Pdf4D.Vcl.PrintDialog.pas:152](../../../src/Vcl/Pdf4D.Vcl.PrintDialog.pas#L152)

Shows the print dialog form modally with the current `Settings`. When the user confirms, it applies the chosen printer, stores the choice in `Settings`, starts printing as `Print` does and returns True; it returns False on cancel. Raises `EInvalidOpException` before the form shows when there is no document, a job runs or the document may not be printed.

#### TPdf4DPrintDialog.Print

```delphi
procedure Print(const Settings: TPdfPrintSettings);
```

[Pdf4D.Vcl.PrintDialog.pas:155](../../../src/Vcl/Pdf4D.Vcl.PrintDialog.pas#L155)

Starts printing with `Settings` on the printer of `Vcl.Printers`, without the dialog, and returns at once; an empty title becomes the file name of the document. `OnPrinted` or `OnPrintFailed` come when the job is over; a cancelled job gives neither. Raises `EInvalidOpException` without a document, while a job runs or when the document may not be printed; the job raises for a range outside the document.

#### TPdf4DPrintDialog.IsPrinting

```delphi
function IsPrinting: Boolean;
```

[Pdf4D.Vcl.PrintDialog.pas:156](../../../src/Vcl/Pdf4D.Vcl.PrintDialog.pas#L156)

Returns True while a print job of this dialog runs.

### Properties

#### TPdf4DPrintDialog.Settings

```delphi
property Settings: TPdfPrintSettings read FSettings write FSettings;
```

[Pdf4D.Vcl.PrintDialog.pas:163](../../../src/Vcl/Pdf4D.Vcl.PrintDialog.pas#L163)

The print settings: range, pages, scale, copies, maximum DPI and title. `Execute` fills the range, pages, scale and copies from the choice of the user, so that the next `Execute` starts with them.

#### TPdf4DPrintDialog.MaxBandPixels

```delphi
property MaxBandPixels: Int64 read FMaxBandPixels write FMaxBandPixels;
```

[Pdf4D.Vcl.PrintDialog.pas:165](../../../src/Vcl/Pdf4D.Vcl.PrintDialog.pas#L165)

The largest number of pixels of one rendered band of a page, which caps the memory of a print job; default `DefaultMaxBandPixels` (8 Mi pixels).

#### TPdf4DPrintDialog.ProgressForm

```delphi
property ProgressForm: TPdf4DPrintProgressForm read FProgressForm;
```

[Pdf4D.Vcl.PrintDialog.pas:167](../../../src/Vcl/Pdf4D.Vcl.PrintDialog.pas#L167)

The progress window of the running job; nil when there is none or `ShowProgress` is False. The dialog owns it.

#### TPdf4DPrintDialog.FreeWhenDone

```delphi
property FreeWhenDone: Boolean read FIsFreeWhenDone write FIsFreeWhenDone;
```

[Pdf4D.Vcl.PrintDialog.pas:169](../../../src/Vcl/Pdf4D.Vcl.PrintDialog.pas#L169)

True to make the dialog free itself when the running job is over, after its events. Meant for a dialog that nobody else holds, as `TPdf4DPrintAction` creates; default False.

#### TPdf4DPrintDialog.Document

```delphi
property Document: TPdf4DCustomDocument read FDocument write SetDocument;
```

[Pdf4D.Vcl.PrintDialog.pas:172](../../../src/Vcl/Pdf4D.Vcl.PrintDialog.pas#L172)

The document to print. The dialog is told when the document is freed and then sets it to nil.

#### TPdf4DPrintDialog.RangeKind

```delphi
property RangeKind: TPdfPrintRangeKind read GetRangeKind write SetRangeKind default TPdfPrintRangeKind.All;
```

[Pdf4D.Vcl.PrintDialog.pas:173](../../../src/Vcl/Pdf4D.Vcl.PrintDialog.pas#L173)

Which pages to print: `All`, `Current` (the current page of the document) or `Pages` (the range in `Settings.FromPage` to `ToPage`). Default `All`.

#### TPdf4DPrintDialog.Scale

```delphi
property Scale: TPdfPrintScale read GetScale write SetScale default TPdfPrintScale.Fit;
```

[Pdf4D.Vcl.PrintDialog.pas:174](../../../src/Vcl/Pdf4D.Vcl.PrintDialog.pas#L174)

How a page is put on the paper: `Fit` scales it to the printable area, `ActualSize` prints it at its real size. Default `Fit`.

#### TPdf4DPrintDialog.Copies

```delphi
property Copies: Integer read GetCopies write SetCopies default 1;
```

[Pdf4D.Vcl.PrintDialog.pas:175](../../../src/Vcl/Pdf4D.Vcl.PrintDialog.pas#L175)

The number of copies; default 1. The printer driver makes the copies, and a driver that cannot prints one.

#### TPdf4DPrintDialog.MaxDpi

```delphi
property MaxDpi: Integer read GetMaxDpi write SetMaxDpi default DefaultMaxPrintDpi;
```

[Pdf4D.Vcl.PrintDialog.pas:176](../../../src/Vcl/Pdf4D.Vcl.PrintDialog.pas#L176)

The highest resolution in dots per inch at which pages are rendered for the printer; a finer printer gets the render stretched. Default `DefaultMaxPrintDpi` (300).

#### TPdf4DPrintDialog.ShowProgress

```delphi
property ShowProgress: Boolean read FShowProgress write FShowProgress default True;
```

[Pdf4D.Vcl.PrintDialog.pas:177](../../../src/Vcl/Pdf4D.Vcl.PrintDialog.pas#L177)

True to show the progress window with a cancel button while a job runs, and an error message when it fails without an `OnPrintFailed` handler. Default True.

#### TPdf4DPrintDialog.OnPrinted

```delphi
property OnPrinted: TNotifyEvent read FOnPrinted write FOnPrinted;
```

[Pdf4D.Vcl.PrintDialog.pas:178](../../../src/Vcl/Pdf4D.Vcl.PrintDialog.pas#L178)

Occurs when a print job has completed; not for a cancelled or failed job.

#### TPdf4DPrintDialog.OnPrintFailed

```delphi
property OnPrintFailed: TPdfPrintFailedEvent read FOnPrintFailed write FOnPrintFailed;
```

[Pdf4D.Vcl.PrintDialog.pas:179](../../../src/Vcl/Pdf4D.Vcl.PrintDialog.pas#L179)

Occurs when a print job fails, with the reason in `ErrorMessage`. Without a handler the dialog shows the error in a message box, but only while `ShowProgress` is True.

## Constants

```delphi
MaxPrintCopies = 999;
```

[Pdf4D.Vcl.PrintDialog.pas:21](../../../src/Vcl/Pdf4D.Vcl.PrintDialog.pas#L21)

The highest number of copies that the print dialog form accepts: 999.
