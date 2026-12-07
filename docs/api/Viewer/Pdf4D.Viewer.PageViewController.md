# Pdf4D.Viewer.PageViewController

Source: [src/Viewer/Pdf4D.Viewer.PageViewController.pas](../../../src/Viewer/Pdf4D.Viewer.PageViewController.pas) · Package: `Pdf4D.Viewer`

Holds the framework-neutral logic of the page view: layout, scrolling, zoom, rotation, tile rendering, hover, selection, links and painting. The VCL and FMX page view components wrap it; you need it only when you build a page view control of your own.

## Types

| Type | Kind |
|---|---|
| [TPdfPageViewController](#tpdfpageviewcontroller) | class |

## TPdfPageViewController

`class` · [Pdf4D.Viewer.PageViewController.pas:39](../../../src/Viewer/Pdf4D.Viewer.PageViewController.pas#L39)

```delphi
TPdfPageViewController = class
```

Shows the pages of a document in a viewport: it places the pages, asks the session for the tiles the viewport needs, keeps them in a bounded cache and paints them with search hits, selection, overlays and hover over them. It works in device pixels of the viewport and draws through `IPdfViewPainter`. The control creates and frees it; UI thread only.

### Constructors

#### TPdfPageViewController.Create

```delphi
constructor Create(const Host: IPdfViewHost);
```

[Pdf4D.Viewer.PageViewController.pas:246](../../../src/Viewer/Pdf4D.Viewer.PageViewController.pas#L246)

Creates a controller that reports to `Host`, without a document, at 96 pixels per inch, in `FitWidth` zoom mode and continuous scroll mode, with hover, selection and internal links enabled and the default colors. The controller keeps a reference to `Host`.

### Destructors

#### TPdfPageViewController.Destroy

```delphi
destructor Destroy; override;
```

[Pdf4D.Viewer.PageViewController.pas:247](../../../src/Viewer/Pdf4D.Viewer.PageViewController.pas#L247)

Cancels the pending tile and text requests, detaches from the document and frees the cached tiles. The document is not freed.

### Methods

#### TPdfPageViewController.SetViewport

```delphi
procedure SetViewport(const Size: TSize; const PixelsPerInch: Single);
```

[Pdf4D.Viewer.PageViewController.pas:250](../../../src/Viewer/Pdf4D.Viewer.PageViewController.pas#L250)

Sets the viewport size in device pixels and the pixels per inch of the control, and lays out again while the point at the viewport centre stays in place. A change of `PixelsPerInch` renders again at the new scale. Raises `EArgumentException` when `PixelsPerInch` is not above zero.

#### TPdfPageViewController.ScrollTo

```delphi
procedure ScrollTo(const Position: TPoint);
```

[Pdf4D.Viewer.PageViewController.pas:252](../../../src/Viewer/Pdf4D.Viewer.PageViewController.pas#L252)

Scrolls so that the content point `Position` is at the top left of the viewport, clamped to the content. Requests the tiles that came into view and, in continuous mode, sets `Document.CurrentPage` to the page most in view; does nothing without an open document.

#### TPdfPageViewController.ScrollBy

```delphi
procedure ScrollBy(const DeltaX, DeltaY: Integer);
```

[Pdf4D.Viewer.PageViewController.pas:253](../../../src/Viewer/Pdf4D.Viewer.PageViewController.pas#L253)

Scrolls by `DeltaX` and `DeltaY` device pixels, clamped like `ScrollTo`.

#### TPdfPageViewController.GoToPage

```delphi
procedure GoToPage(const PageIndex: Integer);
```

[Pdf4D.Viewer.PageViewController.pas:254](../../../src/Viewer/Pdf4D.Viewer.PageViewController.pas#L254)

Shows the 0-based page `PageIndex`, clamped to the pages, and makes it the current page of the document. In continuous mode it scrolls the top of the page into view; does nothing without an open document.

#### TPdfPageViewController.ScrollIntoView

```delphi
procedure ScrollIntoView(const PageIndex: Integer; const Quads: TArray<TPdfQuad>);
```

[Pdf4D.Viewer.PageViewController.pas:256](../../../src/Viewer/Pdf4D.Viewer.PageViewController.pas#L256)

Scrolls so that the quads, in PDF user space on the 0-based page, are centred in the viewport as far as the content allows. Does nothing when they are fully in view already; in single page mode it first makes that page current.

#### TPdfPageViewController.ZoomIn

```delphi
procedure ZoomIn;
```

[Pdf4D.Viewer.PageViewController.pas:257](../../../src/Viewer/Pdf4D.Viewer.PageViewController.pas#L257)

Sets the zoom to the next larger step of `PdfZoomSteps`, or `MaxZoom` past the last, keeping the viewport centre in place. Sets `ZoomMode` to `Factor`.

#### TPdfPageViewController.ZoomOut

```delphi
procedure ZoomOut;
```

[Pdf4D.Viewer.PageViewController.pas:258](../../../src/Viewer/Pdf4D.Viewer.PageViewController.pas#L258)

Sets the zoom to the next smaller step of `PdfZoomSteps`, or `MinZoom` below the first, keeping the viewport centre in place. Sets `ZoomMode` to `Factor`.

#### TPdfPageViewController.ZoomAt

```delphi
procedure ZoomAt(const Zoom: Single; const ViewportPoint: TPointF);
```

[Pdf4D.Viewer.PageViewController.pas:260](../../../src/Viewer/Pdf4D.Viewer.PageViewController.pas#L260)

Sets the zoom factor, clamped to `MinZoom`..`MaxZoom`, while the PDF point under `ViewportPoint` stays in place. Sets `ZoomMode` to `Factor`.

#### TPdfPageViewController.RotateClockwise

```delphi
procedure RotateClockwise;
```

[Pdf4D.Viewer.PageViewController.pas:261](../../../src/Viewer/Pdf4D.Viewer.PageViewController.pas#L261)

Turns the view 90 degrees clockwise, keeping the point at the viewport centre in place.

#### TPdfPageViewController.RotateCounterclockwise

```delphi
procedure RotateCounterclockwise;
```

[Pdf4D.Viewer.PageViewController.pas:262](../../../src/Viewer/Pdf4D.Viewer.PageViewController.pas#L262)

Turns the view 90 degrees counterclockwise, keeping the point at the viewport centre in place.

#### TPdfPageViewController.MouseMove

```delphi
procedure MouseMove(const Point: TPointF);
```

[Pdf4D.Viewer.PageViewController.pas:264](../../../src/Viewer/Pdf4D.Viewer.PageViewController.pas#L264)

Handles a pointer move to `Point`, in viewport pixels: updates the hover segment, or the selection while the left button is down and the pointer moved beyond a small tolerance, and the cursor kind. Uses only page text that is cached; it requests nothing.

#### TPdfPageViewController.MouseDown

```delphi
procedure MouseDown(const Point: TPointF);
```

[Pdf4D.Viewer.PageViewController.pas:266](../../../src/Viewer/Pdf4D.Viewer.PageViewController.pas#L266)

Handles a press of the left button at `Point`, in viewport pixels. When selection is enabled, the word at or nearest to the point becomes the anchor of a drag selection.

#### TPdfPageViewController.MouseUp

```delphi
procedure MouseUp(const Point: TPointF);
```

[Pdf4D.Viewer.PageViewController.pas:267](../../../src/Viewer/Pdf4D.Viewer.PageViewController.pas#L267)

Handles the release of the left button at `Point`, in viewport pixels. A drag finishes its selection and calls `OnTextSelected`; a click follows a link, selects the segment under the point, or clears the selection.

#### TPdfPageViewController.MouseLeave

```delphi
procedure MouseLeave;
```

[Pdf4D.Viewer.PageViewController.pas:268](../../../src/Viewer/Pdf4D.Viewer.PageViewController.pas#L268)

Clears the hover and sets the cursor kind back to `Default`. Call it when the pointer leaves the control.

#### TPdfPageViewController.MouseWheel

```delphi
procedure MouseWheel(const WheelDelta: Integer; const Ctrl: Boolean; const Point: TPointF);
```

[Pdf4D.Viewer.PageViewController.pas:270](../../../src/Viewer/Pdf4D.Viewer.PageViewController.pas#L270)

Handles a wheel turn of `WheelDelta`, 120 per notch, at `Point` in viewport pixels. Without `Ctrl` it scrolls vertically; with `Ctrl` it zooms one step per full notch around `Point`, adding up partial notches.

#### TPdfPageViewController.KeyDown

```delphi
function KeyDown(const Key: TPdfViewerKey): Boolean;
```

[Pdf4D.Viewer.PageViewController.pas:272](../../../src/Viewer/Pdf4D.Viewer.PageViewController.pas#L272)

Handles a viewer key: scrolls, pages, goes home or to the end, zooms, resets the zoom to 1, or selects all text of the current page. Returns True when handled, and False without an open document or for `SelectAll` while selection is disabled.

#### TPdfPageViewController.ClearSelection

```delphi
procedure ClearSelection;
```

[Pdf4D.Viewer.PageViewController.pas:273](../../../src/Viewer/Pdf4D.Viewer.PageViewController.pas#L273)

Removes the text selection and repaints where it was. Does not call `OnTextSelected`.

#### TPdfPageViewController.TryGetSelection

```delphi
function TryGetSelection(out Selection: TPdfTextSelection): Boolean;
```

[Pdf4D.Viewer.PageViewController.pas:274](../../../src/Viewer/Pdf4D.Viewer.PageViewController.pas#L274)

Returns True with the current text selection. Returns False and an empty selection when nothing is selected.

#### TPdfPageViewController.TryGetHoverSegment

```delphi
function TryGetHoverSegment(out Segment: TPdfTextFragment): Boolean;
```

[Pdf4D.Viewer.PageViewController.pas:275](../../../src/Viewer/Pdf4D.Viewer.PageViewController.pas#L275)

Returns True with the text segment under the pointer. Returns False and an empty fragment when there is none or hover is disabled.

#### TPdfPageViewController.CursorKind

```delphi
function CursorKind: TPdfCursorKind;
```

[Pdf4D.Viewer.PageViewController.pas:276](../../../src/Viewer/Pdf4D.Viewer.PageViewController.pas#L276)

Returns the mouse cursor the control should show: `Default`, `Text` over selectable text, or `Link` over a link. The controller calls `IPdfViewHost.CursorChanged` when it changes.

#### TPdfPageViewController.Paint

```delphi
procedure Paint(const Painter: IPdfViewPainter; const ClipRect: TRect);
```

[Pdf4D.Viewer.PageViewController.pas:277](../../../src/Viewer/Pdf4D.Viewer.PageViewController.pas#L277)

Paints the part `ClipRect` of the viewport through `Painter`: the background, the visible pages with their tiles, then search hits, the selection, overlays and the hover frame. A tile that has not arrived shows an older scale or a white page.

#### TPdfPageViewController.ContentSize

```delphi
function ContentSize: TSize;
```

[Pdf4D.Viewer.PageViewController.pas:278](../../../src/Viewer/Pdf4D.Viewer.PageViewController.pas#L278)

Returns the size in device pixels of all laid out pages with their gaps. Returns 0 by 0 without an open document.

#### TPdfPageViewController.ScrollPosition

```delphi
function ScrollPosition: TPoint;
```

[Pdf4D.Viewer.PageViewController.pas:279](../../../src/Viewer/Pdf4D.Viewer.PageViewController.pas#L279)

Returns the content point in device pixels that is at the top left of the viewport.

#### TPdfPageViewController.TileCacheCost

```delphi
function TileCacheCost: Int64;
```

[Pdf4D.Viewer.PageViewController.pas:281](../../../src/Viewer/Pdf4D.Viewer.PageViewController.pas#L281)

Returns the bytes the cached tiles take, counted as 4 bytes per pixel.

#### TPdfPageViewController.ViewportToPage

```delphi
function ViewportToPage(const Point: TPointF; out PageIndex: Integer; out PagePoint: TPointF): Boolean;
```

[Pdf4D.Viewer.PageViewController.pas:283](../../../src/Viewer/Pdf4D.Viewer.PageViewController.pas#L283)

Returns True with the 0-based page under `Point`, in viewport pixels, and the point on it in PDF user space. Returns False, page 0 and a zero point when no page is there or no document is open.

#### TPdfPageViewController.TryPageToViewport

```delphi
function TryPageToViewport(const PageIndex: Integer; const PagePoint: TPointF; out Point: TPointF): Boolean;
```

[Pdf4D.Viewer.PageViewController.pas:285](../../../src/Viewer/Pdf4D.Viewer.PageViewController.pas#L285)

Returns True with the viewport position of `PagePoint`, in PDF user space on the 0-based page; the result may lie outside the viewport. Returns False and a zero point when the page is not laid out, as for other pages in single page mode.

#### TPdfPageViewController.PendingTileCount

```delphi
function PendingTileCount: Integer;
```

[Pdf4D.Viewer.PageViewController.pas:287](../../../src/Viewer/Pdf4D.Viewer.PageViewController.pas#L287)

Returns the number of tiles that were requested and have not arrived.

### Properties

#### TPdfPageViewController.Document

```delphi
property Document: TPdf4DCustomDocument read GetDocument write SetDocument;
```

[Pdf4D.Viewer.PageViewController.pas:290](../../../src/Viewer/Pdf4D.Viewer.PageViewController.pas#L290)

The document the view shows, through an internal link; nil when none is attached. A document that is open already is shown at once; setting it drops the cached tiles, hover and selection of the former one.

#### TPdfPageViewController.Zoom

```delphi
property Zoom: Single read FZoom write SetZoom;
```

[Pdf4D.Viewer.PageViewController.pas:292](../../../src/Viewer/Pdf4D.Viewer.PageViewController.pas#L292)

Zoom factor, where 1 shows a page at its size at the pixels per inch of the viewport. Setting it clamps it to `MinZoom`..`MaxZoom`, sets `ZoomMode` to `Factor` and keeps the viewport centre in place; in a fit mode it gives the computed zoom.

#### TPdfPageViewController.ZoomMode

```delphi
property ZoomMode: TPdfZoomMode read FZoomMode write SetZoomMode;
```

[Pdf4D.Viewer.PageViewController.pas:293](../../../src/Viewer/Pdf4D.Viewer.PageViewController.pas#L293)

How the zoom is chosen: a fixed `Factor`, `FitWidth` or `FitPage` of the current page. Default `FitWidth`; a change lays out again around the viewport centre.

#### TPdfPageViewController.ViewRotation

```delphi
property ViewRotation: Integer read FViewRotation write SetViewRotation;
```

[Pdf4D.Viewer.PageViewController.pas:295](../../../src/Viewer/Pdf4D.Viewer.PageViewController.pas#L295)

Rotation of the view in degrees on top of the page rotation: 0, 90, 180 or 270. Default 0; another value raises `EArgumentException`.

#### TPdfPageViewController.ScrollMode

```delphi
property ScrollMode: TPdfScrollMode read FScrollMode write SetScrollMode;
```

[Pdf4D.Viewer.PageViewController.pas:296](../../../src/Viewer/Pdf4D.Viewer.PageViewController.pas#L296)

`Continuous` shows all pages below each other; `SinglePage` shows only the current page. Default `Continuous`; a change scrolls to the current page.

#### TPdfPageViewController.TileCacheBytes

```delphi
property TileCacheBytes: Int64 read FTileCacheBytes write SetTileCacheBytes;
```

[Pdf4D.Viewer.PageViewController.pas:297](../../../src/Viewer/Pdf4D.Viewer.PageViewController.pas#L297)

Largest number of bytes the cached tiles may take. Default `DefaultTileCacheBytes`; lowering it drops the least recently used tiles, and a negative value raises `EArgumentOutOfRangeException`.

#### TPdfPageViewController.HoverEnabled

```delphi
property HoverEnabled: Boolean read FHoverEnabled write SetHoverEnabled;
```

[Pdf4D.Viewer.PageViewController.pas:298](../../../src/Viewer/Pdf4D.Viewer.PageViewController.pas#L298)

True when the segment under the pointer is framed and reported through `OnHoverChanged`. Default True; setting False clears the hover.

#### TPdfPageViewController.SelectionEnabled

```delphi
property SelectionEnabled: Boolean read FSelectionEnabled write SetSelectionEnabled;
```

[Pdf4D.Viewer.PageViewController.pas:299](../../../src/Viewer/Pdf4D.Viewer.PageViewController.pas#L299)

True when the user can select text by clicking, dragging or select all. Default True; setting False clears the selection.

#### TPdfPageViewController.FollowInternalLinks

```delphi
property FollowInternalLinks: Boolean read FFollowInternalLinks write FFollowInternalLinks;
```

[Pdf4D.Viewer.PageViewController.pas:301](../../../src/Viewer/Pdf4D.Viewer.PageViewController.pas#L301)

True when a click on a GoTo link sets `Document.CurrentPage` to its target, after `OnLinkClick`. Default True.

#### TPdfPageViewController.HoverColor

```delphi
property HoverColor: TAlphaColor read FHoverColor write FHoverColor;
```

[Pdf4D.Viewer.PageViewController.pas:302](../../../src/Viewer/Pdf4D.Viewer.PageViewController.pas#L302)

Color of the frame around the segment under the pointer. Default `DefaultHoverColor`; a change shows at the next paint.

#### TPdfPageViewController.SelectionColor

```delphi
property SelectionColor: TAlphaColor read FSelectionColor write FSelectionColor;
```

[Pdf4D.Viewer.PageViewController.pas:303](../../../src/Viewer/Pdf4D.Viewer.PageViewController.pas#L303)

Fill color of the text selection. Default `DefaultSelectionColor`; a change shows at the next paint.

#### TPdfPageViewController.SearchHitColor

```delphi
property SearchHitColor: TAlphaColor read FSearchHitColor write FSearchHitColor;
```

[Pdf4D.Viewer.PageViewController.pas:304](../../../src/Viewer/Pdf4D.Viewer.PageViewController.pas#L304)

Fill color of the search hits other than the current one. Default `DefaultSearchHitColor`.

#### TPdfPageViewController.CurrentSearchHitColor

```delphi
property CurrentSearchHitColor: TAlphaColor read FCurrentSearchHitColor write FCurrentSearchHitColor;
```

[Pdf4D.Viewer.PageViewController.pas:305](../../../src/Viewer/Pdf4D.Viewer.PageViewController.pas#L305)

Fill color of the current search hit. Default `DefaultCurrentSearchHitColor`.

#### TPdfPageViewController.BackgroundColor

```delphi
property BackgroundColor: TAlphaColor read FBackgroundColor write FBackgroundColor;
```

[Pdf4D.Viewer.PageViewController.pas:306](../../../src/Viewer/Pdf4D.Viewer.PageViewController.pas#L306)

Color around and between the pages. Default `DefaultBackgroundColor`; a change shows at the next paint.

#### TPdfPageViewController.OnTextSelected

```delphi
property OnTextSelected: TPdfTextSelectedEvent read FOnTextSelected write FOnTextSelected;
```

[Pdf4D.Viewer.PageViewController.pas:307](../../../src/Viewer/Pdf4D.Viewer.PageViewController.pas#L307)

Called with the selection when a drag selection ends with selected text, or when a click selects a segment. Not called by `KeyDown` select all or `ClearSelection`.

#### TPdfPageViewController.OnHoverChanged

```delphi
property OnHoverChanged: TPdfHoverChangedEvent read FOnHoverChanged write FOnHoverChanged;
```

[Pdf4D.Viewer.PageViewController.pas:308](../../../src/Viewer/Pdf4D.Viewer.PageViewController.pas#L308)

Called when the segment under the pointer changes, with `HasSegment` False and an empty segment when the hover ends.

#### TPdfPageViewController.OnLinkClick

```delphi
property OnLinkClick: TPdfLinkClickEvent read FOnLinkClick write FOnLinkClick;
```

[Pdf4D.Viewer.PageViewController.pas:309](../../../src/Viewer/Pdf4D.Viewer.PageViewController.pas#L309)

Called with the link when the user clicks one, before an internal link is followed.

#### TPdfPageViewController.OnZoomChanged

```delphi
property OnZoomChanged: TNotifyEvent read FOnZoomChanged write FOnZoomChanged;
```

[Pdf4D.Viewer.PageViewController.pas:311](../../../src/Viewer/Pdf4D.Viewer.PageViewController.pas#L311)

Called after `Zoom` or `ZoomMode` changed, also when a fit mode computes a new zoom after a resize or rotation.

## Constants

### DefaultHoverColor

```delphi
DefaultHoverColor: TAlphaColor = $FF1E90FF;
```

[Pdf4D.Viewer.PageViewController.pas:29](../../../src/Viewer/Pdf4D.Viewer.PageViewController.pas#L29)

Default `HoverColor`: opaque dodger blue (`$FF1E90FF`).

### DefaultSelectionColor

```delphi
DefaultSelectionColor: TAlphaColor = $663399FF;
```

[Pdf4D.Viewer.PageViewController.pas:30](../../../src/Viewer/Pdf4D.Viewer.PageViewController.pas#L30)

Default `SelectionColor`: a translucent blue (`$663399FF`).

### DefaultSearchHitColor

```delphi
DefaultSearchHitColor: TAlphaColor = $66FFD700;
```

[Pdf4D.Viewer.PageViewController.pas:31](../../../src/Viewer/Pdf4D.Viewer.PageViewController.pas#L31)

Default `SearchHitColor`: a translucent gold (`$66FFD700`).

### DefaultCurrentSearchHitColor

```delphi
DefaultCurrentSearchHitColor: TAlphaColor = $99FF8C00;
```

[Pdf4D.Viewer.PageViewController.pas:32](../../../src/Viewer/Pdf4D.Viewer.PageViewController.pas#L32)

Default `CurrentSearchHitColor`: a translucent dark orange (`$99FF8C00`), more opaque than the other hits.

### DefaultBackgroundColor

```delphi
DefaultBackgroundColor: TAlphaColor = $FFE0E0E0;
```

[Pdf4D.Viewer.PageViewController.pas:33](../../../src/Viewer/Pdf4D.Viewer.PageViewController.pas#L33)

Default `BackgroundColor` of the page view: opaque light grey (`$FFE0E0E0`).
