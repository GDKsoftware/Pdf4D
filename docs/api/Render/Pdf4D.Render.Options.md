# Pdf4D.Render.Options

Source: [src/Render/Pdf4D.Render.Options.pas](../../../src/Render/Pdf4D.Render.Options.pas) · Package: `Pdf4D.Render`

Holds `TPdfRenderOptions`, the options and limits of one render, the render destination and the defaults of the limits. A user needs it to change the background, anti-aliasing, annotations or a limit through `TPdfRenderParams.Options`.

## Types

| Type | Kind |
|---|---|
| [TPdfRenderDestination](#tpdfrenderdestination) | enum |
| [TPdfRenderOptions](#tpdfrenderoptions) | record |

## TPdfRenderDestination

`enum` · [Pdf4D.Render.Options.pas:32](../../../src/Render/Pdf4D.Render.Options.pas#L32)

```delphi
TPdfRenderDestination = (Export, View, Print);
```

The purpose of a render, as `RenderDestination` of PDFBox: `Export` (the default of `PDFRenderer.renderImage`), `View` or `Print`. It selects the usage of optional content and which annotation flags count: `Print` skips annotations without the print flag, `View` and `Export` skip those with the no-view flag. The enum is scoped.

## TPdfRenderOptions

`record` · [Pdf4D.Render.Options.pas:35](../../../src/Render/Pdf4D.Render.Options.pas#L35)

```delphi
TPdfRenderOptions = record
```

The options of one render: destination, background, anti-aliasing, annotations and the limits that keep a page from using unbounded memory or time. Content that runs into a limit is skipped or drawn smaller with a line in the log. Start from `TPdfRenderOptions.Default`.

### Fields

#### TPdfRenderOptions.Destination

```delphi
Destination: TPdfRenderDestination;
```

[Pdf4D.Render.Options.pas:36](../../../src/Render/Pdf4D.Render.Options.pas#L36)

The purpose of the render, which selects the optional content usage and the annotation flags that count. Default `Export`.

#### TPdfRenderOptions.Background

```delphi
Background: TPdfDeviceColor;
```

[Pdf4D.Render.Options.pas:38](../../../src/Render/Pdf4D.Render.Options.pas#L38)

The colour of the background, in sRGB with straight alpha. Only `RenderToBitmap` uses it; `RenderPage` does not clear the device. Default opaque white.

#### TPdfRenderOptions.AntiAlias

```delphi
AntiAlias: Boolean;
```

[Pdf4D.Render.Options.pas:39](../../../src/Render/Pdf4D.Render.Options.pas#L39)

True when the renderer asks the device for anti-aliased draws; with False no draw is anti-aliased. Some fills are never anti-aliased, as in PDFBox. Default True.

#### TPdfRenderOptions.RenderAnnotations

```delphi
RenderAnnotations: Boolean;
```

[Pdf4D.Render.Options.pas:40](../../../src/Render/Pdf4D.Render.Options.pas#L40)

True when the annotations of the page that have an appearance stream are drawn. Default True.

#### TPdfRenderOptions.MaxRenderPixels

```delphi
MaxRenderPixels: Int64;
```

[Pdf4D.Render.Options.pas:42](../../../src/Render/Pdf4D.Render.Options.pas#L42)

The largest width times height in pixels of one render target. `RenderToBitmap` and `RenderPage` raise `EPdfLimitExceededException` before they draw when the target is larger. Default `DefaultMaxRenderPixels` (64 Mi).

#### TPdfRenderOptions.MaxImagePixels

```delphi
MaxImagePixels: Int64;
```

[Pdf4D.Render.Options.pas:44](../../../src/Render/Pdf4D.Render.Options.pas#L44)

The largest number of pixels of one image. A larger image is subsampled until it fits, with a warning in the log. Default `DefaultMaxImagePixels` (64 Mi).

#### TPdfRenderOptions.MaxPatternDepth

```delphi
MaxPatternDepth: Integer;
```

[Pdf4D.Render.Options.pas:45](../../../src/Render/Pdf4D.Render.Options.pas#L45)

The deepest nesting of tiling patterns. A pattern at the limit is skipped with a warning; a value below 1 counts as 1. Default `DefaultMaxPatternDepth` (8).

#### TPdfRenderOptions.MaxSoftMaskDepth

```delphi
MaxSoftMaskDepth: Integer;
```

[Pdf4D.Render.Options.pas:46](../../../src/Render/Pdf4D.Render.Options.pas#L46)

The deepest nesting of soft masks. A soft mask at the limit is skipped with a warning; a value below 1 counts as 1. Default `DefaultMaxSoftMaskDepth` (8).

#### TPdfRenderOptions.MaxTransparencyGroupDepth

```delphi
MaxTransparencyGroupDepth: Integer;
```

[Pdf4D.Render.Options.pas:47](../../../src/Render/Pdf4D.Render.Options.pas#L47)

The deepest nesting of transparency groups. A group at the limit is skipped with a warning; a value below 1 counts as 1. Default `DefaultMaxTransparencyGroupDepth` (16).

#### TPdfRenderOptions.MaxType3Depth

```delphi
MaxType3Depth: Integer;
```

[Pdf4D.Render.Options.pas:48](../../../src/Render/Pdf4D.Render.Options.pas#L48)

The deepest nesting of Type 3 glyph procedures. A glyph at the limit is skipped with a warning; a value below 1 counts as 1. Default `DefaultMaxType3Depth` (8).

#### TPdfRenderOptions.MaxTilingCells

```delphi
MaxTilingCells: Int64;
```

[Pdf4D.Render.Options.pas:50](../../../src/Render/Pdf4D.Render.Options.pas#L50)

The largest number of cells that a tiling pattern may paint in one fill. Above it nothing is painted for that fill, with a warning. Default `DefaultMaxTilingCells` (1,048,576).

#### TPdfRenderOptions.MaxTileEdge

```delphi
MaxTileEdge: Integer;
```

[Pdf4D.Render.Options.pas:51](../../../src/Render/Pdf4D.Render.Options.pas#L51)

The largest size in pixels of one pattern cell along an edge; a larger cell is drawn smaller. A value below 1 counts as 1. Default `DefaultMaxTileEdge` (3000).

#### TPdfRenderOptions.MaxAnnotations

```delphi
MaxAnnotations: Integer;
```

[Pdf4D.Render.Options.pas:53](../../../src/Render/Pdf4D.Render.Options.pas#L53)

The largest number of annotations drawn per page; the rest is skipped with a warning. A negative value counts as 0. Default 10,000 (`DefaultMaxAnnotations` of `Pdf4D.Model.Page`).

#### TPdfRenderOptions.MaxShadingWork

```delphi
MaxShadingWork: Int64;
```

[Pdf4D.Render.Options.pas:56](../../../src/Render/Pdf4D.Render.Options.pas#L56)

The work that all shadings of one page may do together: their pixels, the steps of a line, the pixels tested against a triangle, the triangles, and a fixed amount per painted shading. When it is spent, further shadings of the page are skipped with a warning. Default `DefaultMaxShadingWork`.

#### TPdfRenderOptions.MaxClipDepth

```delphi
MaxClipDepth: Integer;
```

[Pdf4D.Render.Options.pas:60](../../../src/Render/Pdf4D.Render.Options.pas#L60)

The number of clipping paths (`W` and `W*`, the clips of forms and groups) that the clip of one page may chain. Beyond it the chain is replaced by the rectangle of its bounds, so the shapes of the paths are lost, and the page logs one warning. Default `DefaultMaxClipDepth` (1000).

#### TPdfRenderOptions.MaxPostScriptWork

```delphi
MaxPostScriptWork: Int64;
```

[Pdf4D.Render.Options.pas:65](../../../src/Render/Pdf4D.Render.Options.pas#L65)

The instructions that all type 4 (PostScript calculator) functions of one page may execute together. When the budget is spent the page logs one warning and the functions give the start of their range: a shading becomes a flat colour, an image keeps its tint. Default `DefaultMaxPostScriptWork`.

### Methods

#### TPdfRenderOptions.Default

```delphi
class function Default: TPdfRenderOptions; static;
```

[Pdf4D.Render.Options.pas:68](../../../src/Render/Pdf4D.Render.Options.pas#L68)

Returns the options with destination `Export`, an opaque white background, anti-aliasing on, annotations on, and every limit at its default.

## Constants

### DefaultMaxRenderPixels

```delphi
DefaultMaxRenderPixels: Int64          = 64 * 1024 * 1024;
```

[Pdf4D.Render.Options.pas:13](../../../src/Render/Pdf4D.Render.Options.pas#L13)

The default of `TPdfRenderOptions.MaxRenderPixels`: 64 Mi pixels.

### DefaultMaxImagePixels

```delphi
DefaultMaxImagePixels: Int64           = 64 * 1024 * 1024;
```

[Pdf4D.Render.Options.pas:14](../../../src/Render/Pdf4D.Render.Options.pas#L14)

The default of `TPdfRenderOptions.MaxImagePixels`: 64 Mi pixels.

### DefaultMaxPatternDepth

```delphi
DefaultMaxPatternDepth                 = 8;
```

[Pdf4D.Render.Options.pas:15](../../../src/Render/Pdf4D.Render.Options.pas#L15)

The default of `TPdfRenderOptions.MaxPatternDepth`: 8.

### DefaultMaxSoftMaskDepth

```delphi
DefaultMaxSoftMaskDepth                = 8;
```

[Pdf4D.Render.Options.pas:16](../../../src/Render/Pdf4D.Render.Options.pas#L16)

The default of `TPdfRenderOptions.MaxSoftMaskDepth`: 8.

### DefaultMaxTransparencyGroupDepth

```delphi
DefaultMaxTransparencyGroupDepth       = 16;
```

[Pdf4D.Render.Options.pas:17](../../../src/Render/Pdf4D.Render.Options.pas#L17)

The default of `TPdfRenderOptions.MaxTransparencyGroupDepth`: 16.

### DefaultMaxType3Depth

```delphi
DefaultMaxType3Depth                   = 8;
```

[Pdf4D.Render.Options.pas:18](../../../src/Render/Pdf4D.Render.Options.pas#L18)

The default of `TPdfRenderOptions.MaxType3Depth`: 8.

### DefaultMaxTilingCells

```delphi
DefaultMaxTilingCells: Int64           = 1048576;
```

[Pdf4D.Render.Options.pas:19](../../../src/Render/Pdf4D.Render.Options.pas#L19)

The default of `TPdfRenderOptions.MaxTilingCells`: 1,048,576 cells.

### DefaultMaxTileEdge

```delphi
DefaultMaxTileEdge                     = 3000;
```

[Pdf4D.Render.Options.pas:21](../../../src/Render/Pdf4D.Render.Options.pas#L21)

The default of `TPdfRenderOptions.MaxTileEdge`: 3000 pixels, `TilingPaint.MAXEDGE` of PDFBox.

### DefaultMaxShadingWork

```delphi
DefaultMaxShadingWork: Int64           = 400000000;
```

[Pdf4D.Render.Options.pas:23](../../../src/Render/Pdf4D.Render.Options.pas#L23)

The default of `TPdfRenderOptions.MaxShadingWork`: 400,000,000, in the units that the work limit of one mesh shading counts.

### DefaultMaxClipDepth

```delphi
DefaultMaxClipDepth                    = 1000;
```

[Pdf4D.Render.Options.pas:25](../../../src/Render/Pdf4D.Render.Options.pas#L25)

The default of `TPdfRenderOptions.MaxClipDepth`: 1000 clipping paths in the chain of one page.

### DefaultMaxPostScriptWork

```delphi
DefaultMaxPostScriptWork: Int64        = 500000000;
```

[Pdf4D.Render.Options.pas:27](../../../src/Render/Pdf4D.Render.Options.pas#L27)

The default of `TPdfRenderOptions.MaxPostScriptWork`: 500,000,000 instructions of all type 4 functions of one page, about ten seconds of work.
