# Pdf4D.Viewer.Session

Source: [src/Viewer/Pdf4D.Viewer.Session.pas](../../../src/Viewer/Pdf4D.Viewer.Session.pas) · Package: `Pdf4D.Viewer`

Holds the viewer session: the object that opens one document on its own worker thread and renders, reads and searches it there, delivering the results on the UI thread. Views and the print job use it through `TPdf4DCustomDocument.Session`; most of the other types here are public only because the session holds them.

## Types

| Type | Kind |
|---|---|
| [IPdfViewerRequest](#ipdfviewerrequest) | interface |
| [TPdfOpenResult](#tpdfopenresult) | record |
| [TPdfRenderResult](#tpdfrenderresult) | record |
| [TPdfOpenDoneEvent](#tpdfopendoneevent) | reference |
| [TPdfRenderDoneEvent](#tpdfrenderdoneevent) | reference |
| [TPdfTileDoneEvent](#tpdftiledoneevent) | reference |
| [TPdfPageTextDoneEvent](#tpdfpagetextdoneevent) | reference |
| [TPdfSearchHitsEvent](#tpdfsearchhitsevent) | reference |
| [TPdfSearchDoneEvent](#tpdfsearchdoneevent) | reference |
| [TPdfSessionFatalEvent](#tpdfsessionfatalevent) | reference |
| [IPdfViewerSession](#ipdfviewersession) | interface |
| [TRequestCallbacks](#trequestcallbacks) | record |
| [IPdfRequestState](#ipdfrequeststate) | interface |
| [TPdfViewerRequest](#tpdfviewerrequest) | class |
| [TDocumentEvent](#tdocumentevent) | reference |
| [TDocumentSlot](#tdocumentslot) | class |
| [TSessionEnvironment](#tsessionenvironment) | class |
| [TOpenOutcome](#topenoutcome) | record |
| [TOpenOutcomeProc](#topenoutcomeproc) | reference |
| [TSessionJob](#tsessionjob) | class |
| [TPdfViewerSession](#tpdfviewersession) | class |

## IPdfViewerRequest

`interface` · [Pdf4D.Viewer.Session.pas:28](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L28)

```delphi
IPdfViewerRequest = interface
```

A piece of work that a session started: a render, tiles, a page text or a search. The caller keeps it to cancel the work. Reference counted.

### Methods

#### IPdfViewerRequest.Cancel

```delphi
procedure Cancel;
```

[Pdf4D.Viewer.Session.pas:31](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L31)

Cancels the request; no callback comes after this call. Call it on the UI thread.

#### IPdfViewerRequest.IsDone

```delphi
function IsDone: Boolean;
```

[Pdf4D.Viewer.Session.pas:33](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L33)

Returns True when the request was delivered, failed or was cancelled.

## TPdfOpenResult

`record` · [Pdf4D.Viewer.Session.pas:36](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L36)

```delphi
TPdfOpenResult = record
```

The outcome of a session open, passed to the `OnDone` callback of `Open`.

### Fields

#### TPdfOpenResult.Succeeded

```delphi
Succeeded: Boolean;
```

[Pdf4D.Viewer.Session.pas:37](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L37)

True when the document was opened.

#### TPdfOpenResult.ErrorKind

```delphi
ErrorKind: TPdfOpenErrorKind;
```

[Pdf4D.Viewer.Session.pas:39](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L39)

Why the open failed; meaningful only when `Succeeded` is False.

#### TPdfOpenResult.ErrorMessage

```delphi
ErrorMessage: string;
```

[Pdf4D.Viewer.Session.pas:40](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L40)

The message of the exception that made the open fail; empty on success.

## TPdfRenderResult

`record` · [Pdf4D.Viewer.Session.pas:43](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L43)

```delphi
TPdfRenderResult = record
```

The outcome of a render or of one tile, passed to the render and tile callbacks.

### Fields

#### TPdfRenderResult.Succeeded

```delphi
Succeeded: Boolean;
```

[Pdf4D.Viewer.Session.pas:44](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L44)

True when the render produced a bitmap.

#### TPdfRenderResult.Bitmap

```delphi
Bitmap: TPdfBitmap;
```

[Pdf4D.Viewer.Session.pas:46](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L46)

The rendered pixels: opaque, flattened on white. Owned by the session and valid during the callback only; nil when not `Succeeded`.

#### TPdfRenderResult.ErrorMessage

```delphi
ErrorMessage: string;
```

[Pdf4D.Viewer.Session.pas:47](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L47)

Why the render failed; empty on success.

## TPdfOpenDoneEvent

`reference` · [Pdf4D.Viewer.Session.pas:50](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L50)

```delphi
TPdfOpenDoneEvent = reference to procedure(const Result: TPdfOpenResult);
```

Called on the UI thread when an open finished, with its outcome.

## TPdfRenderDoneEvent

`reference` · [Pdf4D.Viewer.Session.pas:51](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L51)

```delphi
TPdfRenderDoneEvent = reference to procedure(const Result: TPdfRenderResult);
```

Called on the UI thread when a render finished, with its outcome.

## TPdfTileDoneEvent

`reference` · [Pdf4D.Viewer.Session.pas:52](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L52)

```delphi
TPdfTileDoneEvent = reference to procedure(const Tile: TPoint; const Result: TPdfRenderResult);
```

Called on the UI thread for each tile of a tiles request, with the tile's column and row in `Tile` and its outcome.

## TPdfPageTextDoneEvent

`reference` · [Pdf4D.Viewer.Session.pas:54](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L54)

```delphi
TPdfPageTextDoneEvent = reference to procedure(const PageText: IPdfPageText);
```

Called on the UI thread with the text of a page. A failure gives `TPdfPageText.Empty` and a log line, never an exception.

## TPdfSearchHitsEvent

`reference` · [Pdf4D.Viewer.Session.pas:56](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L56)

```delphi
TPdfSearchHitsEvent = reference to procedure(const Hits: TArray<TPdfSearchHit>);
```

Called on the UI thread with the hits of one page, for each page that has hits, in page order.

## TPdfSearchDoneEvent

`reference` · [Pdf4D.Viewer.Session.pas:58](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L58)

```delphi
TPdfSearchDoneEvent = reference to procedure(const Completed: Boolean);
```

Called on the UI thread when a search ends. `Completed` is False when a page failed; there is no call after the request was cancelled.

## TPdfSessionFatalEvent

`reference` · [Pdf4D.Viewer.Session.pas:60](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L60)

```delphi
TPdfSessionFatalEvent = reference to procedure(const Message: string);
```

Called once on the UI thread when a fatal exception (see `TPdfFailure.IsFatal`) stopped the worker of an open document, with the exception message.

## IPdfViewerSession

`interface` · [Pdf4D.Viewer.Session.pas:66](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L66)

```delphi
IPdfViewerSession = interface
```

The work on one document, done by the worker thread of the session. Callbacks run on the UI thread through the dispatcher, never after `Cancel` of their request or after `Close` or destruction of the session. A failed job reports its failure and logs it; after a fatal exception every queued and later request gets its failure, the state becomes `Failed` and the next `Open` starts a new worker.

### Methods

#### IPdfViewerSession.Open

```delphi
procedure Open(const FileName, Password: string; const OnDone: TPdfOpenDoneEvent); overload;
procedure Open(const Data: TBytes; const Password: string; const OnDone: TPdfOpenDoneEvent); overload;
```

[Pdf4D.Viewer.Session.pas:69](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L69), [Pdf4D.Viewer.Session.pas:70](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L70)

Opens a file, or a PDF held in `Data`, with an optional password, and closes a previous document first. Returns at once; `OnDone` always comes unless the session is closed or destroyed first.

#### IPdfViewerSession.Close

```delphi
procedure Close;
```

[Pdf4D.Viewer.Session.pas:72](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L72)

Cancels every request, sets the state to `Closed` and returns at once; the worker releases the document on its own thread.

#### IPdfViewerSession.State

```delphi
function State: TPdfDocumentState;
```

[Pdf4D.Viewer.Session.pas:73](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L73)

Returns the state of the document in the session.

#### IPdfViewerSession.Pages

```delphi
function Pages: TArray<TPdfPageInfo>;
```

[Pdf4D.Viewer.Session.pas:74](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L74)

Returns the crop box, rotation and label of every page. Empty until an open succeeded.

#### IPdfViewerSession.PageCount

```delphi
function PageCount: Integer;
```

[Pdf4D.Viewer.Session.pas:75](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L75)

Returns the number of pages; 0 until an open succeeded.

#### IPdfViewerSession.Outline

```delphi
function Outline: TArray<TPdfOutlineEntry>;
```

[Pdf4D.Viewer.Session.pas:76](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L76)

Returns the outline flattened in pre-order, at most 100000 entries and 64 levels deep. Empty until an open succeeded.

#### IPdfViewerSession.Permissions

```delphi
function Permissions: TPdfViewerPermissions;
```

[Pdf4D.Viewer.Session.pas:77](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L77)

Returns the print and copy permissions of the open document; all False until an open succeeded.

#### IPdfViewerSession.RequestRender

```delphi
function RequestRender(const PageIndex: Integer; const Scale: Single; const ViewRotation: Integer; const Region: TRect; const Priority: TPdfJobPriority; const OnDone: TPdfRenderDoneEvent): IPdfViewerRequest;
```

[Pdf4D.Viewer.Session.pas:79](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L79)

Renders `Region` of a page, given in pixels of the whole page at `Scale` as `TPdfRenderParams.Region`, turned by `ViewRotation` (0, 90, 180 or 270). Raises `EInvalidOpException` when not open, `EArgumentOutOfRangeException` for a page outside the document or a scale that is not above zero, and `EArgumentException` for another rotation.

#### IPdfViewerSession.RequestTiles

```delphi
function RequestTiles(const PageIndex: Integer; const Scale: Single; const ViewRotation: Integer; const Tiles: TArray<TPoint>; const Priority: TPdfJobPriority; const OnTile: TPdfTileDoneEvent): IPdfViewerRequest;
```

[Pdf4D.Viewer.Session.pas:82](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L82)

Renders the bounding region of `Tiles` once, in bands of at most `MaxTileBatchPixels`, and cuts it into tiles of `PdfTileSize`; `OnTile` comes once per tile. An empty `Tiles` returns a request that is done. Raises the same exceptions as `RequestRender`.

#### IPdfViewerSession.RequestPageText

```delphi
function RequestPageText(const PageIndex: Integer; const Priority: TPdfJobPriority; const OnDone: TPdfPageTextDoneEvent): IPdfViewerRequest;
```

[Pdf4D.Viewer.Session.pas:84](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L84)

Reads the text layout and the links of a page. Raises `EInvalidOpException` when not open and `EArgumentOutOfRangeException` for a page outside the document.

#### IPdfViewerSession.Search

```delphi
function Search(const Query: string; const MatchCase: Boolean; const OnHits: TPdfSearchHitsEvent; const OnDone: TPdfSearchDoneEvent): IPdfViewerRequest;
```

[Pdf4D.Viewer.Session.pas:86](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L86)

Searches all pages for `Query`, one page per job so that other work can go in between. `OnHits` comes per page with hits, `OnDone` at the end; a query of only spaces finds nothing. Raises `EInvalidOpException` when the document is not open.

## TRequestCallbacks

`record` · [Pdf4D.Viewer.Session.pas:99](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L99)

```delphi
TRequestCallbacks = record
```

The callbacks of one request, held by `TPdfViewerRequest`. Only the field of the kind of request is set. Internal to the session.

### Fields

#### TRequestCallbacks.OnOpen

```delphi
OnOpen: TPdfOpenDoneEvent;
```

[Pdf4D.Viewer.Session.pas:100](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L100)

The callback of an open request.

#### TRequestCallbacks.OnRender

```delphi
OnRender: TPdfRenderDoneEvent;
```

[Pdf4D.Viewer.Session.pas:101](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L101)

The callback of a render request.

#### TRequestCallbacks.OnTile

```delphi
OnTile: TPdfTileDoneEvent;
```

[Pdf4D.Viewer.Session.pas:102](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L102)

The callback of a tiles request.

#### TRequestCallbacks.OnPageText

```delphi
OnPageText: TPdfPageTextDoneEvent;
```

[Pdf4D.Viewer.Session.pas:103](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L103)

The callback of a page text request.

#### TRequestCallbacks.OnHits

```delphi
OnHits: TPdfSearchHitsEvent;
```

[Pdf4D.Viewer.Session.pas:104](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L104)

The hits callback of a search request.

#### TRequestCallbacks.OnSearchDone

```delphi
OnSearchDone: TPdfSearchDoneEvent;
```

[Pdf4D.Viewer.Session.pas:105](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L105)

The completion callback of a search request.

## IPdfRequestState

`interface` · [Pdf4D.Viewer.Session.pas:110](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L110)

```delphi
IPdfRequestState = interface(IPdfViewerRequest)
```

What the jobs and the delivery procedures of the session need of a request. The callbacks are used and released on the UI thread only, so a closure that captures a reference is never freed by the worker. Internal to the session; reference counted.

### Methods

#### IPdfRequestState.IsCancelled

```delphi
function IsCancelled: Boolean;
```

[Pdf4D.Viewer.Session.pas:113](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L113)

Returns True after `Cancel`. Thread safe.

#### IPdfRequestState.MarkDone

```delphi
procedure MarkDone;
```

[Pdf4D.Viewer.Session.pas:114](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L114)

Marks the request as done, so `IsDone` returns True.

#### IPdfRequestState.Callbacks

```delphi
function Callbacks: TRequestCallbacks;
```

[Pdf4D.Viewer.Session.pas:115](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L115)

Returns a copy of the callbacks of the request.

#### IPdfRequestState.ReleaseCallbacks

```delphi
procedure ReleaseCallbacks;
```

[Pdf4D.Viewer.Session.pas:116](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L116)

Clears the callbacks, which releases what their closures captured. Call it on the UI thread.

#### IPdfRequestState.BindToken

```delphi
procedure BindToken(const Token: TPdfCancelToken);
```

[Pdf4D.Viewer.Session.pas:118](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L118)

Connects the cancel token of the job, so that `Cancel` also cancels the running job. Thread safe; a token that is bound after `Cancel` is cancelled at once.

## TPdfViewerRequest

`class` · [Pdf4D.Viewer.Session.pas:121](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L121)

```delphi
TPdfViewerRequest = class(TInterfacedObject, IPdfViewerRequest, IPdfRequestState)
```

The request object that a session hands out as `IPdfViewerRequest` and uses internally as `IPdfRequestState`. The session creates it; it is reference counted.

### Constructors

#### TPdfViewerRequest.Create

```delphi
constructor Create;
```

[Pdf4D.Viewer.Session.pas:132](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L132)

Creates a request that is neither done nor cancelled and has no callbacks.

### Destructors

#### TPdfViewerRequest.Destroy

```delphi
destructor Destroy; override;
```

[Pdf4D.Viewer.Session.pas:133](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L133)

Frees the lock of the request.

### Methods

#### TPdfViewerRequest.Cancel

```delphi
procedure Cancel;
```

[Pdf4D.Viewer.Session.pas:135](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L135)

Marks the request as cancelled and done, cancels the bound job token and releases the callbacks. Call it on the UI thread.

#### TPdfViewerRequest.IsDone

```delphi
function IsDone: Boolean;
```

[Pdf4D.Viewer.Session.pas:136](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L136)

Returns True when the request was delivered, failed or was cancelled. Thread safe.

#### TPdfViewerRequest.IsCancelled

```delphi
function IsCancelled: Boolean;
```

[Pdf4D.Viewer.Session.pas:137](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L137)

Returns True after `Cancel`. Thread safe.

#### TPdfViewerRequest.MarkDone

```delphi
procedure MarkDone;
```

[Pdf4D.Viewer.Session.pas:138](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L138)

Marks the request as done.

#### TPdfViewerRequest.Callbacks

```delphi
function Callbacks: TRequestCallbacks;
```

[Pdf4D.Viewer.Session.pas:139](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L139)

Returns a copy of the callbacks of the request.

#### TPdfViewerRequest.ReleaseCallbacks

```delphi
procedure ReleaseCallbacks;
```

[Pdf4D.Viewer.Session.pas:140](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L140)

Clears all callbacks of the request.

#### TPdfViewerRequest.BindToken

```delphi
procedure BindToken(const Token: TPdfCancelToken);
```

[Pdf4D.Viewer.Session.pas:141](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L141)

Keeps the cancel token of the job alive and cancels it at once when the request was cancelled already. Thread safe.

### Properties

#### TPdfViewerRequest.OnOpen

```delphi
property OnOpen: TPdfOpenDoneEvent write FCallbacks.OnOpen;
```

[Pdf4D.Viewer.Session.pas:143](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L143)

Sets the callback of an open request. Write only.

#### TPdfViewerRequest.OnRender

```delphi
property OnRender: TPdfRenderDoneEvent write FCallbacks.OnRender;
```

[Pdf4D.Viewer.Session.pas:144](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L144)

Sets the callback of a render request. Write only.

#### TPdfViewerRequest.OnTile

```delphi
property OnTile: TPdfTileDoneEvent write FCallbacks.OnTile;
```

[Pdf4D.Viewer.Session.pas:145](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L145)

Sets the callback of a tiles request. Write only.

#### TPdfViewerRequest.OnPageText

```delphi
property OnPageText: TPdfPageTextDoneEvent write FCallbacks.OnPageText;
```

[Pdf4D.Viewer.Session.pas:146](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L146)

Sets the callback of a page text request. Write only.

#### TPdfViewerRequest.OnHits

```delphi
property OnHits: TPdfSearchHitsEvent write FCallbacks.OnHits;
```

[Pdf4D.Viewer.Session.pas:147](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L147)

Sets the hits callback of a search request. Write only.

#### TPdfViewerRequest.OnSearchDone

```delphi
property OnSearchDone: TPdfSearchDoneEvent write FCallbacks.OnSearchDone;
```

[Pdf4D.Viewer.Session.pas:148](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L148)

Sets the completion callback of a search request. Write only.

## TDocumentEvent

`reference` · [Pdf4D.Viewer.Session.pas:151](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L151)

```delphi
TDocumentEvent = reference to procedure(const IsRelease: Boolean; const ThreadId: TThreadID);
```

Called on the worker thread when the document slot loads a document (`IsRelease` False) or releases it (`IsRelease` True), with the id of that thread.

## TDocumentSlot

`class` · [Pdf4D.Viewer.Session.pas:154](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L154)

```delphi
TDocumentSlot = class
```

Holds the document, its stream and its renderer for a session. Only the worker thread uses it and releases it; the session environment owns it.

### Constructors

#### TDocumentSlot.Create

```delphi
constructor Create(const Backend: IPdfRenderBackend; const OnEvent: TDocumentEvent);
```

[Pdf4D.Viewer.Session.pas:163](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L163)

Creates an empty slot that makes renderers with `Backend` and reports loads and releases to `OnEvent`.

### Destructors

#### TDocumentSlot.Destroy

```delphi
destructor Destroy; override;
```

[Pdf4D.Viewer.Session.pas:164](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L164)

Releases the document, if the worker did not already, and frees the slot.

### Methods

#### TDocumentSlot.LoadFile

```delphi
procedure LoadFile(const FileName: string; const Options: TPdfLoadOptions);
```

[Pdf4D.Viewer.Session.pas:166](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L166)

Loads the document from a file and creates its renderer. Raises what `TPdfDocument.Load` raises.

#### TDocumentSlot.LoadBytes

```delphi
procedure LoadBytes(const Data: TBytes; const Options: TPdfLoadOptions);
```

[Pdf4D.Viewer.Session.pas:167](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L167)

Loads the document from `Data` through a stream that lives as long as the document, and creates its renderer. On failure the stream is freed and the exception is raised again.

#### TDocumentSlot.Release

```delphi
procedure Release;
```

[Pdf4D.Viewer.Session.pas:169](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L169)

Releases the renderer, the document and the stream, in that order. Nothing happens when there is no document.

### Properties

#### TDocumentSlot.Document

```delphi
property Document: IPdfDocument read FDocument;
```

[Pdf4D.Viewer.Session.pas:171](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L171)

The loaded document; nil when none is loaded. Worker thread only.

#### TDocumentSlot.Renderer

```delphi
property Renderer: IPdfRenderer read FRenderer;
```

[Pdf4D.Viewer.Session.pas:172](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L172)

The renderer of the loaded document; nil when none is loaded. Worker thread only.

## TSessionEnvironment

`class` · [Pdf4D.Viewer.Session.pas:175](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L175)

```delphi
TSessionEnvironment = class
```

What the jobs of a session share: the document slot, the dispatcher, the log callback and the worker. The session creates and owns it.

### Constructors

#### TSessionEnvironment.Create

```delphi
constructor Create(const Backend: IPdfRenderBackend; const Dispatcher: IPdfViewerDispatcher; const OnLog: TPdfLogEvent; const OnDocumentEvent: TDocumentEvent);
```

[Pdf4D.Viewer.Session.pas:183](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L183)

Creates the environment and its document slot with the backend, dispatcher, log callback and document event of the session.

### Destructors

#### TSessionEnvironment.Destroy

```delphi
destructor Destroy; override;
```

[Pdf4D.Viewer.Session.pas:185](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L185)

Frees the document slot and the environment.

### Methods

#### TSessionEnvironment.Log

```delphi
procedure Log(const Alive: IPdfLifetimeToken; const Level: TPdfLogLevel; const Message: string);
```

[Pdf4D.Viewer.Session.pas:188](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L188)

Posts a log line from the worker thread to the log callback on the UI thread. The line is dropped when there is no callback or `Alive` is off, before or after posting.

#### TSessionEnvironment.LogCallback

```delphi
function LogCallback(const Alive: IPdfLifetimeToken): TPdfLogEvent;
```

[Pdf4D.Viewer.Session.pas:189](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L189)

Returns a log callback that forwards to `Log` with the given lifetime token, for the load options of a document.

### Properties

#### TSessionEnvironment.Slot

```delphi
property Slot: TDocumentSlot read FSlot;
```

[Pdf4D.Viewer.Session.pas:191](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L191)

The document slot of the session; owned by the environment.

#### TSessionEnvironment.Dispatcher

```delphi
property Dispatcher: IPdfViewerDispatcher read FDispatcher;
```

[Pdf4D.Viewer.Session.pas:192](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L192)

The dispatcher that brings results to the UI thread.

#### TSessionEnvironment.Worker

```delphi
property Worker: TPdfDocumentWorker read FWorker write FWorker;
```

[Pdf4D.Viewer.Session.pas:193](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L193)

The worker thread of the session, which search jobs use to queue the next page. Not owned by the environment.

## TOpenOutcome

`record` · [Pdf4D.Viewer.Session.pas:197](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L197)

```delphi
TOpenOutcome = record
```

What a finished open hands to the session on the UI thread: success or the error, and the pages, outline and permissions of the document.

### Fields

#### TOpenOutcome.Succeeded

```delphi
Succeeded: Boolean;
```

[Pdf4D.Viewer.Session.pas:198](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L198)

True when the document was opened.

#### TOpenOutcome.ErrorKind

```delphi
ErrorKind: TPdfOpenErrorKind;
```

[Pdf4D.Viewer.Session.pas:199](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L199)

Why the open failed; `Other` on success.

#### TOpenOutcome.ErrorMessage

```delphi
ErrorMessage: string;
```

[Pdf4D.Viewer.Session.pas:200](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L200)

The message of the failure; empty on success.

#### TOpenOutcome.Pages

```delphi
Pages: TArray<TPdfPageInfo>;
```

[Pdf4D.Viewer.Session.pas:201](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L201)

The crop box, rotation and label of every page; empty on failure.

#### TOpenOutcome.Outline

```delphi
Outline: TArray<TPdfOutlineEntry>;
```

[Pdf4D.Viewer.Session.pas:202](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L202)

The flattened outline; empty on failure.

#### TOpenOutcome.Permissions

```delphi
Permissions: TPdfViewerPermissions;
```

[Pdf4D.Viewer.Session.pas:203](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L203)

The print and copy permissions of the document; all False on failure.

## TOpenOutcomeProc

`reference` · [Pdf4D.Viewer.Session.pas:206](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L206)

```delphi
TOpenOutcomeProc = reference to procedure(const Outcome: TOpenOutcome);
```

Receives the outcome of an open on the UI thread.

## TSessionJob

`class` · [Pdf4D.Viewer.Session.pas:210](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L210)

```delphi
TSessionJob = class(TPdfWorkerJob)
```

The abstract base of the jobs of a session. It catches what a job raises, logs it and hands the failure to the waiting request, and delivers results to the UI thread only while the request is alive and the session is not closed.

### Constructors

#### TSessionJob.Create

```delphi
constructor Create(const Environment: TSessionEnvironment; const Alive: IPdfLifetimeToken; const Request: IPdfRequestState; const Priority: TPdfJobPriority);
```

[Pdf4D.Viewer.Session.pas:235](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L235)

Creates a job for a request with the given priority, and binds the job's cancel token to the request so that cancelling the request cancels the job.

### Methods

#### TSessionJob.Execute

```delphi
procedure Execute(const Cancel: IPdfCancelToken); override;
```

[Pdf4D.Viewer.Session.pas:237](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L237)

Runs the job on the worker thread. An exception is logged and handed to the request as a failure; a fatal one is raised again so that the worker stops.

#### TSessionJob.Abandon

```delphi
procedure Abandon; override;
```

[Pdf4D.Viewer.Session.pas:239](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L239)

Called when the worker stopped after a fatal error: hands the request a failure that says the worker stopped.

## TPdfViewerSession

`class` · [Pdf4D.Viewer.Session.pas:242](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L242)

```delphi
TPdfViewerSession = class(TInterfacedObject, IPdfViewerSession)
```

The standard `IPdfViewerSession`. It does all its work for the document on its own worker thread and delivers results through the dispatcher. Use it through the interface, which is reference counted. `TPdf4DCustomDocument` creates and owns one.

### Constructors

#### TPdfViewerSession.Create

```delphi
constructor Create(const Backend: IPdfRenderBackend; const Dispatcher: IPdfViewerDispatcher; const OnLog: TPdfLogEvent); overload;
constructor Create(const Backend: IPdfRenderBackend; const Dispatcher: IPdfViewerDispatcher; const OnLog: TPdfLogEvent; const OnFatal: TPdfSessionFatalEvent); overload;
```

[Pdf4D.Viewer.Session.pas:284](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L284), [Pdf4D.Viewer.Session.pas:287](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L287)

Creates a closed session and starts its worker. `OnLog` gets the log lines of the document and of failed jobs on the UI thread; `OnFatal` is called when a fatal exception stopped the worker of an open document, with the state already `Failed`. Raises `EArgumentNilException` when `Backend` or `Dispatcher` is nil.

### Destructors

#### TPdfViewerSession.Destroy

```delphi
destructor Destroy; override;
```

[Pdf4D.Viewer.Session.pas:290](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L290)

Cancels every request and waits for the worker, which releases the document on its own thread. Notes about worker failures go to `OnLog`.

### Methods

#### TPdfViewerSession.Open

```delphi
procedure Open(const FileName, Password: string; const OnDone: TPdfOpenDoneEvent); overload;
procedure Open(const Data: TBytes; const Password: string; const OnDone: TPdfOpenDoneEvent); overload;
```

[Pdf4D.Viewer.Session.pas:292](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L292), [Pdf4D.Viewer.Session.pas:293](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L293)

Opens a file, or a PDF held in `Data`, with an optional password, after cancelling everything of the previous document. A worker that a fatal exception stopped is replaced first. Returns at once; `OnDone` comes on the UI thread unless the session is closed or destroyed first.

#### TPdfViewerSession.Close

```delphi
procedure Close;
```

[Pdf4D.Viewer.Session.pas:294](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L294)

Cancels every request, forgets the pages, outline and permissions, and sets the state to `Closed`. Returns at once; a release job frees the document on the worker thread.

#### TPdfViewerSession.State

```delphi
function State: TPdfDocumentState;
```

[Pdf4D.Viewer.Session.pas:295](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L295)

Returns the state of the document in the session.

#### TPdfViewerSession.Pages

```delphi
function Pages: TArray<TPdfPageInfo>;
```

[Pdf4D.Viewer.Session.pas:296](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L296)

Returns the crop box, rotation and label of every page; empty unless an open succeeded.

#### TPdfViewerSession.PageCount

```delphi
function PageCount: Integer;
```

[Pdf4D.Viewer.Session.pas:297](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L297)

Returns the number of pages; 0 unless an open succeeded.

#### TPdfViewerSession.Outline

```delphi
function Outline: TArray<TPdfOutlineEntry>;
```

[Pdf4D.Viewer.Session.pas:298](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L298)

Returns the outline flattened in pre-order; empty unless an open succeeded.

#### TPdfViewerSession.Permissions

```delphi
function Permissions: TPdfViewerPermissions;
```

[Pdf4D.Viewer.Session.pas:299](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L299)

Returns the print and copy permissions of the open document; all False unless an open succeeded.

#### TPdfViewerSession.RequestRender

```delphi
function RequestRender(const PageIndex: Integer; const Scale: Single; const ViewRotation: Integer; const Region: TRect; const Priority: TPdfJobPriority; const OnDone: TPdfRenderDoneEvent): IPdfViewerRequest;
```

[Pdf4D.Viewer.Session.pas:300](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L300)

Queues a render of `Region` of a page at `Scale` and `ViewRotation`. Raises `EInvalidOpException` when not open, `EArgumentOutOfRangeException` for a page outside the document or a scale that is not a finite number above zero, and `EArgumentException` for a rotation other than 0, 90, 180 or 270.

#### TPdfViewerSession.RequestTiles

```delphi
function RequestTiles(const PageIndex: Integer; const Scale: Single; const ViewRotation: Integer; const Tiles: TArray<TPoint>; const Priority: TPdfJobPriority; const OnTile: TPdfTileDoneEvent): IPdfViewerRequest;
```

[Pdf4D.Viewer.Session.pas:302](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L302)

Queues one job that renders `Tiles` row by row in bands of at most `MaxTileBatchPixels` and delivers each tile; a tile outside the page fails on its own. An empty `Tiles` returns a request that is done. Raises like `RequestRender`.

#### TPdfViewerSession.RequestPageText

```delphi
function RequestPageText(const PageIndex: Integer; const Priority: TPdfJobPriority; const OnDone: TPdfPageTextDoneEvent): IPdfViewerRequest;
```

[Pdf4D.Viewer.Session.pas:304](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L304)

Queues a job that reads the text and links of a page. Raises `EInvalidOpException` when not open and `EArgumentOutOfRangeException` for a page outside the document.

#### TPdfViewerSession.Search

```delphi
function Search(const Query: string; const MatchCase: Boolean; const OnHits: TPdfSearchHitsEvent; const OnDone: TPdfSearchDoneEvent): IPdfViewerRequest;
```

[Pdf4D.Viewer.Session.pas:306](../../../src/Viewer/Pdf4D.Viewer.Session.pas#L306)

Queues a search that runs one page per job with priority `Search`, so other work goes in between. A page that fails is logged and skipped, and the search then ends with `Completed` False; a query of only spaces completes at once without hits. Raises `EInvalidOpException` when not open.
