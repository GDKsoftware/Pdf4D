# Pdf4D.FMX.Backend.Skia

Source: [src/FMX/Skia/Pdf4D.FMX.Backend.Skia.pas](../../../../src/FMX/Skia/Pdf4D.FMX.Backend.Skia.pas) · Package: `Pdf4D.FMX.Skia`

Holds the component that selects the Skia render backend for an FMX document. Use it when pages should be rendered through the Skia library that ships with RAD Studio instead of the built-in rasterizer.

## Types

| Type | Kind |
|---|---|
| [TPdf4DSkiaBackend](#tpdf4dskiabackend) | class |

## TPdf4DSkiaBackend

`class` · [Pdf4D.FMX.Backend.Skia.pas:16](../../../../src/FMX/Skia/Pdf4D.FMX.Backend.Skia.pas#L16)

```delphi
TPdf4DSkiaBackend = class(TPdf4DRenderBackend)
```

A non-visual component that puts the Skia render backend on a form; link it to the `Backend` property of a document. The application needs `sk4d.dll` next to its program.

### Methods

#### TPdf4DSkiaBackend.CreateBackend

```delphi
function CreateBackend: IPdfRenderBackend; override;
```

[Pdf4D.FMX.Backend.Skia.pas:18](../../../../src/FMX/Skia/Pdf4D.FMX.Backend.Skia.pas#L18)

Returns a new `TPdfSkiaBackend` as a reference-counted `IPdfRenderBackend`. The document calls it when it opens and its `RenderBackend` is not set.
