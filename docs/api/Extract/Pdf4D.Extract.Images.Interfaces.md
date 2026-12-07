# Pdf4D.Extract.Images.Interfaces

Source: [src/Extract/Pdf4D.Extract.Images.Interfaces.pas](../../../src/Extract/Pdf4D.Extract.Images.Interfaces.pas) · Package: `Pdf4D.Extract`

Declares the image records of the content model and `IPdfPageImages`, which lists the images of a page and gives their data. Use it with `TPdfImages.OfPage` or `IPdfContentReader.Images`.

## Types

| Type | Kind |
|---|---|
| [TPdfImageInfo](#tpdfimageinfo) | record |
| [TPdfImageDataFormat](#tpdfimagedataformat) | enum |
| [TPdfImageData](#tpdfimagedata) | record |
| [IPdfPageImages](#ipdfpageimages) | interface |

## TPdfImageInfo

`record` · [Pdf4D.Extract.Images.Interfaces.pas:18](../../../src/Extract/Pdf4D.Extract.Images.Interfaces.pas#L18)

```delphi
TPdfImageInfo = record
```

One placement of an image on a page; nothing is decoded to fill it. The same XObject drawn twice gives two records with the same `ObjectNumber` and `Generation`.

### Fields

#### TPdfImageInfo.PageIndex

```delphi
PageIndex: Integer;
```

[Pdf4D.Extract.Images.Interfaces.pas:19](../../../src/Extract/Pdf4D.Extract.Images.Interfaces.pas#L19)

The 0-based index of the page.

#### TPdfImageInfo.Index

```delphi
Index: Integer;
```

[Pdf4D.Extract.Images.Interfaces.pas:21](../../../src/Extract/Pdf4D.Extract.Images.Interfaces.pas#L21)

The 0-based order of drawing on the page; the index to pass to `IPdfPageImages.GetData`.

#### TPdfImageInfo.Box

```delphi
Box: TRectF;
```

[Pdf4D.Extract.Images.Interfaces.pas:23](../../../src/Extract/Pdf4D.Extract.Images.Interfaces.pas#L23)

Where the image is drawn: an axis-aligned box in page coordinates (points, origin at the upper left of the CropBox, /Rotate applied). It is not clamped to the page.

#### TPdfImageInfo.Matrix

```delphi
Matrix: TPdfMatrix;
```

[Pdf4D.Extract.Images.Interfaces.pas:25](../../../src/Extract/Pdf4D.Extract.Images.Interfaces.pas#L25)

The CTM that maps the unit square of the image into PDF user space.

#### TPdfImageInfo.PixelWidth

```delphi
PixelWidth: Integer;
```

[Pdf4D.Extract.Images.Interfaces.pas:26](../../../src/Extract/Pdf4D.Extract.Images.Interfaces.pas#L26)

The width of the image in pixels.

#### TPdfImageInfo.PixelHeight

```delphi
PixelHeight: Integer;
```

[Pdf4D.Extract.Images.Interfaces.pas:27](../../../src/Extract/Pdf4D.Extract.Images.Interfaces.pas#L27)

The height of the image in pixels.

#### TPdfImageInfo.BitsPerComponent

```delphi
BitsPerComponent: Integer;
```

[Pdf4D.Extract.Images.Interfaces.pas:28](../../../src/Extract/Pdf4D.Extract.Images.Interfaces.pas#L28)

The bits per colour component.

#### TPdfImageInfo.ComponentCount

```delphi
ComponentCount: Integer;
```

[Pdf4D.Extract.Images.Interfaces.pas:30](../../../src/Extract/Pdf4D.Extract.Images.Interfaces.pas#L30)

The number of colour components; 1 for a stencil. 0 when the colour space cannot be made: an image without /ColorSpace, or JPX and JBIG2 that carry it in the stream.

#### TPdfImageInfo.ColorSpace

```delphi
ColorSpace: string;
```

[Pdf4D.Extract.Images.Interfaces.pas:32](../../../src/Extract/Pdf4D.Extract.Images.Interfaces.pas#L32)

The name of the colour space family, for example `DeviceRGB`, `ICCBased` or `Indexed`. Empty for a stencil and when the colour space cannot be made.

#### TPdfImageInfo.Filters

```delphi
Filters: TArray<string>;
```

[Pdf4D.Extract.Images.Interfaces.pas:34](../../../src/Extract/Pdf4D.Extract.Images.Interfaces.pas#L34)

The /Filter names in full, in the order of the filter chain; an abbreviation of an inline image is spelled out. Empty when the image has no filter.

#### TPdfImageInfo.IsStencil

```delphi
IsStencil: Boolean;
```

[Pdf4D.Extract.Images.Interfaces.pas:35](../../../src/Extract/Pdf4D.Extract.Images.Interfaces.pas#L35)

True when the image is an image mask (stencil).

#### TPdfImageInfo.HasMask

```delphi
HasMask: Boolean;
```

[Pdf4D.Extract.Images.Interfaces.pas:37](../../../src/Extract/Pdf4D.Extract.Images.Interfaces.pas#L37)

True when the image has /Mask or /SMask.

#### TPdfImageInfo.IsInline

```delphi
IsInline: Boolean;
```

[Pdf4D.Extract.Images.Interfaces.pas:38](../../../src/Extract/Pdf4D.Extract.Images.Interfaces.pas#L38)

True for an inline image (`BI ... EI`).

#### TPdfImageInfo.ObjectNumber

```delphi
ObjectNumber: Integer;
```

[Pdf4D.Extract.Images.Interfaces.pas:40](../../../src/Extract/Pdf4D.Extract.Images.Interfaces.pas#L40)

The object number of the image XObject. 0 for an inline image and for an XObject that is a direct object.

#### TPdfImageInfo.Generation

```delphi
Generation: Integer;
```

[Pdf4D.Extract.Images.Interfaces.pas:41](../../../src/Extract/Pdf4D.Extract.Images.Interfaces.pas#L41)

The generation number of the image XObject; 0 when `ObjectNumber` is 0.

## TPdfImageDataFormat

`enum` · [Pdf4D.Extract.Images.Interfaces.pas:44](../../../src/Extract/Pdf4D.Extract.Images.Interfaces.pas#L44)

```delphi
TPdfImageDataFormat = (Jpeg, Png, Raw, None);
```

The format of `TPdfImageData.Bytes`. `Jpeg` is the DCT stream as in the file, `Png` an encoded PNG of the decoded pixels, `Raw` the stream of a JPX or JBIG2 image, and `None` means there is no data.

## TPdfImageData

`record` · [Pdf4D.Extract.Images.Interfaces.pas:46](../../../src/Extract/Pdf4D.Extract.Images.Interfaces.pas#L46)

```delphi
TPdfImageData = record
```

The content of one image placement, from `IPdfPageImages.GetData` or `GetAllData`. When `Format` is `None`, `Error` says why there are no bytes.

### Fields

#### TPdfImageData.Format

```delphi
Format: TPdfImageDataFormat;
```

[Pdf4D.Extract.Images.Interfaces.pas:47](../../../src/Extract/Pdf4D.Extract.Images.Interfaces.pas#L47)

The format of `Bytes`.

#### TPdfImageData.MimeType

```delphi
MimeType: string;
```

[Pdf4D.Extract.Images.Interfaces.pas:49](../../../src/Extract/Pdf4D.Extract.Images.Interfaces.pas#L49)

`image/jpeg`, `image/png` or `application/octet-stream` for `Raw`; empty when there is no data.

#### TPdfImageData.Bytes

```delphi
Bytes: TBytes;
```

[Pdf4D.Extract.Images.Interfaces.pas:50](../../../src/Extract/Pdf4D.Extract.Images.Interfaces.pas#L50)

The encoded image: the JPEG stream, a complete PNG file, or the raw JPX or JBIG2 stream. Empty when there is no data.

#### TPdfImageData.RawFilter

```delphi
RawFilter: string;
```

[Pdf4D.Extract.Images.Interfaces.pas:52](../../../src/Extract/Pdf4D.Extract.Images.Interfaces.pas#L52)

`JPXDecode` or `JBIG2Decode` when `Format` is `Raw`; empty otherwise.

#### TPdfImageData.Width

```delphi
Width: Integer;
```

[Pdf4D.Extract.Images.Interfaces.pas:54](../../../src/Extract/Pdf4D.Extract.Images.Interfaces.pas#L54)

The width in pixels of the encoded image. It differs from `PixelWidth` of the placement when the image was downscaled.

#### TPdfImageData.Height

```delphi
Height: Integer;
```

[Pdf4D.Extract.Images.Interfaces.pas:55](../../../src/Extract/Pdf4D.Extract.Images.Interfaces.pas#L55)

The height in pixels of the encoded image. It differs from `PixelHeight` of the placement when the image was downscaled.

#### TPdfImageData.Downscaled

```delphi
Downscaled: Boolean;
```

[Pdf4D.Extract.Images.Interfaces.pas:56](../../../src/Extract/Pdf4D.Extract.Images.Interfaces.pas#L56)

True when the PNG was reduced to stay under the pixel limit; its size then differs from the size of the placement.

#### TPdfImageData.Error

```delphi
Error: string;
```

[Pdf4D.Extract.Images.Interfaces.pas:58](../../../src/Extract/Pdf4D.Extract.Images.Interfaces.pas#L58)

Why there is no data when `Format` is `None`: free text from the decoder or an exception message. Do not parse it.

## IPdfPageImages

`interface` · [Pdf4D.Extract.Images.Interfaces.pas:61](../../../src/Extract/Pdf4D.Extract.Images.Interfaces.pas#L61)

```delphi
IPdfPageImages = interface
```

Lists the image placements of one page and decodes their data on request. `TPdfImages.OfPage` and `IPdfContentReader.Images` create it; it is reference counted and keeps the page, and so its document, alive.

### Methods

#### IPdfPageImages.Images

```delphi
function Images: TArray<TPdfImageInfo>;
```

[Pdf4D.Extract.Images.Interfaces.pas:64](../../../src/Extract/Pdf4D.Extract.Images.Interfaces.pas#L64)

Returns a copy of the placements in the order of drawing. The page is walked once, on the first call that needs the list; nothing is decoded.

#### IPdfPageImages.GetData

```delphi
function GetData(const Index: Integer): TPdfImageData;
```

[Pdf4D.Extract.Images.Interfaces.pas:66](../../../src/Extract/Pdf4D.Extract.Images.Interfaces.pas#L66)

Returns the data of the placement with 0-based `Index`, walking the page again up to that placement. Raises `EArgumentOutOfRangeException` for an index outside the placements; a failure to decode gives `Format` `None` with an `Error`.

#### IPdfPageImages.GetAllData

```delphi
function GetAllData: TArray<TPdfImageData>;
```

[Pdf4D.Extract.Images.Interfaces.pas:68](../../../src/Extract/Pdf4D.Extract.Images.Interfaces.pas#L68)

Returns the data of all placements in one walk of the page, in the order of `Images`. An XObject that is drawn more than once is decoded once.

## Constants

### DefaultMaxImagesPerPage

```delphi
DefaultMaxImagesPerPage = 100000;
```

[Pdf4D.Extract.Images.Interfaces.pas:14](../../../src/Extract/Pdf4D.Extract.Images.Interfaces.pas#L14)

The default number of image placements that one page lists: 100 000. The placements after them are dropped with one log line for the page.
