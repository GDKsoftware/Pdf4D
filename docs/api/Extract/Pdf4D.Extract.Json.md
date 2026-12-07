# Pdf4D.Extract.Json

Source: [src/Extract/Pdf4D.Extract.Json.pas](../../../src/Extract/Pdf4D.Extract.Json.pas) · Package: `Pdf4D.Extract`

Holds `TPdfJsonExporter`, which writes the content model of a document as one JSON document, and its options. The format is described in `docs/json-schema.md`.

## Types

| Type | Kind |
|---|---|
| [TPdfJsonOptions](#tpdfjsonoptions) | record |
| [TPdfJsonExporter](#tpdfjsonexporter) | class |

## TPdfJsonOptions

`record` · [Pdf4D.Extract.Json.pas:15](../../../src/Extract/Pdf4D.Extract.Json.pas#L15)

```delphi
TPdfJsonOptions = record
```

The options of a JSON export: the content options plus the parts that only the export writes. Start from `TPdfJsonOptions.Default`.

### Fields

#### TPdfJsonOptions.Content

```delphi
Content: TPdfContentOptions;
```

[Pdf4D.Extract.Json.pas:16](../../../src/Extract/Pdf4D.Extract.Json.pas#L16)

The content options: text detail, fonts, quads, images, graphics, page range and limits.

#### TPdfJsonOptions.IncludeImageData

```delphi
IncludeImageData: Boolean;
```

[Pdf4D.Extract.Json.pas:18](../../../src/Extract/Pdf4D.Extract.Json.pas#L18)

True to write image data as base64, once per object key, on its first placement whose data can be read; an inline image always carries its own. The data of a page is held in memory while that page is written.

#### TPdfJsonOptions.IncludeAttachmentData

```delphi
IncludeAttachmentData: Boolean;
```

[Pdf4D.Extract.Json.pas:19](../../../src/Extract/Pdf4D.Extract.Json.pas#L19)

True to write the data of every attachment as base64 in `data`.

#### TPdfJsonOptions.IncludeXmp

```delphi
IncludeXmp: Boolean;
```

[Pdf4D.Extract.Json.pas:20](../../../src/Extract/Pdf4D.Extract.Json.pas#L20)

True to write the XMP packet as text in `document.xmp` when the file has one.

#### TPdfJsonOptions.Indented

```delphi
Indented: Boolean;
```

[Pdf4D.Extract.Json.pas:21](../../../src/Extract/Pdf4D.Extract.Json.pas#L21)

True to write indented JSON, whose line breaks are line feeds on every platform. False writes compact JSON.

### Methods

#### TPdfJsonOptions.Default

```delphi
class function Default: TPdfJsonOptions; static;
```

[Pdf4D.Extract.Json.pas:24](../../../src/Extract/Pdf4D.Extract.Json.pas#L24)

Returns `TPdfContentOptions.Default` as content options, with image data, attachment data and XMP off and no indentation.

## TPdfJsonExporter

`class` · [Pdf4D.Extract.Json.pas:33](../../../src/Extract/Pdf4D.Extract.Json.pas#L33)

```delphi
TPdfJsonExporter = class
```

Writes the content model of a document as JSON that follows `docs/json-schema.md`: UTF-8 without a byte order mark, one page at a time. It has class methods only.

### Methods

#### TPdfJsonExporter.Export

```delphi
class procedure Export(const Document: IPdfDocument; const Stream: TStream; const Options: TPdfJsonOptions); overload; static;
class function Export(const Document: IPdfDocument; const Options: TPdfJsonOptions): string; overload; static;
class function Export(const Document: IPdfDocument): string; overload; static;
```

[Pdf4D.Extract.Json.pas:42](../../../src/Extract/Pdf4D.Extract.Json.pas#L42), [Pdf4D.Extract.Json.pas:43](../../../src/Extract/Pdf4D.Extract.Json.pas#L43), [Pdf4D.Extract.Json.pas:44](../../../src/Extract/Pdf4D.Extract.Json.pas#L44)

Writes the JSON to `Stream`, flushed after every page, or returns it as a string; without options it uses `TPdfJsonOptions.Default`. A page that cannot be read gets an entry with an `error` and the export goes on. Any other failure reaches the caller and leaves an incomplete, unparsable document in the stream; a nil `Stream` raises `EArgumentNilException`.
