# Pdf4D.Common.Log

Source: [src/Common/Pdf4D.Common.Log.pas](../../../src/Common/Pdf4D.Common.Log.pas) · Package: `Pdf4D`

Holds `TPdfLog`, the object through which the library writes its messages to the `TPdfLogEvent` that a caller sets in `TPdfLoadOptions.OnLog`. An application receives the messages through that callback and only needs this unit to write to the same log.

## Types

| Type | Kind |
|---|---|
| [TPdfLog](#tpdflog) | class |

## TPdfLog

`class` · [Pdf4D.Common.Log.pas:12](../../../src/Common/Pdf4D.Common.Log.pas#L12)

```delphi
TPdfLog = class
```

Passes messages with a level to a `TPdfLogEvent`. A log without a callback drops every message, and an exception raised by the callback is swallowed, so logging never breaks a load or a render. The creator owns the object.

### Constructors

#### TPdfLog.Create

```delphi
constructor Create(const OnLog: TPdfLogEvent);
```

[Pdf4D.Common.Log.pas:23](../../../src/Common/Pdf4D.Common.Log.pas#L23)

Creates a log that writes to `OnLog`. `OnLog` may be nil; the log then drops every message.

### Methods

#### TPdfLog.Debug

```delphi
procedure Debug(const Message: string); overload;
procedure Debug(const Fmt: string; const Args: array of const); overload;
```

[Pdf4D.Common.Log.pas:25](../../../src/Common/Pdf4D.Common.Log.pas#L25), [Pdf4D.Common.Log.pas:26](../../../src/Common/Pdf4D.Common.Log.pas#L26)

Writes a message at level `Debug`. The second overload formats `Fmt` with `Args`; when the format fails, it writes the raw format followed by the arguments.

#### TPdfLog.Info

```delphi
procedure Info(const Message: string); overload;
procedure Info(const Fmt: string; const Args: array of const); overload;
```

[Pdf4D.Common.Log.pas:28](../../../src/Common/Pdf4D.Common.Log.pas#L28), [Pdf4D.Common.Log.pas:29](../../../src/Common/Pdf4D.Common.Log.pas#L29)

Writes a message at level `Info`. The second overload formats `Fmt` with `Args`; when the format fails, it writes the raw format followed by the arguments.

#### TPdfLog.Warning

```delphi
procedure Warning(const Message: string); overload;
procedure Warning(const Fmt: string; const Args: array of const); overload;
```

[Pdf4D.Common.Log.pas:31](../../../src/Common/Pdf4D.Common.Log.pas#L31), [Pdf4D.Common.Log.pas:32](../../../src/Common/Pdf4D.Common.Log.pas#L32)

Writes a message at level `Warning`. The second overload formats `Fmt` with `Args`; when the format fails, it writes the raw format followed by the arguments.

#### TPdfLog.Error

```delphi
procedure Error(const Message: string); overload;
procedure Error(const Fmt: string; const Args: array of const); overload;
```

[Pdf4D.Common.Log.pas:34](../../../src/Common/Pdf4D.Common.Log.pas#L34), [Pdf4D.Common.Log.pas:35](../../../src/Common/Pdf4D.Common.Log.pas#L35)

Writes a message at level `Error`. The second overload formats `Fmt` with `Args`; when the format fails, it writes the raw format followed by the arguments.
