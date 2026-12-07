# Pdf4D.Viewer.Dispatcher

Source: [src/Viewer/Pdf4D.Viewer.Dispatcher.pas](../../../src/Viewer/Pdf4D.Viewer.Dispatcher.pas) · Package: `Pdf4D.Viewer`

Holds the interface through which the viewer gets results from its worker thread back to the UI thread, and the default implementation. A user needs it only to replace the dispatcher, for instance in tests or in a host with its own message loop.

## Types

| Type | Kind |
|---|---|
| [IPdfViewerDispatcher](#ipdfviewerdispatcher) | interface |
| [TPdfQueueDispatcher](#tpdfqueuedispatcher) | class |

## IPdfViewerDispatcher

`interface` · [Pdf4D.Viewer.Dispatcher.pas:13](../../../src/Viewer/Pdf4D.Viewer.Dispatcher.pas#L13)

```delphi
IPdfViewerDispatcher = interface
```

Moves work to the UI thread. The session posts every callback and log line through it; `TPdf4DCustomDocument.Dispatcher` sets the one a document uses. Reference counted.

### Methods

#### IPdfViewerDispatcher.Post

```delphi
procedure Post(const Proc: TProc);
```

[Pdf4D.Viewer.Dispatcher.pas:16](../../../src/Viewer/Pdf4D.Viewer.Dispatcher.pas#L16)

Runs `Proc` later on the UI thread, in posting order. May be called from any thread.

## TPdfQueueDispatcher

`class` · [Pdf4D.Viewer.Dispatcher.pas:20](../../../src/Viewer/Pdf4D.Viewer.Dispatcher.pas#L20)

```delphi
TPdfQueueDispatcher = class(TInterfacedObject, IPdfViewerDispatcher)
```

The default dispatcher: the procedures run on the main thread when it processes its queue. A document creates one when no other dispatcher is set.

### Methods

#### TPdfQueueDispatcher.Post

```delphi
procedure Post(const Proc: TProc);
```

[Pdf4D.Viewer.Dispatcher.pas:22](../../../src/Viewer/Pdf4D.Viewer.Dispatcher.pas#L22)

Queues `Proc` to the main thread with `TThread.ForceQueue` and returns at once, also when called on the main thread.
