# Pdf4D.Api.GuardedWriter

Source: [src/Api/Pdf4D.Api.GuardedWriter.pas](../../../src/Api/Pdf4D.Api.GuardedWriter.pas) · Package: `Pdf4D`

Holds the writer wrapper that the text extraction uses to protect itself from a failing destination writer. It is internal; library users do not need it.

## Types

| Type | Kind |
|---|---|
| [EPdfWriterAborted](#epdfwriteraborted) | exception |
| [TPdfGuardedWriter](#tpdfguardedwriter) | class |

## EPdfWriterAborted

`exception` · [Pdf4D.Api.GuardedWriter.pas:13](../../../src/Api/Pdf4D.Api.GuardedWriter.pas#L13)

```delphi
EPdfWriterAborted = class(Exception);
```

Raised inside the text extraction to stop it after the destination writer failed. It does not reach the caller of `WriteText`, who gets the exception of the writer instead.

## TPdfGuardedWriter

`class` · [Pdf4D.Api.GuardedWriter.pas:19](../../../src/Api/Pdf4D.Api.GuardedWriter.pas#L19)

```delphi
TPdfGuardedWriter = class(TStringWriter)
```

Forwards the text of the extraction to the writer of the caller. When that writer raises, it keeps the exception and stops the extraction with `EPdfWriterAborted`, so the caller can re-raise the original after clean-up. Only `Write(string)`, `Write(Char)` and the `WriteLine` overloads are forwarded; other overloads write into an unused buffer.

### Constructors

#### TPdfGuardedWriter.Create

```delphi
constructor Create(const Destination: TTextWriter);
```

[Pdf4D.Api.GuardedWriter.pas:29](../../../src/Api/Pdf4D.Api.GuardedWriter.pas#L29)

Creates the wrapper around `Destination`. The destination is not owned.

### Destructors

#### TPdfGuardedWriter.Destroy

```delphi
destructor Destroy; override;
```

[Pdf4D.Api.GuardedWriter.pas:30](../../../src/Api/Pdf4D.Api.GuardedWriter.pas#L30)

Frees a kept exception of the destination that nobody took, then the writer.

### Methods

#### TPdfGuardedWriter.Write

```delphi
procedure Write(const Value: string); override;
procedure Write(Value: Char); override;
```

[Pdf4D.Api.GuardedWriter.pas:32](../../../src/Api/Pdf4D.Api.GuardedWriter.pas#L32), [Pdf4D.Api.GuardedWriter.pas:33](../../../src/Api/Pdf4D.Api.GuardedWriter.pas#L33)

Writes `Value` to the destination. When the destination raises, keeps that exception and raises `EPdfWriterAborted`.

#### TPdfGuardedWriter.WriteLine

```delphi
procedure WriteLine; override;
procedure WriteLine(const Value: string); override;
procedure WriteLine(Value: Char); override;
```

[Pdf4D.Api.GuardedWriter.pas:34](../../../src/Api/Pdf4D.Api.GuardedWriter.pas#L34), [Pdf4D.Api.GuardedWriter.pas:35](../../../src/Api/Pdf4D.Api.GuardedWriter.pas#L35), [Pdf4D.Api.GuardedWriter.pas:36](../../../src/Api/Pdf4D.Api.GuardedWriter.pas#L36)

Writes a line break, or `Value` and a line break, to the destination. When the destination raises, keeps that exception and raises `EPdfWriterAborted`.

#### TPdfGuardedWriter.HasFailure

```delphi
function HasFailure: Boolean;
```

[Pdf4D.Api.GuardedWriter.pas:38](../../../src/Api/Pdf4D.Api.GuardedWriter.pas#L38)

True when the destination raised and its exception is kept.

#### TPdfGuardedWriter.TakeFailure

```delphi
function TakeFailure: TObject;
```

[Pdf4D.Api.GuardedWriter.pas:40](../../../src/Api/Pdf4D.Api.GuardedWriter.pas#L40)

Returns the kept exception of the destination and gives up ownership of it; returns nil when there is none. The caller raises it, which hands it over to the exception handling.
