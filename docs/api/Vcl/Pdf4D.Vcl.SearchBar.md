# Pdf4D.Vcl.SearchBar

Source: [src/Vcl/Pdf4D.Vcl.SearchBar.pas](../../../src/Vcl/Pdf4D.Vcl.SearchBar.pas) · Package: `Pdf4D.Vcl`

Holds `TPdf4DSearchBar`, the VCL panel for searching the text of a document. Link it to the same `TPdf4DDocument` as the page view, which then marks the hits.

## Types

| Type | Kind |
|---|---|
| [TPdf4DSearchBar](#tpdf4dsearchbar) | class |

## TPdf4DSearchBar

`class` · [Pdf4D.Vcl.SearchBar.pas:21](../../../src/Vcl/Pdf4D.Vcl.SearchBar.pas#L21)

```delphi
TPdf4DSearchBar = class(TCustomPanel)
```

A panel with a query edit, previous and next buttons, a match-case check box and a label with the number of the current hit. Enter searches, or goes to the next hit when the query and match case did not change; Shift+Enter goes to the previous hit; Escape clears the search. The logic lives in `TPdfSearchBarModel`.

### Constructors

#### TPdf4DSearchBar.Create

```delphi
constructor Create(Owner: TComponent); override;
```

[Pdf4D.Vcl.SearchBar.pas:50](../../../src/Vcl/Pdf4D.Vcl.SearchBar.pas#L50)

Creates the panel, 28 pixels high and without a caption or outer bevel, with its child controls as subcomponents and the search model that it owns.

### Destructors

#### TPdf4DSearchBar.Destroy

```delphi
destructor Destroy; override;
```

[Pdf4D.Vcl.SearchBar.pas:51](../../../src/Vcl/Pdf4D.Vcl.SearchBar.pas#L51)

Frees the search model and destroys the panel with its child controls.

### Methods

#### TPdf4DSearchBar.FocusQuery

```delphi
procedure FocusQuery;
```

[Pdf4D.Vcl.SearchBar.pas:53](../../../src/Vcl/Pdf4D.Vcl.SearchBar.pas#L53)

Moves the focus to the query edit and selects its text. Does nothing when the edit cannot take the focus, for example while the bar is hidden.

### Properties

#### TPdf4DSearchBar.EditQuery

```delphi
property EditQuery: TEdit read FEditQuery;
```

[Pdf4D.Vcl.SearchBar.pas:55](../../../src/Vcl/Pdf4D.Vcl.SearchBar.pas#L55)

The edit that holds the query. The bar owns it as a subcomponent; its key handlers carry the Enter and Escape behaviour of the bar.

#### TPdf4DSearchBar.ButtonPrior

```delphi
property ButtonPrior: TSpeedButton read FButtonPrior;
```

[Pdf4D.Vcl.SearchBar.pas:56](../../../src/Vcl/Pdf4D.Vcl.SearchBar.pas#L56)

The speed button that goes to the previous hit, or starts a search when the query changed. Owned by the bar as a subcomponent.

#### TPdf4DSearchBar.ButtonNext

```delphi
property ButtonNext: TSpeedButton read FButtonNext;
```

[Pdf4D.Vcl.SearchBar.pas:57](../../../src/Vcl/Pdf4D.Vcl.SearchBar.pas#L57)

The speed button that goes to the next hit, or starts a search when the query changed. Owned by the bar as a subcomponent.

#### TPdf4DSearchBar.CheckBoxMatchCase

```delphi
property CheckBoxMatchCase: TCheckBox read FCheckBoxMatchCase;
```

[Pdf4D.Vcl.SearchBar.pas:58](../../../src/Vcl/Pdf4D.Vcl.SearchBar.pas#L58)

The check box that makes the search case sensitive. Toggling it repeats the last search with the new setting when one was made. Owned by the bar as a subcomponent.

#### TPdf4DSearchBar.LabelResult

```delphi
property LabelResult: TLabel read FLabelResult;
```

[Pdf4D.Vcl.SearchBar.pas:59](../../../src/Vcl/Pdf4D.Vcl.SearchBar.pas#L59)

The label that shows the place of the current hit and the hit count (`n of m`), a searching or no-results text, or nothing before the first search. Owned by the bar as a subcomponent.

#### TPdf4DSearchBar.Document

```delphi
property Document: TPdf4DCustomDocument read FDocument write SetDocument;
```

[Pdf4D.Vcl.SearchBar.pas:62](../../../src/Vcl/Pdf4D.Vcl.SearchBar.pas#L62)

The document that the bar searches; nil disables searching. The bar is told when the document is freed, then sets it to nil and clears the query.

### Inherited members made visible

`Align`, `Anchors`, `Visible`.
