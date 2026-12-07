# Pdf4D.Vcl.Backend.Skia

Source: [src/Vcl/Skia/Pdf4D.Vcl.Backend.Skia.pas](../../../../src/Vcl/Skia/Pdf4D.Vcl.Backend.Skia.pas) · Package: `Pdf4D.Vcl.Skia`

Holds the component that selects the Skia render backend on a VCL form. Use it when pages should render through Skia instead of the built-in rasterizer; the application then needs `sk4d.dll` next to its program.

## Types

| Type | Kind |
|---|---|
| [TPdf4DSkiaBackend](#tpdf4dskiabackend) | class |

## TPdf4DSkiaBackend

`class` · [Pdf4D.Vcl.Backend.Skia.pas:16](../../../../src/Vcl/Skia/Pdf4D.Vcl.Backend.Skia.pas#L16)

```delphi
TPdf4DSkiaBackend = class(TPdf4DRenderBackend)
```

A non-visual component that makes a Skia render backend for a document. Assign it to the `Backend` property of a `TPdf4DDocument`; without one the document uses the built-in native rasterizer.

### Methods

#### TPdf4DSkiaBackend.CreateBackend

```delphi
function CreateBackend: IPdfRenderBackend; override;
```

[Pdf4D.Vcl.Backend.Skia.pas:18](../../../../src/Vcl/Skia/Pdf4D.Vcl.Backend.Skia.pas#L18)

Returns a new `TPdfSkiaBackend` as an `IPdfRenderBackend`. The result is reference counted; the document calls it when it opens and keeps the backend for its session.
