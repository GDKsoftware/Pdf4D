# Pdf4D.Viewer.Types

Source: [src/Viewer/Pdf4D.Viewer.Types.pas](../../../src/Viewer/Pdf4D.Viewer.Types.pas) · Package: `Pdf4D.Viewer`

Holds the enums, records, events, constants and the lifetime token that the viewer core and the VCL and FMX viewer components share. A user of the library meets these types in the properties and events of the document and the page view, such as zoom modes, search hits, overlays and text selections.

## Types

| Type | Kind |
|---|---|
| [TPdfDocumentState](#tpdfdocumentstate) | enum |
| [TPdfOpenErrorKind](#tpdfopenerrorkind) | enum |
| [TPdfZoomMode](#tpdfzoommode) | enum |
| [TPdfScrollMode](#tpdfscrollmode) | enum |
| [TPdfOverlayStyle](#tpdfoverlaystyle) | enum |
| [TPdfSelectionKind](#tpdfselectionkind) | enum |
| [TPdfJobPriority](#tpdfjobpriority) | enum |
| [TPdfDocumentChange](#tpdfdocumentchange) | enum |
| [TPdfCursorKind](#tpdfcursorkind) | enum |
| [TPdfViewerKey](#tpdfviewerkey) | enum |
| [EPdfViewerException](#epdfviewerexception) | exception |
| [TPdfPageInfo](#tpdfpageinfo) | record |
| [TPdfOutlineEntry](#tpdfoutlineentry) | record |
| [TPdfViewerPermissions](#tpdfviewerpermissions) | record |
| [TPdfTextSelection](#tpdftextselection) | record |
| [TPdfOverlay](#tpdfoverlay) | record |
| [TPdfSearchHit](#tpdfsearchhit) | record |
| [TPdfTextSelectedEvent](#tpdftextselectedevent) | procedural |
| [TPdfHoverChangedEvent](#tpdfhoverchangedevent) | procedural |
| [TPdfLinkClickEvent](#tpdflinkclickevent) | procedural |
| [TPdfOpenErrorEvent](#tpdfopenerrorevent) | procedural |
| [TPdfLogNotifyEvent](#tpdflognotifyevent) | procedural |
| [TPdfPrintFailedEvent](#tpdfprintfailedevent) | procedural |
| [IPdfLifetimeToken](#ipdflifetimetoken) | interface |
| [TPdfLifetimeToken](#tpdflifetimetoken) | class |

## TPdfDocumentState

`enum` · [Pdf4D.Viewer.Types.pas:42](../../../src/Viewer/Pdf4D.Viewer.Types.pas#L42)

```delphi
TPdfDocumentState = (Closed, Opening, Open, Failed);
```

The state of a viewer document or session. `Closed` holds no document, `Opening` waits for the worker to load it, `Open` can be shown and searched, and `Failed` means the last open failed or the worker stopped after a fatal error.

## TPdfOpenErrorKind

`enum` · [Pdf4D.Viewer.Types.pas:43](../../../src/Viewer/Pdf4D.Viewer.Types.pas#L43)

```delphi
TPdfOpenErrorKind = (InvalidPassword, FileError, ParseError, LimitExceeded, Other);
```

Why an open failed. The session maps `EPdfInvalidPasswordException` to `InvalidPassword`, `EPdfFileException` to `FileError`, `EPdfParseException` to `ParseError`, `EPdfLimitExceededException` to `LimitExceeded`, and every other exception to `Other`.

## TPdfZoomMode

`enum` · [Pdf4D.Viewer.Types.pas:44](../../../src/Viewer/Pdf4D.Viewer.Types.pas#L44)

```delphi
TPdfZoomMode = (Factor, FitWidth, FitPage);
```

How a page view chooses its zoom. `Factor` uses an explicit zoom factor; `FitWidth` fits the page width in the window and `FitPage` fits the whole page, both clamped to `MinZoom`..`MaxZoom`.

## TPdfScrollMode

`enum` · [Pdf4D.Viewer.Types.pas:45](../../../src/Viewer/Pdf4D.Viewer.Types.pas#L45)

```delphi
TPdfScrollMode = (Continuous, SinglePage);
```

How a page view lays out the pages. `Continuous` places all pages below each other, centred horizontally; `SinglePage` places only the current page.

## TPdfOverlayStyle

`enum` · [Pdf4D.Viewer.Types.pas:46](../../../src/Viewer/Pdf4D.Viewer.Types.pas#L46)

```delphi
TPdfOverlayStyle = (Fill, Frame, Ellipse);
```

How an overlay is painted. `Fill` fills its quads with the overlay color, `Frame` draws the outline of each quad, and `Ellipse` draws one ellipse around the bounding rectangle of all its quads.

## TPdfSelectionKind

`enum` · [Pdf4D.Viewer.Types.pas:47](../../../src/Viewer/Pdf4D.Viewer.Types.pas#L47)

```delphi
TPdfSelectionKind = (Click, Drag);
```

How a text selection was made. `Click` selects the one text segment under a click; `Drag` selects a range of words, by a mouse drag or by select all.

## TPdfJobPriority

`enum` · [Pdf4D.Viewer.Types.pas:49](../../../src/Viewer/Pdf4D.Viewer.Types.pas#L49)

```delphi
TPdfJobPriority = (Open, Print, Visible, PageText, Prefetch, Thumbnail, Search);
```

The priority of a job on the document worker; the first value is the most urgent. The worker runs the queued job with the lowest ordinal first, and jobs of equal priority in the order they were queued. Opening and releasing a document use `Open`, a print job uses `Print`, and a search uses `Search`.

## TPdfDocumentChange

`enum` · [Pdf4D.Viewer.Types.pas:50](../../../src/Viewer/Pdf4D.Viewer.Types.pas#L50)

```delphi
TPdfDocumentChange = (Opening, Opened, OpenFailed, Closed, CurrentPage, Overlays, SearchResults, CurrentSearchHit);
```

What changed in a `TPdf4DCustomDocument`, as its document links hear it. The values cover the open cycle (`Opening`, `Opened`, `OpenFailed`, `Closed`), the current page, the overlays, the search results and the current search hit.

## TPdfCursorKind

`enum` · [Pdf4D.Viewer.Types.pas:51](../../../src/Viewer/Pdf4D.Viewer.Types.pas#L51)

```delphi
TPdfCursorKind = (Default, Text, Link);
```

The mouse cursor that a page view asks for. `Text` is shown over selectable text or during a selection drag, `Link` over a link, and `Default` elsewhere.

## TPdfViewerKey

`enum` · [Pdf4D.Viewer.Types.pas:52](../../../src/Viewer/Pdf4D.Viewer.Types.pas#L52)

```delphi
TPdfViewerKey = (Up, Down, Left, Right, PageUp, PageDown, Home, End_, ZoomIn, ZoomOut, ZoomReset, SelectAll);
```

The keys that a page view controller handles. The arrow keys scroll by a step, `PageUp` and `PageDown` scroll by a viewport height, `Home` and `End_` go to the top and the end, the zoom keys zoom in, out or back to factor 1, and `SelectAll` selects the text of the current page.

## EPdfViewerException

`exception` · [Pdf4D.Viewer.Types.pas:56](../../../src/Viewer/Pdf4D.Viewer.Types.pas#L56)

```delphi
EPdfViewerException = class(Exception);
```

Raised for a programming or configuration error in the viewer. `TPdfViewerCommands.Execute` raises it for a command that the framework must run itself, such as Copy, Print or Search.

## TPdfPageInfo

`record` · [Pdf4D.Viewer.Types.pas:58](../../../src/Viewer/Pdf4D.Viewer.Types.pas#L58)

```delphi
TPdfPageInfo = record
```

What the viewer keeps of one page after the document is opened: its crop box, rotation and label. The session copies it from the document on the worker thread when the open succeeds.

### Fields

#### TPdfPageInfo.CropBox

```delphi
CropBox: TPdfRectangle;
```

[Pdf4D.Viewer.Types.pas:59](../../../src/Viewer/Pdf4D.Viewer.Types.pas#L59)

The crop box of the page in PDF user space units (points).

#### TPdfPageInfo.Rotation

```delphi
Rotation: Integer;
```

[Pdf4D.Viewer.Types.pas:61](../../../src/Viewer/Pdf4D.Viewer.Types.pas#L61)

The /Rotate value of the page, normalised to 0, 90, 180 or 270 degrees as `TPdfRenderer` does.

#### TPdfPageInfo.Label_

```delphi
Label_: string;
```

[Pdf4D.Viewer.Types.pas:62](../../../src/Viewer/Pdf4D.Viewer.Types.pas#L62)

The page label of the page, such as '1', 'iv' or 'A-3'. Empty when the document has no /PageLabels or the label cannot be made.

## TPdfOutlineEntry

`record` · [Pdf4D.Viewer.Types.pas:66](../../../src/Viewer/Pdf4D.Viewer.Types.pas#L66)

```delphi
TPdfOutlineEntry = record
```

One item of the document outline (bookmarks), flattened in pre-order. The session keeps at most 100000 entries and a depth of 64 levels; deeper children are left out.

### Fields

#### TPdfOutlineEntry.Title

```delphi
Title: string;
```

[Pdf4D.Viewer.Types.pas:67](../../../src/Viewer/Pdf4D.Viewer.Types.pas#L67)

The title of the outline item as it is shown.

#### TPdfOutlineEntry.Level

```delphi
Level: Integer;
```

[Pdf4D.Viewer.Types.pas:69](../../../src/Viewer/Pdf4D.Viewer.Types.pas#L69)

The depth of the item in the outline; 0 for top-level items.

#### TPdfOutlineEntry.HasPage

```delphi
HasPage: Boolean;
```

[Pdf4D.Viewer.Types.pas:70](../../../src/Viewer/Pdf4D.Viewer.Types.pas#L70)

True when the item points at a page of the document.

#### TPdfOutlineEntry.PageIndex

```delphi
PageIndex: Integer;
```

[Pdf4D.Viewer.Types.pas:72](../../../src/Viewer/Pdf4D.Viewer.Types.pas#L72)

The 0-based index of the page that the item points at. Valid only when `HasPage` is True; 0 otherwise.

## TPdfViewerPermissions

`record` · [Pdf4D.Viewer.Types.pas:75](../../../src/Viewer/Pdf4D.Viewer.Types.pas#L75)

```delphi
TPdfViewerPermissions = record
```

The permissions of the open document that the viewer acts on. `TPdf4DCustomDocument.CanPrint` and `CanCopy` use them unless `IgnorePermissions` is set.

### Fields

#### TPdfViewerPermissions.CanPrint

```delphi
CanPrint: Boolean;
```

[Pdf4D.Viewer.Types.pas:76](../../../src/Viewer/Pdf4D.Viewer.Types.pas#L76)

True when the document allows printing.

#### TPdfViewerPermissions.CanCopy

```delphi
CanCopy: Boolean;
```

[Pdf4D.Viewer.Types.pas:78](../../../src/Viewer/Pdf4D.Viewer.Types.pas#L78)

True when the document allows content extraction (`CanExtractContent`), which the viewer uses for copying text.

## TPdfTextSelection

`record` · [Pdf4D.Viewer.Types.pas:81](../../../src/Viewer/Pdf4D.Viewer.Types.pas#L81)

```delphi
TPdfTextSelection = record
```

A text selection on one page of a page view, passed to `OnTextSelected` and used by the Copy command.

### Fields

#### TPdfTextSelection.Kind

```delphi
Kind: TPdfSelectionKind;
```

[Pdf4D.Viewer.Types.pas:82](../../../src/Viewer/Pdf4D.Viewer.Types.pas#L82)

Whether the selection came from a click on one segment or from a drag.

#### TPdfTextSelection.PageIndex

```delphi
PageIndex: Integer;
```

[Pdf4D.Viewer.Types.pas:83](../../../src/Viewer/Pdf4D.Viewer.Types.pas#L83)

The 0-based index of the page that holds the selection.

#### TPdfTextSelection.Text

```delphi
Text: string;
```

[Pdf4D.Viewer.Types.pas:85](../../../src/Viewer/Pdf4D.Viewer.Types.pas#L85)

The selected text: words joined with a space on a line, and `sLineBreak` between lines.

#### TPdfTextSelection.Quads

```delphi
Quads: TArray<TPdfQuad>;
```

[Pdf4D.Viewer.Types.pas:87](../../../src/Viewer/Pdf4D.Viewer.Types.pas#L87)

The areas of the selection, one quad per line, in PDF user space.

## TPdfOverlay

`record` · [Pdf4D.Viewer.Types.pas:90](../../../src/Viewer/Pdf4D.Viewer.Types.pas#L90)

```delphi
TPdfOverlay = record
```

A coloured mark on a page that the application adds through `TPdf4DCustomDocument.Overlays`, such as a highlight. The page views paint it in the given style above the page.

### Fields

#### TPdfOverlay.Id

```delphi
Id: Integer;
```

[Pdf4D.Viewer.Types.pas:91](../../../src/Viewer/Pdf4D.Viewer.Types.pas#L91)

The identifier that the overlay list assigns in `Add`, counting from 1. Pass it to `Remove` to take the overlay away.

#### TPdfOverlay.PageIndex

```delphi
PageIndex: Integer;
```

[Pdf4D.Viewer.Types.pas:92](../../../src/Viewer/Pdf4D.Viewer.Types.pas#L92)

The 0-based index of the page that the overlay lies on.

#### TPdfOverlay.Quads

```delphi
Quads: TArray<TPdfQuad>;
```

[Pdf4D.Viewer.Types.pas:93](../../../src/Viewer/Pdf4D.Viewer.Types.pas#L93)

The areas of the overlay in PDF user space.

#### TPdfOverlay.Style

```delphi
Style: TPdfOverlayStyle;
```

[Pdf4D.Viewer.Types.pas:94](../../../src/Viewer/Pdf4D.Viewer.Types.pas#L94)

How the overlay is painted: filled, framed or as an ellipse.

#### TPdfOverlay.Color

```delphi
Color: TAlphaColor;
```

[Pdf4D.Viewer.Types.pas:96](../../../src/Viewer/Pdf4D.Viewer.Types.pas#L96)

The color of the overlay, alpha included, so a fill can be translucent.

## TPdfSearchHit

`record` · [Pdf4D.Viewer.Types.pas:99](../../../src/Viewer/Pdf4D.Viewer.Types.pas#L99)

```delphi
TPdfSearchHit = record
```

One match of a search, as the session finds it and `TPdf4DCustomDocument` keeps it.

### Fields

#### TPdfSearchHit.PageIndex

```delphi
PageIndex: Integer;
```

[Pdf4D.Viewer.Types.pas:100](../../../src/Viewer/Pdf4D.Viewer.Types.pas#L100)

The 0-based index of the page with the match.

#### TPdfSearchHit.Text

```delphi
Text: string;
```

[Pdf4D.Viewer.Types.pas:101](../../../src/Viewer/Pdf4D.Viewer.Types.pas#L101)

The matched text as it appears in the extracted text of the page.

#### TPdfSearchHit.Quads

```delphi
Quads: TArray<TPdfQuad>;
```

[Pdf4D.Viewer.Types.pas:102](../../../src/Viewer/Pdf4D.Viewer.Types.pas#L102)

The areas of the match in PDF user space, made from the quads of the text fragments it covers.

## TPdfTextSelectedEvent

`procedural` · [Pdf4D.Viewer.Types.pas:105](../../../src/Viewer/Pdf4D.Viewer.Types.pas#L105)

```delphi
TPdfTextSelectedEvent = procedure(Sender: TObject; const Selection: TPdfTextSelection) of object;
```

Event of a page view when the user selected text; `Selection` describes the selected text and where it lies.

## TPdfHoverChangedEvent

`procedural` · [Pdf4D.Viewer.Types.pas:106](../../../src/Viewer/Pdf4D.Viewer.Types.pas#L106)

```delphi
TPdfHoverChangedEvent = procedure(Sender: TObject; const HasSegment: Boolean; const Segment: TPdfTextFragment) of object;
```

Event of a page view when the text segment under the mouse changes. `HasSegment` is True with the new segment, and False with the segment that the mouse left.

## TPdfLinkClickEvent

`procedural` · [Pdf4D.Viewer.Types.pas:107](../../../src/Viewer/Pdf4D.Viewer.Types.pas#L107)

```delphi
TPdfLinkClickEvent = procedure(Sender: TObject; const Link: TPdfLink) of object;
```

Event of a page view when the user clicks a link; `Link` is the link that was clicked.

## TPdfOpenErrorEvent

`procedural` · [Pdf4D.Viewer.Types.pas:108](../../../src/Viewer/Pdf4D.Viewer.Types.pas#L108)

```delphi
TPdfOpenErrorEvent = procedure(Sender: TObject; const Kind: TPdfOpenErrorKind; const Message: string) of object;
```

Event of a document whose open failed, or whose worker stopped after a fatal error. `Kind` tells why and `Message` holds the error text.

## TPdfLogNotifyEvent

`procedural` · [Pdf4D.Viewer.Types.pas:109](../../../src/Viewer/Pdf4D.Viewer.Types.pas#L109)

```delphi
TPdfLogNotifyEvent = procedure(Sender: TObject; const Level: TPdfLogLevel; const Message: string) of object;
```

Event that receives a log line of the viewer with its level, such as `TPdf4DCustomDocument.OnLog`.

## TPdfPrintFailedEvent

`procedural` · [Pdf4D.Viewer.Types.pas:110](../../../src/Viewer/Pdf4D.Viewer.Types.pas#L110)

```delphi
TPdfPrintFailedEvent = procedure(Sender: TObject; const Message: string) of object;
```

Event signature for a print that failed; `Message` holds the error text.

## IPdfLifetimeToken

`interface` · [Pdf4D.Viewer.Types.pas:114](../../../src/Viewer/Pdf4D.Viewer.Types.pas#L114)

```delphi
IPdfLifetimeToken = interface
```

A switch that an owner turns off when it dies, and that the closures it handed out check before they touch the owner. A session shares it with the jobs and results it started, and a print dialog with the print job it frees late; nothing that finds it off is delivered. Reference counted.

### Methods

#### IPdfLifetimeToken.IsAlive

```delphi
function IsAlive: Boolean;
```

[Pdf4D.Viewer.Types.pas:116](../../../src/Viewer/Pdf4D.Viewer.Types.pas#L116)

Returns True until `Kill` was called.

#### IPdfLifetimeToken.Kill

```delphi
procedure Kill;
```

[Pdf4D.Viewer.Types.pas:117](../../../src/Viewer/Pdf4D.Viewer.Types.pas#L117)

Turns the token off for good; every later `IsAlive` returns False.

## TPdfLifetimeToken

`class` · [Pdf4D.Viewer.Types.pas:120](../../../src/Viewer/Pdf4D.Viewer.Types.pas#L120)

```delphi
TPdfLifetimeToken = class(TInterfacedObject, IPdfLifetimeToken)
```

The standard `IPdfLifetimeToken`, safe to use from any thread. Use it through the interface; it is reference counted.

### Constructors

#### TPdfLifetimeToken.Create

```delphi
constructor Create;
```

[Pdf4D.Viewer.Types.pas:125](../../../src/Viewer/Pdf4D.Viewer.Types.pas#L125)

Creates a token that is alive.

### Methods

#### TPdfLifetimeToken.IsAlive

```delphi
function IsAlive: Boolean;
```

[Pdf4D.Viewer.Types.pas:127](../../../src/Viewer/Pdf4D.Viewer.Types.pas#L127)

Returns True until `Kill` was called. Thread safe.

#### TPdfLifetimeToken.Kill

```delphi
procedure Kill;
```

[Pdf4D.Viewer.Types.pas:128](../../../src/Viewer/Pdf4D.Viewer.Types.pas#L128)

Turns the token off for good. Thread safe.

## Constants

### MinZoom

```delphi
MinZoom: Single = 0.1;
```

[Pdf4D.Viewer.Types.pas:19](../../../src/Viewer/Pdf4D.Viewer.Types.pas#L19)

The smallest zoom factor of a page view (10%). Zoom values and the fit modes are clamped to it.

### MaxZoom

```delphi
MaxZoom: Single = 8;
```

[Pdf4D.Viewer.Types.pas:20](../../../src/Viewer/Pdf4D.Viewer.Types.pas#L20)

The largest zoom factor of a page view (800%). Zoom values and the fit modes are clamped to it.

### PdfZoomSteps

```delphi
PdfZoomSteps: array[0..11] of Integer = (10, 25, 50, 75, 100, 125, 150, 200, 300, 400, 600, 800);
```

[Pdf4D.Viewer.Types.pas:22](../../../src/Viewer/Pdf4D.Viewer.Types.pas#L22)

The zoom percentages that `ZoomIn` and `ZoomOut` step through, and that a zoom list shows after the fit modes.

### PercentPerFactor

```delphi
PercentPerFactor = 100;
```

[Pdf4D.Viewer.Types.pas:23](../../../src/Viewer/Pdf4D.Viewer.Types.pas#L23)

The percentage of zoom factor 1; converts between a zoom factor and a zoom percentage.

### MaxPageEdgePixels

```delphi
MaxPageEdgePixels = 100000;
```

[Pdf4D.Viewer.Types.pas:25](../../../src/Viewer/Pdf4D.Viewer.Types.pas#L25)

The largest side of a page in pixels. A zoom that would make a page larger is clamped.

### PageGap

```delphi
PageGap = 8;
```

[Pdf4D.Viewer.Types.pas:27](../../../src/Viewer/Pdf4D.Viewer.Types.pas#L27)

The gap between pages and around them, in logical pixels at 96 dpi.

### DefaultTileCacheBytes

```delphi
DefaultTileCacheBytes: Int64 = 128 * 1024 * 1024;
```

[Pdf4D.Viewer.Types.pas:28](../../../src/Viewer/Pdf4D.Viewer.Types.pas#L28)

The default size of the tile cache of a page view, in bytes (128 MB).

### DefaultThumbnailCacheBytes

```delphi
DefaultThumbnailCacheBytes: Int64 = 32 * 1024 * 1024;
```

[Pdf4D.Viewer.Types.pas:29](../../../src/Viewer/Pdf4D.Viewer.Types.pas#L29)

The default size of the thumbnail cache, in bytes (32 MB).

### DefaultPageTextCacheCount

```delphi
DefaultPageTextCacheCount = 64;
```

[Pdf4D.Viewer.Types.pas:31](../../../src/Viewer/Pdf4D.Viewer.Types.pas#L31)

The default number of page texts that a document keeps in its cache.

### DefaultMaxSearchHits

```delphi
DefaultMaxSearchHits = 10000;
```

[Pdf4D.Viewer.Types.pas:33](../../../src/Viewer/Pdf4D.Viewer.Types.pas#L33)

The default number of search hits that a document keeps; a search that finds more stops there.

### MaxTileBatchPixels

```delphi
MaxTileBatchPixels: Int64 = 8 * 1024 * 1024;
```

[Pdf4D.Viewer.Types.pas:35](../../../src/Viewer/Pdf4D.Viewer.Types.pas#L35)

The most pixels of one render of the missing tiles of a page. A larger batch is split in bands.

### DefaultMaxPrintDpi

```delphi
DefaultMaxPrintDpi = 300;
```

[Pdf4D.Viewer.Types.pas:37](../../../src/Viewer/Pdf4D.Viewer.Types.pas#L37)

The default highest resolution, in dots per inch, at which printing renders a page.

### DefaultMaxBandPixels

```delphi
DefaultMaxBandPixels: Int64 = 8 * 1024 * 1024;
```

[Pdf4D.Viewer.Types.pas:38](../../../src/Viewer/Pdf4D.Viewer.Types.pas#L38)

The default most pixels of one band that a print job renders at a time.
