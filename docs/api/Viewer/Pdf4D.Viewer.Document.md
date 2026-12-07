# Pdf4D.Viewer.Document

Source: [src/Viewer/Pdf4D.Viewer.Document.pas](../../../src/Viewer/Pdf4D.Viewer.Document.pas) · Package: `Pdf4D.Viewer`

Holds the framework-independent viewer document and the link through which views follow it. The VCL and FMX document components descend from `TPdf4DCustomDocument`; a user needs this unit to open, close and search a document from code and to react to its changes.

## Types

| Type | Kind |
|---|---|
| [TPdfDocumentChangeEvent](#tpdfdocumentchangeevent) | procedural |
| [TPdfDocumentLink](#tpdfdocumentlink) | class |
| [TPdf4DCustomDocument](#tpdf4dcustomdocument) | class |

## TPdfDocumentChangeEvent

`procedural` · [Pdf4D.Viewer.Document.pas:24](../../../src/Viewer/Pdf4D.Viewer.Document.pas#L24)

```delphi
TPdfDocumentChangeEvent = procedure(const Change: TPdfDocumentChange) of object;
```

The handler that a `TPdfDocumentLink` calls with each change of its document. Runs on the UI thread.

## TPdfDocumentLink

`class` · [Pdf4D.Viewer.Document.pas:30](../../../src/Viewer/Pdf4D.Viewer.Document.pas#L30)

```delphi
TPdfDocumentLink = class
```

What a view holds to follow a document, like a `TDataLink`: the document tells every registered link what changed. The view owns the link; freeing it unregisters it, and a document that is freed first lets go of its links.

### Constructors

#### TPdfDocumentLink.Create

```delphi
constructor Create(const OnChange: TPdfDocumentChangeEvent);
```

[Pdf4D.Viewer.Document.pas:39](../../../src/Viewer/Pdf4D.Viewer.Document.pas#L39)

Creates a link that calls `OnChange` for every change of its document. The link follows no document until `Document` is set.

### Destructors

#### TPdfDocumentLink.Destroy

```delphi
destructor Destroy; override;
```

[Pdf4D.Viewer.Document.pas:41](../../../src/Viewer/Pdf4D.Viewer.Document.pas#L41)

Unregisters the link from its document, if it has one, and frees it.

### Properties

#### TPdfDocumentLink.Document

```delphi
property Document: TPdf4DCustomDocument read FDocument write SetDocument;
```

[Pdf4D.Viewer.Document.pas:44](../../../src/Viewer/Pdf4D.Viewer.Document.pas#L44)

The document that the link follows; nil for none. Setting it unregisters from the old document and registers with the new one. A document that is freed sets it to nil.

## TPdf4DCustomDocument

`class` · [Pdf4D.Viewer.Document.pas:49](../../../src/Viewer/Pdf4D.Viewer.Document.pas#L49)

```delphi
TPdf4DCustomDocument = class(TComponent)
```

The document that the views show, without a framework: it opens, closes and searches, and tells its links what changes. All its methods belong to the UI thread; the work on the document itself is done by the worker of its session. The VCL and FMX document components descend from it.

### Constructors

#### TPdf4DCustomDocument.Create

```delphi
constructor Create(Owner: TComponent); override;
```

[Pdf4D.Viewer.Document.pas:126](../../../src/Viewer/Pdf4D.Viewer.Document.pas#L126)

Creates a closed document with a `TPdfQueueDispatcher`, an empty overlay list, a page text cache of `DefaultPageTextCacheCount` pages and a search limit of `DefaultMaxSearchHits`.

### Destructors

#### TPdf4DCustomDocument.Destroy

```delphi
destructor Destroy; override;
```

[Pdf4D.Viewer.Document.pas:127](../../../src/Viewer/Pdf4D.Viewer.Document.pas#L127)

Closes the document without calling `OnOpened`, `OnOpenError`, `OnClosed` or `OnLog`, detaches its links and frees it. Releasing the session waits for its worker thread.

### Methods

#### TPdf4DCustomDocument.Open

```delphi
procedure Open; overload;
procedure Open(const Stream: TStream); overload;
```

[Pdf4D.Viewer.Document.pas:132](../../../src/Viewer/Pdf4D.Viewer.Document.pas#L132), [Pdf4D.Viewer.Document.pas:134](../../../src/Viewer/Pdf4D.Viewer.Document.pas#L134)

Opens `FileName`, or the bytes of `Stream` from its position to its end; the stream is not used afterwards and nil raises `EArgumentNilException`. Closes the open document first and returns at once: the worker loads the document, then the state becomes `Open` and `OnOpened` is called. A failure is not raised: the state becomes `Failed`, the links get `OpenFailed` and `OnOpenError` is called. Does nothing at design time.

#### TPdf4DCustomDocument.CanReopen

```delphi
function CanReopen: Boolean;
```

[Pdf4D.Viewer.Document.pas:136](../../../src/Viewer/Pdf4D.Viewer.Document.pas#L136)

Returns True when there is a file to open again, that is when `FileName` is not empty. A document from a stream is gone once it is closed or has failed.

#### TPdf4DCustomDocument.Reopen

```delphi
procedure Reopen(const Password: string);
```

[Pdf4D.Viewer.Document.pas:138](../../../src/Viewer/Pdf4D.Viewer.Document.pas#L138)

Opens the file again with another password, as the password prompt does. Raises `EInvalidOpException` when `CanReopen` is False.

#### TPdf4DCustomDocument.Close

```delphi
procedure Close;
```

[Pdf4D.Viewer.Document.pas:139](../../../src/Viewer/Pdf4D.Viewer.Document.pas#L139)

Stops the search, closes the document in the session and clears the current page, the page text cache, the search results and the overlays. Tells the links `Closed` and calls `OnClosed`; does nothing when the document is closed already.

#### TPdf4DCustomDocument.Log

```delphi
procedure Log(const Level: TPdfLogLevel; const Message: string);
```

[Pdf4D.Viewer.Document.pas:141](../../../src/Viewer/Pdf4D.Viewer.Document.pas#L141)

Passes a log line to `OnLog`. The views of the document log through it, as they have no log of their own.

#### TPdf4DCustomDocument.State

```delphi
function State: TPdfDocumentState;
```

[Pdf4D.Viewer.Document.pas:142](../../../src/Viewer/Pdf4D.Viewer.Document.pas#L142)

Returns whether the document is closed, opening, open or failed.

#### TPdf4DCustomDocument.Session

```delphi
function Session: IPdfViewerSession;
```

[Pdf4D.Viewer.Document.pas:144](../../../src/Viewer/Pdf4D.Viewer.Document.pas#L144)

Returns the session that does the work on the document, for views that render or read text. Nil while the state is `Closed`.

#### TPdf4DCustomDocument.PageCount

```delphi
function PageCount: Integer;
```

[Pdf4D.Viewer.Document.pas:145](../../../src/Viewer/Pdf4D.Viewer.Document.pas#L145)

Returns the number of pages; 0 unless the state is `Open`.

#### TPdf4DCustomDocument.Pages

```delphi
function Pages: TArray<TPdfPageInfo>;
```

[Pdf4D.Viewer.Document.pas:146](../../../src/Viewer/Pdf4D.Viewer.Document.pas#L146)

Returns the crop box, rotation and label of every page. Empty unless the state is `Open`.

#### TPdf4DCustomDocument.Outline

```delphi
function Outline: TArray<TPdfOutlineEntry>;
```

[Pdf4D.Viewer.Document.pas:147](../../../src/Viewer/Pdf4D.Viewer.Document.pas#L147)

Returns the outline (bookmarks) flattened in pre-order. Empty unless the state is `Open` or when the document has no outline.

#### TPdf4DCustomDocument.CanPrint

```delphi
function CanPrint: Boolean;
```

[Pdf4D.Viewer.Document.pas:149](../../../src/Viewer/Pdf4D.Viewer.Document.pas#L149)

Returns True when the document is open and either `IgnorePermissions` is set or the document allows printing.

#### TPdf4DCustomDocument.CanCopy

```delphi
function CanCopy: Boolean;
```

[Pdf4D.Viewer.Document.pas:150](../../../src/Viewer/Pdf4D.Viewer.Document.pas#L150)

Returns True when the document is open and either `IgnorePermissions` is set or the document allows content extraction.

#### TPdf4DCustomDocument.TryGetPageText

```delphi
function TryGetPageText(const PageIndex: Integer; out PageText: IPdfPageText): Boolean;
```

[Pdf4D.Viewer.Document.pas:152](../../../src/Viewer/Pdf4D.Viewer.Document.pas#L152)

Looks up the text of a page in the page text cache. Returns False when the page is not cached; it does not start any work.

#### TPdf4DCustomDocument.RequestPageText

```delphi
function RequestPageText(const PageIndex: Integer; const Priority: TPdfJobPriority; const OnDone: TPdfPageTextDoneEvent): IPdfViewerRequest;
```

[Pdf4D.Viewer.Document.pas:154](../../../src/Viewer/Pdf4D.Viewer.Document.pas#L154)

Asks the session for the text of a page and adds the result to the page text cache before it calls `OnDone`, which may be nil. Raises `EInvalidOpException` when the document is not open. Returns the request, which can be cancelled.

#### TPdf4DCustomDocument.Search

```delphi
procedure Search(const Query: string; const MatchCase: Boolean);
```

[Pdf4D.Viewer.Document.pas:156](../../../src/Viewer/Pdf4D.Viewer.Document.pas#L156)

Starts a search for `Query` on all pages and replaces the previous search; an empty `Query` only clears the results. Hits arrive page by page; the first hit becomes the current hit and its page the current page. Raises `EInvalidOpException` for a non-empty query while the document is not open.

#### TPdf4DCustomDocument.CancelSearch

```delphi
procedure CancelSearch;
```

[Pdf4D.Viewer.Document.pas:158](../../../src/Viewer/Pdf4D.Viewer.Document.pas#L158)

Stops a running search and keeps the hits found so far. Does nothing when no search runs.

#### TPdf4DCustomDocument.IsSearching

```delphi
function IsSearching: Boolean;
```

[Pdf4D.Viewer.Document.pas:159](../../../src/Viewer/Pdf4D.Viewer.Document.pas#L159)

Returns True while a search runs.

#### TPdf4DCustomDocument.SearchHits

```delphi
function SearchHits: TArray<TPdfSearchHit>;
```

[Pdf4D.Viewer.Document.pas:161](../../../src/Viewer/Pdf4D.Viewer.Document.pas#L161)

Returns a copy of all hits, for a caller that wants them all. A view asks for `SearchHitCount` and `SearchHitsOnPage` instead.

#### TPdf4DCustomDocument.SearchHitCount

```delphi
function SearchHitCount: Integer;
```

[Pdf4D.Viewer.Document.pas:162](../../../src/Viewer/Pdf4D.Viewer.Document.pas#L162)

Returns the number of hits found so far.

#### TPdf4DCustomDocument.IsSearchCapped

```delphi
function IsSearchCapped: Boolean;
```

[Pdf4D.Viewer.Document.pas:164](../../../src/Viewer/Pdf4D.Viewer.Document.pas#L164)

Returns True when the search stopped at `MaxSearchHits` with hits left over, so the count is a lower bound. Reset by the next search and on close.

#### TPdf4DCustomDocument.SearchHitsOnPage

```delphi
function SearchHitsOnPage(const PageIndex: Integer): TArray<TPdfSearchHit>;
```

[Pdf4D.Viewer.Document.pas:166](../../../src/Viewer/Pdf4D.Viewer.Document.pas#L166)

Returns a copy of the hits on one page, in the order they were found. Empty for a page without hits.

#### TPdf4DCustomDocument.CurrentSearchHitOnPage

```delphi
function CurrentSearchHitOnPage(const PageIndex: Integer): Integer;
```

[Pdf4D.Viewer.Document.pas:168](../../../src/Viewer/Pdf4D.Viewer.Document.pas#L168)

Returns the position of the current hit among `SearchHitsOnPage(PageIndex)`. Returns -1 when the current hit is not on that page or there is none.

#### TPdf4DCustomDocument.TryGetCurrentSearchHit

```delphi
function TryGetCurrentSearchHit(out Index: Integer; out Hit: TPdfSearchHit): Boolean;
```

[Pdf4D.Viewer.Document.pas:169](../../../src/Viewer/Pdf4D.Viewer.Document.pas#L169)

Returns the index in `SearchHits` and the hit that is current. Returns False, with `Index` -1 and an empty hit, when there is none.

#### TPdf4DCustomDocument.NextSearchHit

```delphi
procedure NextSearchHit;
```

[Pdf4D.Viewer.Document.pas:171](../../../src/Viewer/Pdf4D.Viewer.Document.pas#L171)

Makes the next hit current, wrapping around to the first, and sets `CurrentPage` to its page. Does nothing without hits.

#### TPdf4DCustomDocument.PriorSearchHit

```delphi
procedure PriorSearchHit;
```

[Pdf4D.Viewer.Document.pas:172](../../../src/Viewer/Pdf4D.Viewer.Document.pas#L172)

Makes the previous hit current, wrapping around to the last, and sets `CurrentPage` to its page. Does nothing without hits.

#### TPdf4DCustomDocument.RegisterLink

```delphi
procedure RegisterLink(const Link: TPdfDocumentLink);
```

[Pdf4D.Viewer.Document.pas:173](../../../src/Viewer/Pdf4D.Viewer.Document.pas#L173)

Adds a link that hears the changes of the document; a link that is registered already is not added twice. Normally called by setting `TPdfDocumentLink.Document`.

#### TPdf4DCustomDocument.UnregisterLink

```delphi
procedure UnregisterLink(const Link: TPdfDocumentLink);
```

[Pdf4D.Viewer.Document.pas:174](../../../src/Viewer/Pdf4D.Viewer.Document.pas#L174)

Removes a link, which then hears no more changes. Normally called by setting `TPdfDocumentLink.Document` to another document or nil.

### Properties

#### TPdf4DCustomDocument.FileName

```delphi
property FileName: string read FFileName write FFileName;
```

[Pdf4D.Viewer.Document.pas:181](../../../src/Viewer/Pdf4D.Viewer.Document.pas#L181)

The file that `Open` opens; empty for a document from a stream.

#### TPdf4DCustomDocument.CurrentPage

```delphi
property CurrentPage: Integer read FCurrentPage write SetCurrentPage;
```

[Pdf4D.Viewer.Document.pas:183](../../../src/Viewer/Pdf4D.Viewer.Document.pas#L183)

The 0-based current page, clamped to the pages; 0 while closed. Setting it to another page tells the links `CurrentPage`.

#### TPdf4DCustomDocument.Overlays

```delphi
property Overlays: TPdfOverlayList read FOverlays;
```

[Pdf4D.Viewer.Document.pas:185](../../../src/Viewer/Pdf4D.Viewer.Document.pas#L185)

The overlays that the views paint on the pages. Owned by the document and cleared on `Close`; overlays can be added only while the document is open.

#### TPdf4DCustomDocument.OpenErrorKind

```delphi
property OpenErrorKind: TPdfOpenErrorKind read FOpenErrorKind;
```

[Pdf4D.Viewer.Document.pas:187](../../../src/Viewer/Pdf4D.Viewer.Document.pas#L187)

Why the last open failed. Valid while the state is `Failed`, and set already when the links hear `OpenFailed`.

#### TPdf4DCustomDocument.MaxSearchHits

```delphi
property MaxSearchHits: Integer read FMaxSearchHits write SetMaxSearchHits;
```

[Pdf4D.Viewer.Document.pas:190](../../../src/Viewer/Pdf4D.Viewer.Document.pas#L190)

The most hits a search keeps; `DefaultMaxSearchHits` by default and never below 0. A search that finds more stops, logs a warning and sets `IsSearchCapped`; 0 means no hits at all, not no limit.

#### TPdf4DCustomDocument.RenderBackend

```delphi
property RenderBackend: IPdfRenderBackend read FRenderBackend write FRenderBackend;
```

[Pdf4D.Viewer.Document.pas:191](../../../src/Viewer/Pdf4D.Viewer.Document.pas#L191)

The render backend for the next open. When nil, `Open` uses the `Backend` component, or else the default backend of `TPdfViewerDefaults`.

#### TPdf4DCustomDocument.Dispatcher

```delphi
property Dispatcher: IPdfViewerDispatcher read FDispatcher write SetDispatcher;
```

[Pdf4D.Viewer.Document.pas:193](../../../src/Viewer/Pdf4D.Viewer.Document.pas#L193)

The dispatcher that brings the results of the worker to the UI thread; a `TPdfQueueDispatcher` by default, and setting nil restores one. Set it before `Open`.
