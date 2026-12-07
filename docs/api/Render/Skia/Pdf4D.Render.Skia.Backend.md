# Pdf4D.Render.Skia.Backend

Source: [src/Render/Skia/Pdf4D.Render.Skia.Backend.pas](../../../../src/Render/Skia/Pdf4D.Render.Skia.Backend.pas) · Package: `Pdf4D.Render.Skia`

Holds `TPdfSkiaBackend`, the render backend on the Skia that ships with RAD Studio (package `Pdf4D.Render.Skia`). An application uses it as an explicit choice instead of the native backend; it then needs `sk4d.dll` (`libsk4d.so` on Linux) next to the program.

## Types

| Type | Kind |
|---|---|
| [TPdfSkiaBackend](#tpdfskiabackend) | class |

## TPdfSkiaBackend

`class` · [Pdf4D.Render.Skia.Backend.pas:15](../../../../src/Render/Skia/Pdf4D.Render.Skia.Backend.pas#L15)

```delphi
TPdfSkiaBackend = class(TInterfacedObject, IPdfRenderBackend)
```

The render backend on Skia (`System.Skia`). Applications that use it need `sk4d.dll` (`libsk4d.so`) next to the program. It holds no state and is reference counted through `IPdfRenderBackend`.

### Constructors

#### TPdfSkiaBackend.Create

```delphi
constructor Create;
```

[Pdf4D.Render.Skia.Backend.pas:17](../../../../src/Render/Skia/Pdf4D.Render.Skia.Backend.pas#L17)

Creates the backend.

### Methods

#### TPdfSkiaBackend.Name

```delphi
function Name: string;
```

[Pdf4D.Render.Skia.Backend.pas:19](../../../../src/Render/Skia/Pdf4D.Render.Skia.Backend.pas#L19)

Returns `'Skia'`.

#### TPdfSkiaBackend.CreateRasterDevice

```delphi
function CreateRasterDevice(const Width, Height: Integer): IPdfRasterDevice;
```

[Pdf4D.Render.Skia.Backend.pas:20](../../../../src/Render/Skia/Pdf4D.Render.Skia.Backend.pas#L20)

Returns a new raster device of `Width` by `Height` pixels on a Skia surface. Raises `EArgumentOutOfRangeException` when `Width` or `Height` is below 1 or `Width * Height` is over `MaxBitmapPixels`.
