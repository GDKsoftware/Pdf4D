# Pdf4D.Vcl.OutlineView

Source: [src/Vcl/Pdf4D.Vcl.OutlineView.pas](../../../src/Vcl/Pdf4D.Vcl.OutlineView.pas) · Package: `Pdf4D.Vcl`

Holds `TPdf4DOutlineView`, the VCL tree view that shows the bookmarks of a document. Put one next to a page view and link both to the same `TPdf4DDocument`.

## Types

| Type | Kind |
|---|---|
| [TPdf4DOutlineView](#tpdf4doutlineview) | class |

## TPdf4DOutlineView

`class` · [Pdf4D.Vcl.OutlineView.pas:18](../../../src/Vcl/Pdf4D.Vcl.OutlineView.pas#L18)

```delphi
TPdf4DOutlineView = class(TCustomTreeView)
```

A tree view that shows the outline (bookmarks) of its `Document`, nested by level. Selecting, clicking or pressing Enter on an item that has a destination page makes that page the current page of the document. It fills when the document opens and empties when it closes or fails.

### Constructors

#### TPdf4DOutlineView.Create

```delphi
constructor Create(Owner: TComponent); override;
```

[Pdf4D.Vcl.OutlineView.pas:44](../../../src/Vcl/Pdf4D.Vcl.OutlineView.pas#L44)

Creates the tree view with `ReadOnly` True and `HideSelection` False, and makes the link through which it follows its document.

### Destructors

#### TPdf4DOutlineView.Destroy

```delphi
destructor Destroy; override;
```

[Pdf4D.Vcl.OutlineView.pas:45](../../../src/Vcl/Pdf4D.Vcl.OutlineView.pas#L45)

Frees the document link, which unregisters the view from its document, and destroys the tree view.

### Properties

#### TPdf4DOutlineView.Document

```delphi
property Document: TPdf4DCustomDocument read FDocument write SetDocument;
```

[Pdf4D.Vcl.OutlineView.pas:50](../../../src/Vcl/Pdf4D.Vcl.OutlineView.pas#L50)

The document whose outline the view shows; nil shows nothing. Setting it clears the tree and fills it at once when the document is already open. The view is told when the document is freed and then sets it to nil.

### Inherited members made visible

`Items`, `Align`, `Anchors`, `BorderStyle`, `Color`, `Enabled`, `Font`, `HideSelection`, `Indent`, `ParentColor`, `ParentFont`, `PopupMenu`, `ReadOnly`, `RowSelect`, `ShowButtons`, `ShowLines`, `ShowRoot`, `TabOrder`, `TabStop`, `Visible`, `OnEnter`, `OnExit`.
