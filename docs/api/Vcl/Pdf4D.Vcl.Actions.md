# Pdf4D.Vcl.Actions

Source: [src/Vcl/Pdf4D.Vcl.Actions.pas](../../../src/Vcl/Pdf4D.Vcl.Actions.pas) · Package: `Pdf4D.Vcl`

Holds the standard VCL actions of the viewer: zoom, rotate, copy, page navigation, print and search. Put them in a `TActionList` or `TActionManager` to drive menus, buttons and shortcuts; each sets its own caption, hint and shortcut.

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

## TPdf4DPageViewAction

`class` · [Pdf4D.Vcl.Actions.pas:23](../../../src/Vcl/Pdf4D.Vcl.Actions.pas#L23)

```delphi
TPdf4DPageViewAction = class(TCustomAction)
```

The base class of the actions that work on a page view: the one in `PageView`, or the page view that has the focus in the active form when `PageView` is nil. On update the action is enabled when its command applies to that view and its document; an `OnExecute` or `OnUpdate` handler takes the place of the standard behaviour. When a command applies and what it does is in `TPdfViewerCommands`.

### Constructors

#### TPdf4DPageViewAction.Create

```delphi
constructor Create(Owner: TComponent); override;
```

[Pdf4D.Vcl.Actions.pas:46](../../../src/Vcl/Pdf4D.Vcl.Actions.pas#L46)

Creates the action with `DisableIfNoHandler` False, so that it works without an `OnExecute` handler.

### Methods

#### TPdf4DPageViewAction.HandlesTarget

```delphi
function HandlesTarget(Target: TObject): Boolean; override;
```

[Pdf4D.Vcl.Actions.pas:47](../../../src/Vcl/Pdf4D.Vcl.Actions.pas#L47)

Returns True when the action has a page view to act on: `PageView`, or `Target` itself when `PageView` is nil and `Target` is a `TPdf4DPageView`.

#### TPdf4DPageViewAction.ExecuteTarget

```delphi
procedure ExecuteTarget(Target: TObject); override;
```

[Pdf4D.Vcl.Actions.pas:48](../../../src/Vcl/Pdf4D.Vcl.Actions.pas#L48)

Runs the command on the page view of `PageView`, or on `Target` when that is nil and `Target` is a page view. Does nothing when the command does not apply.

#### TPdf4DPageViewAction.UpdateTarget

```delphi
procedure UpdateTarget(Target: TObject); override;
```

[Pdf4D.Vcl.Actions.pas:49](../../../src/Vcl/Pdf4D.Vcl.Actions.pas#L49)

Sets `Enabled` to whether the command applies to the page view of `PageView` or `Target`, and lets a descendant set more state, such as `Checked`.

#### TPdf4DPageViewAction.Execute

```delphi
function Execute: Boolean; override;
```

[Pdf4D.Vcl.Actions.pas:50](../../../src/Vcl/Pdf4D.Vcl.Actions.pas#L50)

Updates the action and returns False when it is suspended or disabled, so that a shortcut key goes on to the control with the focus. Otherwise calls `OnExecute` when assigned, else runs the command on the resolved page view, and returns True.

#### TPdf4DPageViewAction.Update

```delphi
function Update: Boolean; override;
```

[Pdf4D.Vcl.Actions.pas:51](../../../src/Vcl/Pdf4D.Vcl.Actions.pas#L51)

Calls `OnUpdate` when assigned. Otherwise enables the action when its command applies to the resolved page view, and disables it when there is no page view. Returns True.

### Properties

#### TPdf4DPageViewAction.PageView

```delphi
property PageView: TPdf4DPageView read FPageView write SetPageView;
```

[Pdf4D.Vcl.Actions.pas:54](../../../src/Vcl/Pdf4D.Vcl.Actions.pas#L54)

The page view that the action works on; nil means the page view that has the focus in the active form. The action is told when the page view is freed and then sets it to nil.

### Inherited members made visible

`Caption`, `Checked`, `Enabled`, `Hint`, `ImageIndex`, `ShortCut`, `SecondaryShortCuts`, `Visible`, `OnExecute`, `OnUpdate`.

## TPdf4DZoomInAction

`class` · [Pdf4D.Vcl.Actions.pas:67](../../../src/Vcl/Pdf4D.Vcl.Actions.pas#L67)

```delphi
TPdf4DZoomInAction = class(TPdf4DPageViewAction)
```

Zooms the page view in to the next zoom step. Caption `Zoom in`, shortcut Ctrl and the plus key of the main keyboard; enabled while the document is open.

### Constructors

#### TPdf4DZoomInAction.Create

```delphi
constructor Create(Owner: TComponent); override;
```

[Pdf4D.Vcl.Actions.pas:71](../../../src/Vcl/Pdf4D.Vcl.Actions.pas#L71)

Creates the action with its caption, the shortcut Ctrl+plus (main keyboard) and a hint that names the shortcut.

## TPdf4DZoomOutAction

`class` · [Pdf4D.Vcl.Actions.pas:74](../../../src/Vcl/Pdf4D.Vcl.Actions.pas#L74)

```delphi
TPdf4DZoomOutAction = class(TPdf4DPageViewAction)
```

Zooms the page view out to the previous zoom step. Caption `Zoom out`, shortcut Ctrl and the minus key of the main keyboard; enabled while the document is open.

### Constructors

#### TPdf4DZoomOutAction.Create

```delphi
constructor Create(Owner: TComponent); override;
```

[Pdf4D.Vcl.Actions.pas:78](../../../src/Vcl/Pdf4D.Vcl.Actions.pas#L78)

Creates the action with its caption, the shortcut Ctrl+minus (main keyboard) and a hint that names the shortcut.

## TPdf4DZoomFitWidthAction

`class` · [Pdf4D.Vcl.Actions.pas:81](../../../src/Vcl/Pdf4D.Vcl.Actions.pas#L81)

```delphi
TPdf4DZoomFitWidthAction = class(TPdf4DPageViewAction)
```

Sets the `ZoomMode` of the page view to `FitWidth`. It is checked while the page view is in that mode; enabled while the document is open.

### Constructors

#### TPdf4DZoomFitWidthAction.Create

```delphi
constructor Create(Owner: TComponent); override;
```

[Pdf4D.Vcl.Actions.pas:86](../../../src/Vcl/Pdf4D.Vcl.Actions.pas#L86)

Creates the action with the caption `Fit width` and its hint; it has no shortcut.

## TPdf4DZoomFitPageAction

`class` · [Pdf4D.Vcl.Actions.pas:89](../../../src/Vcl/Pdf4D.Vcl.Actions.pas#L89)

```delphi
TPdf4DZoomFitPageAction = class(TPdf4DPageViewAction)
```

Sets the `ZoomMode` of the page view to `FitPage`. It is checked while the page view is in that mode; enabled while the document is open.

### Constructors

#### TPdf4DZoomFitPageAction.Create

```delphi
constructor Create(Owner: TComponent); override;
```

[Pdf4D.Vcl.Actions.pas:94](../../../src/Vcl/Pdf4D.Vcl.Actions.pas#L94)

Creates the action with the caption `Fit page` and its hint; it has no shortcut.

## TPdf4DRotateClockwiseAction

`class` · [Pdf4D.Vcl.Actions.pas:97](../../../src/Vcl/Pdf4D.Vcl.Actions.pas#L97)

```delphi
TPdf4DRotateClockwiseAction = class(TPdf4DPageViewAction)
```

Turns the view of the page view 90 degrees clockwise; the document is not changed. Enabled while the document is open.

### Constructors

#### TPdf4DRotateClockwiseAction.Create

```delphi
constructor Create(Owner: TComponent); override;
```

[Pdf4D.Vcl.Actions.pas:101](../../../src/Vcl/Pdf4D.Vcl.Actions.pas#L101)

Creates the action with the caption and hint `Rotate clockwise`; it has no shortcut.

## TPdf4DRotateCounterclockwiseAction

`class` · [Pdf4D.Vcl.Actions.pas:104](../../../src/Vcl/Pdf4D.Vcl.Actions.pas#L104)

```delphi
TPdf4DRotateCounterclockwiseAction = class(TPdf4DPageViewAction)
```

Turns the view of the page view 90 degrees counterclockwise; the document is not changed. Enabled while the document is open.

### Constructors

#### TPdf4DRotateCounterclockwiseAction.Create

```delphi
constructor Create(Owner: TComponent); override;
```

[Pdf4D.Vcl.Actions.pas:108](../../../src/Vcl/Pdf4D.Vcl.Actions.pas#L108)

Creates the action with the caption and hint `Rotate counterclockwise`; it has no shortcut.

## TPdf4DCopyAction

`class` · [Pdf4D.Vcl.Actions.pas:113](../../../src/Vcl/Pdf4D.Vcl.Actions.pas#L113)

```delphi
TPdf4DCopyAction = class(TPdf4DPageViewAction)
```

Copies the selected text of the page view to the clipboard; enabled when there is a selection and the document allows copying. Its shortcut Ctrl+C works only while the page view has the focus, so that Ctrl+C in an edit of the form still copies the text of the edit.

### Constructors

#### TPdf4DCopyAction.Create

```delphi
constructor Create(Owner: TComponent); override;
```

[Pdf4D.Vcl.Actions.pas:118](../../../src/Vcl/Pdf4D.Vcl.Actions.pas#L118)

Creates the action with the caption `Copy`, the shortcut Ctrl+C and a hint that names the shortcut.

### Methods

#### TPdf4DCopyAction.HandleShortCut

```delphi
function HandleShortCut: Boolean; override;
```

[Pdf4D.Vcl.Actions.pas:119](../../../src/Vcl/Pdf4D.Vcl.Actions.pas#L119)

Handles the shortcut only while the resolved page view has the focus; otherwise returns False and the key goes on to the focused control.

## TPdf4DDocumentAction

`class` · [Pdf4D.Vcl.Actions.pas:123](../../../src/Vcl/Pdf4D.Vcl.Actions.pas#L123)

```delphi
TPdf4DDocumentAction = class(TCustomAction)
```

The base class of the actions that work on a document, such as page navigation and printing. It is disabled while `Document` is nil or not open; an `OnExecute` or `OnUpdate` handler takes the place of the standard behaviour.

### Methods

#### TPdf4DDocumentAction.Execute

```delphi
function Execute: Boolean; override;
```

[Pdf4D.Vcl.Actions.pas:138](../../../src/Vcl/Pdf4D.Vcl.Actions.pas#L138)

Updates the action and returns False when it is suspended or disabled, so that a shortcut key goes on to the focused control. Otherwise calls `OnExecute` when assigned, else runs the command on `Document`, and returns True.

#### TPdf4DDocumentAction.Update

```delphi
function Update: Boolean; override;
```

[Pdf4D.Vcl.Actions.pas:139](../../../src/Vcl/Pdf4D.Vcl.Actions.pas#L139)

Calls `OnUpdate` when assigned; otherwise sets `Enabled` to whether the command applies to `Document` now. Returns True.

### Properties

#### TPdf4DDocumentAction.Document

```delphi
property Document: TPdf4DCustomDocument read FDocument write SetDocument;
```

[Pdf4D.Vcl.Actions.pas:142](../../../src/Vcl/Pdf4D.Vcl.Actions.pas#L142)

The document that the action works on; nil disables the action. The action is told when the document is freed and then sets it to nil.

### Inherited members made visible

`Caption`, `Enabled`, `Hint`, `ImageIndex`, `ShortCut`, `SecondaryShortCuts`, `Visible`, `OnExecute`, `OnUpdate`.

## TPdf4DFirstPageAction

`class` · [Pdf4D.Vcl.Actions.pas:154](../../../src/Vcl/Pdf4D.Vcl.Actions.pas#L154)

```delphi
TPdf4DFirstPageAction = class(TPdf4DDocumentAction)
```

Makes the first page the current page of the document. Enabled while the document is open and the current page is not the first.

### Constructors

#### TPdf4DFirstPageAction.Create

```delphi
constructor Create(Owner: TComponent); override;
```

[Pdf4D.Vcl.Actions.pas:158](../../../src/Vcl/Pdf4D.Vcl.Actions.pas#L158)

Creates the action with the caption and hint `First page`; it has no shortcut.

## TPdf4DPriorPageAction

`class` · [Pdf4D.Vcl.Actions.pas:161](../../../src/Vcl/Pdf4D.Vcl.Actions.pas#L161)

```delphi
TPdf4DPriorPageAction = class(TPdf4DDocumentAction)
```

Makes the previous page the current page of the document. Enabled while the document is open and the current page is not the first.

### Constructors

#### TPdf4DPriorPageAction.Create

```delphi
constructor Create(Owner: TComponent); override;
```

[Pdf4D.Vcl.Actions.pas:165](../../../src/Vcl/Pdf4D.Vcl.Actions.pas#L165)

Creates the action with the caption `Previous page` and a hint that names the Page Up key. The action has no shortcut of its own; the page view handles that key.

## TPdf4DNextPageAction

`class` · [Pdf4D.Vcl.Actions.pas:168](../../../src/Vcl/Pdf4D.Vcl.Actions.pas#L168)

```delphi
TPdf4DNextPageAction = class(TPdf4DDocumentAction)
```

Makes the next page the current page of the document. Enabled while the document is open and the current page is not the last.

### Constructors

#### TPdf4DNextPageAction.Create

```delphi
constructor Create(Owner: TComponent); override;
```

[Pdf4D.Vcl.Actions.pas:172](../../../src/Vcl/Pdf4D.Vcl.Actions.pas#L172)

Creates the action with the caption `Next page` and a hint that names the Page Down key. The action has no shortcut of its own; the page view handles that key.

## TPdf4DLastPageAction

`class` · [Pdf4D.Vcl.Actions.pas:175](../../../src/Vcl/Pdf4D.Vcl.Actions.pas#L175)

```delphi
TPdf4DLastPageAction = class(TPdf4DDocumentAction)
```

Makes the last page the current page of the document. Enabled while the document is open and the current page is not the last.

### Constructors

#### TPdf4DLastPageAction.Create

```delphi
constructor Create(Owner: TComponent); override;
```

[Pdf4D.Vcl.Actions.pas:179](../../../src/Vcl/Pdf4D.Vcl.Actions.pas#L179)

Creates the action with the caption and hint `Last page`; it has no shortcut.

## TPdf4DPrintAction

`class` · [Pdf4D.Vcl.Actions.pas:184](../../../src/Vcl/Pdf4D.Vcl.Actions.pas#L184)

```delphi
TPdf4DPrintAction = class(TPdf4DDocumentAction)
```

Shows a print dialog for the document and prints what the user chooses; enabled while the document is open and may be printed. It uses `PrintDialog`, or a dialog of its own when that is nil, which frees itself when its print job is over.

### Constructors

#### TPdf4DPrintAction.Create

```delphi
constructor Create(Owner: TComponent); override;
```

[Pdf4D.Vcl.Actions.pas:200](../../../src/Vcl/Pdf4D.Vcl.Actions.pas#L200)

Creates the action with the caption `Print`, the shortcut Ctrl+P and a hint that names the shortcut.

### Methods

#### TPdf4DPrintAction.HandleShortCut

```delphi
function HandleShortCut: Boolean; override;
```

[Pdf4D.Vcl.Actions.pas:201](../../../src/Vcl/Pdf4D.Vcl.Actions.pas#L201)

Handles the shortcut only while the focus is inside `FocusScope`, or always when `FocusScope` is nil; otherwise returns False.

### Properties

#### TPdf4DPrintAction.FocusScope

```delphi
property FocusScope: TWinControl read FFocusScope write SetFocusScope;
```

[Pdf4D.Vcl.Actions.pas:204](../../../src/Vcl/Pdf4D.Vcl.Actions.pas#L204)

When set, the shortcut works only while the focused control is this control or lies inside it; nil (the default) lets it work anywhere. The action is told when the control is freed and then sets it to nil.

#### TPdf4DPrintAction.PrintDialog

```delphi
property PrintDialog: TPdf4DPrintDialog read FPrintDialog write SetPrintDialog;
```

[Pdf4D.Vcl.Actions.pas:207](../../../src/Vcl/Pdf4D.Vcl.Actions.pas#L207)

The print dialog that the action shows, which keeps the choices of the user between prints; nil makes the action create a dialog for each print. The action gives the dialog its `Document` unless the application set another document on it.

## TPdf4DSearchAction

`class` · [Pdf4D.Vcl.Actions.pas:211](../../../src/Vcl/Pdf4D.Vcl.Actions.pas#L211)

```delphi
TPdf4DSearchAction = class(TCustomAction)
```

Shows the search bar and puts the cursor in its query field, with its text selected. Caption `Search`, shortcut Ctrl+F; enabled while the document of the search bar is open.

### Constructors

#### TPdf4DSearchAction.Create

```delphi
constructor Create(Owner: TComponent); override;
```

[Pdf4D.Vcl.Actions.pas:223](../../../src/Vcl/Pdf4D.Vcl.Actions.pas#L223)

Creates the action with `DisableIfNoHandler` False, the caption `Search`, the shortcut Ctrl+F and a hint that names the shortcut.

### Methods

#### TPdf4DSearchAction.Execute

```delphi
function Execute: Boolean; override;
```

[Pdf4D.Vcl.Actions.pas:224](../../../src/Vcl/Pdf4D.Vcl.Actions.pas#L224)

Updates the action and returns False when it is suspended or disabled. Otherwise calls `OnExecute` when assigned or `SearchBar` is nil; else makes the search bar visible, focuses its query field and returns True.

#### TPdf4DSearchAction.Update

```delphi
function Update: Boolean; override;
```

[Pdf4D.Vcl.Actions.pas:225](../../../src/Vcl/Pdf4D.Vcl.Actions.pas#L225)

Calls `OnUpdate` when assigned; otherwise enables the action when `SearchBar` is set and its document is open. Returns True.

#### TPdf4DSearchAction.HandleShortCut

```delphi
function HandleShortCut: Boolean; override;
```

[Pdf4D.Vcl.Actions.pas:226](../../../src/Vcl/Pdf4D.Vcl.Actions.pas#L226)

Handles the shortcut only while the focus is inside `FocusScope`, or always when `FocusScope` is nil; otherwise returns False.

### Properties

#### TPdf4DSearchAction.FocusScope

```delphi
property FocusScope: TWinControl read FFocusScope write SetFocusScope;
```

[Pdf4D.Vcl.Actions.pas:229](../../../src/Vcl/Pdf4D.Vcl.Actions.pas#L229)

When set, the shortcut works only while the focused control is this control or lies inside it; nil (the default) lets it work anywhere. The action is told when the control is freed and then sets it to nil.

#### TPdf4DSearchAction.SearchBar

```delphi
property SearchBar: TPdf4DSearchBar read FSearchBar write SetSearchBar;
```

[Pdf4D.Vcl.Actions.pas:232](../../../src/Vcl/Pdf4D.Vcl.Actions.pas#L232)

The search bar that the action shows and focuses; nil disables the action unless `OnUpdate` enables it. The action is told when the search bar is freed and then sets it to nil.

### Inherited members made visible

`Caption`, `Enabled`, `Hint`, `ImageIndex`, `ShortCut`, `SecondaryShortCuts`, `Visible`, `OnExecute`, `OnUpdate`.
