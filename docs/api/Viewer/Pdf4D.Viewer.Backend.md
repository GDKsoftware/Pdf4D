# Pdf4D.Viewer.Backend

Source: [src/Viewer/Pdf4D.Viewer.Backend.pas](../../../src/Viewer/Pdf4D.Viewer.Backend.pas) · Package: `Pdf4D.Viewer`

Holds the component base class that chooses the render backend of a viewer document, and the default backend. A user needs it to plug in another backend, such as Skia, as a component on the form.

## Types

| Type | Kind |
|---|---|
| [TPdf4DRenderBackend](#tpdf4drenderbackend) | class |
| [TPdfViewerDefaults](#tpdfviewerdefaults) | class |

## TPdf4DRenderBackend

`class` · [Pdf4D.Viewer.Backend.pas:15](../../../src/Viewer/Pdf4D.Viewer.Backend.pas#L15)

```delphi
TPdf4DRenderBackend = class(TComponent)
```

Abstract component that makes the render backend of a document, so that the choice of backend is a property on the form. Descendants such as `TPdf4DSkiaBackend` implement `CreateBackend`; a document is told when the component is freed and drops its reference.

### Methods

#### TPdf4DRenderBackend.CreateBackend

```delphi
function CreateBackend: IPdfRenderBackend; virtual; abstract;
```

[Pdf4D.Viewer.Backend.pas:17](../../../src/Viewer/Pdf4D.Viewer.Backend.pas#L17)

Returns a new render backend. A document calls it on every open when its `RenderBackend` property is not set. The result is reference counted.

## TPdfViewerDefaults

`class` · [Pdf4D.Viewer.Backend.pas:20](../../../src/Viewer/Pdf4D.Viewer.Backend.pas#L20)

```delphi
TPdfViewerDefaults = class
```

Holds the defaults of the viewer. It has only class members; there is nothing to create.

### Methods

#### TPdfViewerDefaults.CreateBackend

```delphi
class function CreateBackend: IPdfRenderBackend; static;
```

[Pdf4D.Viewer.Backend.pas:23](../../../src/Viewer/Pdf4D.Viewer.Backend.pas#L23)

Returns a new instance of the built-in rasterizer (`TPdfNativeBackend`). A document uses it when it has neither `RenderBackend` nor a `Backend` component.
