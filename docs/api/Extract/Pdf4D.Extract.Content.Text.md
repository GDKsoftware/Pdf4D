# Pdf4D.Extract.Content.Text

Source: [src/Extract/Pdf4D.Extract.Content.Text.pas](../../../src/Extract/Pdf4D.Extract.Content.Text.pas) · Package: `Pdf4D.Extract`

Internal unit of the content reader that turns the text layout of a page into the blocks, lines, segments and words of the content model. A user of the library does not call it.

## Types

| Type | Kind |
|---|---|
| [TPdfContentTextBuilder](#tpdfcontenttextbuilder) | class |

## TPdfContentTextBuilder

`class` · [Pdf4D.Extract.Content.Text.pas:19](../../../src/Extract/Pdf4D.Extract.Content.Text.pas#L19)

```delphi
TPdfContentTextBuilder = class
```

Internal. Nests the words, segments and lines of the text layout of a page into blocks, one per paragraph start of the text stripper. It is used only through its class functions.

### Methods

#### TPdfContentTextBuilder.Build

```delphi
class function Build(const Positioned: TPdfPositionedText; const PageIndex: Integer; const Space: TPdfPageSpace; const Options: TPdfContentOptions): TArray<TPdfContentBlock>; static;
```

[Pdf4D.Extract.Content.Text.pas:45](../../../src/Extract/Pdf4D.Extract.Content.Text.pas#L45)

Returns the blocks of the text of a page with boxes in `Space`; the words are kept only when `Options.TextDetail` is `Words`. Returns an empty array for `None` and `PlainText`.

#### TPdfContentTextBuilder.UnionOf

```delphi
class function UnionOf(const First, Second: TRectF): TRectF; static;
```

[Pdf4D.Extract.Content.Text.pas:49](../../../src/Extract/Pdf4D.Extract.Content.Text.pas#L49)

Returns the smallest box that holds both `First` and `Second`, also when one of them has no width or no height.
