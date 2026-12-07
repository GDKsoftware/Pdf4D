# Pdf4D.Api.OutlineItem

Source: [src/Api/Pdf4D.Api.OutlineItem.pas](../../../src/Api/Pdf4D.Api.OutlineItem.pas) · Package: `Pdf4D`

Holds `TPdfOutlineItem`, the implementation of `IPdfOutlineItem` over the outline model. Library users work with `IPdfOutlineItem`; the text extraction uses this class to check that a bookmark belongs to the document.

## Types

| Type | Kind |
|---|---|
| [TPdfOutlineItem](#tpdfoutlineitem) | class |

## TPdfOutlineItem

`class` · [Pdf4D.Api.OutlineItem.pas:13](../../../src/Api/Pdf4D.Api.OutlineItem.pas#L13)

```delphi
TPdfOutlineItem = class(TInterfacedObject, IPdfOutlineItem)
```

Implements `IPdfOutlineItem` for one item of the outline. It holds the document handle, which keeps the document alive, and does not own the model item.

### Constructors

#### TPdfOutlineItem.Create

```delphi
constructor Create(const Handle: IPdfDocumentHandle; const Item: TPDOutlineItem);
```

[Pdf4D.Api.OutlineItem.pas:19](../../../src/Api/Pdf4D.Api.OutlineItem.pas#L19)

Creates the API object for `Item` and keeps a reference to `Handle`. The document keeps owning the model item.

### Methods

#### TPdfOutlineItem.Wrap

```delphi
class function Wrap(const Handle: IPdfDocumentHandle; const Items: TArray<TPDOutlineItem>): TArray<IPdfOutlineItem>; static;
```

[Pdf4D.Api.OutlineItem.pas:22](../../../src/Api/Pdf4D.Api.OutlineItem.pas#L22)

Returns one `IPdfOutlineItem` for each model item, in the same order. Returns an empty array when `Items` is empty.

#### TPdfOutlineItem.Title

```delphi
function Title: string;
```

[Pdf4D.Api.OutlineItem.pas:24](../../../src/Api/Pdf4D.Api.OutlineItem.pas#L24)

Returns the `/Title` of the item, or an empty string when there is none.

#### TPdfOutlineItem.TryGetPageIndex

```delphi
function TryGetPageIndex(out Index: Integer): Boolean;
```

[Pdf4D.Api.OutlineItem.pas:25](../../../src/Api/Pdf4D.Api.OutlineItem.pas#L25)

Gets the 0-based index of the target page. Returns False when there is no destination, no page, or the destination is broken.

#### TPdfOutlineItem.Children

```delphi
function Children: TArray<IPdfOutlineItem>;
```

[Pdf4D.Api.OutlineItem.pas:26](../../../src/Api/Pdf4D.Api.OutlineItem.pas#L26)

Returns the child items as new `IPdfOutlineItem` objects.

#### TPdfOutlineItem.Handle

```delphi
function Handle: IPdfDocumentHandle;
```

[Pdf4D.Api.OutlineItem.pas:28](../../../src/Api/Pdf4D.Api.OutlineItem.pas#L28)

Returns the document handle that the item holds. The text extraction compares it to tell whether a bookmark belongs to the document.

#### TPdfOutlineItem.ModelItem

```delphi
function ModelItem: TPDOutlineItem;
```

[Pdf4D.Api.OutlineItem.pas:30](../../../src/Api/Pdf4D.Api.OutlineItem.pas#L30)

Returns the outline item of the model layer. It is valid as long as the document is; do not free it.
