# Pdf4D.Vcl.Toolbar

Source: [src/Vcl/Pdf4D.Vcl.Toolbar.pas](../../../src/Vcl/Pdf4D.Vcl.Toolbar.pas) · Package: `Pdf4D.Vcl`

Holds `TPdf4DToolbar`, a ready-made VCL toolbar for a viewer, and the set type that chooses its parts. Drop it on a form and link it to the document, page view, search bar and print dialog to get navigation, zoom, rotation, search and print without writing actions yourself.

## Types

| Type | Kind |
|---|---|
| [TPdf4DToolbarButton](#tpdf4dtoolbarbutton) | enum |
| [TPdf4DToolbarButtons](#tpdf4dtoolbarbuttons) | set |
| [TPdf4DToolbar](#tpdf4dtoolbar) | class |

## TPdf4DToolbarButton

`enum` · [Pdf4D.Vcl.Toolbar.pas:28](../../../src/Vcl/Pdf4D.Vcl.Toolbar.pas#L28)

```delphi
TPdf4DToolbarButton = (Navigation, PageNumber, Zoom, Rotate, Search, Print);
```

A part of `TPdf4DToolbar`. `Navigation` is the first, previous, next and last page buttons; `PageNumber` the page number field with the page count; `Zoom` the zoom out and in buttons with the zoom combo box; `Rotate` the two rotate buttons; `Search` and `Print` one button each.

## TPdf4DToolbarButtons

`set` · [Pdf4D.Vcl.Toolbar.pas:29](../../../src/Vcl/Pdf4D.Vcl.Toolbar.pas#L29)

```delphi
TPdf4DToolbarButtons = set of TPdf4DToolbarButton;
```

The set of parts that `TPdf4DToolbar` shows; see `TPdf4DToolbarButton`. The default of `Buttons` is all parts.

## TPdf4DToolbar

`class` · [Pdf4D.Vcl.Toolbar.pas:34](../../../src/Vcl/Pdf4D.Vcl.Toolbar.pas#L34)

```delphi
TPdf4DToolbar = class(TToolBar)
```

A `TToolBar` with the parts chosen in `Buttons`, in a fixed order. Its buttons run on actions that the toolbar owns and links to `Document`, `PageView`, `SearchBar` and `PrintDialog`; it follows the document and the zoom of the page view to keep the buttons, the page number and the zoom box up to date. The icons come from an image list that the toolbar makes and scales with the DPI, unless `Images` is set to another list before the buttons are made, in which case the buttons show text.

### Constructors

#### TPdf4DToolbar.Create

```delphi
constructor Create(Owner: TComponent); override;
```

[Pdf4D.Vcl.Toolbar.pas:130](../../../src/Vcl/Pdf4D.Vcl.Toolbar.pas#L130)

Creates the toolbar with all parts in `Buttons`, the image list with its own icons and the actions that it owns. The buttons themselves are made when the toolbar gets its window.

### Destructors

#### TPdf4DToolbar.Destroy

```delphi
destructor Destroy; override;
```

[Pdf4D.Vcl.Toolbar.pas:131](../../../src/Vcl/Pdf4D.Vcl.Toolbar.pas#L131)

Stops listening to the zoom of the page view, frees the document link and its lists, and destroys the toolbar with its buttons and actions.

### Properties

#### TPdf4DToolbar.ButtonFirst

```delphi
property ButtonFirst: TToolButton read FButtonFirst;
```

[Pdf4D.Vcl.Toolbar.pas:134](../../../src/Vcl/Pdf4D.Vcl.Toolbar.pas#L134)

The button that goes to the first page; nil when `Buttons` leaves out `Navigation` or before the buttons are made. Owned by the toolbar and replaced when it rebuilds.

#### TPdf4DToolbar.ButtonPrior

```delphi
property ButtonPrior: TToolButton read FButtonPrior;
```

[Pdf4D.Vcl.Toolbar.pas:135](../../../src/Vcl/Pdf4D.Vcl.Toolbar.pas#L135)

The button that goes to the previous page; nil when `Buttons` leaves out `Navigation` or before the buttons are made. Owned by the toolbar and replaced when it rebuilds.

#### TPdf4DToolbar.ButtonNext

```delphi
property ButtonNext: TToolButton read FButtonNext;
```

[Pdf4D.Vcl.Toolbar.pas:136](../../../src/Vcl/Pdf4D.Vcl.Toolbar.pas#L136)

The button that goes to the next page; nil when `Buttons` leaves out `Navigation` or before the buttons are made. Owned by the toolbar and replaced when it rebuilds.

#### TPdf4DToolbar.ButtonLast

```delphi
property ButtonLast: TToolButton read FButtonLast;
```

[Pdf4D.Vcl.Toolbar.pas:137](../../../src/Vcl/Pdf4D.Vcl.Toolbar.pas#L137)

The button that goes to the last page; nil when `Buttons` leaves out `Navigation` or before the buttons are made. Owned by the toolbar and replaced when it rebuilds.

#### TPdf4DToolbar.ButtonZoomOut

```delphi
property ButtonZoomOut: TToolButton read FButtonZoomOut;
```

[Pdf4D.Vcl.Toolbar.pas:138](../../../src/Vcl/Pdf4D.Vcl.Toolbar.pas#L138)

The zoom out button; nil when `Buttons` leaves out `Zoom` or before the buttons are made. Owned by the toolbar and replaced when it rebuilds.

#### TPdf4DToolbar.ButtonZoomIn

```delphi
property ButtonZoomIn: TToolButton read FButtonZoomIn;
```

[Pdf4D.Vcl.Toolbar.pas:139](../../../src/Vcl/Pdf4D.Vcl.Toolbar.pas#L139)

The zoom in button; nil when `Buttons` leaves out `Zoom` or before the buttons are made. Owned by the toolbar and replaced when it rebuilds.

#### TPdf4DToolbar.ButtonRotateCounterclockwise

```delphi
property ButtonRotateCounterclockwise: TToolButton read FButtonRotateCounterclockwise;
```

[Pdf4D.Vcl.Toolbar.pas:140](../../../src/Vcl/Pdf4D.Vcl.Toolbar.pas#L140)

The button that turns the view counterclockwise; nil when `Buttons` leaves out `Rotate` or before the buttons are made. Owned by the toolbar and replaced when it rebuilds.

#### TPdf4DToolbar.ButtonRotateClockwise

```delphi
property ButtonRotateClockwise: TToolButton read FButtonRotateClockwise;
```

[Pdf4D.Vcl.Toolbar.pas:141](../../../src/Vcl/Pdf4D.Vcl.Toolbar.pas#L141)

The button that turns the view clockwise; nil when `Buttons` leaves out `Rotate` or before the buttons are made. Owned by the toolbar and replaced when it rebuilds.

#### TPdf4DToolbar.ButtonSearch

```delphi
property ButtonSearch: TToolButton read FButtonSearch;
```

[Pdf4D.Vcl.Toolbar.pas:142](../../../src/Vcl/Pdf4D.Vcl.Toolbar.pas#L142)

The button that shows the search bar; nil when `Buttons` leaves out `Search` or before the buttons are made. Owned by the toolbar and replaced when it rebuilds.

#### TPdf4DToolbar.ButtonPrint

```delphi
property ButtonPrint: TToolButton read FButtonPrint;
```

[Pdf4D.Vcl.Toolbar.pas:143](../../../src/Vcl/Pdf4D.Vcl.Toolbar.pas#L143)

The button that shows the print dialog; nil when `Buttons` leaves out `Print` or before the buttons are made. Owned by the toolbar and replaced when it rebuilds.

#### TPdf4DToolbar.EditPage

```delphi
property EditPage: TEdit read FEditPage;
```

[Pdf4D.Vcl.Toolbar.pas:144](../../../src/Vcl/Pdf4D.Vcl.Toolbar.pas#L144)

The field with the 1-based number of the current page. Enter goes to the typed page, Escape or leaving the field restores the current number; a number that is not a page is ignored. Nil when `Buttons` leaves out `PageNumber` or before the buttons are made.

#### TPdf4DToolbar.LabelPages

```delphi
property LabelPages: TLabel read FLabelPages;
```

[Pdf4D.Vcl.Toolbar.pas:145](../../../src/Vcl/Pdf4D.Vcl.Toolbar.pas#L145)

The label after the page number field that shows the page count, as ` / n` (0 while no document is open). Nil when `Buttons` leaves out `PageNumber` or before the buttons are made.

#### TPdf4DToolbar.ComboZoom

```delphi
property ComboZoom: TComboBox read FComboZoom;
```

[Pdf4D.Vcl.Toolbar.pas:146](../../../src/Vcl/Pdf4D.Vcl.Toolbar.pas#L146)

The combo box with the zoom of the page view: Fit width, Fit page and the zoom steps from 10% to 800%. Choosing an item or typing a value and pressing Enter sets the zoom; Escape restores it. Nil when `Buttons` leaves out `Zoom` or before the buttons are made.

#### TPdf4DToolbar.Document

```delphi
property Document: TPdf4DCustomDocument read FDocument write SetDocument;
```

[Pdf4D.Vcl.Toolbar.pas:149](../../../src/Vcl/Pdf4D.Vcl.Toolbar.pas#L149)

The document that the navigation and print buttons and the page number field work on; the toolbar follows its changes. The toolbar is told when the document is freed and then sets it to nil.

#### TPdf4DToolbar.PageView

```delphi
property PageView: TPdf4DPageView read FPageView write SetPageView;
```

[Pdf4D.Vcl.Toolbar.pas:150](../../../src/Vcl/Pdf4D.Vcl.Toolbar.pas#L150)

The page view that the zoom and rotate buttons and the zoom box work on; the toolbar listens to its zoom changes. The toolbar is told when the page view is freed and then sets it to nil.

#### TPdf4DToolbar.SearchBar

```delphi
property SearchBar: TPdf4DSearchBar read FSearchBar write SetSearchBar;
```

[Pdf4D.Vcl.Toolbar.pas:151](../../../src/Vcl/Pdf4D.Vcl.Toolbar.pas#L151)

The search bar that the search button shows and focuses; the button is disabled while it is nil. The toolbar is told when the search bar is freed and then sets it to nil.

#### TPdf4DToolbar.PrintDialog

```delphi
property PrintDialog: TPdf4DPrintDialog read GetPrintDialog write SetPrintDialog;
```

[Pdf4D.Vcl.Toolbar.pas:153](../../../src/Vcl/Pdf4D.Vcl.Toolbar.pas#L153)

The print dialog that the print button shows, held by the print action of the toolbar; nil makes the action create a dialog of its own for each print.

#### TPdf4DToolbar.Buttons

```delphi
property Buttons: TPdf4DToolbarButtons read FButtons write SetButtons default [Low(TPdf4DToolbarButton)..High(TPdf4DToolbarButton)];
```

[Pdf4D.Vcl.Toolbar.pas:154](../../../src/Vcl/Pdf4D.Vcl.Toolbar.pas#L154)

The parts that the toolbar shows; default all parts. Changing it after the buttons are made rebuilds them, which frees and replaces the button and field controls.
