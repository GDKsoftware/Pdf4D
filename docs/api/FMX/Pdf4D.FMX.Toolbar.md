# Pdf4D.FMX.Toolbar

Source: [src/FMX/Pdf4D.FMX.Toolbar.pas](../../../src/FMX/Pdf4D.FMX.Toolbar.pas) · Package: `Pdf4D.FMX`

Holds the FMX toolbar for a viewer, with page navigation, a page number field, zoom, rotation, search and print. Add it above a page view and link it to the document, the page view and, for the search button, a search bar.

## Types

| Type | Kind |
|---|---|
| [TPdf4DToolbarButton](#tpdf4dtoolbarbutton) | enum |
| [TPdf4DToolbarButtons](#tpdf4dtoolbarbuttons) | set |
| [TPdf4DToolbar](#tpdf4dtoolbar) | class |

## TPdf4DToolbarButton

`enum` · [Pdf4D.FMX.Toolbar.pas:29](../../../src/FMX/Pdf4D.FMX.Toolbar.pas#L29)

```delphi
TPdf4DToolbarButton = (Navigation, PageNumber, Zoom, Rotate, Search, Print);
```

A group of controls that the toolbar can show. `Navigation` is the first, previous, next and last page buttons; `PageNumber` the page field with the page count; `Zoom` the zoom out and in buttons around the zoom box; `Rotate` the two rotate buttons; `Search` and `Print` one button each.

## TPdf4DToolbarButtons

`set` · [Pdf4D.FMX.Toolbar.pas:30](../../../src/FMX/Pdf4D.FMX.Toolbar.pas#L30)

```delphi
TPdf4DToolbarButtons = set of TPdf4DToolbarButton;
```

The set of control groups that `TPdf4DToolbar.Buttons` shows. All groups by default.

## TPdf4DToolbar

`class` · [Pdf4D.FMX.Toolbar.pas:35](../../../src/FMX/Pdf4D.FMX.Toolbar.pas#L35)

```delphi
TPdf4DToolbar = class(TToolBar)
```

A `TToolBar` for a viewer whose buttons run actions of its own on `Document`, `PageView` and `SearchBar`, with icons from an image list it makes. The zoom box is an editable combo box: a zoom between the steps shows as text, and a typed zoom applies on Enter. The toolbar enables its buttons from the actions when the application is idle.

### Constructors

#### TPdf4DToolbar.Create

```delphi
constructor Create(Owner: TComponent); override;
```

[Pdf4D.FMX.Toolbar.pas:132](../../../src/FMX/Pdf4D.FMX.Toolbar.pas#L132)

Creates the toolbar with all button groups, its icons, its actions, its link to a document, and builds the row of controls. It subscribes to the idle message to keep the button state up to date.

### Destructors

#### TPdf4DToolbar.Destroy

```delphi
destructor Destroy; override;
```

[Pdf4D.FMX.Toolbar.pas:133](../../../src/FMX/Pdf4D.FMX.Toolbar.pas#L133)

Removes the toolbar as zoom listener of its page view, unsubscribes from the idle message, and frees the toolbar with its controls and actions.

### Methods

#### TPdf4DToolbar.RowCount

```delphi
function RowCount: Integer;
```

[Pdf4D.FMX.Toolbar.pas:152](../../../src/FMX/Pdf4D.FMX.Toolbar.pas#L152)

Returns the number of controls in the row of the toolbar, as made by the last build of `Buttons`.

### Properties

#### TPdf4DToolbar.ButtonFirst

```delphi
property ButtonFirst: TSpeedButton read FButtonFirst;
```

[Pdf4D.FMX.Toolbar.pas:136](../../../src/FMX/Pdf4D.FMX.Toolbar.pas#L136)

The button that goes to the first page; nil when `Buttons` leaves out `Navigation`. The toolbar owns it and frees it on a rebuild.

#### TPdf4DToolbar.ButtonPrior

```delphi
property ButtonPrior: TSpeedButton read FButtonPrior;
```

[Pdf4D.FMX.Toolbar.pas:137](../../../src/FMX/Pdf4D.FMX.Toolbar.pas#L137)

The button that goes to the previous page; nil when `Buttons` leaves out `Navigation`. The toolbar owns it and frees it on a rebuild.

#### TPdf4DToolbar.ButtonNext

```delphi
property ButtonNext: TSpeedButton read FButtonNext;
```

[Pdf4D.FMX.Toolbar.pas:138](../../../src/FMX/Pdf4D.FMX.Toolbar.pas#L138)

The button that goes to the next page; nil when `Buttons` leaves out `Navigation`. The toolbar owns it and frees it on a rebuild.

#### TPdf4DToolbar.ButtonLast

```delphi
property ButtonLast: TSpeedButton read FButtonLast;
```

[Pdf4D.FMX.Toolbar.pas:139](../../../src/FMX/Pdf4D.FMX.Toolbar.pas#L139)

The button that goes to the last page; nil when `Buttons` leaves out `Navigation`. The toolbar owns it and frees it on a rebuild.

#### TPdf4DToolbar.ButtonZoomOut

```delphi
property ButtonZoomOut: TSpeedButton read FButtonZoomOut;
```

[Pdf4D.FMX.Toolbar.pas:140](../../../src/FMX/Pdf4D.FMX.Toolbar.pas#L140)

The button that zooms the page view out; nil when `Buttons` leaves out `Zoom`. The toolbar owns it and frees it on a rebuild.

#### TPdf4DToolbar.ButtonZoomIn

```delphi
property ButtonZoomIn: TSpeedButton read FButtonZoomIn;
```

[Pdf4D.FMX.Toolbar.pas:141](../../../src/FMX/Pdf4D.FMX.Toolbar.pas#L141)

The button that zooms the page view in; nil when `Buttons` leaves out `Zoom`. The toolbar owns it and frees it on a rebuild.

#### TPdf4DToolbar.ButtonRotateCounterclockwise

```delphi
property ButtonRotateCounterclockwise: TSpeedButton read FButtonRotateCounterclockwise;
```

[Pdf4D.FMX.Toolbar.pas:142](../../../src/FMX/Pdf4D.FMX.Toolbar.pas#L142)

The button that turns the view counterclockwise; nil when `Buttons` leaves out `Rotate`. The toolbar owns it and frees it on a rebuild.

#### TPdf4DToolbar.ButtonRotateClockwise

```delphi
property ButtonRotateClockwise: TSpeedButton read FButtonRotateClockwise;
```

[Pdf4D.FMX.Toolbar.pas:143](../../../src/FMX/Pdf4D.FMX.Toolbar.pas#L143)

The button that turns the view clockwise; nil when `Buttons` leaves out `Rotate`. The toolbar owns it and frees it on a rebuild.

#### TPdf4DToolbar.ButtonSearch

```delphi
property ButtonSearch: TSpeedButton read FButtonSearch;
```

[Pdf4D.FMX.Toolbar.pas:144](../../../src/FMX/Pdf4D.FMX.Toolbar.pas#L144)

The button that moves the focus to the search bar; nil when `Buttons` leaves out `Search`. The toolbar owns it and frees it on a rebuild.

#### TPdf4DToolbar.ButtonPrint

```delphi
property ButtonPrint: TSpeedButton read FButtonPrint;
```

[Pdf4D.FMX.Toolbar.pas:145](../../../src/FMX/Pdf4D.FMX.Toolbar.pas#L145)

The button that shows the print dialog; nil when `Buttons` leaves out `Print`. The toolbar owns it and frees it on a rebuild.

#### TPdf4DToolbar.EditPage

```delphi
property EditPage: TEdit read FEditPage;
```

[Pdf4D.FMX.Toolbar.pas:146](../../../src/FMX/Pdf4D.FMX.Toolbar.pas#L146)

The field with the 1-based number of the current page. Enter goes to the typed page, Escape or leaving the field shows the current page again; nil when `Buttons` leaves out `PageNumber`.

#### TPdf4DToolbar.LabelPages

```delphi
property LabelPages: TLabel read FLabelPages;
```

[Pdf4D.FMX.Toolbar.pas:147](../../../src/FMX/Pdf4D.FMX.Toolbar.pas#L147)

The label with the page count of the document, next to `EditPage`; nil when `Buttons` leaves out `PageNumber`. The toolbar owns it.

#### TPdf4DToolbar.ComboZoom

```delphi
property ComboZoom: TComboEdit read FComboZoom;
```

[Pdf4D.FMX.Toolbar.pas:148](../../../src/FMX/Pdf4D.FMX.Toolbar.pas#L148)

The editable zoom box with the zoom steps and the fit modes. Choosing an item, leaving it after typing, or Enter applies the zoom to the page view; Escape shows the current zoom again; nil when `Buttons` leaves out `Zoom`.

#### TPdf4DToolbar.Icons

```delphi
property Icons: TImageList read FIcons;
```

[Pdf4D.FMX.Toolbar.pas:150](../../../src/FMX/Pdf4D.FMX.Toolbar.pas#L150)

The image list with the 16 by 16 icons of the buttons, loaded from the resources of the package. The toolbar owns it.

#### TPdf4DToolbar.Document

```delphi
property Document: TPdf4DCustomDocument read FDocument write SetDocument;
```

[Pdf4D.FMX.Toolbar.pas:155](../../../src/FMX/Pdf4D.FMX.Toolbar.pas#L155)

The document that the navigation, page number and print controls work on; nil by default. When the document is freed the property becomes nil.

#### TPdf4DToolbar.PageView

```delphi
property PageView: TPdf4DPageView read FPageView write SetPageView;
```

[Pdf4D.FMX.Toolbar.pas:156](../../../src/FMX/Pdf4D.FMX.Toolbar.pas#L156)

The page view that the zoom and rotate controls work on; nil by default. The toolbar follows its zoom as a zoom listener; when the page view is freed the property becomes nil.

#### TPdf4DToolbar.SearchBar

```delphi
property SearchBar: TPdf4DSearchBar read FSearchBar write SetSearchBar;
```

[Pdf4D.FMX.Toolbar.pas:157](../../../src/FMX/Pdf4D.FMX.Toolbar.pas#L157)

The search bar that the search button focuses; nil by default. When the search bar is freed the property becomes nil.

#### TPdf4DToolbar.PrintDialog

```delphi
property PrintDialog: TPdf4DPrintDialog read GetPrintDialog write SetPrintDialog;
```

[Pdf4D.FMX.Toolbar.pas:159](../../../src/FMX/Pdf4D.FMX.Toolbar.pas#L159)

The print dialog that the print button shows. When nil, the print action makes a dialog of its own.

#### TPdf4DToolbar.Buttons

```delphi
property Buttons: TPdf4DToolbarButtons read FButtons write SetButtons default [Low(TPdf4DToolbarButton)..High(TPdf4DToolbarButton)];
```

[Pdf4D.FMX.Toolbar.pas:160](../../../src/FMX/Pdf4D.FMX.Toolbar.pas#L160)

The groups of controls the toolbar shows; all groups by default. Changing it frees the controls and builds the row again, so references to the old controls become invalid; while the form loads, the build waits until loading is done.
