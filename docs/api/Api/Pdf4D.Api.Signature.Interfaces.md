# Pdf4D.Api.Signature.Interfaces

Source: [src/Api/Pdf4D.Api.Signature.Interfaces.pas](../../../src/Api/Pdf4D.Api.Signature.Interfaces.pas) · Package: `Pdf4D`

Declares `IPdfSignature`, the signature dictionary of a signed signature field. Use it to list who signed a document and which bytes a signature covers; it does not verify signatures.

## Types

| Type | Kind |
|---|---|
| [IPdfSignature](#ipdfsignature) | interface |

## IPdfSignature

`interface` · [Pdf4D.Api.Signature.Interfaces.pas:16](../../../src/Api/Pdf4D.Api.Signature.Interfaces.pas#L16)

```delphi
IPdfSignature = interface
```

The signature dictionary (`/V`) of a signed signature field, read as the file holds it like PDFBox's `PDSignature`. The interface is reference counted and keeps its document alive. Nothing is verified; broken data gives an empty result and the problem goes to the log.

### Methods

#### IPdfSignature.Name

```delphi
function Name: string;
```

[Pdf4D.Api.Signature.Interfaces.pas:20](../../../src/Api/Pdf4D.Api.Signature.Interfaces.pas#L20)

Returns the name of the signer (`/Name`). Returns an empty string when the entry is missing.

#### IPdfSignature.Reason

```delphi
function Reason: string;
```

[Pdf4D.Api.Signature.Interfaces.pas:21](../../../src/Api/Pdf4D.Api.Signature.Interfaces.pas#L21)

Returns the reason for signing (`/Reason`). Returns an empty string when the entry is missing.

#### IPdfSignature.Location

```delphi
function Location: string;
```

[Pdf4D.Api.Signature.Interfaces.pas:22](../../../src/Api/Pdf4D.Api.Signature.Interfaces.pas#L22)

Returns the place of signing (`/Location`). Returns an empty string when the entry is missing.

#### IPdfSignature.ContactInfo

```delphi
function ContactInfo: string;
```

[Pdf4D.Api.Signature.Interfaces.pas:23](../../../src/Api/Pdf4D.Api.Signature.Interfaces.pas#L23)

Returns the contact information of the signer (`/ContactInfo`). Returns an empty string when the entry is missing.

#### IPdfSignature.HasSignDate

```delphi
function HasSignDate: Boolean;
```

[Pdf4D.Api.Signature.Interfaces.pas:25](../../../src/Api/Pdf4D.Api.Signature.Interfaces.pas#L25)

True when `/M` holds a date, read like the dates of the document information.

#### IPdfSignature.SignDate

```delphi
function SignDate: TDateTime;
```

[Pdf4D.Api.Signature.Interfaces.pas:27](../../../src/Api/Pdf4D.Api.Signature.Interfaces.pas#L27)

Returns the wall clock time of `/M`, without its time zone. Returns 0 when `HasSignDate` is False.

#### IPdfSignature.SignDateOffsetMinutes

```delphi
function SignDateOffsetMinutes: Integer;
```

[Pdf4D.Api.Signature.Interfaces.pas:29](../../../src/Api/Pdf4D.Api.Signature.Interfaces.pas#L29)

Returns the time zone offset of `/M` in minutes east of UTC (+01:00 is 60); `SignDate` minus the offset is UTC. Returns 0 when there is no sign date.

#### IPdfSignature.Filter

```delphi
function Filter: string;
```

[Pdf4D.Api.Signature.Interfaces.pas:31](../../../src/Api/Pdf4D.Api.Signature.Interfaces.pas#L31)

Returns the name of the preferred signature handler (`/Filter`), for example `Adobe.PPKLite`. Returns an empty string when the entry is missing.

#### IPdfSignature.SubFilter

```delphi
function SubFilter: string;
```

[Pdf4D.Api.Signature.Interfaces.pas:32](../../../src/Api/Pdf4D.Api.Signature.Interfaces.pas#L32)

Returns the encoding of the signature value (`/SubFilter`), for example `adbe.pkcs7.detached`. Returns an empty string when the entry is missing.

#### IPdfSignature.ByteRange

```delphi
function ByteRange: TArray<Int64>;
```

[Pdf4D.Api.Signature.Interfaces.pas:35](../../../src/Api/Pdf4D.Api.Signature.Interfaces.pas#L35)

Returns the pairs of offset and length of the signed bytes of the file, flattened. Returns an empty array when `/ByteRange` is no array; an item that is no number gives -1.

#### IPdfSignature.Contents

```delphi
function Contents: TBytes;
```

[Pdf4D.Api.Signature.Interfaces.pas:38](../../../src/Api/Pdf4D.Api.Signature.Interfaces.pas#L38)

Returns the bytes of `/Contents` as the file holds them, usually a DER-encoded PKCS#7 object padded with zeros. They are never decrypted, because encryption does not apply to them. Returns an empty array when `/Contents` is no string.

#### IPdfSignature.CoversWholeDocument

```delphi
function CoversWholeDocument: Boolean;
```

[Pdf4D.Api.Signature.Interfaces.pas:45](../../../src/Api/Pdf4D.Api.Signature.Interfaces.pas#L45)

True when the signed bytes are the whole file except the signature value itself: `ByteRange` has exactly two ranges, the first starts at offset 0, the second ends at the end of the file, and the gap between them is one hexadecimal string and nothing else (a `<`, hexadecimal digits and white space, a `>`) whose bytes are the bytes of `Contents`. False after a later incremental update, for a missing or malformed `ByteRange`, for more than two ranges, for a gap that holds anything else and for a `/Contents` that is written as a literal string. The string in the gap is compared with `Contents` by its bytes. The signature itself is not verified: True says which bytes a verifier has to hash, not that the hash is right.
