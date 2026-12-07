# Pdf4D.Render.Renderer

Source: [src/Render/Pdf4D.Render.Renderer.pas](../../../src/Render/Pdf4D.Render.Renderer.pas) · Package: `Pdf4D.Render`

Holds `TPdfRenderer`, the implementation of `IPdfRenderer` and a port of `renderImage` and `hasBlendMode` of `PDFRenderer` in PDFBox. An application creates it with a document and a backend to render pages to bitmaps or onto a device.

## Types

| Type | Kind |
|---|---|
| [TPdfRenderer](#tpdfrenderer) | class |

## TPdfRenderer

`class` · [Pdf4D.Render.Renderer.pas:25](../../../src/Render/Pdf4D.Render.Renderer.pas#L25)

```delphi
TPdfRenderer = class(TInterfacedObject, IPdfRenderer)
```

Renders the pages of one `IPdfDocument` through an `IPdfRenderBackend`. It keeps the document alive as long as it lives and is reference counted through `IPdfRenderer`. It is not thread safe: use it on the thread that uses the document.

### Constructors

#### TPdfRenderer.Create

```delphi
constructor Create(const Document: IPdfDocument; const Backend: IPdfRenderBackend);
```

[Pdf4D.Render.Renderer.pas:47](../../../src/Render/Pdf4D.Render.Renderer.pas#L47)

Creates a renderer for `Document` that draws with `Backend`. `Document` must be made by this library (`TPdfDocument`), because the renderer reads its model. Raises `EArgumentNilException` for a nil document or backend and `EArgumentException` for another implementation of `IPdfDocument`.

### Destructors

#### TPdfRenderer.Destroy

```delphi
destructor Destroy; override;
```

[Pdf4D.Render.Renderer.pas:48](../../../src/Render/Pdf4D.Render.Renderer.pas#L48)

Frees the glyph cache. The document and the backend are released with the renderer.

### Methods

#### TPdfRenderer.Backend

```delphi
function Backend: IPdfRenderBackend;
```

[Pdf4D.Render.Renderer.pas:50](../../../src/Render/Pdf4D.Render.Renderer.pas#L50)

Returns the backend that was passed to the constructor.

#### TPdfRenderer.TryGetOptionalContentProperties

```delphi
function TryGetOptionalContentProperties(out Properties: TPDOptionalContentProperties): Boolean;
```

[Pdf4D.Render.Renderer.pas:52](../../../src/Render/Pdf4D.Render.Renderer.pas#L52)

Returns the optional content configuration (`/OCProperties`) of the document in `Properties`; the catalog of the document owns it. Returns False when the document has none.

#### TPdfRenderer.PageTransform

```delphi
function PageTransform(const PageIndex: Integer; const Scale: Single; const ExtraRotation: Integer = 0): TPdfPageTransform;
```

[Pdf4D.Render.Renderer.pas:53](../../../src/Render/Pdf4D.Render.Renderer.pas#L53)

Returns the size in pixels and the matrix of the page at `PageIndex` (0-based) as `RenderToBitmap` uses them, at `Scale` pixels per point with `ExtraRotation` added to `/Rotate`. Raises `EArgumentOutOfRangeException` for a page index outside the document or a scale that is not a positive finite number, and `EArgumentException` for a rotation other than 0, 90, 180 or 270.

#### TPdfRenderer.RenderPage

```delphi
function RenderPage(const PageIndex: Integer; const Device: IPdfGraphicsDevice; const Params: TPdfRenderParams): TPdfRenderStatus;
```

[Pdf4D.Render.Renderer.pas:54](../../../src/Render/Pdf4D.Render.Renderer.pas#L54)

Draws the page at `PageIndex` (0-based) into `Device` without clearing it; device pixel (0, 0) is pixel `Params.Region.TopLeft` of the whole page. Raises `EArgumentNilException` for a nil device, `EPdfLimitExceededException` before drawing when the device has more pixels than `Params.Options.MaxRenderPixels`, and `EPdfParseException` for a failure of the file data that is no `EPdfException`. Returns `Cancelled` when the cancel token stops the render.

#### TPdfRenderer.RenderToBitmap

```delphi
function RenderToBitmap(const PageIndex: Integer; const Params: TPdfRenderParams; out Bitmap: TPdfBitmap): TPdfRenderStatus;
```

[Pdf4D.Render.Renderer.pas:55](../../../src/Render/Pdf4D.Render.Renderer.pas#L55)

Renders the page at `PageIndex` (0-based) on a new raster device of the size of the region (or page), cleared with `Params.Options.Background`; a page with blend modes is drawn on a transparent device and flattened afterwards (PDFBOX-4095). Raises `EPdfLimitExceededException` before drawing when the target is over `MaxRenderPixels` or `MaxBitmapPixels`. The caller owns `Bitmap`; it is nil when the result is `Cancelled` or an exception is raised.

### Properties

#### TPdfRenderer.GlyphCache

```delphi
property GlyphCache: TPdfGlyphCache read FGlyphCache;
```

[Pdf4D.Render.Renderer.pas:58](../../../src/Render/Pdf4D.Render.Renderer.pas#L58)

The glyph outlines of the pages that this renderer has drawn. The renderer owns the cache and frees it in its destructor.
