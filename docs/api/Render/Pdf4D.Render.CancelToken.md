# Pdf4D.Render.CancelToken

Source: [src/Render/Pdf4D.Render.CancelToken.pas](../../../src/Render/Pdf4D.Render.CancelToken.pas) · Package: `Pdf4D.Render`

Holds `TPdfCancelToken`, the standard implementation of `IPdfCancelToken`. A user needs it to stop a render from another thread.

## Types

| Type | Kind |
|---|---|
| [TPdfCancelToken](#tpdfcanceltoken) | class |

## TPdfCancelToken

`class` · [Pdf4D.Render.CancelToken.pas:14](../../../src/Render/Pdf4D.Render.CancelToken.pas#L14)

```delphi
TPdfCancelToken = class(TInterfacedObject, IPdfCancelToken)
```

A cancel flag for a render, and the one render object that any thread may use. Create it, pass it in `TPdfRenderParams.Cancel`, and call `Cancel` from any thread; the render then ends between two operators with `TPdfRenderStatus.Cancelled`. It is reference counted.

### Methods

#### TPdfCancelToken.Cancel

```delphi
procedure Cancel;
```

[Pdf4D.Render.CancelToken.pas:20](../../../src/Render/Pdf4D.Render.CancelToken.pas#L20)

Requests the cancel. Thread safe; calling it again changes nothing, and the token cannot be reset.

#### TPdfCancelToken.IsCancelled

```delphi
function IsCancelled: Boolean;
```

[Pdf4D.Render.CancelToken.pas:22](../../../src/Render/Pdf4D.Render.CancelToken.pas#L22)

Returns True once `Cancel` has been called. Thread safe.
