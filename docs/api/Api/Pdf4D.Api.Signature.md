# Pdf4D.Api.Signature

Source: [src/Api/Pdf4D.Api.Signature.pas](../../../src/Api/Pdf4D.Api.Signature.pas) · Package: `Pdf4D`

Holds `TPdfSignature`, the implementation of `IPdfSignature` over the signature model. Library users work with `IPdfSignature` and do not need this unit directly.

## Types

| Type | Kind |
|---|---|
| [TPdfSignature](#tpdfsignature) | class |

## TPdfSignature

`class` · [Pdf4D.Api.Signature.pas:14](../../../src/Api/Pdf4D.Api.Signature.pas#L14)

```delphi
TPdfSignature = class(TInterfacedObject, IPdfSignature)
```

Implements `IPdfSignature` for one signature dictionary. It holds the document handle, which keeps the document alive; the model signature belongs to its field. Every member catches an `EPdfException`, logs it and returns an empty result.

### Constructors

#### TPdfSignature.Create

```delphi
constructor Create(const Handle: IPdfDocumentHandle; const Signature: TPDSignature);
```

[Pdf4D.Api.Signature.pas:24](../../../src/Api/Pdf4D.Api.Signature.pas#L24)

Creates the API object for `Signature` and keeps a reference to `Handle`. The signature belongs to its field, which the handle keeps alive.

### Methods

#### TPdfSignature.Wrap

```delphi
class function Wrap(const Handle: IPdfDocumentHandle; const Signatures: TArray<TPDSignature>): TArray<IPdfSignature>; static;
```

[Pdf4D.Api.Signature.pas:27](../../../src/Api/Pdf4D.Api.Signature.pas#L27)

Returns one `IPdfSignature` for each model signature, in the same order. Returns an empty array when `Signatures` is empty.

#### TPdfSignature.Name

```delphi
function Name: string;
```

[Pdf4D.Api.Signature.pas:29](../../../src/Api/Pdf4D.Api.Signature.pas#L29)

Returns `/Name`, or an empty string when it is missing or cannot be read.

#### TPdfSignature.Reason

```delphi
function Reason: string;
```

[Pdf4D.Api.Signature.pas:30](../../../src/Api/Pdf4D.Api.Signature.pas#L30)

Returns `/Reason`, or an empty string when it is missing or cannot be read.

#### TPdfSignature.Location

```delphi
function Location: string;
```

[Pdf4D.Api.Signature.pas:31](../../../src/Api/Pdf4D.Api.Signature.pas#L31)

Returns `/Location`, or an empty string when it is missing or cannot be read.

#### TPdfSignature.ContactInfo

```delphi
function ContactInfo: string;
```

[Pdf4D.Api.Signature.pas:32](../../../src/Api/Pdf4D.Api.Signature.pas#L32)

Returns `/ContactInfo`, or an empty string when it is missing or cannot be read.

#### TPdfSignature.HasSignDate

```delphi
function HasSignDate: Boolean;
```

[Pdf4D.Api.Signature.pas:33](../../../src/Api/Pdf4D.Api.Signature.pas#L33)

True when `/M` holds a readable date. Reads the date on every call.

#### TPdfSignature.SignDate

```delphi
function SignDate: TDateTime;
```

[Pdf4D.Api.Signature.pas:34](../../../src/Api/Pdf4D.Api.Signature.pas#L34)

Returns the wall clock time of `/M`, or 0 when there is no readable date.

#### TPdfSignature.SignDateOffsetMinutes

```delphi
function SignDateOffsetMinutes: Integer;
```

[Pdf4D.Api.Signature.pas:35](../../../src/Api/Pdf4D.Api.Signature.pas#L35)

Returns the time zone offset of `/M` in minutes east of UTC, or 0 when there is no readable date.

#### TPdfSignature.Filter

```delphi
function Filter: string;
```

[Pdf4D.Api.Signature.pas:36](../../../src/Api/Pdf4D.Api.Signature.pas#L36)

Returns `/Filter`, or an empty string when it is missing or cannot be read.

#### TPdfSignature.SubFilter

```delphi
function SubFilter: string;
```

[Pdf4D.Api.Signature.pas:37](../../../src/Api/Pdf4D.Api.Signature.pas#L37)

Returns `/SubFilter`, or an empty string when it is missing or cannot be read.

#### TPdfSignature.ByteRange

```delphi
function ByteRange: TArray<Int64>;
```

[Pdf4D.Api.Signature.pas:38](../../../src/Api/Pdf4D.Api.Signature.pas#L38)

Returns the values of `/ByteRange`, or an empty array when it is no array or cannot be read. An item that is no number gives -1.

#### TPdfSignature.Contents

```delphi
function Contents: TBytes;
```

[Pdf4D.Api.Signature.pas:39](../../../src/Api/Pdf4D.Api.Signature.pas#L39)

Returns the raw bytes of `/Contents`, or an empty array when it is no string or cannot be read.

#### TPdfSignature.CoversWholeDocument

```delphi
function CoversWholeDocument: Boolean;
```

[Pdf4D.Api.Signature.pas:40](../../../src/Api/Pdf4D.Api.Signature.pas#L40)

True when the two ranges of the byte range cover the source file from offset 0 to its full length except for the hexadecimal string of `/Contents`; see `IPdfSignature.CoversWholeDocument`. It reads the gap between the ranges from the source file, once for each signature dictionary of the document, and leaves the position of the source as it was. An `EPdfException` is logged and gives False.
