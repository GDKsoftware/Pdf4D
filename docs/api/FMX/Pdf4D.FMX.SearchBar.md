# Pdf4D.FMX.SearchBar

Source: [src/FMX/Pdf4D.FMX.SearchBar.pas](../../../src/FMX/Pdf4D.FMX.SearchBar.pas) · Package: `Pdf4D.FMX`

Holds the FMX search bar: a query field with buttons to step through the hits of a text search in a document. Add it above or below a page view to let the user search the text of the document.

## Types

| Type | Kind |
|---|---|
| [TPdf4DSearchBar](#tpdf4dsearchbar) | class |

## TPdf4DSearchBar

`class` · [Pdf4D.FMX.SearchBar.pas:22](../../../src/FMX/Pdf4D.FMX.SearchBar.pas#L22)

```delphi
TPdf4DSearchBar = class(TLayout)
```

A `TLayout` with a query field, previous and next buttons, a match case check box and a label with the number of the current hit; a shell around `TPdfSearchBarModel`. Enter searches, or goes to the next hit when the query did not change; Shift+Enter goes to the previous hit; Escape clears the search.

### Constructors

#### TPdf4DSearchBar.Create

```delphi
constructor Create(Owner: TComponent); override;
```

[Pdf4D.FMX.SearchBar.pas:51](../../../src/FMX/Pdf4D.FMX.SearchBar.pas#L51)

Creates the bar with its child controls and its search model. The child controls are sub-components that are not stored with the form.

### Destructors

#### TPdf4DSearchBar.Destroy

```delphi
destructor Destroy; override;
```

[Pdf4D.FMX.SearchBar.pas:52](../../../src/FMX/Pdf4D.FMX.SearchBar.pas#L52)

Detaches the bar from its document, frees the search model and frees the bar with its child controls.

### Methods

#### TPdf4DSearchBar.FocusQuery

```delphi
procedure FocusQuery;
```

[Pdf4D.FMX.SearchBar.pas:54](../../../src/FMX/Pdf4D.FMX.SearchBar.pas#L54)

Moves the focus to the query field and selects its text. Does nothing when the field cannot take the focus.

### Properties

#### TPdf4DSearchBar.EditQuery

```delphi
property EditQuery: TEdit read FEditQuery;
```

[Pdf4D.FMX.SearchBar.pas:56](../../../src/FMX/Pdf4D.FMX.SearchBar.pas#L56)

The query field. The bar owns it; use it to change its look, not to replace it.

#### TPdf4DSearchBar.ButtonPrior

```delphi
property ButtonPrior: TSpeedButton read FButtonPrior;
```

[Pdf4D.FMX.SearchBar.pas:57](../../../src/FMX/Pdf4D.FMX.SearchBar.pas#L57)

The button that goes to the previous hit, or starts the search when the query changed. The bar owns it.

#### TPdf4DSearchBar.ButtonNext

```delphi
property ButtonNext: TSpeedButton read FButtonNext;
```

[Pdf4D.FMX.SearchBar.pas:58](../../../src/FMX/Pdf4D.FMX.SearchBar.pas#L58)

The button that goes to the next hit, or starts the search when the query changed. The bar owns it.

#### TPdf4DSearchBar.CheckBoxMatchCase

```delphi
property CheckBoxMatchCase: TCheckBox read FCheckBoxMatchCase;
```

[Pdf4D.FMX.SearchBar.pas:59](../../../src/FMX/Pdf4D.FMX.SearchBar.pas#L59)

The check box that makes the search case sensitive. Changing it repeats a search that was done with the other case; the bar owns it.

#### TPdf4DSearchBar.LabelResult

```delphi
property LabelResult: TLabel read FLabelResult;
```

[Pdf4D.FMX.SearchBar.pas:60](../../../src/FMX/Pdf4D.FMX.SearchBar.pas#L60)

The label that shows `n of m` (`n of m+` when the search stopped at its limit), a searching text or a no-results text after a search, and is empty otherwise. The bar owns it.

#### TPdf4DSearchBar.Document

```delphi
property Document: TPdf4DCustomDocument read FDocument write SetDocument;
```

[Pdf4D.FMX.SearchBar.pas:63](../../../src/FMX/Pdf4D.FMX.SearchBar.pas#L63)

The document to search; nil by default. Without a document the bar does not search; when the document is freed the property becomes nil and the search is cleared.
