# Pdf4D.Extract.Images

Source: [src/Extract/Pdf4D.Extract.Images.pas](../../../src/Extract/Pdf4D.Extract.Images.pas) · Package: `Pdf4D.Extract`

Holds `TPdfImages`, which lists the images of a single page and gives their data without opening a content reader.

## Types

| Type | Kind |
|---|---|
| [TPdfImages](#tpdfimages) | class |

## TPdfImages

`class` · [Pdf4D.Extract.Images.pas:12](../../../src/Extract/Pdf4D.Extract.Images.pas#L12)

```delphi
TPdfImages = class
```

A static factory for `IPdfPageImages`. It has no state and is not instantiated.

### Methods

#### TPdfImages.OfPage

```delphi
class function OfPage(const Page: IPdfPage): IPdfPageImages; overload; static;
class function OfPage(const Page: IPdfPage; const MaxImagePixels: Int64; const MaxImagesPerPage: Integer): IPdfPageImages; overload; static;
```

[Pdf4D.Extract.Images.pas:16](../../../src/Extract/Pdf4D.Extract.Images.pas#L16), [Pdf4D.Extract.Images.pas:19](../../../src/Extract/Pdf4D.Extract.Images.pas#L19)

Returns the images of `Page` with their place, under the default limits or under `MaxImagePixels` and `MaxImagesPerPage`, where 0 or less means the default. The result keeps the page and its document alive; raises `EArgumentNilException` for nil and `EArgumentException` for a page that does not come from this library.
