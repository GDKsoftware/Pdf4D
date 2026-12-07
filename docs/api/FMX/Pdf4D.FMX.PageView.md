# Pdf4D.FMX.PageView

Source: [src/FMX/Pdf4D.FMX.PageView.pas](../../../src/FMX/Pdf4D.FMX.PageView.pas) · Package: `Pdf4D.FMX`

Holds the FMX control that shows the pages of a document. It is the centre of an FMX viewer: link it to a document and it renders, scrolls, zooms and lets the user select text and click links.

## Types

| Type | Kind |
|---|---|
| [TPdf4DPageView](#tpdf4dpageview) | class |

## TPdf4DPageView

`class` · [Pdf4D.FMX.PageView.pas:32](../../../src/FMX/Pdf4D.FMX.PageView.pas#L32)

```delphi
TPdf4DPageView = class(TPdfFmxViewControl, IPdfViewHost)
```

Shows the pages of the linked document and handles mouse, wheel and keyboard input. A thin shell around `TPdfPageViewController`: FMX works in logical units and the controller in device pixels, so positions are multiplied by the form scale on the way in and divided by it on the way out.

### Constructors

#### TPdf4DPageView.Create

```delphi
constructor Create(Owner: TComponent); override;
```

[Pdf4D.FMX.PageView.pas:120](../../../src/FMX/Pdf4D.FMX.PageView.pas#L120)

Creates the control with its controller, its zoom listener list and hidden scroll bars on the right and at the bottom. The control can take the focus, is a tab stop, captures the mouse and takes mouse input.

### Destructors

#### TPdf4DPageView.Destroy

```delphi
destructor Destroy; override;
```

[Pdf4D.FMX.PageView.pas:121](../../../src/FMX/Pdf4D.FMX.PageView.pas#L121)

Clears the events, detaches the document and frees the control. The controller, the zoom listener list and the font are freed after the inherited destructor, so a zoom listener can still unregister while it is told that the control goes.

### Methods

#### TPdf4DPageView.ZoomIn

```delphi
procedure ZoomIn;
```

[Pdf4D.FMX.PageView.pas:123](../../../src/FMX/Pdf4D.FMX.PageView.pas#L123)

Zooms in to the next step of `PdfZoomSteps` (10% to 800%) around the centre of the viewport and sets `ZoomMode` to `Factor`. Above the last step the zoom becomes `MaxZoom`, 8.

#### TPdf4DPageView.ZoomOut

```delphi
procedure ZoomOut;
```

[Pdf4D.FMX.PageView.pas:124](../../../src/FMX/Pdf4D.FMX.PageView.pas#L124)

Zooms out to the previous step of `PdfZoomSteps` (10% to 800%) around the centre of the viewport and sets `ZoomMode` to `Factor`. Below the first step the zoom becomes `MinZoom`, 0.1.

#### TPdf4DPageView.RotateClockwise

```delphi
procedure RotateClockwise;
```

[Pdf4D.FMX.PageView.pas:125](../../../src/FMX/Pdf4D.FMX.PageView.pas#L125)

Turns the view 90 degrees clockwise, keeping the centre of the viewport in place. It changes `ViewRotation`, not the document.

#### TPdf4DPageView.RotateCounterclockwise

```delphi
procedure RotateCounterclockwise;
```

[Pdf4D.FMX.PageView.pas:126](../../../src/FMX/Pdf4D.FMX.PageView.pas#L126)

Turns the view 90 degrees counterclockwise, keeping the centre of the viewport in place. It changes `ViewRotation`, not the document.

#### TPdf4DPageView.GoToPage

```delphi
procedure GoToPage(const PageIndex: Integer);
```

[Pdf4D.FMX.PageView.pas:127](../../../src/FMX/Pdf4D.FMX.PageView.pas#L127)

Scrolls to the 0-based page `PageIndex` and makes it the current page of the document. An index out of range is clamped to the first or last page; nothing happens while no document is laid out.

#### TPdf4DPageView.ScrollIntoView

```delphi
procedure ScrollIntoView(const PageIndex: Integer; const Quads: TArray<TPdfQuad>);
```

[Pdf4D.FMX.PageView.pas:128](../../../src/FMX/Pdf4D.FMX.PageView.pas#L128)

Scrolls so that `Quads` on the 0-based page `PageIndex` are in view, centred as far as the content allows. Does nothing when they are fully in view already or no document is laid out.

#### TPdf4DPageView.CopyToClipboard

```delphi
procedure CopyToClipboard;
```

[Pdf4D.FMX.PageView.pas:130](../../../src/FMX/Pdf4D.FMX.PageView.pas#L130)

Puts the selected text on the clipboard. Does nothing without a selection, without a document, or when the document does not allow copying; a platform without a clipboard service gives a warning in the log of the document instead.

#### TPdf4DPageView.TryGetSelection

```delphi
function TryGetSelection(out Selection: TPdfTextSelection): Boolean;
```

[Pdf4D.FMX.PageView.pas:131](../../../src/FMX/Pdf4D.FMX.PageView.pas#L131)

Returns True and the current text selection in `Selection` when there is one, else False.

#### TPdf4DPageView.AddZoomListener

```delphi
procedure AddZoomListener(const Listener: TNotifyEvent);
```

[Pdf4D.FMX.PageView.pas:133](../../../src/FMX/Pdf4D.FMX.PageView.pas#L133)

Adds `Listener` to the handlers called after each change of `Zoom` or `ZoomMode`, after `OnZoomChanged`. Use it when several parties follow the zoom; a listener may remove itself while it is called.

#### TPdf4DPageView.RemoveZoomListener

```delphi
procedure RemoveZoomListener(const Listener: TNotifyEvent);
```

[Pdf4D.FMX.PageView.pas:134](../../../src/FMX/Pdf4D.FMX.PageView.pas#L134)

Removes `Listener` from the zoom listeners. Nothing happens when it was not added.

#### TPdf4DPageView.HandleMouseMove

```delphi
procedure HandleMouseMove(const LocalPoint: TPointF);
```

[Pdf4D.FMX.PageView.pas:141](../../../src/FMX/Pdf4D.FMX.PageView.pas#L141)

Passes a pointer move at `LocalPoint`, in local logical units, to the controller, which updates the hover, the cursor and a drag selection. The mouse calls it; gestures can call it too.

#### TPdf4DPageView.HandleMouseDown

```delphi
procedure HandleMouseDown(const LocalPoint: TPointF);
```

[Pdf4D.FMX.PageView.pas:142](../../../src/FMX/Pdf4D.FMX.PageView.pas#L142)

Passes a press of the left button at `LocalPoint`, in local logical units, to the controller, which may start a text selection. The left mouse button calls it.

#### TPdf4DPageView.HandleMouseUp

```delphi
procedure HandleMouseUp(const LocalPoint: TPointF);
```

[Pdf4D.FMX.PageView.pas:143](../../../src/FMX/Pdf4D.FMX.PageView.pas#L143)

Passes a release of the left button at `LocalPoint`, in local logical units, to the controller, which finishes a selection or a click on a link. The left mouse button calls it.

#### TPdf4DPageView.HandleMouseLeave

```delphi
procedure HandleMouseLeave;
```

[Pdf4D.FMX.PageView.pas:144](../../../src/FMX/Pdf4D.FMX.PageView.pas#L144)

Tells the controller that the pointer left the control, so it clears the hover.

#### TPdf4DPageView.HandleWheel

```delphi
procedure HandleWheel(const WheelDelta: Integer; const Ctrl: Boolean; const LocalPoint: TPointF);
```

[Pdf4D.FMX.PageView.pas:146](../../../src/FMX/Pdf4D.FMX.PageView.pas#L146)

Scrolls vertically by `WheelDelta` (120 per notch, positive for the wheel up), or zooms around `LocalPoint` one step per notch when `Ctrl` is True. Does nothing while no document is laid out or for a delta of 0.

#### TPdf4DPageView.HandleSidewaysWheel

```delphi
procedure HandleSidewaysWheel(const WheelDelta: Integer);
```

[Pdf4D.FMX.PageView.pas:148](../../../src/FMX/Pdf4D.FMX.PageView.pas#L148)

Scrolls horizontally by `WheelDelta`, 120 per notch, three lines of 40 logical units per notch; the wheel up goes to the left. The wheel with Shift calls it.

#### TPdf4DPageView.HandleKey

```delphi
function HandleKey(const Key: Word; const KeyChar: Char; const Shift: TShiftState): Boolean;
```

[Pdf4D.FMX.PageView.pas:150](../../../src/FMX/Pdf4D.FMX.PageView.pas#L150)

Handles a key: the arrows, Page Up/Down, Home and End scroll; Ctrl+C copies; Ctrl+A selects the text of the current page; Ctrl with plus, minus or 0 zooms in, out or to 100%. Returns True when the key was used.

### Properties

#### TPdf4DPageView.Controller

```delphi
property Controller: TPdfPageViewController read FController;
```

[Pdf4D.FMX.PageView.pas:153](../../../src/FMX/Pdf4D.FMX.PageView.pas#L153)

The controller that lays out, renders and paints the pages. The control owns it; it lives as long as the control.

#### TPdf4DPageView.VScrollBar

```delphi
property VScrollBar: TScrollBar read FVScrollBar;
```

[Pdf4D.FMX.PageView.pas:154](../../../src/FMX/Pdf4D.FMX.PageView.pas#L154)

The vertical scroll bar, shown only when the content is taller than the control. The control owns it and sets its values; it is not stored with the form.

#### TPdf4DPageView.HScrollBar

```delphi
property HScrollBar: TScrollBar read FHScrollBar;
```

[Pdf4D.FMX.PageView.pas:155](../../../src/FMX/Pdf4D.FMX.PageView.pas#L155)

The horizontal scroll bar, shown only when the content is wider than the control. The control owns it and sets its values; it is not stored with the form.

#### TPdf4DPageView.Document

```delphi
property Document: TPdf4DCustomDocument read FDocument write SetDocument;
```

[Pdf4D.FMX.PageView.pas:158](../../../src/FMX/Pdf4D.FMX.PageView.pas#L158)

The document to show; nil by default. A document that is already open is shown at once; when the document is freed the property becomes nil.

#### TPdf4DPageView.ZoomMode

```delphi
property ZoomMode: TPdfZoomMode read GetZoomMode write SetZoomMode default TPdfZoomMode.FitWidth;
```

[Pdf4D.FMX.PageView.pas:159](../../../src/FMX/Pdf4D.FMX.PageView.pas#L159)

How the zoom is chosen: `Factor` uses `Zoom`, `FitWidth` fits the page width in the control, `FitPage` fits the whole page. `FitWidth` by default.

#### TPdf4DPageView.Zoom

```delphi
property Zoom: Single read GetZoom write SetZoom stored IsZoomStored;
```

[Pdf4D.FMX.PageView.pas:161](../../../src/FMX/Pdf4D.FMX.PageView.pas#L161)

The zoom factor, where 1.0 is the real size; clamped to 0.1 to 8. Setting it sets `ZoomMode` to `Factor`, and it is stored with the form only in that mode.

#### TPdf4DPageView.ViewRotation

```delphi
property ViewRotation: Integer read GetViewRotation write SetViewRotation default 0;
```

[Pdf4D.FMX.PageView.pas:162](../../../src/FMX/Pdf4D.FMX.PageView.pas#L162)

The rotation of the view in degrees clockwise: 0, 90, 180 or 270; 0 by default. Another value raises `EArgumentException`; it does not change the document.

#### TPdf4DPageView.ScrollMode

```delphi
property ScrollMode: TPdfScrollMode read GetScrollMode write SetScrollMode default TPdfScrollMode.Continuous;
```

[Pdf4D.FMX.PageView.pas:163](../../../src/FMX/Pdf4D.FMX.PageView.pas#L163)

`Continuous` shows all pages in one scrolling column, `SinglePage` shows one page at a time. `Continuous` by default.

#### TPdf4DPageView.HoverEnabled

```delphi
property HoverEnabled: Boolean read GetHoverEnabled write SetHoverEnabled default True;
```

[Pdf4D.FMX.PageView.pas:164](../../../src/FMX/Pdf4D.FMX.PageView.pas#L164)

True when the text under the pointer is highlighted and `OnHoverChanged` is raised; True by default. Setting it to False clears the hover.

#### TPdf4DPageView.SelectionEnabled

```delphi
property SelectionEnabled: Boolean read GetSelectionEnabled write SetSelectionEnabled default True;
```

[Pdf4D.FMX.PageView.pas:165](../../../src/FMX/Pdf4D.FMX.PageView.pas#L165)

True when the user can select text with the mouse or Ctrl+A; True by default. Setting it to False clears the selection.

#### TPdf4DPageView.FollowInternalLinks

```delphi
property FollowInternalLinks: Boolean read GetFollowInternalLinks write SetFollowInternalLinks default True;
```

[Pdf4D.FMX.PageView.pas:166](../../../src/FMX/Pdf4D.FMX.PageView.pas#L166)

True when a click on a link to a page of the same document makes that page current, after `OnLinkClick`; True by default.

#### TPdf4DPageView.HoverColor

```delphi
property HoverColor: TAlphaColor read GetHoverColor write SetHoverColor default $FF1E90FF;
```

[Pdf4D.FMX.PageView.pas:167](../../../src/FMX/Pdf4D.FMX.PageView.pas#L167)

The colour that highlights the text under the pointer; `$FF1E90FF` by default. Setting it repaints the control.

#### TPdf4DPageView.SelectionColor

```delphi
property SelectionColor: TAlphaColor read GetSelectionColor write SetSelectionColor default $663399FF;
```

[Pdf4D.FMX.PageView.pas:168](../../../src/FMX/Pdf4D.FMX.PageView.pas#L168)

The colour of the selected text; `$663399FF`, translucent, by default. Setting it repaints the control.

#### TPdf4DPageView.SearchHitColor

```delphi
property SearchHitColor: TAlphaColor read GetSearchHitColor write SetSearchHitColor default $66FFD700;
```

[Pdf4D.FMX.PageView.pas:169](../../../src/FMX/Pdf4D.FMX.PageView.pas#L169)

The colour of the search hits; `$66FFD700`, translucent, by default. Setting it repaints the control.

#### TPdf4DPageView.CurrentSearchHitColor

```delphi
property CurrentSearchHitColor: TAlphaColor read GetCurrentSearchHitColor write SetCurrentSearchHitColor default $99FF8C00;
```

[Pdf4D.FMX.PageView.pas:170](../../../src/FMX/Pdf4D.FMX.PageView.pas#L170)

The colour of the current search hit; `$99FF8C00`, translucent, by default. Setting it repaints the control.

#### TPdf4DPageView.BackgroundColor

```delphi
property BackgroundColor: TAlphaColor read GetBackgroundColor write SetBackgroundColor default $FFE0E0E0;
```

[Pdf4D.FMX.PageView.pas:171](../../../src/FMX/Pdf4D.FMX.PageView.pas#L171)

The colour around and between the pages; `$FFE0E0E0` by default. Setting it repaints the control.

#### TPdf4DPageView.OnTextSelected

```delphi
property OnTextSelected: TPdfTextSelectedEvent read FOnTextSelected write FOnTextSelected;
```

[Pdf4D.FMX.PageView.pas:172](../../../src/FMX/Pdf4D.FMX.PageView.pas#L172)

Occurs when the user selected text, with the selection. `Sender` is the page view.

#### TPdf4DPageView.OnHoverChanged

```delphi
property OnHoverChanged: TPdfHoverChangedEvent read FOnHoverChanged write FOnHoverChanged;
```

[Pdf4D.FMX.PageView.pas:173](../../../src/FMX/Pdf4D.FMX.PageView.pas#L173)

Occurs when the text under the pointer changes; `HasSegment` is False when the pointer is over no text. `Sender` is the page view.

#### TPdf4DPageView.OnLinkClick

```delphi
property OnLinkClick: TPdfLinkClickEvent read FOnLinkClick write FOnLinkClick;
```

[Pdf4D.FMX.PageView.pas:174](../../../src/FMX/Pdf4D.FMX.PageView.pas#L174)

Occurs when the user clicks a link, with the link. An internal link is followed after the event when `FollowInternalLinks` is True; other links are left to the handler.

#### TPdf4DPageView.OnZoomChanged

```delphi
property OnZoomChanged: TNotifyEvent read FOnZoomChanged write FOnZoomChanged;
```

[Pdf4D.FMX.PageView.pas:175](../../../src/FMX/Pdf4D.FMX.PageView.pas#L175)

Occurs after a change of `Zoom` or `ZoomMode`, before the zoom listeners are called. It is meant for the owner of the page view; other parties use `AddZoomListener`.

### Inherited members made visible

`Align`, `Anchors`, `Enabled`, `Height`, `HitTest`, `Margins`, `Padding`, `PopupMenu`, `Position`, `Size`, `TabOrder`, `TabStop`, `Visible`, `Width`, `OnEnter`, `OnExit`.
