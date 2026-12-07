# Pdf4D.Viewer.ViewLayout

Source: [src/Viewer/Pdf4D.Viewer.ViewLayout.pas](../../../src/Viewer/Pdf4D.Viewer.ViewLayout.pas) · Package: `Pdf4D.Viewer`

Places the pages of a document in the scrollable content of a page view. You need it only when you build your own view on the viewer core; the page view controller uses it for scrolling, hit testing and zoom to fit.

## Types

| Type | Kind |
|---|---|
| [TPdfViewLayout](#tpdfviewlayout) | class |

## TPdfViewLayout

`class` · [Pdf4D.Viewer.ViewLayout.pas:17](../../../src/Viewer/Pdf4D.Viewer.ViewLayout.pas#L17)

```delphi
TPdfViewLayout = class
```

Places pages in content coordinates (pixels, origin top left): below each other and centred horizontally in continuous mode, or only the current page in single page mode. The view that uses it creates and frees it. Not thread safe; UI thread only.

### Constructors

#### TPdfViewLayout.Create

```delphi
constructor Create(const Pages: TArray<TPdfPageInfo>);
```

[Pdf4D.Viewer.ViewLayout.pas:47](../../../src/Viewer/Pdf4D.Viewer.ViewLayout.pas#L47)

Creates a layout for a copy of `Pages` and places them at rotation 0, zoom 1 and 96 pixels per inch, in continuous mode with page 0 current.

### Methods

#### TPdfViewLayout.Update

```delphi
procedure Update(const ViewRotation: Integer; const Zoom, PixelsPerInch: Single; const Mode: TPdfScrollMode; const CurrentPage: Integer);
```

[Pdf4D.Viewer.ViewLayout.pas:49](../../../src/Viewer/Pdf4D.Viewer.ViewLayout.pas#L49)

Places the pages again for the view rotation in degrees, zoom factor, pixels per inch, scroll mode and 0-based current page. `CurrentPage` is clamped to the pages. Raises `EArgumentException` when the rotation is not 0, 90, 180 or 270, or the zoom or pixels per inch is not above zero.

#### TPdfViewLayout.ContentSize

```delphi
function ContentSize: TSize;
```

[Pdf4D.Viewer.ViewLayout.pas:50](../../../src/Viewer/Pdf4D.Viewer.ViewLayout.pas#L50)

Returns the size in pixels of all placed pages with their gaps, as of the last `Update`. Returns 0 by 0 for a document without pages.

#### TPdfViewLayout.TryGetPageRect

```delphi
function TryGetPageRect(const PageIndex: Integer; out Rect: TRect): Boolean;
```

[Pdf4D.Viewer.ViewLayout.pas:52](../../../src/Viewer/Pdf4D.Viewer.ViewLayout.pas#L52)

Returns True with the rectangle of the 0-based page in content coordinates. Returns False and an empty rectangle for an index outside the pages, and in single page mode for every page but the current one.

#### TPdfViewLayout.Transform

```delphi
function Transform(const PageIndex: Integer): TPdfViewTransform;
```

[Pdf4D.Viewer.ViewLayout.pas:55](../../../src/Viewer/Pdf4D.Viewer.ViewLayout.pas#L55)

Returns the transform of the 0-based page at the rotation and zoom of the last `Update`, with the zoom lowered so that no side exceeds `MaxPageEdgePixels`. Raises `EArgumentOutOfRangeException` for an index outside the pages.

#### TPdfViewLayout.TryFindPageAt

```delphi
function TryFindPageAt(const ContentPoint: TPoint; out PageIndex: Integer): Boolean;
```

[Pdf4D.Viewer.ViewLayout.pas:56](../../../src/Viewer/Pdf4D.Viewer.ViewLayout.pas#L56)

Returns True with the 0-based index of the page under `ContentPoint`, in content coordinates. Returns False when the point lies in a gap, beside the pages or the document has no pages.

#### TPdfViewLayout.VisiblePages

```delphi
function VisiblePages(const Viewport: TRect): TArray<Integer>;
```

[Pdf4D.Viewer.ViewLayout.pas:58](../../../src/Viewer/Pdf4D.Viewer.ViewLayout.pas#L58)

Returns the 0-based indexes of the pages that `Viewport` shows, in ascending order; only the vertical extent of the viewport counts. Returns an empty array for an empty viewport or no pages.

#### TPdfViewLayout.MostVisiblePage

```delphi
function MostVisiblePage(const Viewport: TRect): Integer;
```

[Pdf4D.Viewer.ViewLayout.pas:60](../../../src/Viewer/Pdf4D.Viewer.ViewLayout.pas#L60)

Returns the 0-based index of the page with the largest visible height in `Viewport`, the lowest index on a tie. Returns 0 when no page is visible or the document has no pages.

#### TPdfViewLayout.ZoomToFit

```delphi
function ZoomToFit(const Mode: TPdfZoomMode; const ViewportSize: TSize; const PageIndex: Integer): Single;
```

[Pdf4D.Viewer.ViewLayout.pas:62](../../../src/Viewer/Pdf4D.Viewer.ViewLayout.pas#L62)

Returns the zoom that fits the 0-based page in `ViewportSize` for `Mode`, minus the gaps. `Factor` gives the zoom of the last `Update`; `FitWidth` and `FitPage` are clamped to `MinZoom`..`MaxZoom`. Raises `EArgumentOutOfRangeException` for an index outside the pages.

#### TPdfViewLayout.Gap

```delphi
function Gap: Integer;
```

[Pdf4D.Viewer.ViewLayout.pas:63](../../../src/Viewer/Pdf4D.Viewer.ViewLayout.pas#L63)

Returns the gap in pixels around and between the pages: `PageGap` scaled from 96 pixels per inch to the pixels per inch of the last `Update`.
