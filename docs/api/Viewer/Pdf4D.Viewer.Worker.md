# Pdf4D.Viewer.Worker

Source: [src/Viewer/Pdf4D.Viewer.Worker.pas](../../../src/Viewer/Pdf4D.Viewer.Worker.pas) · Package: `Pdf4D.Viewer`

Holds the worker thread that runs all the work on one viewer document, and the base class of its jobs. The viewer session uses it internally; a user of the components normally does not touch it.

## Types

| Type | Kind |
|---|---|
| [TPdfWorkerReportKind](#tpdfworkerreportkind) | enum |
| [TPdfWorkerReportEvent](#tpdfworkerreportevent) | reference |
| [TPdfWorkerJob](#tpdfworkerjob) | class |
| [TPdfDocumentWorker](#tpdfdocumentworker) | class |

## TPdfWorkerReportKind

`enum` · [Pdf4D.Viewer.Worker.pas:21](../../../src/Viewer/Pdf4D.Viewer.Worker.pas#L21)

```delphi
TPdfWorkerReportKind = (JobFatal, AbandonFailed, EndProcedureFailed);
```

What a worker tells its owner, on the worker thread, about something it cannot handle itself. `JobFatal`: a job raised a fatal exception and the worker is now failed; `AbandonFailed`: a job's `Abandon` raised; `EndProcedureFailed`: the end procedure raised.

## TPdfWorkerReportEvent

`reference` · [Pdf4D.Viewer.Worker.pas:24](../../../src/Viewer/Pdf4D.Viewer.Worker.pas#L24)

```delphi
TPdfWorkerReportEvent = reference to procedure(const Kind: TPdfWorkerReportKind; const Message: string);
```

The report callback of a worker, called on the worker thread with the kind and the exception message.

## TPdfWorkerJob

`class` · [Pdf4D.Viewer.Worker.pas:27](../../../src/Viewer/Pdf4D.Viewer.Worker.pas#L27)

```delphi
TPdfWorkerJob = class abstract
```

One unit of work for the worker thread, with a priority and its own cancel token. Descendants implement `Execute`. The worker owns a queued job and frees it after it ran or when the worker stops.

### Constructors

#### TPdfWorkerJob.Create

```delphi
constructor Create(const Priority: TPdfJobPriority);
```

[Pdf4D.Viewer.Worker.pas:34](../../../src/Viewer/Pdf4D.Viewer.Worker.pas#L34)

Creates a job with the given priority and a new cancel token.

### Methods

#### TPdfWorkerJob.Execute

```delphi
procedure Execute(const Cancel: IPdfCancelToken); virtual; abstract;
```

[Pdf4D.Viewer.Worker.pas:37](../../../src/Viewer/Pdf4D.Viewer.Worker.pas#L37)

Does the work of the job on the worker thread. `Cancel` is the job's own token; a job that is cancelled before it starts is not executed.

#### TPdfWorkerJob.Abandon

```delphi
procedure Abandon; virtual;
```

[Pdf4D.Viewer.Worker.pas:40](../../../src/Viewer/Pdf4D.Viewer.Worker.pas#L40)

Runs on the worker thread instead of `Execute` when the worker is in its failed state, to tell whoever waits for the result that it will not come. The base version does nothing.

### Properties

#### TPdfWorkerJob.Priority

```delphi
property Priority: TPdfJobPriority read FPriority;
```

[Pdf4D.Viewer.Worker.pas:42](../../../src/Viewer/Pdf4D.Viewer.Worker.pas#L42)

The priority of the job; the worker runs the most urgent job first.

#### TPdfWorkerJob.Cancel

```delphi
property Cancel: TPdfCancelToken read FCancel;
```

[Pdf4D.Viewer.Worker.pas:44](../../../src/Viewer/Pdf4D.Viewer.Worker.pas#L44)

The cancel token of the job, owned by the job. Thread safe.

## TPdfDocumentWorker

`class` · [Pdf4D.Viewer.Worker.pas:50](../../../src/Viewer/Pdf4D.Viewer.Worker.pas#L50)

```delphi
TPdfDocumentWorker = class(TThread)
```

The one thread of a document. Jobs run one at a time, the most urgent first and first in first out within one priority. An exception in a job is swallowed, except a fatal one (see `TPdfFailure.IsFatal`): that is reported and puts the worker in a failed state, in which every queued and later job goes to `Abandon` instead of `Execute`.

### Constructors

#### TPdfDocumentWorker.Create

```delphi
constructor Create; overload;
constructor Create(const OnEnd: TProc); overload;
constructor Create(const OnEnd: TProc; const OnReport: TPdfWorkerReportEvent); overload;
```

[Pdf4D.Viewer.Worker.pas:78](../../../src/Viewer/Pdf4D.Viewer.Worker.pas#L78), [Pdf4D.Viewer.Worker.pas:81](../../../src/Viewer/Pdf4D.Viewer.Worker.pas#L81), [Pdf4D.Viewer.Worker.pas:84](../../../src/Viewer/Pdf4D.Viewer.Worker.pas#L84)

Creates and starts the worker thread. `OnEnd` runs on the worker thread when it ends, also after a fatal failure, so the owner can release the document there; `OnReport` gets fatal job exceptions and exceptions of `Abandon` or `OnEnd`, on the worker thread. Both may be nil.

### Destructors

#### TPdfDocumentWorker.Destroy

```delphi
destructor Destroy; override;
```

[Pdf4D.Viewer.Worker.pas:85](../../../src/Viewer/Pdf4D.Viewer.Worker.pas#L85)

Stops the worker, waits for the thread and frees the jobs that did not start.

### Methods

#### TPdfDocumentWorker.Enqueue

```delphi
procedure Enqueue(const Job: TPdfWorkerJob);
```

[Pdf4D.Viewer.Worker.pas:88](../../../src/Viewer/Pdf4D.Viewer.Worker.pas#L88)

Takes ownership of `Job` and queues it; may be called from any thread. After `Stop` the job is freed unexecuted.

#### TPdfDocumentWorker.CancelAll

```delphi
procedure CancelAll;
```

[Pdf4D.Viewer.Worker.pas:90](../../../src/Viewer/Pdf4D.Viewer.Worker.pas#L90)

Cancels the token of the running job and of every queued job. Cancelled jobs that have not started are skipped.

#### TPdfDocumentWorker.Stop

```delphi
procedure Stop;
```

[Pdf4D.Viewer.Worker.pas:92](../../../src/Viewer/Pdf4D.Viewer.Worker.pas#L92)

Cancels all jobs, ends the thread and waits for it; jobs that have not started are freed unexecuted. Raises `EInvalidOpException` when called on the worker thread itself.

#### TPdfDocumentWorker.IsFailed

```delphi
function IsFailed: Boolean;
```

[Pdf4D.Viewer.Worker.pas:94](../../../src/Viewer/Pdf4D.Viewer.Worker.pas#L94)

Returns True after a fatal exception in a job. Thread safe. An exception that `OnReport` raised ends the thread and stays in `FatalException`.
