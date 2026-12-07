# Pdf4D.Render.Bitmap

Source: [src/Render/Pdf4D.Render.Bitmap.pas](../../../src/Render/Pdf4D.Render.Bitmap.pas) · Package: `Pdf4D.Render`

Holds the pixel types of the renderer: `TPdfBitmap` (premultiplied RGBA), `TPdfDeviceColor` and `TPdfAlphaMask`, and the hard size limit `MaxBitmapPixels`. A user needs it to read the result of a render or to pass a background colour.

## Types

| Type | Kind |
|---|---|
| [TPdfDeviceColor](#tpdfdevicecolor) | record |
| [TPdfBitmap](#tpdfbitmap) | class |
| [TPdfAlphaMask](#tpdfalphamask) | class |

## TPdfDeviceColor

`record` · [Pdf4D.Render.Bitmap.pas:19](../../../src/Render/Pdf4D.Render.Bitmap.pas#L19)

```delphi
TPdfDeviceColor = record
```

A colour in sRGB with straight (not premultiplied) alpha, 8 bits per channel. `TPdfBitmap.GetPixel` and `SetPixel` use the same record for premultiplied values. It is a value record.

### Fields

#### TPdfDeviceColor.R,G,B,A

```delphi
R, G, B, A: Byte;
```

[Pdf4D.Render.Bitmap.pas:20](../../../src/Render/Pdf4D.Render.Bitmap.pas#L20)

The red, green, blue and alpha channels, 0 to 255. Alpha 0 is transparent and 255 opaque.

### Methods

#### TPdfDeviceColor.Create

```delphi
class function Create(const R, G, B: Byte; const A: Byte = 255): TPdfDeviceColor; static;
```

[Pdf4D.Render.Bitmap.pas:22](../../../src/Render/Pdf4D.Render.Bitmap.pas#L22)

Returns the colour with the channels `R`, `G`, `B` and `A`; `A` defaults to 255 (opaque).

#### TPdfDeviceColor.White

```delphi
class function White: TPdfDeviceColor; static;
```

[Pdf4D.Render.Bitmap.pas:23](../../../src/Render/Pdf4D.Render.Bitmap.pas#L23)

Returns opaque white (255, 255, 255, 255).

#### TPdfDeviceColor.Transparent

```delphi
class function Transparent: TPdfDeviceColor; static;
```

[Pdf4D.Render.Bitmap.pas:24](../../../src/Render/Pdf4D.Render.Bitmap.pas#L24)

Returns transparent black (0, 0, 0, 0).

## TPdfBitmap

`class` · [Pdf4D.Render.Bitmap.pas:28](../../../src/Render/Pdf4D.Render.Bitmap.pas#L28)

```delphi
TPdfBitmap = class
```

A bitmap of premultiplied RGBA pixels, 8 bits per channel, stored as bytes R, G, B, A with rows from top to bottom and a stride of `Width * 4`. It is not thread safe. The code that creates it, or receives it from a function such as `ToBitmap` or `Clone`, owns it and frees it.

### Constructors

#### TPdfBitmap.Create

```delphi
constructor Create(const Width, Height: Integer);
```

[Pdf4D.Render.Bitmap.pas:43](../../../src/Render/Pdf4D.Render.Bitmap.pas#L43)

Creates a bitmap of `Width` by `Height` pixels, all transparent black. Raises `EArgumentOutOfRangeException` when `Width` or `Height` is below 1 or `Width * Height` is over `MaxBitmapPixels`.

### Methods

#### TPdfBitmap.CheckSize

```delphi
class procedure CheckSize(const Width, Height: Integer); static;
```

[Pdf4D.Render.Bitmap.pas:40](../../../src/Render/Pdf4D.Render.Bitmap.pas#L40)

Raises `EArgumentOutOfRangeException` when `Width` or `Height` is below 1 or `Width * Height` is over `MaxBitmapPixels`; does nothing otherwise.

#### TPdfBitmap.Clone

```delphi
function Clone: TPdfBitmap;
```

[Pdf4D.Render.Bitmap.pas:45](../../../src/Render/Pdf4D.Render.Bitmap.pas#L45)

Returns a new bitmap with a copy of the pixels. The caller owns it.

#### TPdfBitmap.ScanLine

```delphi
function ScanLine(const Y: Integer): PByte;
```

[Pdf4D.Render.Bitmap.pas:47](../../../src/Render/Pdf4D.Render.Bitmap.pas#L47)

Returns a pointer to the first byte of row `Y` (0-based from the top). Raises `EArgumentOutOfRangeException` when `Y` lies outside the bitmap.

#### TPdfBitmap.GetPixel

```delphi
function GetPixel(const X, Y: Integer): TPdfDeviceColor;
```

[Pdf4D.Render.Bitmap.pas:49](../../../src/Render/Pdf4D.Render.Bitmap.pas#L49)

Returns the pixel at `X` and `Y` (0-based from the top left) with its premultiplied values as stored. Raises `EArgumentOutOfRangeException` outside the bitmap.

#### TPdfBitmap.SetPixel

```delphi
procedure SetPixel(const X, Y: Integer; const Value: TPdfDeviceColor);
```

[Pdf4D.Render.Bitmap.pas:50](../../../src/Render/Pdf4D.Render.Bitmap.pas#L50)

Stores `Value` at `X` and `Y` (0-based from the top left) as it is, so the values must already be premultiplied. Raises `EArgumentOutOfRangeException` outside the bitmap.

#### TPdfBitmap.FlattenOn

```delphi
procedure FlattenOn(const Background: TPdfDeviceColor);
```

[Pdf4D.Render.Bitmap.pas:52](../../../src/Render/Pdf4D.Render.Bitmap.pas#L52)

Composites every pixel source-over on the opaque colour `Background`, whose alpha is ignored. Afterwards every pixel is opaque.

### Properties

#### TPdfBitmap.Width

```delphi
property Width: Integer read FWidth;
```

[Pdf4D.Render.Bitmap.pas:54](../../../src/Render/Pdf4D.Render.Bitmap.pas#L54)

The width in pixels.

#### TPdfBitmap.Height

```delphi
property Height: Integer read FHeight;
```

[Pdf4D.Render.Bitmap.pas:55](../../../src/Render/Pdf4D.Render.Bitmap.pas#L55)

The height in pixels.

#### TPdfBitmap.Stride

```delphi
property Stride: Integer read GetStride;
```

[Pdf4D.Render.Bitmap.pas:56](../../../src/Render/Pdf4D.Render.Bitmap.pas#L56)

The number of bytes per row: `Width * 4`.

#### TPdfBitmap.Pixels

```delphi
property Pixels: TBytes read FPixels;
```

[Pdf4D.Render.Bitmap.pas:57](../../../src/Render/Pdf4D.Render.Bitmap.pas#L57)

The pixel bytes, `Stride * Height` of them. The array is the storage of the bitmap itself, not a copy, so a write through it changes the bitmap.

## TPdfAlphaMask

`class` · [Pdf4D.Render.Bitmap.pas:61](../../../src/Render/Pdf4D.Render.Bitmap.pas#L61)

```delphi
TPdfAlphaMask = class
```

An 8-bit alpha mask in device pixels, used for soft masks. Value 0 is transparent and 255 opaque. It covers a rectangle of the device and gives a fixed value outside it; the creator owns it.

### Constructors

#### TPdfAlphaMask.Create

```delphi
constructor Create(const Left, Top, Width, Height: Integer; const OutsideValue: Byte);
```

[Pdf4D.Render.Bitmap.pas:72](../../../src/Render/Pdf4D.Render.Bitmap.pas#L72)

Creates a mask of `Width` by `Height` values, all 0, with its top left corner at `Left` and `Top` in device pixels and `OutsideValue` for the pixels outside. Raises `EArgumentOutOfRangeException` when `Width` or `Height` is negative or `Width * Height` is over `MaxBitmapPixels`.

### Methods

#### TPdfAlphaMask.ValueAt

```delphi
function ValueAt(const X, Y: Integer): Byte;
```

[Pdf4D.Render.Bitmap.pas:75](../../../src/Render/Pdf4D.Render.Bitmap.pas#L75)

Returns the value at the device pixel `X` and `Y`, or `OutsideValue` outside the rectangle of the mask.

### Properties

#### TPdfAlphaMask.Left

```delphi
property Left: Integer read FLeft;
```

[Pdf4D.Render.Bitmap.pas:77](../../../src/Render/Pdf4D.Render.Bitmap.pas#L77)

The device x of the left column of the mask.

#### TPdfAlphaMask.Top

```delphi
property Top: Integer read FTop;
```

[Pdf4D.Render.Bitmap.pas:78](../../../src/Render/Pdf4D.Render.Bitmap.pas#L78)

The device y of the top row of the mask.

#### TPdfAlphaMask.Width

```delphi
property Width: Integer read FWidth;
```

[Pdf4D.Render.Bitmap.pas:79](../../../src/Render/Pdf4D.Render.Bitmap.pas#L79)

The number of columns.

#### TPdfAlphaMask.Height

```delphi
property Height: Integer read FHeight;
```

[Pdf4D.Render.Bitmap.pas:80](../../../src/Render/Pdf4D.Render.Bitmap.pas#L80)

The number of rows.

#### TPdfAlphaMask.OutsideValue

```delphi
property OutsideValue: Byte read FOutsideValue;
```

[Pdf4D.Render.Bitmap.pas:81](../../../src/Render/Pdf4D.Render.Bitmap.pas#L81)

The value that `ValueAt` gives for a pixel outside the rectangle of the mask.

#### TPdfAlphaMask.Values

```delphi
property Values: TBytes read FValues;
```

[Pdf4D.Render.Bitmap.pas:83](../../../src/Render/Pdf4D.Render.Bitmap.pas#L83)

The values row by row, `Width * Height` of them. The array is the storage of the mask itself, not a copy.

## Constants

### MaxBitmapPixels

```delphi
MaxBitmapPixels: Int64 = 256 * 1024 * 1024;
```

[Pdf4D.Render.Bitmap.pas:15](../../../src/Render/Pdf4D.Render.Bitmap.pas#L15)

The hard ceiling on the pixels (width times height) of any bitmap or mask: 256 Mi. `TPdfRenderOptions` has the configurable limits below it.
