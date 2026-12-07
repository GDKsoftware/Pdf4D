# Pdf4D.Api.Attachment

Source: [src/Api/Pdf4D.Api.Attachment.pas](../../../src/Api/Pdf4D.Api.Attachment.pas) · Package: `Pdf4D`

Holds `TPdfAttachment`, the implementation of `IPdfAttachment` over the embedded file model. Library users work with `IPdfAttachment` and do not need this unit directly.

## Types

| Type | Kind |
|---|---|
| [TPdfAttachment](#tpdfattachment) | class |

## TPdfAttachment

`class` · [Pdf4D.Api.Attachment.pas:14](../../../src/Api/Pdf4D.Api.Attachment.pas#L14)

```delphi
TPdfAttachment = class(TInterfacedObject, IPdfAttachment)
```

Implements `IPdfAttachment` for one entry of the `/EmbeddedFiles` name tree. It holds the document handle, which keeps the document alive, and does not own the model object it wraps.

### Constructors

#### TPdfAttachment.Create

```delphi
constructor Create(const Handle: IPdfDocumentHandle; const EmbeddedFile: TPDEmbeddedFile);
```

[Pdf4D.Api.Attachment.pas:20](../../../src/Api/Pdf4D.Api.Attachment.pas#L20)

Creates an attachment for `EmbeddedFile` and keeps a reference to `Handle`. The model object stays owned by the document.

### Methods

#### TPdfAttachment.Wrap

```delphi
class function Wrap(const Handle: IPdfDocumentHandle; const Files: TArray<TPDEmbeddedFile>): TArray<IPdfAttachment>; static;
```

[Pdf4D.Api.Attachment.pas:23](../../../src/Api/Pdf4D.Api.Attachment.pas#L23)

Returns one `IPdfAttachment` for each embedded file of the model, in the same order. Returns an empty array when `Files` is empty.

#### TPdfAttachment.FileName

```delphi
function FileName: string;
```

[Pdf4D.Api.Attachment.pas:25](../../../src/Api/Pdf4D.Api.Attachment.pas#L25)

Returns the file name of the specification, or the key in the name tree when it states none. See `IPdfAttachment.FileName`.

#### TPdfAttachment.Description

```delphi
function Description: string;
```

[Pdf4D.Api.Attachment.pas:26](../../../src/Api/Pdf4D.Api.Attachment.pas#L26)

Returns the `/Desc` text of the file specification, or an empty string when there is none.

#### TPdfAttachment.TryGetSize

```delphi
function TryGetSize(out Size: Int64): Boolean;
```

[Pdf4D.Api.Attachment.pas:27](../../../src/Api/Pdf4D.Api.Attachment.pas#L27)

Gets the size in bytes stated in `/Params /Size` of the embedded stream. Returns False when no size is stated or there is no stream.

#### TPdfAttachment.Data

```delphi
function Data: TBytes;
```

[Pdf4D.Api.Attachment.pas:28](../../../src/Api/Pdf4D.Api.Attachment.pas#L28)

Returns the decoded content of the file. Passes on `EPdfException` descendants and converts input failures such as `EOutOfMemory` or `EStreamError` into `EPdfParseException`; other exceptions propagate unchanged.
