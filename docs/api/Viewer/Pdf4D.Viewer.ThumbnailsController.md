# Pdf4D.Viewer.ThumbnailsController

Source: [src/Viewer/Pdf4D.Viewer.ThumbnailsController.pas](../../../src/Viewer/Pdf4D.Viewer.ThumbnailsController.pas) · Package: `Pdf4D.Viewer`

Holds the framework-neutral logic of the thumbnails panel: layout, scrolling, rendering in the background and painting. The VCL and FMX thumbnails components use it; you need it only when you build a thumbnails control of your own.

## Types

| Type | Kind |
|---|---|
| [TPdfThumbnailsController](#tpdfthumbnailscontroller) | class |

## TPdfThumbnailsController

`class` · [Pdf4D.Viewer.ThumbnailsController.pas:32](../../../src/Viewer/Pdf4D.Viewer.ThumbnailsController.pas#L32)

```delphi
TPdfThumbnailsController = class
```

Shows the pages of a document as small pictures in one column, each with its page label, and frames the current page. It renders only the thumbnails in view and keeps them in a bounded cache; it works in device pixels of the viewport. The control creates and frees it; UI thread only.

### Constructors

#### TPdfThumbnailsController.Create

```delphi
constructor Create(const Host: IPdfViewHost);
```

[Pdf4D.Viewer.ThumbnailsController.pas:112](../../../src/Viewer/Pdf4D.Viewer.ThumbnailsController.pas#L112)

Creates a controller that reports to `Host`, without a document, at 96 pixels per inch and with the default width, cache size and colors. The controller keeps a reference to `Host`.

### Destructors

#### TPdfThumbnailsController.Destroy

```delphi
destructor Destroy; override;
```

[Pdf4D.Viewer.ThumbnailsController.pas:113](../../../src/Viewer/Pdf4D.Viewer.ThumbnailsController.pas#L113)

Cancels the renders that are still pending, detaches from the document and frees the cached thumbnails. The document is not freed.

### Methods

#### TPdfThumbnailsController.SetViewport

```delphi
procedure SetViewport(const Size: TSize; const PixelsPerInch: Single);
```

[Pdf4D.Viewer.ThumbnailsController.pas:115](../../../src/Viewer/Pdf4D.Viewer.ThumbnailsController.pas#L115)

Sets the viewport size in device pixels and the pixels per inch of the control, then lays out, scrolls and requests renders again. A change of pixels per inch drops the cached thumbnails. Raises `EArgumentException` when `PixelsPerInch` is not above zero.

#### TPdfThumbnailsController.ScrollTo

```delphi
procedure ScrollTo(const Position: TPoint);
```

[Pdf4D.Viewer.ThumbnailsController.pas:117](../../../src/Viewer/Pdf4D.Viewer.ThumbnailsController.pas#L117)

Scrolls so that the content point `Position` is at the top left of the viewport, clamped to the content. Repaints and requests the thumbnails that came into view; does nothing without an open document.

#### TPdfThumbnailsController.ScrollBy

```delphi
procedure ScrollBy(const DeltaX, DeltaY: Integer);
```

[Pdf4D.Viewer.ThumbnailsController.pas:118](../../../src/Viewer/Pdf4D.Viewer.ThumbnailsController.pas#L118)

Scrolls by `DeltaX` and `DeltaY` device pixels, clamped like `ScrollTo`.

#### TPdfThumbnailsController.Click

```delphi
procedure Click(const Point: TPointF);
```

[Pdf4D.Viewer.ThumbnailsController.pas:120](../../../src/Viewer/Pdf4D.Viewer.ThumbnailsController.pas#L120)

Sets `Document.CurrentPage` to the page at `Point`, in viewport pixels. Does nothing when there is no page there or no document.

#### TPdfThumbnailsController.TryFindPageAt

```delphi
function TryFindPageAt(const Point: TPointF; out PageIndex: Integer): Boolean;
```

[Pdf4D.Viewer.ThumbnailsController.pas:121](../../../src/Viewer/Pdf4D.Viewer.ThumbnailsController.pas#L121)

Returns True with the 0-based index of the page whose thumbnail or label lies at `Point`, in viewport pixels. Returns False for the gaps, outside the column, or without an open document.

#### TPdfThumbnailsController.Paint

```delphi
procedure Paint(const Painter: IPdfViewPainter; const ClipRect: TRect);
```

[Pdf4D.Viewer.ThumbnailsController.pas:122](../../../src/Viewer/Pdf4D.Viewer.ThumbnailsController.pas#L122)

Paints the part `ClipRect` of the viewport through `Painter`: the background, then each thumbnail that is cached, its label and the frame of the current page. A thumbnail that is not rendered yet shows as a white page.

#### TPdfThumbnailsController.ContentSize

```delphi
function ContentSize: TSize;
```

[Pdf4D.Viewer.ThumbnailsController.pas:123](../../../src/Viewer/Pdf4D.Viewer.ThumbnailsController.pas#L123)

Returns the size in device pixels of the whole column of thumbnails with its gaps. Returns 0 by 0 without an open document.

#### TPdfThumbnailsController.ScrollPosition

```delphi
function ScrollPosition: TPoint;
```

[Pdf4D.Viewer.ThumbnailsController.pas:124](../../../src/Viewer/Pdf4D.Viewer.ThumbnailsController.pas#L124)

Returns the content point in device pixels that is at the top left of the viewport.

#### TPdfThumbnailsController.CacheCost

```delphi
function CacheCost: Int64;
```

[Pdf4D.Viewer.ThumbnailsController.pas:126](../../../src/Viewer/Pdf4D.Viewer.ThumbnailsController.pas#L126)

Returns the bytes the cached thumbnails take, counted as 4 bytes per pixel.

### Properties

#### TPdfThumbnailsController.Document

```delphi
property Document: TPdf4DCustomDocument read GetDocument write SetDocument;
```

[Pdf4D.Viewer.ThumbnailsController.pas:129](../../../src/Viewer/Pdf4D.Viewer.ThumbnailsController.pas#L129)

The document the thumbnails show, through an internal link; nil when none is attached. A document that is open already is shown at once; setting it drops the cached thumbnails of the former one.

#### TPdfThumbnailsController.ThumbnailWidth

```delphi
property ThumbnailWidth: Integer read FThumbnailWidth write SetThumbnailWidth;
```

[Pdf4D.Viewer.ThumbnailsController.pas:131](../../../src/Viewer/Pdf4D.Viewer.ThumbnailsController.pas#L131)

Width of a thumbnail in logical pixels; the thumbnails are rendered this wide times `PixelsPerInch` / 96. Default `DefaultThumbnailWidth`. Raises `EArgumentOutOfRangeException` for a value below 1; a change drops the cached thumbnails.

#### TPdfThumbnailsController.CacheBytes

```delphi
property CacheBytes: Int64 read FCacheBytes write SetCacheBytes;
```

[Pdf4D.Viewer.ThumbnailsController.pas:132](../../../src/Viewer/Pdf4D.Viewer.ThumbnailsController.pas#L132)

Largest number of bytes the cached thumbnails may take; it also limits the pixels of one thumbnail. Default `DefaultThumbnailCacheBytes`. A negative value raises `EArgumentOutOfRangeException`; a change drops the cached thumbnails.

#### TPdfThumbnailsController.SelectedColor

```delphi
property SelectedColor: TAlphaColor read FSelectedColor write SetSelectedColor;
```

[Pdf4D.Viewer.ThumbnailsController.pas:134](../../../src/Viewer/Pdf4D.Viewer.ThumbnailsController.pas#L134)

Color of the frame around the thumbnail of the current page. Default `DefaultSelectedColor`; a change repaints the viewport.

#### TPdfThumbnailsController.BackgroundColor

```delphi
property BackgroundColor: TAlphaColor read FBackgroundColor write SetBackgroundColor;
```

[Pdf4D.Viewer.ThumbnailsController.pas:136](../../../src/Viewer/Pdf4D.Viewer.ThumbnailsController.pas#L136)

Color around and between the thumbnails. Default `DefaultThumbnailsBackgroundColor`; a change repaints the viewport.

## Constants

### DefaultThumbnailWidth

```delphi
DefaultThumbnailWidth = 120;
```

[Pdf4D.Viewer.ThumbnailsController.pas:24](../../../src/Viewer/Pdf4D.Viewer.ThumbnailsController.pas#L24)

Default `ThumbnailWidth` of a thumbnails controller in logical pixels. Its value is 120.

### DefaultSelectedColor

```delphi
DefaultSelectedColor: TAlphaColor = $FF1E90FF;
```

[Pdf4D.Viewer.ThumbnailsController.pas:25](../../../src/Viewer/Pdf4D.Viewer.ThumbnailsController.pas#L25)

Default `SelectedColor` of a thumbnails controller: opaque dodger blue (`$FF1E90FF`).

### DefaultThumbnailsBackgroundColor

```delphi
DefaultThumbnailsBackgroundColor: TAlphaColor = $FFE0E0E0;
```

[Pdf4D.Viewer.ThumbnailsController.pas:26](../../../src/Viewer/Pdf4D.Viewer.ThumbnailsController.pas#L26)

Default `BackgroundColor` of a thumbnails controller: opaque light grey (`$FFE0E0E0`).
