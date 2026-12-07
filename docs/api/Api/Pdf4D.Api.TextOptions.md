# Pdf4D.Api.TextOptions

Source: [src/Api/Pdf4D.Api.TextOptions.pas](../../../src/Api/Pdf4D.Api.TextOptions.pas) · Package: `Pdf4D`

Holds `TPdfTextOptions`, the settings of text extraction. Use it when the default extraction of `ExtractText` or `ExtractTextWithPositions` does not fit, for example to select pages or change separators.

## Types

| Type | Kind |
|---|---|
| [TPdfTextOptions](#tpdftextoptions) | record |

## TPdfTextOptions

`record` · [Pdf4D.Api.TextOptions.pas:13](../../../src/Api/Pdf4D.Api.TextOptions.pas#L13)

```delphi
TPdfTextOptions = record
```

The settings of `PDFTextStripper` in PDFBox, with the same defaults. Start from `TPdfTextOptions.Default` and change what you need; an uninitialized record does not hold the defaults.

### Fields

#### TPdfTextOptions.SortByPosition

```delphi
SortByPosition: Boolean;
```

[Pdf4D.Api.TextOptions.pas:15](../../../src/Api/Pdf4D.Api.TextOptions.pas#L15)

True to sort the text by its position on the page instead of the order of the content stream. Default False.

#### TPdfTextOptions.StartPage

```delphi
StartPage: Integer;
```

[Pdf4D.Api.TextOptions.pas:17](../../../src/Api/Pdf4D.Api.TextOptions.pas#L17)

The first page to extract, 1-based and inclusive. Default 1.

#### TPdfTextOptions.EndPage

```delphi
EndPage: Integer;
```

[Pdf4D.Api.TextOptions.pas:18](../../../src/Api/Pdf4D.Api.TextOptions.pas#L18)

The last page to extract, 1-based and inclusive. Default `MaxInt`, so up to the last page.

#### TPdfTextOptions.StartBookmark

```delphi
StartBookmark: IPdfOutlineItem;
```

[Pdf4D.Api.TextOptions.pas:20](../../../src/Api/Pdf4D.Api.TextOptions.pas#L20)

When set, the text starts at the page of this bookmark. It must come from the same document, or the extraction raises `EArgumentException`. Default nil.

#### TPdfTextOptions.EndBookmark

```delphi
EndBookmark: IPdfOutlineItem;
```

[Pdf4D.Api.TextOptions.pas:21](../../../src/Api/Pdf4D.Api.TextOptions.pas#L21)

When set, the text ends at the page of this bookmark. It must come from the same document, or the extraction raises `EArgumentException`. Default nil.

#### TPdfTextOptions.SuppressDuplicateOverlappingText

```delphi
SuppressDuplicateOverlappingText: Boolean;
```

[Pdf4D.Api.TextOptions.pas:23](../../../src/Api/Pdf4D.Api.TextOptions.pas#L23)

True to skip a character that repeats another one at nearly the same place, which is how some producers fake bold text. Default True.

#### TPdfTextOptions.ShouldSeparateByBeads

```delphi
ShouldSeparateByBeads: Boolean;
```

[Pdf4D.Api.TextOptions.pas:25](../../../src/Api/Pdf4D.Api.TextOptions.pas#L25)

True to write the text of the articles (threads) of a page separately. Default True.

#### TPdfTextOptions.AddMoreFormatting

```delphi
AddMoreFormatting: Boolean;
```

[Pdf4D.Api.TextOptions.pas:27](../../../src/Api/Pdf4D.Api.TextOptions.pas#L27)

True to use `LineSeparator` for `ParagraphEnd`, `PageStart`, `ArticleStart` and `ArticleEnd`, overriding their own values. Default False.

#### TPdfTextOptions.IgnoreContentStreamSpaceGlyphs

```delphi
IgnoreContentStreamSpaceGlyphs: Boolean;
```

[Pdf4D.Api.TextOptions.pas:28](../../../src/Api/Pdf4D.Api.TextOptions.pas#L28)

True to skip the space characters that the content stream itself shows (PDFBOX-3774); word separators then come only from the spacing analysis. Default False.

#### TPdfTextOptions.LineSeparator

```delphi
LineSeparator: string;
```

[Pdf4D.Api.TextOptions.pas:29](../../../src/Api/Pdf4D.Api.TextOptions.pas#L29)

The text written at the end of each line. Default `sLineBreak`.

#### TPdfTextOptions.WordSeparator

```delphi
WordSeparator: string;
```

[Pdf4D.Api.TextOptions.pas:30](../../../src/Api/Pdf4D.Api.TextOptions.pas#L30)

The text written between words where the spacing analysis finds a gap. Default a single space.

#### TPdfTextOptions.ParagraphStart

```delphi
ParagraphStart: string;
```

[Pdf4D.Api.TextOptions.pas:31](../../../src/Api/Pdf4D.Api.TextOptions.pas#L31)

The text written at the start of each paragraph. Default empty.

#### TPdfTextOptions.ParagraphEnd

```delphi
ParagraphEnd: string;
```

[Pdf4D.Api.TextOptions.pas:32](../../../src/Api/Pdf4D.Api.TextOptions.pas#L32)

The text written at the end of each paragraph. Default empty.

#### TPdfTextOptions.PageStart

```delphi
PageStart: string;
```

[Pdf4D.Api.TextOptions.pas:33](../../../src/Api/Pdf4D.Api.TextOptions.pas#L33)

The text written at the start of each page. Default empty.

#### TPdfTextOptions.PageEnd

```delphi
PageEnd: string;
```

[Pdf4D.Api.TextOptions.pas:34](../../../src/Api/Pdf4D.Api.TextOptions.pas#L34)

The text written at the end of each page. Default `sLineBreak`.

#### TPdfTextOptions.ArticleStart

```delphi
ArticleStart: string;
```

[Pdf4D.Api.TextOptions.pas:35](../../../src/Api/Pdf4D.Api.TextOptions.pas#L35)

The text written at the start of each article (bead thread). Default empty.

#### TPdfTextOptions.ArticleEnd

```delphi
ArticleEnd: string;
```

[Pdf4D.Api.TextOptions.pas:36](../../../src/Api/Pdf4D.Api.TextOptions.pas#L36)

The text written at the end of each article (bead thread). Default empty.

#### TPdfTextOptions.SpacingTolerance

```delphi
SpacingTolerance: Single;
```

[Pdf4D.Api.TextOptions.pas:37](../../../src/Api/Pdf4D.Api.TextOptions.pas#L37)

The factor applied to the width of a space to decide where a word separator goes; a larger value needs a wider gap. Default 0.5.

#### TPdfTextOptions.AverageCharTolerance

```delphi
AverageCharTolerance: Single;
```

[Pdf4D.Api.TextOptions.pas:38](../../../src/Api/Pdf4D.Api.TextOptions.pas#L38)

The factor applied to the average character width to decide where a word separator goes; the smaller of this estimate and the spacing estimate wins. Default 0.3.

#### TPdfTextOptions.IndentThreshold

```delphi
IndentThreshold: Single;
```

[Pdf4D.Api.TextOptions.pas:39](../../../src/Api/Pdf4D.Api.TextOptions.pas#L39)

A line indented by more than this many space widths starts a new paragraph, unless it is a hanging indent. Default 2.0.

#### TPdfTextOptions.DropThreshold

```delphi
DropThreshold: Single;
```

[Pdf4D.Api.TextOptions.pas:40](../../../src/Api/Pdf4D.Api.TextOptions.pas#L40)

A vertical gap between lines of more than this many line heights starts a new paragraph. Default 2.5.

### Methods

#### TPdfTextOptions.Default

```delphi
class function Default: TPdfTextOptions; static;
```

[Pdf4D.Api.TextOptions.pas:42](../../../src/Api/Pdf4D.Api.TextOptions.pas#L42)

Returns the options with the defaults of PDFBox: all pages, file order, line breaks after lines and pages, a space between words. Use it as the starting point for your own options.
