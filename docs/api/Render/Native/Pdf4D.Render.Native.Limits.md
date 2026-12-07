# Pdf4D.Render.Native.Limits

Source: [src/Render/Native/Pdf4D.Render.Native.Limits.pas](../../../../src/Render/Native/Pdf4D.Render.Native.Limits.pas) · Package: `Pdf4D.Render.Native`

Holds `TPdfNativeLimits`, the limits of the native render backend. It is declared here so that the device can use it; an application uses the same type through `Pdf4D.Render.Native.Backend`.

## Types

| Type | Kind |
|---|---|
| [TPdfNativeLimits](#tpdfnativelimits) | record |

## TPdfNativeLimits

`record` · [Pdf4D.Render.Native.Limits.pas:12](../../../../src/Render/Native/Pdf4D.Render.Native.Limits.pas#L12)

```delphi
TPdfNativeLimits = record
```

The limits of the native backend, passed to `TPdfNativeBackend.Create`. A path over a limit raises `EPdfLimitExceededException` before it changes a pixel; the renderer logs that and goes on with the next operator. It is a value record.

### Fields

#### TPdfNativeLimits.MaxPathVerbs

```delphi
MaxPathVerbs: Integer;
```

[Pdf4D.Render.Native.Limits.pas:14](../../../../src/Render/Native/Pdf4D.Render.Native.Limits.pas#L14)

The largest number of verbs of one fill, stroke or clip path. A draw above it raises `EPdfLimitExceededException` before it changes a pixel. Default 4,194,304 on 64-bit platforms and 1,048,576 on Win32, because a draw needs about 350 bytes per verb.

#### TPdfNativeLimits.MaxEdgeWork

```delphi
MaxEdgeWork: Int64;
```

[Pdf4D.Render.Native.Limits.pas:18](../../../../src/Render/Native/Pdf4D.Render.Native.Limits.pas#L18)

The work that the scan converter may spend on the edges of one path; a row of an anti-aliased walk is a quarter pixel row. An upper bound is taken before the walk, and a path over it raises `EPdfLimitExceededException` before it changes a pixel; a clip path over it raises at the draw that builds the clip. Default 800,000,000.

### Methods

#### TPdfNativeLimits.Default

```delphi
class function Default: TPdfNativeLimits; static;
```

[Pdf4D.Render.Native.Limits.pas:20](../../../../src/Render/Native/Pdf4D.Render.Native.Limits.pas#L20)

Returns the default limits: `MaxPathVerbs` 4,194,304 (1,048,576 on Win32) and `MaxEdgeWork` 800,000,000.
