# JSON schema of the content export

The content exporter writes one JSON document per PDF. The machine-readable schema is
[`pdf4d-content.schema.json`](pdf4d-content.schema.json) (JSON Schema draft 2020-12); this page explains every field.
Validate an export with:

```
python -m pip install --user -r tools/json/requirements.txt
python tools/json/validate-json.py docs/pdf4d-content.schema.json <file-or-folder>
```

Two examples that the script validates are in `tools/json/examples/` (`minimal.json` and `full.json`).

## General rules

- UTF-8 without a byte order mark. Property names are camelCase.
- Optional parts are **omitted**, never `null`. A list is omitted when it is empty or when the option that fills it is off. The
  exceptions are named below (`filters`, `segments`, `lines`, `pages`).
- Numbers for coordinates, sizes and the font size are rounded to 2 decimals. `matrix` and `quads` are rounded the same way.
- Dates are ISO 8601 with an offset (`2026-03-01T09:30:00+01:00`, or `Z` for UTC), as the file states them. A date that the file gives
  without an offset is written with `Z`: the file does not say that it is UTC, but the format needs an offset. A date that cannot be
  read is left out.
- Text is the text the extractor returns, with one change: **every line break in a text value is a line feed (`\n`)**, on every platform.
  A carriage return, alone or before a line feed, is written as a line feed, so the same file gives the same text on Windows and on
  Linux. Lone surrogates are replaced by U+FFFD. The line breaks of an indented file are line feeds as well.
- The file is written one page at a time. When the export fails half-way (a write error, or an error that is not a damaged page), the
  exception reaches the caller and the stream holds an incomplete document that is not closed, so it does not parse. A page that cannot
  be read is not such a failure: it gets an entry with an `error` and the export goes on.

### Coordinates

A **box** is `{left, top, width, height}` in points, with the origin at the upper left of the page as shown (the CropBox after
`/Rotate`), y growing downwards. Boxes are axis aligned and **not clamped** to the page: an image or a word that lies partly or fully
outside the page keeps its real box, so `left` and `top` can be negative and `left + width` can exceed the page width. `width` and
`height` are never negative.

The only exception is a **quad**: an array of 8 numbers `[x1, y1, x2, y2, x3, y3, x4, y4]` in PDF *user space* (origin at the lower
left, no rotation, y growing upwards). Quads are not converted to the box system.

## Top level

| Field | Type | Present | Meaning |
|---|---|---|---|
| `schemaVersion` | string | always | `"major.minor"`, currently `"1.0"` |
| `producer` | string | always | `"Pdf4D <version>"` |
| `options` | object | always | the options of the export, see below |
| `document` | object | always | metadata of the document as a whole |
| `pages` | array | always | the exported pages in page order; `[]` when the page range selects none |

### options

All keys are always present, so a reader knows which detail level is in the file.

| Field | Type | Meaning |
|---|---|---|
| `textDetail` | `"none"`, `"text"`, `"lines"`, `"words"` | `none`: no text at all. `text`: only `text` per page. `lines`: also `blocks`, `lines` and `segments`. `words`: also `words` (and `font`, `quads`, link `words`) |
| `includeFonts` | boolean | `fonts` per page and `font` per word (needs `textDetail` = `words`) |
| `includeQuads` | boolean | `quads` per word (needs `textDetail` = `words`) |
| `includeImages` | boolean | the `images` list per page |
| `includeImageData` | boolean | `data` and `dataError` per image |
| `includeGraphics` | boolean | the `shapes` list per page |
| `includeAttachmentData` | boolean | `data` per attachment |
| `includeXmp` | boolean | `document.xmp` |
| `startPage`, `endPage` | integer | 1-based inclusive page range as requested; `0` is open ended (first / last page); a negative value is written as `0` |

## document

| Field | Type | Present | Meaning |
|---|---|---|---|
| `version` | number | always | PDF version, for example `1.7` |
| `encrypted` | boolean | always | the file is encrypted |
| `permissions` | object | always | booleans `print`, `modify`, `extractContent`, `modifyAnnotations`, `fillInForm`, `extractForAccessibility`, `assembleDocument`, `printFaithful`, `ownerPermission`, and the raw permission flags as integer `bits` |
| `info` | object | when the Info dictionary has content: a string, a date that can be read, or a key of its own | `title`, `author`, `subject`, `keywords`, `creator`, `producer` (strings, each omitted when absent), `creationDate`, `modificationDate` (dates, omitted when absent) and `custom` (object of string values for every other Info key, omitted when empty) |
| `xmp` | string | `includeXmp` and the file has XMP | the XMP packet as XML text (UTF-8, or UTF-16 with a byte order mark; the mark is not part of the text) |
| `pageCount` | integer | always | pages in the document, not in the exported range |
| `outline` | array | when the file has bookmarks | nodes `{title, pageIndex?, children?}` in file order. `pageIndex` (0-based) is omitted for a node without destination or with a broken one. `children` is omitted when empty |
| `fields` | array | when the file has form fields | the field tree: `{name, fullName, kind, value?, values?, children?}`. `name` is the last part of `fullName`. `kind` is `text`, `checkBox`, `radioButton`, `pushButton`, `comboBox`, `listBox`, `signature` or `nonTerminal`. `value` is omitted when empty. `values` is reserved for multi-valued fields; version 1.0 of the exporter writes `value` only |
| `attachments` | array | when the file embeds files | `{fileName, description?, size?, mimeType?, data?}`. `size` in bytes, omitted when the file states none. `mimeType` is the `/Subtype` of the embedded stream, omitted when absent. `data` is base64 and only present with `includeAttachmentData` |

