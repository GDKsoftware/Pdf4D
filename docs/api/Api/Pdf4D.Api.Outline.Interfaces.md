# Pdf4D.Api.Outline.Interfaces

Source: [src/Api/Pdf4D.Api.Outline.Interfaces.pas](../../../src/Api/Pdf4D.Api.Outline.Interfaces.pas) · Package: `Pdf4D`

Declares `IPdfOutlineItem`, one bookmark of the document outline. Use it to show or walk the bookmarks that `IPdfDocument.Outline` returns.

## Types

| Type | Kind |
|---|---|
| [IPdfOutlineItem](#ipdfoutlineitem) | interface |

## IPdfOutlineItem

`interface` · [Pdf4D.Api.Outline.Interfaces.pas:11](../../../src/Api/Pdf4D.Api.Outline.Interfaces.pas#L11)

```delphi
IPdfOutlineItem = interface
```

An item of the outline (a bookmark). The document creates it; the interface is reference counted and keeps its document alive. It can also mark the start or end of text extraction in `TPdfTextOptions`.

### Methods

#### IPdfOutlineItem.Title

```delphi
function Title: string;
```

[Pdf4D.Api.Outline.Interfaces.pas:14](../../../src/Api/Pdf4D.Api.Outline.Interfaces.pas#L14)

Returns the title of the bookmark (`/Title`). Returns an empty string when the item has no title.

#### IPdfOutlineItem.TryGetPageIndex

```delphi
function TryGetPageIndex(out Index: Integer): Boolean;
```

[Pdf4D.Api.Outline.Interfaces.pas:17](../../../src/Api/Pdf4D.Api.Outline.Interfaces.pas#L17)

Gets the 0-based index of the page that the bookmark points to, through `/Dest` or a GoTo action. Returns False when there is no destination, no page, or the destination is broken.

#### IPdfOutlineItem.Children

```delphi
function Children: TArray<IPdfOutlineItem>;
```

[Pdf4D.Api.Outline.Interfaces.pas:18](../../../src/Api/Pdf4D.Api.Outline.Interfaces.pas#L18)

Returns the child bookmarks in the order of the file. Returns an empty array for an item without children.
