# Pdf4D.Render.Renderer.Interfaces

Source: [src/Render/Pdf4D.Render.Renderer.Interfaces.pas](../../../src/Render/Pdf4D.Render.Renderer.Interfaces.pas) · Package: `Pdf4D.Render`

Holds the renderer contract: `IPdfRenderer`, the render parameters `TPdfRenderParams`, the result `TPdfRenderStatus` and the cancel token interface. A user needs it to render a page to a bitmap or onto a device of their own.

## Types

| Type | Kind |
|---|---|
| [IPdfCancelToken](#ipdfcanceltoken) | interface |
| [TPdfRenderStatus](#tpdfrenderstatus) | enum |
| [TPdfRenderParams](#tpdfrenderparams) | record |
| [IPdfRenderer](#ipdfrenderer) | interface |

## IPdfCancelToken

`interface` · [Pdf4D.Render.Renderer.Interfaces.pas:18](../../../src/Render/Pdf4D.Render.Renderer.Interfaces.pas#L18)

```delphi
IPdfCancelToken = interface
```

A flag that a render looks at to stop early. `TPdfCancelToken` implements it; it is reference counted and may be shared between threads.

### Methods

#### IPdfCancelToken.IsCancelled

```delphi
function IsCancelled: Boolean;
```

[Pdf4D.Render.Renderer.Interfaces.pas:21](../../../src/Render/Pdf4D.Render.Renderer.Interfaces.pas#L21)

Returns True once a cancel has been requested. Thread safe.

## TPdfRenderStatus

`enum` · [Pdf4D.Render.Renderer.Interfaces.pas:25](../../../src/Render/Pdf4D.Render.Renderer.Interfaces.pas#L25)

```delphi
TPdfRenderStatus = (Completed, Cancelled);
```

The result of a render: `Completed` when the page was drawn to the end, `Cancelled` when the cancel token stopped it. Cancellation is checked between operators, not inside one. The enum is scoped.

## TPdfRenderParams

`record` · [Pdf4D.Render.Renderer.Interfaces.pas:28](../../../src/Render/Pdf4D.Render.Renderer.Interfaces.pas#L28)

```delphi
TPdfRenderParams = record
```

What to render and how: the scale, an extra rotation, an optional region, the options and a cancel token. It is a value record; start from `Create` or `FromDpi`.

### Fields

#### TPdfRenderParams.Scale

```delphi
Scale: Single;
```

[Pdf4D.Render.Renderer.Interfaces.pas:30](../../../src/Render/Pdf4D.Render.Renderer.Interfaces.pas#L30)

The pixels per point (DPI / 72); it must be greater than 0. The renderer raises `EArgumentOutOfRangeException` for a value that is not positive or is infinite.

#### TPdfRenderParams.ExtraRotation

```delphi
ExtraRotation: Integer;
```

[Pdf4D.Render.Renderer.Interfaces.pas:32](../../../src/Render/Pdf4D.Render.Renderer.Interfaces.pas#L32)

An extra rotation in degrees clockwise, added to the `/Rotate` of the page. It must be 0, 90, 180 or 270; the renderer raises `EArgumentException` for any other value. Default 0.

#### TPdfRenderParams.Region

```delphi
Region: TRect;
```

[Pdf4D.Render.Renderer.Interfaces.pas:34](../../../src/Render/Pdf4D.Render.Renderer.Interfaces.pas#L34)

The part of the page to render, in pixels of the whole page at `Scale` (origin at the top left). An empty rectangle renders the whole page, which is the default.

#### TPdfRenderParams.Options

```delphi
Options: TPdfRenderOptions;
```

[Pdf4D.Render.Renderer.Interfaces.pas:35](../../../src/Render/Pdf4D.Render.Renderer.Interfaces.pas#L35)

The options and limits of the render. `Create` sets `TPdfRenderOptions.Default`.

#### TPdfRenderParams.Cancel

```delphi
Cancel: IPdfCancelToken;
```

[Pdf4D.Render.Renderer.Interfaces.pas:37](../../../src/Render/Pdf4D.Render.Renderer.Interfaces.pas#L37)

The token that can stop the render, or nil when the render cannot be cancelled (the default).

### Methods

#### TPdfRenderParams.Create

```delphi
class function Create(const Scale: Single): TPdfRenderParams; static;
```

[Pdf4D.Render.Renderer.Interfaces.pas:40](../../../src/Render/Pdf4D.Render.Renderer.Interfaces.pas#L40)

Returns parameters for the whole page at `Scale` pixels per point with default options, no extra rotation and no cancel token. Raises `EArgumentOutOfRangeException` when `Scale` is not greater than 0.

#### TPdfRenderParams.FromDpi

```delphi
class function FromDpi(const Dpi: Single): TPdfRenderParams; static;
```

[Pdf4D.Render.Renderer.Interfaces.pas:41](../../../src/Render/Pdf4D.Render.Renderer.Interfaces.pas#L41)

Returns the parameters of `Create` for a resolution of `Dpi` dots per inch, so `Scale` is `Dpi / 72`. Raises `EArgumentOutOfRangeException` when `Dpi` is not greater than 0.

## IPdfRenderer

`interface` · [Pdf4D.Render.Renderer.Interfaces.pas:46](../../../src/Render/Pdf4D.Render.Renderer.Interfaces.pas#L46)

```delphi
IPdfRenderer = interface
```

Draws the pages of one document through a backend; `TPdfRenderer` implements it. It is not thread safe: use it on the thread that uses the document. Input problems that end a page raise `EPdfException` descendants, problems inside a page are logged to the document log, and invalid arguments raise `EArgument*` exceptions.

### Methods

#### IPdfRenderer.Backend

```delphi
function Backend: IPdfRenderBackend;
```

[Pdf4D.Render.Renderer.Interfaces.pas:48](../../../src/Render/Pdf4D.Render.Renderer.Interfaces.pas#L48)

Returns the backend that the renderer creates its raster devices with.

#### IPdfRenderer.PageTransform

```delphi
function PageTransform(const PageIndex: Integer; const Scale: Single; const ExtraRotation: Integer = 0): TPdfPageTransform;
```

[Pdf4D.Render.Renderer.Interfaces.pas:50](../../../src/Render/Pdf4D.Render.Renderer.Interfaces.pas#L50)

Returns the size in pixels and the matrix of the page at `PageIndex` (0-based) as `RenderToBitmap` uses them, at `Scale` pixels per point with `ExtraRotation` added to `/Rotate`. Raises `EArgumentOutOfRangeException` for a page index outside the document or a scale that is not positive, and `EArgumentException` for a rotation other than 0, 90, 180 or 270.

#### IPdfRenderer.RenderPage

```delphi
function RenderPage(const PageIndex: Integer; const Device: IPdfGraphicsDevice; const Params: TPdfRenderParams): TPdfRenderStatus;
```

[Pdf4D.Render.Renderer.Interfaces.pas:53](../../../src/Render/Pdf4D.Render.Renderer.Interfaces.pas#L53)

Draws the page at `PageIndex` (0-based) into `Device` without clearing it; device pixel (0, 0) is pixel `Params.Region.TopLeft` of the whole page. Raises `EPdfLimitExceededException` before drawing when the device has more pixels than `Params.Options.MaxRenderPixels`. Returns `Cancelled` when the cancel token stops the render.

#### IPdfRenderer.RenderToBitmap

```delphi
function RenderToBitmap(const PageIndex: Integer; const Params: TPdfRenderParams; out Bitmap: TPdfBitmap): TPdfRenderStatus;
```

[Pdf4D.Render.Renderer.Interfaces.pas:57](../../../src/Render/Pdf4D.Render.Renderer.Interfaces.pas#L57)

Renders the page at `PageIndex` (0-based) on a new raster device of the size of the region (or page), cleared with `Params.Options.Background`, like `PDFRenderer.renderImage`. A page with blend modes is drawn on a transparent device and flattened onto the background afterwards (PDFBOX-4095). The caller owns `Bitmap`; it is nil when the result is `Cancelled` or an exception is raised.