## pages[]

| Field | Type | Present | Meaning |
|---|---|---|---|
| `index` | integer | always | 0-based page index in the document |
| `label` | string | when the document has page labels | the page label |
| `width`, `height` | number | always | size of the shown page in points (CropBox after `/Rotate`) |
| `rotation` | integer | always | `/Rotate`: 0, 90, 180 or 270 |
| `error` | string | when the page could not be read | why the page is empty, see below |
| `text` | string | `textDetail` is not `none` | the plain text of the page, equal to `ExtractText` with sorting by position |
| `fonts` | array | `includeFonts`, `textDetail` = `words` and the page has text | the fonts of the page, see below |
| `blocks` | array | `textDetail` is `lines` or `words` and the page has text | the layout of the text, see below |
| `images` | array | `includeImages` and the page has images | the image placements, see below |
| `links` | array | the page has links | the link annotations |
| `widgets` | array | the page has form field widgets | the widgets |
| `shapes` | array | `includeGraphics` and the page has lines or rectangles | the shapes |

### Pages that cannot be read

A page of a damaged file can fail while it is read. The export does not stop: the page gets an entry with `index`, `error` (free text,
do not parse it) and `width`, `height` and `rotation` set to `0`, and no other field. The pages after it are exported as usual.

### fonts

`{name, size, bold, italic}`. The list is **per page**: a font index never refers to another page.

- `name`: the BaseFont without the `ABCDEF+` subset prefix. A Type 0 font keeps the suffix of its CMap (for example
  `Arial-BoldMT-Identity-H`); that is how the file names it.
- `size`: the effective size in points of the text as drawn (font size times the scale of the text rendering matrix), rounded to 0.01.
  It is not the integer `fontSizeInPt` of PDFBox.
- `bold`, `italic`: from the font descriptor, otherwise from the name.

A word refers to its font with `font`, an index into `fonts` of the same page. `font` is omitted when the font is unknown or when
`includeFonts` is off.

### blocks, lines, segments, words

`blocks[] -> lines[] -> segments[] -> words[]`, every level with `text` and `box`.

- Blocks come from the paragraph detection of the stripper (heuristic, as in PDFBox). A line of a block can cross several columns; its
  segments are the parts separated by a large horizontal gap, which makes the columns visible.
- `lines` of a block and `segments` of a line are always present (possibly empty) at `textDetail` `lines` and `words`. `words` of a
  segment exist only at `textDetail` = `words`.
- A word has `text`, `box`, `font?` and `quads?`. `quads` is a list of quads in user space (see Coordinates), present with
  `includeQuads`; a word has one quad (the layout merges the runs of a word, and a word never crosses a line).

**Word indexes** count over the whole page depth first: blocks, then lines, then segments, then words, starting at 0. The index of a
word is the number of words before it in that order. Word indexes only exist at `textDetail` = `words`.

### images[]

One entry per placement, in the order of drawing. The same image drawn twice gives two entries with the same `objectKey`.

| Field | Type | Present | Meaning |
|---|---|---|---|
| `index` | integer | always | 0-based order of drawing on the page |
| `box` | box | always | where the image is drawn; may lie outside the page |
| `matrix` | 6 numbers | always | the CTM of the unit square in PDF user space (`a b c d e f`) |
| `pixelWidth`, `pixelHeight` | integer | always | size of the image in pixels |
| `bitsPerComponent` | integer | always | bits per colour component |
| `componentCount` | integer | always | colour components; `0` when the colour space cannot be made (no `/ColorSpace`, JPX or JBIG2 that carry it in the stream) |
| `colorSpace` | string | when known | family name, for example `DeviceRGB`, `ICCBased`, `Indexed`. Omitted for a stencil and when it cannot be made |
| `filters` | array of strings | always (possibly empty) | `/Filter` names in full; an abbreviation of an inline image is spelled out |
| `stencil` | boolean | always | the image is an image mask |
| `hasMask` | boolean | always | the image has `/Mask` or `/SMask` |
| `inline` | boolean | always | inline image (`BI ... EI`) |
| `objectKey` | string | not inline, and the XObject is an indirect object | `"<number> <generation>"`, for example `"12 0"` |
| `data` | object | see below | the image content |
| `dataError` | string | see below | why there is no `data` |

