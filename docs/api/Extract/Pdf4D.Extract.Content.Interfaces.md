# Pdf4D.Extract.Content.Interfaces

Source: [src/Extract/Pdf4D.Extract.Content.Interfaces.pas](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas) · Package: `Pdf4D.Extract`

Declares the content model: the options, the records and classes that hold the text layout, images, links, widgets and shapes of a page, the metadata of the document, and `IPdfContentReader`. Use it together with `TPdfContent.Open` from `Pdf4D.Extract.Content` to read a document as data.

## Types

| Type | Kind |
|---|---|
| [TPdfTextDetail](#tpdftextdetail) | enum |
| [TPdfShapeKind](#tpdfshapekind) | enum |
| [TPdfContentOptions](#tpdfcontentoptions) | record |
| [TPdfContentFont](#tpdfcontentfont) | alias |
| [TPdfContentWord](#tpdfcontentword) | record |
| [TPdfContentSegment](#tpdfcontentsegment) | record |
| [TPdfContentLine](#tpdfcontentline) | record |
| [TPdfContentBlock](#tpdfcontentblock) | record |
| [TPdfContentLink](#tpdfcontentlink) | record |
| [TPdfContentWidget](#tpdfcontentwidget) | record |
| [TPdfContentShape](#tpdfcontentshape) | record |
| [TPdfPageContent](#tpdfpagecontent) | class |
| [TPdfOutlineNode](#tpdfoutlinenode) | record |
| [TPdfFieldNode](#tpdffieldnode) | record |
| [TPdfAttachmentInfo](#tpdfattachmentinfo) | record |
| [TPdfInfoEntry](#tpdfinfoentry) | record |
| [TPdfContentPermissions](#tpdfcontentpermissions) | record |
| [TPdfDocumentContent](#tpdfdocumentcontent) | class |
| [TPdfPageContentEnumerator](#tpdfpagecontentenumerator) | class |
| [IPdfContentReader](#ipdfcontentreader) | interface |

## TPdfTextDetail

`enum` · [Pdf4D.Extract.Content.Interfaces.pas:26](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L26)

```delphi
TPdfTextDetail = (None, PlainText, Lines, Words);
```

How much text a page of the content model holds. `None` gives no text, `PlainText` only the `Text` of the page, `Lines` adds blocks, lines and segments, and `Words` adds the words of every segment as well.

## TPdfShapeKind

`enum` · [Pdf4D.Extract.Content.Interfaces.pas:27](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L27)

```delphi
TPdfShapeKind = (Line, Rectangle);
```

The kind of a `TPdfContentShape`. `Line` is a stroked straight segment, or a thin filled rectangle reported along its long axis; `Rectangle` is a filled or stroked rectangle.

## TPdfContentOptions

`record` · [Pdf4D.Extract.Content.Interfaces.pas:30](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L30)

```delphi
TPdfContentOptions = record
```

Selects what a content reader puts in the model and which pages it reads. Start from `TPdfContentOptions.Default` and change single fields; the reader keeps its own copy.

### Fields

#### TPdfContentOptions.TextDetail

```delphi
TextDetail: TPdfTextDetail;
```

[Pdf4D.Extract.Content.Interfaces.pas:31](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L31)

The level of text detail per page, see `TPdfTextDetail`. `Default` sets `Words`.

#### TPdfContentOptions.TextOptions

```delphi
TextOptions: TPdfTextOptions;
```

[Pdf4D.Extract.Content.Interfaces.pas:33](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L33)

The options of the text extraction behind the content. The reader forces `SortByPosition` to True, and takes the page range from `StartPage` and `EndPage`; the page range and bookmarks of these options are ignored.

#### TPdfContentOptions.IncludeFonts

```delphi
IncludeFonts: Boolean;
```

[Pdf4D.Extract.Content.Interfaces.pas:34](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L34)

True to fill `Fonts` of each page and `FontIndex` of each word. It has effect only when `TextDetail` is `Words`; `Default` sets True.

#### TPdfContentOptions.IncludeQuads

```delphi
IncludeQuads: Boolean;
```

[Pdf4D.Extract.Content.Interfaces.pas:35](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L35)

True to fill `Quads` of each word with its quads in PDF user space. It has effect only when `TextDetail` is `Words`; `Default` sets False.

#### TPdfContentOptions.IncludeImages

```delphi
IncludeImages: Boolean;
```

[Pdf4D.Extract.Content.Interfaces.pas:36](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L36)

True to fill `Images` of each page with the image placements. Nothing is decoded to list them; `Default` sets True.

#### TPdfContentOptions.IncludeGraphics

```delphi
IncludeGraphics: Boolean;
```

[Pdf4D.Extract.Content.Interfaces.pas:37](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L37)

True to fill `Shapes` of each page with the straight lines and rectangles that the content draws. `Default` sets False.

#### TPdfContentOptions.StartPage

```delphi
StartPage: Integer;
```

[Pdf4D.Extract.Content.Interfaces.pas:39](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L39)

The first page to read, 1-based and inclusive. 0 or less starts at the first page; `Default` sets 0.

#### TPdfContentOptions.EndPage

```delphi
EndPage: Integer;
```

[Pdf4D.Extract.Content.Interfaces.pas:40](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L40)

The last page to read, 1-based and inclusive. 0 or less, or a value past the last page, ends at the last page; `Default` sets 0.

#### TPdfContentOptions.MaxImagePixels

```delphi
MaxImagePixels: Int64;
```

[Pdf4D.Extract.Content.Interfaces.pas:43](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L43)

The limit of decoded pixels of one image: when its data is taken, a larger image is read every Nth pixel. 0 or less means the default, `DefaultMaxImagePixels`.

#### TPdfContentOptions.MaxImagesPerPage

```delphi
MaxImagesPerPage: Integer;
```

[Pdf4D.Extract.Content.Interfaces.pas:44](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L44)

The most image placements that one page lists; later placements are dropped with one log line for the page. 0 or less means `DefaultMaxImagesPerPage` (100 000).

#### TPdfContentOptions.MaxShapesPerPage

```delphi
MaxShapesPerPage: Integer;
```

[Pdf4D.Extract.Content.Interfaces.pas:45](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L45)

The most shapes that one page lists; later shapes are dropped with one log line for the page. 0 or less means `DefaultMaxShapesPerPage` (100 000).

### Methods

#### TPdfContentOptions.Default

```delphi
class function Default: TPdfContentOptions; static;
```

[Pdf4D.Extract.Content.Interfaces.pas:48](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L48)

Returns the options with `Words` text detail, fonts on, quads off, images on, graphics off and all pages. `SortByPosition` of `TextOptions` is True and the three limits have their default values.

#### TPdfContentOptions.FirstPageIndex

```delphi
function FirstPageIndex: Integer;
```

[Pdf4D.Extract.Content.Interfaces.pas:51](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L51)

Returns the 0-based index of the first page that `StartPage` selects. A `StartPage` of 0 or less gives 0.

#### TPdfContentOptions.LastPageIndex

```delphi
function LastPageIndex(const PageCount: Integer): Integer;
```

[Pdf4D.Extract.Content.Interfaces.pas:52](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L52)

Returns the 0-based index of the last page that `EndPage` selects in a document of `PageCount` pages. An `EndPage` below 1 or past the last page gives `PageCount - 1`; the range is empty when the result is before `FirstPageIndex`.

## TPdfContentFont

`alias` · [Pdf4D.Extract.Content.Interfaces.pas:55](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L55)

```delphi
TPdfContentFont = TPdfGlyphFont;
```

An alias of `TPdfGlyphFont`: the name without subset prefix, the effective size in points, and the bold and italic flags of a font used on a page. `TPdfPageContent.Fonts` lists them and `TPdfContentWord.FontIndex` points into that list.

## TPdfContentWord

`record` · [Pdf4D.Extract.Content.Interfaces.pas:57](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L57)

```delphi
TPdfContentWord = record
```

One word of the text layout of a page, inside `TPdfContentSegment.Words`. Words are kept only when `TextDetail` is `Words`.

### Fields

#### TPdfContentWord.Text

```delphi
Text: string;
```

[Pdf4D.Extract.Content.Interfaces.pas:58](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L58)

The text of the word.

#### TPdfContentWord.Box

```delphi
Box: TRectF;
```

[Pdf4D.Extract.Content.Interfaces.pas:59](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L59)

The bounds of the word in page coordinates: points, origin at the upper left of the shown page, y downwards. An empty `TRectF` when the layout gives the word no quad.

#### TPdfContentWord.FontIndex

```delphi
FontIndex: Integer;
```

[Pdf4D.Extract.Content.Interfaces.pas:60](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L60)

The index into `Fonts` of the same page: the font of the first glyph of the word. -1 when the font is unknown or `IncludeFonts` is off.

#### TPdfContentWord.Quads

```delphi
Quads: TArray<TPdfQuad>;
```

[Pdf4D.Extract.Content.Interfaces.pas:61](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L61)

The quads of the word in PDF user space (origin at the lower left, no rotation), not in page coordinates. Empty unless `IncludeQuads` is set.

## TPdfContentSegment

`record` · [Pdf4D.Extract.Content.Interfaces.pas:64](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L64)

```delphi
TPdfContentSegment = record
```

A part of a line, separated from the other parts by a large horizontal gap, which makes columns visible. It holds the words of that part when `TextDetail` is `Words`.

### Fields

#### TPdfContentSegment.Text

```delphi
Text: string;
```

[Pdf4D.Extract.Content.Interfaces.pas:65](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L65)

The text of the segment.

#### TPdfContentSegment.Box

```delphi
Box: TRectF;
```

[Pdf4D.Extract.Content.Interfaces.pas:66](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L66)

The bounds of the segment in page coordinates: the union of the boxes of its words, or the box of the layout item when it has no words.

#### TPdfContentSegment.Words

```delphi
Words: TArray<TPdfContentWord>;
```

[Pdf4D.Extract.Content.Interfaces.pas:67](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L67)

The words of the segment in text order. Empty unless `TextDetail` is `Words`.

## TPdfContentLine

`record` · [Pdf4D.Extract.Content.Interfaces.pas:70](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L70)

```delphi
TPdfContentLine = record
```

One line of text in a block, as the text layout gives it. A line can cross several columns; its segments show the parts.

### Fields

#### TPdfContentLine.Text

```delphi
Text: string;
```

[Pdf4D.Extract.Content.Interfaces.pas:71](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L71)

The text of the line.

#### TPdfContentLine.Box

```delphi
Box: TRectF;
```

[Pdf4D.Extract.Content.Interfaces.pas:72](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L72)

The bounds of the line in page coordinates: the union of the boxes of its segments, or the box of the layout item when it has no segments.

#### TPdfContentLine.Segments

```delphi
Segments: TArray<TPdfContentSegment>;
```

[Pdf4D.Extract.Content.Interfaces.pas:73](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L73)

The segments of the line in text order. Present at `Lines` and `Words` detail, possibly empty.

## TPdfContentBlock

`record` · [Pdf4D.Extract.Content.Interfaces.pas:76](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L76)

```delphi
TPdfContentBlock = record
```

A group of lines that starts at a paragraph start of the text stripper; the detection is heuristic, as in PDFBox. Lines before the first paragraph start make a block of their own.

### Fields

#### TPdfContentBlock.Text

```delphi
Text: string;
```

[Pdf4D.Extract.Content.Interfaces.pas:77](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L77)

The text of the block: the page text from the start of its first line to the end of its last line.

#### TPdfContentBlock.Box

```delphi
Box: TRectF;
```

[Pdf4D.Extract.Content.Interfaces.pas:78](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L78)

The bounds of the block in page coordinates: the union of the boxes of its lines.

#### TPdfContentBlock.Lines

```delphi
Lines: TArray<TPdfContentLine>;
```

[Pdf4D.Extract.Content.Interfaces.pas:79](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L79)

The lines of the block in text order.

## TPdfContentLink

`record` · [Pdf4D.Extract.Content.Interfaces.pas:82](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L82)

```delphi
TPdfContentLink = record
```

A link annotation of a page in page coordinates, with the words it covers. A link whose box is not a finite number is left out.

### Fields

#### TPdfContentLink.Kind

```delphi
Kind: TPdfLinkKind;
```

[Pdf4D.Extract.Content.Interfaces.pas:83](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L83)

`GoTo` for a link to a page of the document, `Uri` for a URI action, and `Other` for any other action.

#### TPdfContentLink.TargetPageIndex

```delphi
TargetPageIndex: Integer;
```

[Pdf4D.Extract.Content.Interfaces.pas:84](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L84)

The 0-based index of the target page when `Kind` is `GoTo`; 0 otherwise.

#### TPdfContentLink.Uri

```delphi
Uri: string;
```

[Pdf4D.Extract.Content.Interfaces.pas:85](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L85)

The URI when `Kind` is `Uri`; empty otherwise.

#### TPdfContentLink.Box

```delphi
Box: TRectF;
```

[Pdf4D.Extract.Content.Interfaces.pas:86](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L86)

The axis-aligned bounds of all quads of the link in page coordinates.

#### TPdfContentLink.WordIndexes

```delphi
WordIndexes: TArray<Integer>;
```

[Pdf4D.Extract.Content.Interfaces.pas:87](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L87)

The indexes of the words whose box centre lies in a quad of the link, ascending and each once. A word index counts the words of the page depth first over blocks, lines, segments and words; empty unless `TextDetail` is `Words`.

## TPdfContentWidget

`record` · [Pdf4D.Extract.Content.Interfaces.pas:90](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L90)

```delphi
TPdfContentWidget = record
```

A widget annotation of a form field on a page, in page coordinates. A widget is placed on the page that its /P names, else on the page whose /Annots lists it.

### Fields

#### TPdfContentWidget.FieldName

```delphi
FieldName: string;
```

[Pdf4D.Extract.Content.Interfaces.pas:91](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L91)

The fully qualified name of the field that the widget belongs to, equal to `FullName` of that field in `TPdfDocumentContent.Fields`.

#### TPdfContentWidget.Kind

```delphi
Kind: TPdfFieldKind;
```

[Pdf4D.Extract.Content.Interfaces.pas:92](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L92)

The kind of the field, for example `Text`, `CheckBox` or `Signature`.

#### TPdfContentWidget.Value

```delphi
Value: string;
```

[Pdf4D.Extract.Content.Interfaces.pas:93](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L93)

The value of the field as text; empty when it has none or cannot be read.

#### TPdfContentWidget.Box

```delphi
Box: TRectF;
```

[Pdf4D.Extract.Content.Interfaces.pas:94](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L94)

The /Rect of the widget as an axis-aligned box in page coordinates.

## TPdfContentShape

`record` · [Pdf4D.Extract.Content.Interfaces.pas:97](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L97)

```delphi
TPdfContentShape = record
```

A straight line or a rectangle that the page content draws, in page coordinates. `TPdfPageContent.Shapes` lists them when `IncludeGraphics` is set.

### Fields

#### TPdfContentShape.Kind

```delphi
Kind: TPdfShapeKind;
```

[Pdf4D.Extract.Content.Interfaces.pas:98](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L98)

`Line` or `Rectangle`. A filled rectangle whose short side is at most 1.5 pt is a `Line` along its long axis.

#### TPdfContentShape.Box

```delphi
Box: TRectF;
```

[Pdf4D.Extract.Content.Interfaces.pas:99](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L99)

The bounds of the shape in page coordinates. For a `Line` it is the box of its end points, so a horizontal line has height 0 and a vertical line width 0.

#### TPdfContentShape.From,To_

```delphi
From, To_: TPointF;
```

[Pdf4D.Extract.Content.Interfaces.pas:100](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L100)

The end points of a `Line` in page coordinates. Zero for a `Rectangle`.

#### TPdfContentShape.Stroked,Filled

```delphi
Stroked, Filled: Boolean;
```

[Pdf4D.Extract.Content.Interfaces.pas:101](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L101)

True when the path was stroked, and True when it was filled. A line from a stroked segment has `Filled` False; a line from a thin filled rectangle has `Filled` True.

#### TPdfContentShape.LineWidth

```delphi
LineWidth: Single;
```

[Pdf4D.Extract.Content.Interfaces.pas:102](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L102)

The width in points: the line width of the graphics state scaled by the CTM (square root of the absolute determinant). For a thin filled rectangle it is the short side; for a rectangle that is only filled it is 0.

## TPdfPageContent

`class` · [Pdf4D.Extract.Content.Interfaces.pas:107](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L107)

```delphi
TPdfPageContent = class
```

A copy of the content of one page that does not depend on the document. `IPdfContentReader.ReadPage` creates it and the caller owns it; the enumerator of the reader frees each page when it moves on. The word index of a link is the position in the depth-first order of blocks, lines, segments and words.

### Fields

#### TPdfPageContent.Index

```delphi
Index: Integer;
```

[Pdf4D.Extract.Content.Interfaces.pas:114](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L114)

The 0-based index of the page in the document.

#### TPdfPageContent.Label_

```delphi
Label_: string;
```

[Pdf4D.Extract.Content.Interfaces.pas:115](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L115)

The page label, for example `iv`; empty when the document has no page labels or the label cannot be made.

#### TPdfPageContent.Width

```delphi
Width: Single;
```

[Pdf4D.Extract.Content.Interfaces.pas:117](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L117)

The width in points of the shown page: the CropBox after /Rotate, so width and height swap at 90 and 270 degrees.

#### TPdfPageContent.Height

```delphi
Height: Single;
```

[Pdf4D.Extract.Content.Interfaces.pas:118](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L118)

The height in points of the shown page: the CropBox after /Rotate.

#### TPdfPageContent.Rotation

```delphi
Rotation: Integer;
```

[Pdf4D.Extract.Content.Interfaces.pas:120](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L120)

/Rotate of the page as 0, 90, 180 or 270. A negative value or one beyond 360 is normalised; a value that is not a multiple of 90 counts as 0.

#### TPdfPageContent.Text

```delphi
Text: string;
```

[Pdf4D.Extract.Content.Interfaces.pas:121](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L121)

The plain text of the page, equal to `ExtractText` of that page with sorting by position. Empty when `TextDetail` is `None`.

#### TPdfPageContent.Fonts

```delphi
Fonts: TArray<TPdfContentFont>;
```

[Pdf4D.Extract.Content.Interfaces.pas:122](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L122)

The fonts of the words of this page; `FontIndex` of a word refers into this list. Filled only when `TextDetail` is `Words` and `IncludeFonts` is set.

#### TPdfPageContent.Blocks

```delphi
Blocks: TArray<TPdfContentBlock>;
```

[Pdf4D.Extract.Content.Interfaces.pas:123](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L123)

The text layout of the page as blocks, lines, segments and, at `Words`, words. Empty when `TextDetail` is `None` or `PlainText`.

#### TPdfPageContent.Images

```delphi
Images: TArray<TPdfImageInfo>;
```

[Pdf4D.Extract.Content.Interfaces.pas:126](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L126)

The image placements in the order of drawing, filled when `IncludeImages` is set. Images of an optional content layer that is switched off are listed as well, and the list stops at `MaxImagesPerPage`.

#### TPdfPageContent.Links

```delphi
Links: TArray<TPdfContentLink>;
```

[Pdf4D.Extract.Content.Interfaces.pas:128](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L128)

The link annotations of the page in /Annots order, at most `DefaultMaxAnnotations` of them. `WordIndexes` of a link is empty unless `TextDetail` is `Words`.

#### TPdfPageContent.Widgets

```delphi
Widgets: TArray<TPdfContentWidget>;
```

[Pdf4D.Extract.Content.Interfaces.pas:130](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L130)

The widgets of the form fields on this page, in the order of the field tree. A widget that cannot be read, or whose box is not finite, is left out.

#### TPdfPageContent.Shapes

```delphi
Shapes: TArray<TPdfContentShape>;
```

[Pdf4D.Extract.Content.Interfaces.pas:135](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L135)

The straight lines and rectangles in the order of drawing, filled when `IncludeGraphics` is set, including those of switched-off optional content layers. A path with a curve and the paths of a Type 3 glyph give nothing; the list stops at `MaxShapesPerPage`.

## TPdfOutlineNode

`record` · [Pdf4D.Extract.Content.Interfaces.pas:146](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L146)

```delphi
TPdfOutlineNode = record
```

One bookmark of the document outline, copied into `TPdfDocumentContent.Outline`. The outline is read down to 256 levels and an item that occurs more than once is read once; a cut gives one log line.

### Fields

#### TPdfOutlineNode.Title

```delphi
Title: string;
```

[Pdf4D.Extract.Content.Interfaces.pas:147](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L147)

The title of the bookmark.

#### TPdfOutlineNode.HasPageIndex

```delphi
HasPageIndex: Boolean;
```

[Pdf4D.Extract.Content.Interfaces.pas:149](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L149)

True when the bookmark leads to a page. False when it has no destination, no page, or a broken destination.

#### TPdfOutlineNode.PageIndex

```delphi
PageIndex: Integer;
```

[Pdf4D.Extract.Content.Interfaces.pas:150](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L150)

The 0-based index of the target page; valid only when `HasPageIndex` is True, 0 otherwise.

#### TPdfOutlineNode.Children

```delphi
Children: TArray<TPdfOutlineNode>;
```

[Pdf4D.Extract.Content.Interfaces.pas:151](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L151)

The child bookmarks in file order; empty when there are none.

## TPdfFieldNode

`record` · [Pdf4D.Extract.Content.Interfaces.pas:154](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L154)

```delphi
TPdfFieldNode = record
```

One field of the form field tree, copied into `TPdfDocumentContent.Fields`. A non-terminal field groups its children.

### Fields

#### TPdfFieldNode.FullName

```delphi
FullName: string;
```

[Pdf4D.Extract.Content.Interfaces.pas:155](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L155)

The fully qualified name of the field, made of the names of its parents and its own name.

#### TPdfFieldNode.Kind

```delphi
Kind: TPdfFieldKind;
```

[Pdf4D.Extract.Content.Interfaces.pas:156](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L156)

The kind of the field; `NonTerminal` for a field that only groups children.

#### TPdfFieldNode.Value

```delphi
Value: string;
```

[Pdf4D.Extract.Content.Interfaces.pas:157](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L157)

The value of the field as text.

#### TPdfFieldNode.Children

```delphi
Children: TArray<TPdfFieldNode>;
```

[Pdf4D.Extract.Content.Interfaces.pas:158](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L158)

The child fields; empty when there are none.

## TPdfAttachmentInfo

`record` · [Pdf4D.Extract.Content.Interfaces.pas:162](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L162)

```delphi
TPdfAttachmentInfo = record
```

The metadata of one embedded file of the document. The data of the file is not part of the content model.

### Fields

#### TPdfAttachmentInfo.FileName

```delphi
FileName: string;
```

[Pdf4D.Extract.Content.Interfaces.pas:163](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L163)

The file name of the attachment.

#### TPdfAttachmentInfo.Description

```delphi
Description: string;
```

[Pdf4D.Extract.Content.Interfaces.pas:164](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L164)

The description that the document gives for the attachment.

#### TPdfAttachmentInfo.HasSize

```delphi
HasSize: Boolean;
```

[Pdf4D.Extract.Content.Interfaces.pas:166](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L166)

True when the document states the size of the file. When False, `Size` is 0.

#### TPdfAttachmentInfo.Size

```delphi
Size: Int64;
```

[Pdf4D.Extract.Content.Interfaces.pas:167](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L167)

The size of the file in bytes; valid only when `HasSize` is True.

#### TPdfAttachmentInfo.MimeSubtype

```delphi
MimeSubtype: string;
```

[Pdf4D.Extract.Content.Interfaces.pas:169](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L169)

/Subtype of the embedded stream: the media type, with the slash as the file writes it. Empty when there is none.

## TPdfInfoEntry

`record` · [Pdf4D.Extract.Content.Interfaces.pas:172](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L172)

```delphi
TPdfInfoEntry = record
```

One key and its value from the /Info dictionary of the document.

### Fields

#### TPdfInfoEntry.Key

```delphi
Key: string;
```

[Pdf4D.Extract.Content.Interfaces.pas:173](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L173)

The key of the entry, for example `Title`, `Author` or a custom key.

#### TPdfInfoEntry.Value

```delphi
Value: string;
```

[Pdf4D.Extract.Content.Interfaces.pas:174](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L174)

The value of the entry as text; empty when it cannot be read as text.

## TPdfContentPermissions

`record` · [Pdf4D.Extract.Content.Interfaces.pas:177](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L177)

```delphi
TPdfContentPermissions = record
```

A copy of the permissions of the current user, taken from `IPdfPermissions` of the document. A document without encryption has all permissions.

### Fields

#### TPdfContentPermissions.CanPrint

```delphi
CanPrint: Boolean;
```

[Pdf4D.Extract.Content.Interfaces.pas:178](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L178)

True when the user may print the document.

#### TPdfContentPermissions.CanModify

```delphi
CanModify: Boolean;
```

[Pdf4D.Extract.Content.Interfaces.pas:179](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L179)

True when the user may modify the document.

#### TPdfContentPermissions.CanExtractContent

```delphi
CanExtractContent: Boolean;
```

[Pdf4D.Extract.Content.Interfaces.pas:180](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L180)

True when the user may extract text and graphics.

#### TPdfContentPermissions.CanModifyAnnotations

```delphi
CanModifyAnnotations: Boolean;
```

[Pdf4D.Extract.Content.Interfaces.pas:181](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L181)

True when the user may add or modify annotations.

#### TPdfContentPermissions.CanFillInForm

```delphi
CanFillInForm: Boolean;
```

[Pdf4D.Extract.Content.Interfaces.pas:182](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L182)

True when the user may fill in form fields.

#### TPdfContentPermissions.CanExtractForAccessibility

```delphi
CanExtractForAccessibility: Boolean;
```

[Pdf4D.Extract.Content.Interfaces.pas:183](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L183)

True when the user may extract content for accessibility.

#### TPdfContentPermissions.CanAssembleDocument

```delphi
CanAssembleDocument: Boolean;
```

[Pdf4D.Extract.Content.Interfaces.pas:184](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L184)

True when the user may assemble the document: insert, rotate or delete pages.

#### TPdfContentPermissions.CanPrintFaithful

```delphi
CanPrintFaithful: Boolean;
```

[Pdf4D.Extract.Content.Interfaces.pas:185](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L185)

True when the user may print the document at full quality.

#### TPdfContentPermissions.IsOwnerPermission

```delphi
IsOwnerPermission: Boolean;
```

[Pdf4D.Extract.Content.Interfaces.pas:186](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L186)

True when the user has owner permission.

#### TPdfContentPermissions.Bits

```delphi
Bits: Integer;
```

[Pdf4D.Extract.Content.Interfaces.pas:187](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L187)

The raw permission flags as the /P entry holds them.

## TPdfDocumentContent

`class` · [Pdf4D.Extract.Content.Interfaces.pas:191](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L191)

```delphi
TPdfDocumentContent = class
```

The data of the document as a whole: version, permissions, metadata, outline, form fields and attachments. The reader builds it when it opens and owns it; it does not depend on the document.

### Fields

#### TPdfDocumentContent.Version

```delphi
Version: Single;
```

[Pdf4D.Extract.Content.Interfaces.pas:193](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L193)

The PDF version of the file, for example 1.7.

#### TPdfDocumentContent.IsEncrypted

```delphi
IsEncrypted: Boolean;
```

[Pdf4D.Extract.Content.Interfaces.pas:194](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L194)

True when the file is encrypted.

#### TPdfDocumentContent.Permissions

```delphi
Permissions: TPdfContentPermissions;
```

[Pdf4D.Extract.Content.Interfaces.pas:195](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L195)

The permissions of the current user.

#### TPdfDocumentContent.Info

```delphi
Info: TArray<TPdfInfoEntry>;
```

[Pdf4D.Extract.Content.Interfaces.pas:197](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L197)

The entries of the /Info dictionary in the order of the file.

#### TPdfDocumentContent.HasCreationDate

```delphi
HasCreationDate: Boolean;
```

[Pdf4D.Extract.Content.Interfaces.pas:199](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L199)

True when the /Info dictionary has a creation date that can be read. `CreationDate` and `CreationOffsetMinutes` are valid only then.

#### TPdfDocumentContent.CreationDate

```delphi
CreationDate: TDateTime;
```

[Pdf4D.Extract.Content.Interfaces.pas:200](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L200)

The wall clock time of the creation date as the file states it, not converted to UTC.

#### TPdfDocumentContent.CreationOffsetMinutes

```delphi
CreationOffsetMinutes: Integer;
```

[Pdf4D.Extract.Content.Interfaces.pas:201](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L201)

The offset of the creation date in minutes east of UTC.

#### TPdfDocumentContent.HasModificationDate

```delphi
HasModificationDate: Boolean;
```

[Pdf4D.Extract.Content.Interfaces.pas:202](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L202)

True when the /Info dictionary has a modification date that can be read. `ModificationDate` and `ModificationOffsetMinutes` are valid only then.

#### TPdfDocumentContent.ModificationDate

```delphi
ModificationDate: TDateTime;
```

[Pdf4D.Extract.Content.Interfaces.pas:203](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L203)

The wall clock time of the modification date as the file states it, not converted to UTC.

#### TPdfDocumentContent.ModificationOffsetMinutes

```delphi
ModificationOffsetMinutes: Integer;
```

[Pdf4D.Extract.Content.Interfaces.pas:204](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L204)

The offset of the modification date in minutes east of UTC.

#### TPdfDocumentContent.XmpSize

```delphi
XmpSize: Integer;
```

[Pdf4D.Extract.Content.Interfaces.pas:206](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L206)

The size of the XMP metadata stream in bytes; 0 when there is none or it cannot be read.

#### TPdfDocumentContent.PageCount

```delphi
PageCount: Integer;
```

[Pdf4D.Extract.Content.Interfaces.pas:207](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L207)

The number of pages in the document, not in the selected page range.

#### TPdfDocumentContent.Outline

```delphi
Outline: TArray<TPdfOutlineNode>;
```

[Pdf4D.Extract.Content.Interfaces.pas:208](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L208)

The top-level bookmarks with their children, in file order; empty when the document has no outline.

#### TPdfDocumentContent.Fields

```delphi
Fields: TArray<TPdfFieldNode>;
```

[Pdf4D.Extract.Content.Interfaces.pas:209](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L209)

The top-level fields of the form with their children; empty when there is no form.

#### TPdfDocumentContent.Attachments

```delphi
Attachments: TArray<TPdfAttachmentInfo>;
```

[Pdf4D.Extract.Content.Interfaces.pas:210](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L210)

The embedded files in the order of the name tree; empty when there are none.

## TPdfPageContentEnumerator

`class` · [Pdf4D.Extract.Content.Interfaces.pas:216](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L216)

```delphi
TPdfPageContentEnumerator = class
```

Enumerates the pages of a reader from the first to the last page of the options, for a `for ... in` loop. Each `Current` page is freed when the enumerator moves on, and the last one when the enumerator is freed, so do not keep it.

### Constructors

#### TPdfPageContentEnumerator.Create

```delphi
constructor Create(const Reader: IPdfContentReader; const FirstIndex, LastIndex: Integer);
```

[Pdf4D.Extract.Content.Interfaces.pas:224](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L224)

Creates an enumerator over the 0-based pages `FirstIndex` to `LastIndex` of `Reader`, and holds a reference to the reader. `IPdfContentReader.GetEnumerator` calls it.

### Destructors

#### TPdfPageContentEnumerator.Destroy

```delphi
destructor Destroy; override;
```

[Pdf4D.Extract.Content.Interfaces.pas:225](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L225)

Frees the current page and releases the reader.

### Methods

#### TPdfPageContentEnumerator.MoveNext

```delphi
function MoveNext: Boolean;
```

[Pdf4D.Extract.Content.Interfaces.pas:227](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L227)

Frees the current page and reads the next one with `ReadPage`. Returns False when no page is left; an exception of `ReadPage` reaches the caller.

### Properties

#### TPdfPageContentEnumerator.Current

```delphi
property Current: TPdfPageContent read FCurrent;
```

[Pdf4D.Extract.Content.Interfaces.pas:229](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L229)

The page that the last successful `MoveNext` read; nil before the first call and after the end. The enumerator owns it.

## IPdfContentReader

`interface` · [Pdf4D.Extract.Content.Interfaces.pas:232](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L232)

```delphi
IPdfContentReader = interface
```

Reads the content model of one document page by page. `TPdfContent.Open` creates it; it is reference counted and keeps the document alive.

### Methods

#### IPdfContentReader.Options

```delphi
function Options: TPdfContentOptions;
```

[Pdf4D.Extract.Content.Interfaces.pas:234](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L234)

Returns a copy of the options of the reader, with `SortByPosition` of `TextOptions` forced to True.

#### IPdfContentReader.Document

```delphi
function Document: TPdfDocumentContent;
```

[Pdf4D.Extract.Content.Interfaces.pas:236](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L236)

Returns the data of the document as a whole, built when the reader was opened. The reader owns the object; do not free it.

#### IPdfContentReader.ReadPage

```delphi
function ReadPage(const Index: Integer): TPdfPageContent;
```

[Pdf4D.Extract.Content.Interfaces.pas:238](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L238)

Reads the page with 0-based `Index` into a new `TPdfPageContent`, which the caller owns. The page range of the options does not apply; an index outside the pages raises `EArgumentOutOfRangeException`.

#### IPdfContentReader.GetEnumerator

```delphi
function GetEnumerator: TPdfPageContentEnumerator;
```

[Pdf4D.Extract.Content.Interfaces.pas:239](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L239)

Returns a new enumerator over the pages that `StartPage` and `EndPage` select, so that `for Page in Reader do` works. The enumerator owns and frees each page.

#### IPdfContentReader.Images

```delphi
function Images(const PageIndex: Integer): IPdfPageImages;
```

[Pdf4D.Extract.Content.Interfaces.pas:241](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L241)

Returns the image placements of the page with 0-based `PageIndex`, with access to their data, under the pixel and placement limits of the options. The result keeps the page, and so its document, alive.

## Constants

```delphi
DefaultMaxShapesPerPage = 100000;
```

[Pdf4D.Extract.Content.Interfaces.pas:21](../../../src/Extract/Pdf4D.Extract.Content.Interfaces.pas#L21)

The default number of shapes that one page lists: 100 000. The shapes after them are dropped with one log line for the page.
