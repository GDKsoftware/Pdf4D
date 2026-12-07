# Pdf4D.Extract.Png

Source: [src/Extract/Pdf4D.Extract.Png.pas](../../../src/Extract/Pdf4D.Extract.Png.pas) · Package: `Pdf4D.Extract`

Holds a small PNG encoder for 8-bit RGB and RGBA images. The image export uses it, and it can encode a `TPdfBitmap` of the renderer.

## Types

| Type | Kind |
|---|---|
| [TPdfPngColorType](#tpdfpngcolortype) | enum |
| [TPdfPngEncoder](#tpdfpngencoder) | class |

## TPdfPngColorType

`enum` · [Pdf4D.Extract.Png.pas:15](../../../src/Extract/Pdf4D.Extract.Png.pas#L15)

```delphi
TPdfPngColorType = (Rgb, Rgba);
```

The colour type of the PNG that `Encode` writes: `Rgb` drops the alpha channel, `Rgba` keeps it.

## TPdfPngEncoder

`class` · [Pdf4D.Extract.Png.pas:18](../../../src/Extract/Pdf4D.Extract.Png.pas#L18)

```delphi
TPdfPngEncoder = class
```

Writes 8-bit RGB and RGBA PNG files without interlace, as one zlib stream in IDAT chunks of at most 1 MB. It has class functions only.

### Methods

#### TPdfPngEncoder.Encode

```delphi
class function Encode(const Width, Height: Integer; const Pixels: TBytes; const ColorType: TPdfPngColorType): TBytes; static;
```

[Pdf4D.Extract.Png.pas:45](../../../src/Extract/Pdf4D.Extract.Png.pas#L45)

Returns a complete PNG file of `Width` by `Height` pixels from straight (not premultiplied) RGBA `Pixels`, rows top to bottom with a stride of `Width * 4`. Raises `EArgumentOutOfRangeException` for a size below 1, a row of more than `MaxInt` bytes, or a `Pixels` length other than `Width * Height * 4`.

#### TPdfPngEncoder.EncodeBitmap

```delphi
class function EncodeBitmap(const Bitmap: TPdfBitmap): TBytes; static;
```

[Pdf4D.Extract.Png.pas:47](../../../src/Extract/Pdf4D.Extract.Png.pas#L47)

Returns a PNG file of a premultiplied `TPdfBitmap`, converted to straight alpha first. Writes RGB when every alpha is 255, RGBA otherwise; the caller keeps the bitmap.

#### TPdfPngEncoder.EncodeStraightBitmap

```delphi
class function EncodeStraightBitmap(const Bitmap: TPdfBitmap): TBytes; static;
```

[Pdf4D.Extract.Png.pas:49](../../../src/Extract/Pdf4D.Extract.Png.pas#L49)

Returns a PNG file of a `TPdfBitmap` that already has straight alpha; no colour is changed. Writes RGB when every alpha is 255, RGBA otherwise; the caller keeps the bitmap.
