# Pdf4D.FMX.Actions

Source: [src/FMX/Pdf4D.FMX.Actions.pas](../../../src/FMX/Pdf4D.FMX.Actions.pas) · Package: `Pdf4D.FMX`

Holds the FMX actions of the viewer: zoom, rotate, copy, page navigation, print and search. Put them in an action list to drive menus and buttons of your own; `TPdf4DToolbar` uses them for its buttons.

## Types

| Type | Kind |
|---|---|
| [TPdf4DPageViewAction](#tpdf4dpageviewaction) | class |
| [TPdf4DZoomInAction](#tpdf4dzoominaction) | class |
| [TPdf4DZoomOutAction](#tpdf4dzoomoutaction) | class |
| [TPdf4DZoomFitWidthAction](#tpdf4dzoomfitwidthaction) | class |
| [TPdf4DZoomFitPageAction](#tpdf4dzoomfitpageaction) | class |
| [TPdf4DRotateClockwiseAction](#tpdf4drotateclockwiseaction) | class |
| [TPdf4DRotateCounterclockwiseAction](#tpdf4drotatecounterclockwiseaction) | class |
| [TPdf4DCopyAction](#tpdf4dcopyaction) | class |
| [TPdf4DDocumentAction](#tpdf4ddocumentaction) | class |
| [TPdf4DFirstPageAction](#tpdf4dfirstpageaction) | class |
| [TPdf4DPriorPageAction](#tpdf4dpriorpageaction) | class |
| [TPdf4DNextPageAction](#tpdf4dnextpageaction) | class |
| [TPdf4DLastPageAction](#tpdf4dlastpageaction) | class |
| [TPdf4DPrintAction](#tpdf4dprintaction) | class |
| [TPdf4DSearchAction](#tpdf4dsearchaction) | class |
| [TPdfActionShortCuts](#tpdfactionshortcuts) | class |

## TPdf4DPageViewAction

`class` · [Pdf4D.FMX.Actions.pas:23](../../../src/FMX/Pdf4D.FMX.Actions.pas#L23)

```delphi
TPdf4DPageViewAction = class(TCustomAction)
```

The abstract base of the actions that work on a page view: the one in `PageView`, or the focused page view when `PageView` is nil. An update enables the action when its command applies to the document of that view; an `OnExecute` handler replaces the standard behaviour. The commands are those of `TPdfViewerCommands`.

### Constructors

#### TPdf4DPageViewAction.Create

```delphi
constructor Create(Owner: TComponent); override;
```

[Pdf4D.FMX.Actions.pas:46](../../../src/FMX/Pdf4D.FMX.Actions.pas#L46)

Creates the action with `DisableIfNoHandler` False, so it stays enabled without an `OnExecute` handler.

### Methods

#### TPdf4DPageViewAction.HandlesTarget

```delphi
function HandlesTarget(Target: TObject): Boolean; override;
```

[Pdf4D.FMX.Actions.pas:47](../../../src/FMX/Pdf4D.FMX.Actions.pas#L47)

Returns True when there is a page view to act on: `PageView`, or else `Target` when it is a `TPdf4DPageView`.

#### TPdf4DPageViewAction.ExecuteTarget

```delphi
procedure ExecuteTarget(Target: TObject); override;
```

[Pdf4D.FMX.Actions.pas:48](../../../src/FMX/Pdf4D.FMX.Actions.pas#L48)

Runs the command on `PageView`, or on `Target` when `PageView` is nil and `Target` is a page view. Does nothing when the command does not apply to that view.

#### TPdf4DPageViewAction.UpdateTarget

```delphi
procedure UpdateTarget(Target: TObject); override;
```

[Pdf4D.FMX.Actions.pas:49](../../../src/FMX/Pdf4D.FMX.Actions.pas#L49)

Sets `Enabled` to whether the command applies to `PageView`, or to `Target` when `PageView` is nil and `Target` is a page view; the fit actions also set `Checked`.

#### TPdf4DPageViewAction.Execute

```delphi
function Execute: Boolean; override;
```

[Pdf4D.FMX.Actions.pas:50](../../../src/FMX/Pdf4D.FMX.Actions.pas#L50)

Runs the action. Returns False when it is not supported, is suspended or is disabled after an update, so a shortcut goes on to the focused control; with an `OnExecute` handler or without a page view the inherited behaviour runs.

#### TPdf4DPageViewAction.Update

```delphi
function Update: Boolean; override;
```

[Pdf4D.FMX.Actions.pas:51](../../../src/FMX/Pdf4D.FMX.Actions.pas#L51)

Updates `Enabled` (and `Checked` for the fit actions) from the page view to act on, or disables the action when there is none. An `OnUpdate` handler takes its place; returns True.

### Properties

#### TPdf4DPageViewAction.PageView

```delphi
property PageView: TPdf4DPageView read FPageView write SetPageView;
```

[Pdf4D.FMX.Actions.pas:54](../../../src/FMX/Pdf4D.FMX.Actions.pas#L54)

The page view the action works on; nil by default, which means the page view that has the focus in the active form. When the page view is freed the property becomes nil.

### Inherited members made visible

`Text`, `Checked`, `Enabled`, `Hint`, `ImageIndex`, `ShortCut`, `SecondaryShortCuts`, `Visible`, `OnExecute`, `OnUpdate`.

## TPdf4DZoomInAction

`class` · [Pdf4D.FMX.Actions.pas:67](../../../src/FMX/Pdf4D.FMX.Actions.pas#L67)

```delphi
TPdf4DZoomInAction = class(TPdf4DPageViewAction)
```

Zooms the page view in to the next zoom step. Its shortcut is Ctrl with the plus key (`vkEqual`).

### Constructors

#### TPdf4DZoomInAction.Create

```delphi
constructor Create(Owner: TComponent); override;
```

[Pdf4D.FMX.Actions.pas:71](../../../src/FMX/Pdf4D.FMX.Actions.pas#L71)

Creates the action with its text, the shortcut Ctrl+plus and a hint that names the shortcut.

## TPdf4DZoomOutAction

`class` · [Pdf4D.FMX.Actions.pas:74](../../../src/FMX/Pdf4D.FMX.Actions.pas#L74)

```delphi
TPdf4DZoomOutAction = class(TPdf4DPageViewAction)
```

Zooms the page view out to the previous zoom step. Its shortcut is Ctrl+minus.

### Constructors

#### TPdf4DZoomOutAction.Create

```delphi
constructor Create(Owner: TComponent); override;
```

[Pdf4D.FMX.Actions.pas:78](../../../src/FMX/Pdf4D.FMX.Actions.pas#L78)

Creates the action with its text, the shortcut Ctrl+minus and a hint that names the shortcut.

## TPdf4DZoomFitWidthAction

`class` · [Pdf4D.FMX.Actions.pas:81](../../../src/FMX/Pdf4D.FMX.Actions.pas#L81)

```delphi
TPdf4DZoomFitWidthAction = class(TPdf4DPageViewAction)
```

Sets the zoom mode of the page view to fit the page width. `Checked` is True while the page view is in that mode.

### Constructors

#### TPdf4DZoomFitWidthAction.Create

```delphi
constructor Create(Owner: TComponent); override;
```

[Pdf4D.FMX.Actions.pas:86](../../../src/FMX/Pdf4D.FMX.Actions.pas#L86)

Creates the action with its text and hint; it has no shortcut.

## TPdf4DZoomFitPageAction

`class` · [Pdf4D.FMX.Actions.pas:89](../../../src/FMX/Pdf4D.FMX.Actions.pas#L89)

```delphi
TPdf4DZoomFitPageAction = class(TPdf4DPageViewAction)
```

Sets the zoom mode of the page view to fit the whole page. `Checked` is True while the page view is in that mode.

### Constructors

#### TPdf4DZoomFitPageAction.Create

```delphi
constructor Create(Owner: TComponent); override;
```

[Pdf4D.FMX.Actions.pas:94](../../../src/FMX/Pdf4D.FMX.Actions.pas#L94)

Creates the action with its text and hint; it has no shortcut.

## TPdf4DRotateClockwiseAction

`class` · [Pdf4D.FMX.Actions.pas:97](../../../src/FMX/Pdf4D.FMX.Actions.pas#L97)

```delphi
TPdf4DRotateClockwiseAction = class(TPdf4DPageViewAction)
```

Turns the view of the page view 90 degrees clockwise. The document itself does not change.

### Constructors

#### TPdf4DRotateClockwiseAction.Create

```delphi
constructor Create(Owner: TComponent); override;
```

[Pdf4D.FMX.Actions.pas:101](../../../src/FMX/Pdf4D.FMX.Actions.pas#L101)

Creates the action with its text and hint; it has no shortcut.

## TPdf4DRotateCounterclockwiseAction

`class` · [Pdf4D.FMX.Actions.pas:104](../../../src/FMX/Pdf4D.FMX.Actions.pas#L104)

```delphi
TPdf4DRotateCounterclockwiseAction = class(TPdf4DPageViewAction)
```

Turns the view of the page view 90 degrees counterclockwise. The document itself does not change.

### Constructors

#### TPdf4DRotateCounterclockwiseAction.Create

```delphi
constructor Create(Owner: TComponent); override;
```

[Pdf4D.FMX.Actions.pas:108](../../../src/FMX/Pdf4D.FMX.Actions.pas#L108)

Creates the action with its text and hint; it has no shortcut.

## TPdf4DCopyAction

`class` · [Pdf4D.FMX.Actions.pas:113](../../../src/FMX/Pdf4D.FMX.Actions.pas#L113)

```delphi
TPdf4DCopyAction = class(TPdf4DPageViewAction)
```

Copies the selected text of the page view to the clipboard. It is enabled when there is a selection and the document allows copying; its shortcut Ctrl+C works only while the page view has the focus, so Ctrl+C in an edit copies the text of the edit.

### Constructors

#### TPdf4DCopyAction.Create

```delphi
constructor Create(Owner: TComponent); override;
```

[Pdf4D.FMX.Actions.pas:118](../../../src/FMX/Pdf4D.FMX.Actions.pas#L118)

Creates the action with its text, the shortcut Ctrl+C and a hint that names the shortcut.

### Methods

#### TPdf4DCopyAction.HandlesTarget

```delphi
function HandlesTarget(Target: TObject): Boolean; override;
```

[Pdf4D.FMX.Actions.pas:119](../../../src/FMX/Pdf4D.FMX.Actions.pas#L119)

Returns True when the inherited check finds a page view and, for a call without a target, that page view has the focus. This keeps Ctrl+C with an edit that has the focus.

#### TPdf4DCopyAction.HandleShortCut

```delphi
function HandleShortCut: Boolean; override;
```

[Pdf4D.FMX.Actions.pas:120](../../../src/FMX/Pdf4D.FMX.Actions.pas#L120)

Handles the shortcut only while the page view to act on has the focus; returns False otherwise, so the key goes on to the focused control.

## TPdf4DDocumentAction

`class` · [Pdf4D.FMX.Actions.pas:124](../../../src/FMX/Pdf4D.FMX.Actions.pas#L124)

```delphi
TPdf4DDocumentAction = class(TCustomAction)
```

The abstract base of the actions that work on a document. It is disabled while `Document` is nil or not open, and an `OnExecute` handler replaces the standard behaviour.

### Constructors

#### TPdf4DDocumentAction.Create

```delphi
constructor Create(Owner: TComponent); override;
```

[Pdf4D.FMX.Actions.pas:139](../../../src/FMX/Pdf4D.FMX.Actions.pas#L139)

Creates the action with `DisableIfNoHandler` False, so it stays enabled without an `OnExecute` handler.

### Methods

#### TPdf4DDocumentAction.Execute

```delphi
function Execute: Boolean; override;
```

[Pdf4D.FMX.Actions.pas:140](../../../src/FMX/Pdf4D.FMX.Actions.pas#L140)

Runs the command on `Document`. Returns False when the action is not supported, is suspended or is disabled after an update; with an `OnExecute` handler or without a document the inherited behaviour runs.

#### TPdf4DDocumentAction.Update

```delphi
function Update: Boolean; override;
```

[Pdf4D.FMX.Actions.pas:141](../../../src/FMX/Pdf4D.FMX.Actions.pas#L141)

Sets `Enabled` to whether the command applies to `Document`, which needs an open document. An `OnUpdate` handler takes its place; returns True.

### Properties

#### TPdf4DDocumentAction.Document

```delphi
property Document: TPdf4DCustomDocument read FDocument write SetDocument;
```

[Pdf4D.FMX.Actions.pas:144](../../../src/FMX/Pdf4D.FMX.Actions.pas#L144)

The document the action works on; nil by default, which disables the action. When the document is freed the property becomes nil.

### Inherited members made visible

`Text`, `Enabled`, `Hint`, `ImageIndex`, `ShortCut`, `SecondaryShortCuts`, `Visible`, `OnExecute`, `OnUpdate`.

## TPdf4DFirstPageAction

`class` · [Pdf4D.FMX.Actions.pas:156](../../../src/FMX/Pdf4D.FMX.Actions.pas#L156)

```delphi
TPdf4DFirstPageAction = class(TPdf4DDocumentAction)
```

Makes the first page of the document current. Enabled when the document is open and the current page is not the first.

### Constructors

#### TPdf4DFirstPageAction.Create

```delphi
constructor Create(Owner: TComponent); override;
```

[Pdf4D.FMX.Actions.pas:160](../../../src/FMX/Pdf4D.FMX.Actions.pas#L160)

Creates the action with its text and hint; it has no shortcut.

## TPdf4DPriorPageAction

`class` · [Pdf4D.FMX.Actions.pas:163](../../../src/FMX/Pdf4D.FMX.Actions.pas#L163)

```delphi
TPdf4DPriorPageAction = class(TPdf4DDocumentAction)
```

Makes the previous page of the document current. Enabled when the document is open and the current page is not the first.

### Constructors

#### TPdf4DPriorPageAction.Create

```delphi
constructor Create(Owner: TComponent); override;
```

[Pdf4D.FMX.Actions.pas:167](../../../src/FMX/Pdf4D.FMX.Actions.pas#L167)

Creates the action with its text and a hint that names the Page Up key; the action itself gets no shortcut.

## TPdf4DNextPageAction

`class` · [Pdf4D.FMX.Actions.pas:170](../../../src/FMX/Pdf4D.FMX.Actions.pas#L170)

```delphi
TPdf4DNextPageAction = class(TPdf4DDocumentAction)
```

Makes the next page of the document current. Enabled when the document is open and the current page is not the last.

### Constructors

#### TPdf4DNextPageAction.Create

```delphi
constructor Create(Owner: TComponent); override;
```

[Pdf4D.FMX.Actions.pas:174](../../../src/FMX/Pdf4D.FMX.Actions.pas#L174)

Creates the action with its text and a hint that names the Page Down key; the action itself gets no shortcut.

## TPdf4DLastPageAction

`class` · [Pdf4D.FMX.Actions.pas:177](../../../src/FMX/Pdf4D.FMX.Actions.pas#L177)

```delphi
TPdf4DLastPageAction = class(TPdf4DDocumentAction)
```

Makes the last page of the document current. Enabled when the document is open and the current page is not the last.

### Constructors

#### TPdf4DLastPageAction.Create

```delphi
constructor Create(Owner: TComponent); override;
```

[Pdf4D.FMX.Actions.pas:181](../../../src/FMX/Pdf4D.FMX.Actions.pas#L181)

Creates the action with its text and hint; it has no shortcut.

## TPdf4DPrintAction

`class` · [Pdf4D.FMX.Actions.pas:186](../../../src/FMX/Pdf4D.FMX.Actions.pas#L186)

```delphi
TPdf4DPrintAction = class(TPdf4DDocumentAction)
```

Shows a print dialog and prints what the user chooses; enabled when the document is open and may be printed. It uses `PrintDialog`, or a dialog of its own when that is nil, which frees itself when its print job ends.

### Constructors

#### TPdf4DPrintAction.Create

```delphi
constructor Create(Owner: TComponent); override;
```

[Pdf4D.FMX.Actions.pas:202](../../../src/FMX/Pdf4D.FMX.Actions.pas#L202)

Creates the action with its text, the shortcut Ctrl+P and a hint that names the shortcut.

### Methods

#### TPdf4DPrintAction.HandleShortCut

```delphi
function HandleShortCut: Boolean; override;
```

[Pdf4D.FMX.Actions.pas:203](../../../src/FMX/Pdf4D.FMX.Actions.pas#L203)

Handles the shortcut only while the focus is inside `FocusScope`, or always when `FocusScope` is nil.

### Properties

#### TPdf4DPrintAction.FocusScope

```delphi
property FocusScope: TControl read FFocusScope write SetFocusScope;
```

[Pdf4D.FMX.Actions.pas:206](../../../src/FMX/Pdf4D.FMX.Actions.pas#L206)

The control inside which the focus must be for the shortcut to work; nil by default, which lets the shortcut work everywhere. When the control is freed the property becomes nil.

#### TPdf4DPrintAction.PrintDialog

```delphi
property PrintDialog: TPdf4DPrintDialog read FPrintDialog write SetPrintDialog;
```

[Pdf4D.FMX.Actions.pas:209](../../../src/FMX/Pdf4D.FMX.Actions.pas#L209)

The print dialog to show; nil by default, which makes the action create a dialog of its own each time. The action gives the dialog its document, unless the application gave the dialog another one.

## TPdf4DSearchAction

`class` · [Pdf4D.FMX.Actions.pas:213](../../../src/FMX/Pdf4D.FMX.Actions.pas#L213)

```delphi
TPdf4DSearchAction = class(TCustomAction)
```

Makes the search bar visible and puts the cursor in its query field. Its shortcut is Ctrl+F; it is enabled when `SearchBar` is set and its document is open.

### Constructors

#### TPdf4DSearchAction.Create

```delphi
constructor Create(Owner: TComponent); override;
```

[Pdf4D.FMX.Actions.pas:225](../../../src/FMX/Pdf4D.FMX.Actions.pas#L225)

Creates the action with its text, the shortcut Ctrl+F, a hint that names the shortcut, and `DisableIfNoHandler` False.

### Methods

#### TPdf4DSearchAction.Execute

```delphi
function Execute: Boolean; override;
```

[Pdf4D.FMX.Actions.pas:226](../../../src/FMX/Pdf4D.FMX.Actions.pas#L226)

Makes `SearchBar` visible and focuses its query field. Returns False when the action is not supported, is suspended or is disabled after an update; with an `OnExecute` handler or without a search bar the inherited behaviour runs.

#### TPdf4DSearchAction.Update

```delphi
function Update: Boolean; override;
```

[Pdf4D.FMX.Actions.pas:227](../../../src/FMX/Pdf4D.FMX.Actions.pas#L227)

Sets `Enabled` to True when `SearchBar` is set and its document is open. An `OnUpdate` handler takes its place; returns True.

#### TPdf4DSearchAction.HandleShortCut

```delphi
function HandleShortCut: Boolean; override;
```

[Pdf4D.FMX.Actions.pas:228](../../../src/FMX/Pdf4D.FMX.Actions.pas#L228)

Handles the shortcut only while the focus is inside `FocusScope`, or always when `FocusScope` is nil.

### Properties

#### TPdf4DSearchAction.FocusScope

```delphi
property FocusScope: TControl read FFocusScope write SetFocusScope;
```

[Pdf4D.FMX.Actions.pas:231](../../../src/FMX/Pdf4D.FMX.Actions.pas#L231)

The control inside which the focus must be for the shortcut to work; nil by default, which lets the shortcut work everywhere. When the control is freed the property becomes nil.

#### TPdf4DSearchAction.SearchBar

```delphi
property SearchBar: TPdf4DSearchBar read FSearchBar write SetSearchBar;
```

[Pdf4D.FMX.Actions.pas:234](../../../src/FMX/Pdf4D.FMX.Actions.pas#L234)

The search bar to show and focus; nil by default, which disables the action. When the search bar is freed the property becomes nil.

### Inherited members made visible

`Text`, `Enabled`, `Hint`, `ImageIndex`, `ShortCut`, `SecondaryShortCuts`, `Visible`, `OnExecute`, `OnUpdate`.

## TPdfActionShortCuts

`class` · [Pdf4D.FMX.Actions.pas:247](../../../src/FMX/Pdf4D.FMX.Actions.pas#L247)

```delphi
TPdfActionShortCuts = class
```

A static helper that builds the shortcuts of the actions and their display text. It is never instantiated.

### Methods

#### TPdfActionShortCuts.WithCtrl

```delphi
class function WithCtrl(const Key: Word): TShortCut; static;
```

[Pdf4D.FMX.Actions.pas:250](../../../src/FMX/Pdf4D.FMX.Actions.pas#L250)

Returns the shortcut of `Key` with Ctrl.

#### TPdfActionShortCuts.Plain

```delphi
class function Plain(const Key: Word): TShortCut; static;
```

[Pdf4D.FMX.Actions.pas:251](../../../src/FMX/Pdf4D.FMX.Actions.pas#L251)

Returns the shortcut of `Key` without a modifier.

#### TPdfActionShortCuts.ToText

```delphi
class function ToText(const ShortCut: TShortCut): string; static;
```

[Pdf4D.FMX.Actions.pas:253](../../../src/FMX/Pdf4D.FMX.Actions.pas#L253)

Returns the text that the platform shows for `ShortCut`, such as `Ctrl+P`. Returns an empty string when the platform has no menu service.
