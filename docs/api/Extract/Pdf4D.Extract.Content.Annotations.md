# Pdf4D.Extract.Content.Annotations

Source: [src/Extract/Pdf4D.Extract.Content.Annotations.pas](../../../src/Extract/Pdf4D.Extract.Content.Annotations.pas) · Package: `Pdf4D.Extract`

Internal unit of the content reader that places link and widget annotations in page coordinates and finds the words that a link covers. A user of the library reads the result through `TPdfPageContent.Links` and `TPdfPageContent.Widgets`.

## Types

| Type | Kind |
|---|---|
| [TPdfCornerQuad](#tpdfcornerquad) | record |
| [TPdfWordGrid](#tpdfwordgrid) | class |
| [TPdfContentLinks](#tpdfcontentlinks) | class |
| [TPdfWidgetPlace](#tpdfwidgetplace) | record |
| [TPdfWidgetIndex](#tpdfwidgetindex) | class |

## TPdfCornerQuad

`record` · [Pdf4D.Extract.Content.Annotations.pas:25](../../../src/Extract/Pdf4D.Extract.Content.Annotations.pas#L25)

```delphi
TPdfCornerQuad = record
```

Internal. The four corners of a link quad in page coordinates, sorted by their angle around the centre whatever order the file lists them in. It tests which words a link covers.

### Fields

#### TPdfCornerQuad.Corners

```delphi
Corners: array[0..3] of TPointF;
```

[Pdf4D.Extract.Content.Annotations.pas:26](../../../src/Extract/Pdf4D.Extract.Content.Annotations.pas#L26)

The corners in page coordinates, in order around the quad.

#### TPdfCornerQuad.Bounds

```delphi
Bounds: TRectF;
```

[Pdf4D.Extract.Content.Annotations.pas:27](../../../src/Extract/Pdf4D.Extract.Content.Annotations.pas#L27)

The axis-aligned bounds of the four corners in page coordinates.

### Methods

#### TPdfCornerQuad.Create

```delphi
class function Create(const Quad: TPdfQuad; const Space: TPdfPageSpace): TPdfCornerQuad; static;
```

[Pdf4D.Extract.Content.Annotations.pas:29](../../../src/Extract/Pdf4D.Extract.Content.Annotations.pas#L29)

Returns `Quad`, given in PDF user space, converted to page coordinates through `Space`, with its corners sorted around the centre and `Bounds` filled.

#### TPdfCornerQuad.Contains

```delphi
function Contains(const Point: TPointF): Boolean;
```

[Pdf4D.Extract.Content.Annotations.pas:31](../../../src/Extract/Pdf4D.Extract.Content.Annotations.pas#L31)

Returns True when `Point` lies on the same side of all four edges. A point on the boundary is inside; a point outside `Bounds` is not.

## TPdfWordGrid

`class` · [Pdf4D.Extract.Content.Annotations.pas:35](../../../src/Extract/Pdf4D.Extract.Content.Annotations.pas#L35)

```delphi
TPdfWordGrid = class
```

Internal. Puts the centres of the word boxes of a page in a grid of at most 256 by 256 cells, so that the words under a quad are found without a test of every word. The caller owns it.

### Constructors

#### TPdfWordGrid.Create

```delphi
constructor Create(const WordBoxes: TArray<TRectF>);
```

[Pdf4D.Extract.Content.Annotations.pas:60](../../../src/Extract/Pdf4D.Extract.Content.Annotations.pas#L60)

Creates the grid from the boxes of the words of a page, in word index order. A centre that is not a finite number belongs to no cell and is never found.

### Methods

#### TPdfWordGrid.CollectIn

```delphi
procedure CollectIn(const Quad: TPdfCornerQuad; const Hits: TList<Integer>);
```

[Pdf4D.Extract.Content.Annotations.pas:64](../../../src/Extract/Pdf4D.Extract.Content.Annotations.pas#L64)

Adds the index of every word whose centre lies in `Quad` to `Hits`. The order is not defined and the entries already in `Hits` stay.

## TPdfContentLinks

`class` · [Pdf4D.Extract.Content.Annotations.pas:73](../../../src/Extract/Pdf4D.Extract.Content.Annotations.pas#L73)

```delphi
TPdfContentLinks = class
```

Internal. Builds the links of a page in page coordinates, with the indexes of the words they cover. It is used only through `Build`.

### Methods

#### TPdfContentLinks.Build

```delphi
class function Build(const Page: IPdfPage; const Space: TPdfPageSpace; const Blocks: TArray<TPdfContentBlock>; const Log: TPdfLog): TArray<TPdfContentLink>; static;
```

[Pdf4D.Extract.Content.Annotations.pas:94](../../../src/Extract/Pdf4D.Extract.Content.Annotations.pas#L94)

Returns the links of `Page` with boxes in `Space` and the indexes of the words of `Blocks` whose box centre lies in a quad of the link. At most `DefaultMaxAnnotations` links are listed, with one log line when the page has more annotations; `Log` may be nil.

## TPdfWidgetPlace

`record` · [Pdf4D.Extract.Content.Annotations.pas:108](../../../src/Extract/Pdf4D.Extract.Content.Annotations.pas#L108)

```delphi
TPdfWidgetPlace = record
```

Internal. A widget of a field before it is placed in the space of its page: the field data and the /Rect in user space.

### Fields

#### TPdfWidgetPlace.FieldName

```delphi
FieldName: string;
```

[Pdf4D.Extract.Content.Annotations.pas:109](../../../src/Extract/Pdf4D.Extract.Content.Annotations.pas#L109)

The fully qualified name of the field.

#### TPdfWidgetPlace.Kind

```delphi
Kind: TPdfFieldKind;
```

[Pdf4D.Extract.Content.Annotations.pas:110](../../../src/Extract/Pdf4D.Extract.Content.Annotations.pas#L110)

The kind of the field.

#### TPdfWidgetPlace.Value

```delphi
Value: string;
```

[Pdf4D.Extract.Content.Annotations.pas:111](../../../src/Extract/Pdf4D.Extract.Content.Annotations.pas#L111)

The value of the field as text; empty when it cannot be read.

#### TPdfWidgetPlace.Rect

```delphi
Rect: TPdfRectangle;
```

[Pdf4D.Extract.Content.Annotations.pas:112](../../../src/Extract/Pdf4D.Extract.Content.Annotations.pas#L112)

The /Rect of the widget annotation in PDF user space.

## TPdfWidgetIndex

`class` · [Pdf4D.Extract.Content.Annotations.pas:118](../../../src/Extract/Pdf4D.Extract.Content.Annotations.pas#L118)

```delphi
TPdfWidgetIndex = class
```

Internal. The widgets of the form of a document by page, built on first use and reused for every page. A widget is on the page its /P names, else on the page whose /Annots lists it; a widget or page that cannot be read is left out with one log line for the document.

### Constructors

#### TPdfWidgetIndex.Create

```delphi
constructor Create(const Document: TPDDocument);
```

[Pdf4D.Extract.Content.Annotations.pas:141](../../../src/Extract/Pdf4D.Extract.Content.Annotations.pas#L141)

Creates an empty index on `Document`, which it does not own and which must outlive the index. Nothing is read until `WidgetsOf` is called.

### Destructors

#### TPdfWidgetIndex.Destroy

```delphi
destructor Destroy; override;
```

[Pdf4D.Extract.Content.Annotations.pas:142](../../../src/Extract/Pdf4D.Extract.Content.Annotations.pas#L142)

Frees the index and what it holds; the document is not freed.

### Methods

#### TPdfWidgetIndex.WidgetsOf

```delphi
function WidgetsOf(const PageIndex: Integer; const Space: TPdfPageSpace): TArray<TPdfContentWidget>;
```

[Pdf4D.Extract.Content.Annotations.pas:144](../../../src/Extract/Pdf4D.Extract.Content.Annotations.pas#L144)

Returns the widgets on the page with 0-based `PageIndex`, with boxes in `Space`, in the order of the field tree. Builds the index on the first call; empty when the page has no widgets, and a widget whose box is not finite is left out.
