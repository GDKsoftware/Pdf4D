# Pdf4D.Vcl.PageView

Source: [src/Vcl/Pdf4D.Vcl.PageView.pas](../../../src/Vcl/Pdf4D.Vcl.PageView.pas) · Package: `Pdf4D.Vcl`

Holds `TPdf4DPageView`, the VCL control that shows the pages of a document, and the default colors of its hover frame and selection. It is the central control of a VCL viewer; link it to a `TPdf4DDocument`.

## Types

| Type | Kind |
|---|---|
| [TPdf4DPageView](#tpdf4dpageview) | class |

## TPdf4DPageView

`class` · [Pdf4D.Vcl.PageView.pas:36](../../../src/Vcl/Pdf4D.Vcl.PageView.pas#L36)

```delphi
TPdf4DPageView = class(TPdfVclViewControl, IPdfViewHost)
```

A window that shows the pages of its `Document` with scroll bars, zoom, rotation, text hover, text selection and links. It is a thin shell around `TPdfPageViewController`: it turns mouse, wheel, keyboard and scroll messages into controller calls and paints what the controller draws. In the form designer it paints a grey placeholder and renders nothing.

### Constructors

#### TPdf4DPageView.Create

```delphi
constructor Create(Owner: TComponent); override;
```

[Pdf4D.Vcl.PageView.pas:118](../../../src/Vcl/Pdf4D.Vcl.PageView.pas#L118)

Creates the control at 200 x 200 pixels, double buffered and with `TabStop` True, with the default hover and selection colors, and creates the controller that it owns.

### Destructors

#### TPdf4DPageView.Destroy

```delphi
destructor Destroy; override;
```

[Pdf4D.Vcl.PageView.pas:119](../../../src/Vcl/Pdf4D.Vcl.PageView.pas#L119)

Clears the events, detaches the document and destroys the window; the controller and the list of zoom listeners are freed last, so that a listener can still remove itself while the control goes.

### Methods

#### TPdf4DPageView.ZoomIn

```delphi
procedure ZoomIn;
```

[Pdf4D.Vcl.PageView.pas:121](../../../src/Vcl/Pdf4D.Vcl.PageView.pas#L121)

Zooms in to the next step of `PdfZoomSteps` (10% to 800%) around the centre of the view, and sets `ZoomMode` to `Factor`.

#### TPdf4DPageView.ZoomOut

```delphi
procedure ZoomOut;
```

[Pdf4D.Vcl.PageView.pas:122](../../../src/Vcl/Pdf4D.Vcl.PageView.pas#L122)

Zooms out to the previous step of `PdfZoomSteps` (10% to 800%) around the centre of the view, and sets `ZoomMode` to `Factor`.

#### TPdf4DPageView.RotateClockwise

```delphi
procedure RotateClockwise;
```

[Pdf4D.Vcl.PageView.pas:123](../../../src/Vcl/Pdf4D.Vcl.PageView.pas#L123)

Turns the view 90 degrees clockwise by changing `ViewRotation`; the document itself is not changed.

#### TPdf4DPageView.RotateCounterclockwise

```delphi
procedure RotateCounterclockwise;
```

[Pdf4D.Vcl.PageView.pas:124](../../../src/Vcl/Pdf4D.Vcl.PageView.pas#L124)

Turns the view 90 degrees counterclockwise by changing `ViewRotation`; the document itself is not changed.

#### TPdf4DPageView.GoToPage

```delphi
procedure GoToPage(const PageIndex: Integer);
```

[Pdf4D.Vcl.PageView.pas:125](../../../src/Vcl/Pdf4D.Vcl.PageView.pas#L125)

Shows the page with the 0-based `PageIndex`, clamped to the pages, and makes it the current page of the document. Does nothing while no document is laid out.

#### TPdf4DPageView.ScrollIntoView

```delphi
procedure ScrollIntoView(const PageIndex: Integer; const Quads: TArray<TPdfQuad>);
```

[Pdf4D.Vcl.PageView.pas:126](../../../src/Vcl/Pdf4D.Vcl.PageView.pas#L126)

Scrolls so that `Quads` (PDF user space) on page `PageIndex` are in view, centred as far as the content allows; nothing when they are fully in view already. In `SinglePage` mode it first makes that page the current page.

#### TPdf4DPageView.CopyToClipboard

```delphi
procedure CopyToClipboard;
```

[Pdf4D.Vcl.PageView.pas:128](../../../src/Vcl/Pdf4D.Vcl.PageView.pas#L128)

Puts the selected text on the clipboard. Does nothing without a selection or when the document does not allow copying; when another program holds the clipboard it beeps and writes a warning to the log of the document instead of raising.

#### TPdf4DPageView.AddZoomListener

```delphi
procedure AddZoomListener(const Listener: TNotifyEvent);
```

[Pdf4D.Vcl.PageView.pas:130](../../../src/Vcl/Pdf4D.Vcl.PageView.pas#L130)

Adds `Listener` to the handlers that are called after every change of `Zoom` or `ZoomMode`, after `OnZoomChanged`. Unlike `OnZoomChanged`, which belongs to the owner of the control, any number of parties can listen; a listener may remove itself while it is called.

#### TPdf4DPageView.RemoveZoomListener

```delphi
procedure RemoveZoomListener(const Listener: TNotifyEvent);
```

[Pdf4D.Vcl.PageView.pas:131](../../../src/Vcl/Pdf4D.Vcl.PageView.pas#L131)

Removes `Listener` from the zoom listeners; nothing happens when it is not there.

#### TPdf4DPageView.TryGetSelection

```delphi
function TryGetSelection(out Selection: TPdfTextSelection): Boolean;
```

[Pdf4D.Vcl.PageView.pas:132](../../../src/Vcl/Pdf4D.Vcl.PageView.pas#L132)

Returns True and the current text selection in `Selection` (page, text, and one quad per line in PDF user space). Returns False when nothing is selected.

### Properties

#### TPdf4DPageView.Controller

```delphi
property Controller: TPdfPageViewController read FController;
```

[Pdf4D.Vcl.PageView.pas:139](../../../src/Vcl/Pdf4D.Vcl.PageView.pas#L139)

The `TPdfPageViewController` that lays out, renders and paints the pages. The control owns it and frees it on destroy; use it for settings the control does not publish, such as `TileCacheBytes` or the search hit colors.

#### TPdf4DPageView.Document

```delphi
property Document: TPdf4DCustomDocument read FDocument write SetDocument;
```

[Pdf4D.Vcl.PageView.pas:142](../../../src/Vcl/Pdf4D.Vcl.PageView.pas#L142)

The document that the control shows; nil shows nothing. A document that is open already is shown at once. The control is told when the document is freed and then sets it to nil.

#### TPdf4DPageView.ZoomMode

```delphi
property ZoomMode: TPdfZoomMode read GetZoomMode write SetZoomMode default TPdfZoomMode.FitWidth;
```

[Pdf4D.Vcl.PageView.pas:143](../../../src/Vcl/Pdf4D.Vcl.PageView.pas#L143)

How the zoom is chosen: `Factor` uses `Zoom`, `FitWidth` fits the page width in the view and `FitPage` fits the whole page. Default `FitWidth`.

#### TPdf4DPageView.Zoom

```delphi
property Zoom: Single read GetZoom write SetZoom stored IsZoomStored;
```

[Pdf4D.Vcl.PageView.pas:145](../../../src/Vcl/Pdf4D.Vcl.PageView.pas#L145)

The zoom factor, where 1.0 is the real size; clamped to `MinZoom` (0.1) to `MaxZoom` (8). Setting it sets `ZoomMode` to `Factor`. It is stored in the form only while `ZoomMode` is `Factor`.

#### TPdf4DPageView.ViewRotation

```delphi
property ViewRotation: Integer read GetViewRotation write SetViewRotation default 0;
```

[Pdf4D.Vcl.PageView.pas:146](../../../src/Vcl/Pdf4D.Vcl.PageView.pas#L146)

The extra rotation of the view in degrees: 0, 90, 180 or 270; default 0. Another value raises `EArgumentException`. It does not change the document.

#### TPdf4DPageView.ScrollMode

```delphi
property ScrollMode: TPdfScrollMode read GetScrollMode write SetScrollMode default TPdfScrollMode.Continuous;
```

[Pdf4D.Vcl.PageView.pas:147](../../../src/Vcl/Pdf4D.Vcl.PageView.pas#L147)

`Continuous` shows all pages under each other in one scrolling column; `SinglePage` shows the current page only. Default `Continuous`.

#### TPdf4DPageView.HoverEnabled

```delphi
property HoverEnabled: Boolean read GetHoverEnabled write SetHoverEnabled default True;
```

[Pdf4D.Vcl.PageView.pas:148](../../../src/Vcl/Pdf4D.Vcl.PageView.pas#L148)

True when the text segment under the mouse pointer gets a frame in `HoverColor` and `OnHoverChanged` is called. Default True; turning it off removes the current hover.

#### TPdf4DPageView.SelectionEnabled

```delphi
property SelectionEnabled: Boolean read GetSelectionEnabled write SetSelectionEnabled default True;
```

[Pdf4D.Vcl.PageView.pas:149](../../../src/Vcl/Pdf4D.Vcl.PageView.pas#L149)

True when the user can select text with the mouse and Ctrl+A. Default True; turning it off clears the selection.

#### TPdf4DPageView.FollowInternalLinks

```delphi
property FollowInternalLinks: Boolean read GetFollowInternalLinks write SetFollowInternalLinks default True;
```

[Pdf4D.Vcl.PageView.pas:150](../../../src/Vcl/Pdf4D.Vcl.PageView.pas#L150)

True when a click on a GoTo link makes its target page the current page, after `OnLinkClick`. Default True; links to a URI are never followed by the control.

#### TPdf4DPageView.HoverColor

```delphi
property HoverColor: TColor read FHoverColor write SetHoverColor default $00FF901E;
```

[Pdf4D.Vcl.PageView.pas:151](../../../src/Vcl/Pdf4D.Vcl.PageView.pas#L151)

The color of the frame around the text segment under the mouse pointer; default `$00FF901E` (`DefaultHoverTColor`). Combined with `HoverOpacity`; setting it repaints the control.

#### TPdf4DPageView.HoverOpacity

```delphi
property HoverOpacity: Byte read FHoverOpacity write SetHoverOpacity default DefaultHoverOpacity;
```

[Pdf4D.Vcl.PageView.pas:152](../../../src/Vcl/Pdf4D.Vcl.PageView.pas#L152)

The opacity of `HoverColor`, from 0 (invisible) to 255 (opaque); default `DefaultHoverOpacity` (255). Setting it repaints the control.

#### TPdf4DPageView.SelectionColor

```delphi
property SelectionColor: TColor read FSelectionColor write SetSelectionColor default $00FF9933;
```

[Pdf4D.Vcl.PageView.pas:153](../../../src/Vcl/Pdf4D.Vcl.PageView.pas#L153)

The color with which selected text is filled; default `$00FF9933` (`DefaultSelectionTColor`). Combined with `SelectionOpacity`; setting it repaints the control.

#### TPdf4DPageView.SelectionOpacity

```delphi
property SelectionOpacity: Byte read FSelectionOpacity write SetSelectionOpacity default DefaultSelectionOpacity;
```

[Pdf4D.Vcl.PageView.pas:154](../../../src/Vcl/Pdf4D.Vcl.PageView.pas#L154)

The opacity of `SelectionColor`, from 0 (invisible) to 255 (opaque); default `DefaultSelectionOpacity` (`$66`, 102). Setting it repaints the control.

#### TPdf4DPageView.OnTextSelected

```delphi
property OnTextSelected: TPdfTextSelectedEvent read FOnTextSelected write FOnTextSelected;
```

[Pdf4D.Vcl.PageView.pas:155](../../../src/Vcl/Pdf4D.Vcl.PageView.pas#L155)

Occurs when the user selects text with a click or a drag (not with Ctrl+A). `Selection` holds the page, the text and the quads; `Sender` is the page view.

#### TPdf4DPageView.OnHoverChanged

```delphi
property OnHoverChanged: TPdfHoverChangedEvent read FOnHoverChanged write FOnHoverChanged;
```

[Pdf4D.Vcl.PageView.pas:156](../../../src/Vcl/Pdf4D.Vcl.PageView.pas#L156)

Occurs when the text segment under the mouse pointer changes. `HasSegment` is False when the pointer left the text, and `Segment` is then the segment that was left; `Sender` is the page view.

#### TPdf4DPageView.OnLinkClick

```delphi
property OnLinkClick: TPdfLinkClickEvent read FOnLinkClick write FOnLinkClick;
```

[Pdf4D.Vcl.PageView.pas:157](../../../src/Vcl/Pdf4D.Vcl.PageView.pas#L157)

Occurs when the user clicks a link on a page, before an internal link is followed. Use it to open a URI link, which the control does not do itself; `Sender` is the page view.

#### TPdf4DPageView.OnZoomChanged

```delphi
property OnZoomChanged: TNotifyEvent read FOnZoomChanged write FOnZoomChanged;
```

[Pdf4D.Vcl.PageView.pas:158](../../../src/Vcl/Pdf4D.Vcl.PageView.pas#L158)

Occurs after a change of `Zoom` or `ZoomMode`, before the zoom listeners are called. It is meant for the owner of the control; other parties use `AddZoomListener`.

### Inherited members made visible

`Align`, `Anchors`, `TabOrder`, `TabStop`, `Visible`, `PopupMenu`, `OnEnter`, `OnExit`.

## Constants

```delphi
DefaultHoverTColor: TColor = $00FF901E;
```

[Pdf4D.Vcl.PageView.pas:28](../../../src/Vcl/Pdf4D.Vcl.PageView.pas#L28)

The default `HoverColor` of `TPdf4DPageView`, a blue (`$00FF901E` in BGR order, RGB 30, 144, 255).

```delphi
DefaultHoverOpacity = $FF;
```

[Pdf4D.Vcl.PageView.pas:29](../../../src/Vcl/Pdf4D.Vcl.PageView.pas#L29)

The default `HoverOpacity` of `TPdf4DPageView`: 255, fully opaque.

```delphi
DefaultSelectionTColor: TColor = $00FF9933;
```

[Pdf4D.Vcl.PageView.pas:30](../../../src/Vcl/Pdf4D.Vcl.PageView.pas#L30)

The default `SelectionColor` of `TPdf4DPageView`, a light blue (`$00FF9933` in BGR order, RGB 51, 153, 255).

```delphi
DefaultSelectionOpacity = $66;
```

[Pdf4D.Vcl.PageView.pas:31](../../../src/Vcl/Pdf4D.Vcl.PageView.pas#L31)

The default `SelectionOpacity` of `TPdf4DPageView`: `$66` (102 of 255), so that the text stays readable under the selection.
