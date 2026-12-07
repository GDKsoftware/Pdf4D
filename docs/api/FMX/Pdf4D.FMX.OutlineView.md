# Pdf4D.FMX.OutlineView

Source: [src/FMX/Pdf4D.FMX.OutlineView.pas](../../../src/FMX/Pdf4D.FMX.OutlineView.pas) · Package: `Pdf4D.FMX`

Holds the FMX tree view that shows the outline (bookmarks) of a document. Add it next to a page view so the user can jump to a chapter.

## Types

| Type | Kind |
|---|---|
| [TPdf4DOutlineView](#tpdf4doutlineview) | class |

## TPdf4DOutlineView

`class` · [Pdf4D.FMX.OutlineView.pas:19](../../../src/FMX/Pdf4D.FMX.OutlineView.pas#L19)

```delphi
TPdf4DOutlineView = class(TTreeView)
```

A `TTreeView` that shows the outline of the linked document as a tree. Selecting an item that has a page, by change, click or Enter, sets `CurrentPage` of the document; the `Tag` of an item is the index of its entry in the outline.

### Constructors

#### TPdf4DOutlineView.Create

```delphi
constructor Create(Owner: TComponent); override;
```

[Pdf4D.FMX.OutlineView.pas:39](../../../src/FMX/Pdf4D.FMX.OutlineView.pas#L39)

Creates the tree view and its link to a document, so it can follow the document once `Document` is set.

### Destructors

#### TPdf4DOutlineView.Destroy

```delphi
destructor Destroy; override;
```

[Pdf4D.FMX.OutlineView.pas:40](../../../src/FMX/Pdf4D.FMX.OutlineView.pas#L40)

Frees the link to the document and the tree view.

### Properties

#### TPdf4DOutlineView.Document

```delphi
property Document: TPdf4DCustomDocument read FDocument write SetDocument;
```

[Pdf4D.FMX.OutlineView.pas:43](../../../src/FMX/Pdf4D.FMX.OutlineView.pas#L43)

The document whose outline the tree shows; nil by default. Setting it fills the tree at once when the document is open; the tree is cleared when the document opens, fails, closes or is freed, and filled again when it has opened.
