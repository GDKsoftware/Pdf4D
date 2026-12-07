# Pdf4D.Viewer.SearchBarModel

Source: [src/Viewer/Pdf4D.Viewer.SearchBarModel.pas](../../../src/Viewer/Pdf4D.Viewer.SearchBarModel.pas) · Package: `Pdf4D.Viewer`

Holds the behaviour of a search bar that is the same for VCL and FMX. Use it when you build your own search bar on a viewer document instead of the one the components provide.

## Types

| Type | Kind |
|---|---|
| [TPdfSearchBarModel](#tpdfsearchbarmodel) | class |

## TPdfSearchBarModel

`class` · [Pdf4D.Viewer.SearchBarModel.pas:18](../../../src/Viewer/Pdf4D.Viewer.SearchBarModel.pas#L18)

```delphi
TPdfSearchBarModel = class
```

What a search bar does with its query: Enter searches, or goes to the next hit when the query and the case did not change; Shift+Enter goes to the previous hit; an empty query or Escape clears the search. The bar creates and frees it, shows `ResultText` and updates it in `OnChanged`. UI thread only.

### Constructors

#### TPdfSearchBarModel.Create

```delphi
constructor Create;
```

[Pdf4D.Viewer.SearchBarModel.pas:35](../../../src/Viewer/Pdf4D.Viewer.SearchBarModel.pas#L35)

Creates a model without a document.

### Destructors

#### TPdfSearchBarModel.Destroy

```delphi
destructor Destroy; override;
```

[Pdf4D.Viewer.SearchBarModel.pas:36](../../../src/Viewer/Pdf4D.Viewer.SearchBarModel.pas#L36)

Detaches the model from its document and frees it, without calling `OnChanged`. The document is not freed.

### Methods

#### TPdfSearchBarModel.CanSearch

```delphi
function CanSearch: Boolean;
```

[Pdf4D.Viewer.SearchBarModel.pas:38](../../../src/Viewer/Pdf4D.Viewer.SearchBarModel.pas#L38)

Returns True when a document is attached and its state is `Open`.

#### TPdfSearchBarModel.Advance

```delphi
procedure Advance(const Query: string; const MatchCase, IsForward: Boolean);
```

[Pdf4D.Viewer.SearchBarModel.pas:40](../../../src/Viewer/Pdf4D.Viewer.SearchBarModel.pas#L40)

Goes to the next hit, or the previous one when `IsForward` is False, when the query and `MatchCase` equal those of the last search. Otherwise it starts a new search, or clears the search for an empty query. Does nothing when `CanSearch` is False.

#### TPdfSearchBarModel.MatchCaseChanged

```delphi
procedure MatchCaseChanged(const Query: string; const MatchCase: Boolean);
```

[Pdf4D.Viewer.SearchBarModel.pas:42](../../../src/Viewer/Pdf4D.Viewer.SearchBarModel.pas#L42)

Starts the search again with the new `MatchCase` when a search was done and `Query` is not empty. Does nothing when no search was done or `CanSearch` is False.

#### TPdfSearchBarModel.Clear

```delphi
procedure Clear;
```

[Pdf4D.Viewer.SearchBarModel.pas:44](../../../src/Viewer/Pdf4D.Viewer.SearchBarModel.pas#L44)

Forgets the last search, takes the hits away and stops a search that runs, then calls `OnChanged`.

#### TPdfSearchBarModel.ResultText

```delphi
function ResultText: string;
```

[Pdf4D.Viewer.SearchBarModel.pas:46](../../../src/Viewer/Pdf4D.Viewer.SearchBarModel.pas#L46)

Returns the text for the bar after a search: 'n of m' ('n of m+' when the search stopped at its limit), 'Searching...' or 'No results', from resource strings. Returns an empty string when no search was done or no document is attached.

### Properties

#### TPdfSearchBarModel.Document

```delphi
property Document: TPdf4DCustomDocument read GetDocument write SetDocument;
```

[Pdf4D.Viewer.SearchBarModel.pas:49](../../../src/Viewer/Pdf4D.Viewer.SearchBarModel.pas#L49)

The document the bar searches, through an internal link; nil when none is attached. Setting another document, or a change of its open state, forgets the last search and calls `OnChanged`.

#### TPdfSearchBarModel.HasSearched

```delphi
property HasSearched: Boolean read FHasSearched;
```

[Pdf4D.Viewer.SearchBarModel.pas:50](../../../src/Viewer/Pdf4D.Viewer.SearchBarModel.pas#L50)

True when a search was started and not cleared or forgotten since.

#### TPdfSearchBarModel.OnChanged

```delphi
property OnChanged: TNotifyEvent read FOnChanged write FOnChanged;
```

[Pdf4D.Viewer.SearchBarModel.pas:51](../../../src/Viewer/Pdf4D.Viewer.SearchBarModel.pas#L51)

Called when `ResultText` may have changed: after a search starts or is cleared, on new search results or a new current hit, and on a change of document or of its open state.
