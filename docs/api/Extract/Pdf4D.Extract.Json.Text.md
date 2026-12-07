# Pdf4D.Extract.Json.Text

Source: [src/Extract/Pdf4D.Extract.Json.Text.pas](../../../src/Extract/Pdf4D.Extract.Json.Text.pas) · Package: `Pdf4D.Extract`

Internal unit of the JSON export that formats text, numbers and dates for the file. The API of the export is in `Pdf4D.Extract.Json`.

## Types

| Type | Kind |
|---|---|
| [TPdfJsonText](#tpdfjsontext) | class |

## TPdfJsonText

`class` · [Pdf4D.Extract.Json.Text.pas:15](../../../src/Extract/Pdf4D.Extract.Json.Text.pas#L15)

```delphi
TPdfJsonText = class
```

Internal. Class functions that turn the text, numbers and dates of the content model into the text that the JSON file holds.

### Methods

#### TPdfJsonText.Sanitized

```delphi
class function Sanitized(const Text: string): string; static;
```

[Pdf4D.Extract.Json.Text.pas:30](../../../src/Extract/Pdf4D.Extract.Json.Text.pas#L30)

Returns `Text` with every lone surrogate replaced by U+FFFD, so that it encodes as UTF-8. Valid surrogate pairs stay as they are.

#### TPdfJsonText.Normalized

```delphi
class function Normalized(const Text: string): string; static;
```

[Pdf4D.Extract.Json.Text.pas:33](../../../src/Extract/Pdf4D.Extract.Json.Text.pas#L33)

Returns the text of a JSON value: every CR LF and every lone CR becomes a line feed, and every lone surrogate becomes U+FFFD.

#### TPdfJsonText.XmpText

```delphi
class function XmpText(const Bytes: TBytes): string; static;
```

[Pdf4D.Extract.Json.Text.pas:35](../../../src/Extract/Pdf4D.Extract.Json.Text.pas#L35)

Returns the text of an XMP packet in `Bytes`: UTF-16 when it starts with a byte order mark of either byte order, otherwise UTF-8 decoded leniently. A byte order mark is not part of the text.

#### TPdfJsonText.Number

```delphi
class function Number(const Value: Double): string; static;
```

[Pdf4D.Extract.Json.Text.pas:37](../../../src/Extract/Pdf4D.Extract.Json.Text.pas#L37)

Returns the shortest text of `Value` rounded to 2 decimals, with a point as decimal separator. NaN, infinity and a value that rounds to zero give `0`; a magnitude of 1E15 or more is written unrounded.

#### TPdfJsonText.IsoDate

```delphi
class function IsoDate(const WallClock: TDateTime; const OffsetMinutes: Integer): string; static;
```

[Pdf4D.Extract.Json.Text.pas:39](../../../src/Extract/Pdf4D.Extract.Json.Text.pas#L39)

Returns `WallClock` as `yyyy-mm-ddThh:nn:ss` with the offset: `Z` for 0, otherwise `+hh:nn` or `-hh:nn`. `OffsetMinutes` is clamped to the range -1439 to 1439.
