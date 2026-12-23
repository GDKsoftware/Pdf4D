# Pdf4D.Render.Native.Backend

Source: [src/Render/Native/Pdf4D.Render.Native.Backend.pas](../../../../src/Render/Native/Pdf4D.Render.Native.Backend.pas) · Package: `Pdf4D.Render.Native`

Holds `TPdfNativeBackend`, the render backend on the native rasterizer (a Delphi port of tiny-skia), and the public name of its limits. An application needs it to render without a library next to the program; the viewers use this backend when the application sets none.

## Types

| Type | Kind |
|---|---|
| [TPdfNativeLimits](#tpdfnativelimits) | alias |
| [TPdfNativeBackend](#tpdfnativebackend) | class |

## TPdfNativeLimits

`alias` · [Pdf4D.Render.Native.Backend.pas:14](../../../../src/Render/Native/Pdf4D.Render.Native.Backend.pas#L14)

```delphi
TPdfNativeLimits = Pdf4D.Render.Native.Limits.TPdfNativeLimits;
```

The public name of `Pdf4D.Render.Native.Limits.TPdfNativeLimits`: the two limits that bound the work of one path on the native backend. See that unit for the fields.

## TPdfNativeBackend

`class` · [Pdf4D.Render.Native.Backend.pas:18](../../../../src/Render/Native/Pdf4D.Render.Native.Backend.pas#L18)

```delphi
TPdfNativeBackend = class(TInterfacedObject, IPdfRenderBackend)
```

The render backend on the native rasterizer, which needs no library next to the program. It holds only its limits, which nothing changes after the constructor, so one backend can serve many threads; every device it creates is its own. It is reference counted through `IPdfRenderBackend`.

### Constructors

#### TPdfNativeBackend.Create

```delphi
constructor Create; overload;
constructor Create(const Limits: TPdfNativeLimits); overload;
```

[Pdf4D.Render.Native.Backend.pas:23](../../../../src/Render/Native/Pdf4D.Render.Native.Backend.pas#L23), [Pdf4D.Render.Native.Backend.pas:25](../../../../src/Render/Native/Pdf4D.Render.Native.Backend.pas#L25)

Creates the backend. Without an argument it takes `TPdfNativeLimits.Default`; with `Limits` it raises `EArgumentOutOfRangeException` when `MaxPathVerbs`, `MaxEdgeWork` or `MaxMeasureSegments` is below 1.

### Methods

#### TPdfNativeBackend.Name

```delphi
function Name: string;
```

[Pdf4D.Render.Native.Backend.pas:27](../../../../src/Render/Native/Pdf4D.Render.Native.Backend.pas#L27)

Returns `'Native'`.

#### TPdfNativeBackend.CreateRasterDevice

```delphi
function CreateRasterDevice(const Width, Height: Integer): IPdfRasterDevice;
```

[Pdf4D.Render.Native.Backend.pas:29](../../../../src/Render/Native/Pdf4D.Render.Native.Backend.pas#L29)

Returns a new raster device of `Width` by `Height` pixels on a transparent bitmap, with the limits of the backend. Raises `EArgumentOutOfRangeException` when `Width` or `Height` is below 1 or `Width * Height` is over `MaxBitmapPixels`.