Notes:

- Images of **hidden optional content** layers (switched off) are listed as well: the list says what the page holds, not what is
  shown.
- The lists are capped per page, and a consumer cannot see that a list was cut (a `truncated` flag may come in a later minor version): `images` at 100 000 placements (`MaxImagesPerPage`), `shapes` at 100 000 (`MaxShapesPerPage`), and `links` at 10 000 annotations of the page (the core limit `DefaultMaxAnnotations`; links among the annotations beyond it are not listed). A link with more than 1 024 quads, and a link whose quads no longer fit in the 100 000 quads of the links of one page together, has the quad of its `/Rect` as its only quad. The `words` of a link are empty when the links of the page together cover more words than the work limit of the page allows (100 000 000 word tests). A form field that several parents name as their kid is listed once, under the first parent, and a form lists at most 100 000 fields. Placements and shapes beyond a cap are dropped, and a line in the log of the document says so. A value of 0 or less for `MaxImagesPerPage`, `MaxShapesPerPage` or `MaxImagePixels` means the default.
- **Image data** only appears with `includeImageData`. `data` is written **at most once per `objectKey` in the document**: on the first
  placement of that `objectKey`, in the order of export, whose data could be read. Later placements with the same `objectKey` omit `data`
  (so a consumer finds the data of an image by `objectKey`, on the page where it first appears). When the data of a placement cannot be
  read, that placement has a `dataError` and the next placement of the same `objectKey` tries again and carries the data if it can. An
  inline image has no `objectKey` and **always carries its own data**. `data` and `dataError` never appear together; when the image has
  no data and no error (a placement after the data was written) both are omitted.
- `dataError` is **free text** (taken from the decoder's last error or an exception message). Do not parse it.
- `data` is `{mimeType, base64, width, height, downscaled, rawFilter?}`:
  `image/jpeg` is the DCT stream as in the file; `image/png` is an encoded PNG (a `/SMask` or `/Mask` becomes the alpha channel);
  `application/octet-stream` is the raw stream of a JPX or JBIG2 image, with `rawFilter` = `JPXDecode` or `JBIG2Decode`.
  `width` and `height` are those of the encoded image; `downscaled` is true when the image was reduced to stay under the pixel limit (then
  `width` and `height` differ from `pixelWidth` and `pixelHeight`).

### links[]

`{kind, box, uri?, targetPageIndex?, words?}`. `kind` is `goTo`, `uri` or `other`. `uri` for `uri` links. `targetPageIndex` (0-based)
for `goTo` links whose destination is a page; omitted otherwise. `words` is a list of the word indexes (see above) of the words whose
centre lies in the link; present only at `textDetail` = `words` and when there are such words.

### widgets[]

`{fieldName, kind, value?, box}`: one per widget annotation on the page. `fieldName` is the fully qualified field name of the field the widget belongs to, equal to `fullName` of that field in `fields`, `kind` as in
`fields`, `value` is omitted when empty.

### shapes[]

`{kind, box, from?, to?, stroked, filled, lineWidth}`, in the order of drawing, including shapes of hidden optional content. Only
straight lines and rectangles are listed; curves and Type 3 glyph paths are not.

- `kind` is `line` or `rectangle`. A `line` has `from` and `to` (`{x, y}` in the box coordinate system); a `rectangle` has neither.
- A `line` has the **box of its end points**: for a horizontal line `height` is `0`, for a vertical line `width` is `0`.
- A filled rectangle with a short side of at most 1.5 pt is reported as a `line` along its long axis, with `filled` true; its
  `lineWidth` is that short side.
- `lineWidth` is the line width scaled by the CTM (square root of the absolute determinant), in points.

## Versioning

`schemaVersion` is `"major.minor"`. Every change of the structure raises it:

- **minor** for additions that a reader of the older version can ignore: a new optional field, a new optional list, a new value of an
  open text field.
- **major** for anything that removes or renames a field, changes a type or a unit, makes an optional field required or changes the
  meaning of a value (this includes a new value in one of the closed enumerations `textDetail`, `kind`, `mimeType`, `rawFilter`).

The schema file describes exactly one version; the schema file of a new minor version still has `additionalProperties: false`, so
validate with the schema that matches `schemaVersion`.
