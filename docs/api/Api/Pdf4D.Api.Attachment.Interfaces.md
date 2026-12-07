# Pdf4D.Api.Attachment.Interfaces

Source: [src/Api/Pdf4D.Api.Attachment.Interfaces.pas](../../../src/Api/Pdf4D.Api.Attachment.Interfaces.pas) · Package: `Pdf4D`

Declares `IPdfAttachment`, the public view of a file embedded in a PDF document. Use it when you read the attachments of a document through `IPdfDocument.Attachments`.

## Types

| Type | Kind |
|---|---|
| [IPdfAttachment](#ipdfattachment) | interface |

## IPdfAttachment

`interface` · [Pdf4D.Api.Attachment.Interfaces.pas:12](../../../src/Api/Pdf4D.Api.Attachment.Interfaces.pas#L12)

```delphi
IPdfAttachment = interface
```

A file embedded in the document, from the `/EmbeddedFiles` name tree. The document creates it; the interface is reference counted and keeps its document alive while you hold it.

### Methods

#### IPdfAttachment.FileName

```delphi
function FileName: string;
```

[Pdf4D.Api.Attachment.Interfaces.pas:15](../../../src/Api/Pdf4D.Api.Attachment.Interfaces.pas#L15)

Returns the file name from the file specification: the first string of `/UF`, `/DOS`, `/Mac`, `/Unix` and `/F`. When the specification has none, returns the key of the entry in the name tree.

#### IPdfAttachment.Description

```delphi
function Description: string;
```

[Pdf4D.Api.Attachment.Interfaces.pas:16](../../../src/Api/Pdf4D.Api.Attachment.Interfaces.pas#L16)

Returns the `/Desc` text of the file specification. Returns an empty string when the specification has no description.

#### IPdfAttachment.TryGetSize

```delphi
function TryGetSize(out Size: Int64): Boolean;
```

[Pdf4D.Api.Attachment.Interfaces.pas:18](../../../src/Api/Pdf4D.Api.Attachment.Interfaces.pas#L18)

Gets the size in bytes that the document states in `/Params /Size` of the embedded stream. Returns False when the document states no size or the file has no stream; the actual stream length is not used.

#### IPdfAttachment.Data

```delphi
function Data: TBytes;
```

[Pdf4D.Api.Attachment.Interfaces.pas:20](../../../src/Api/Pdf4D.Api.Attachment.Interfaces.pas#L20)

Returns the content of the file, decoded through the filters of its stream. Raises an `EPdfException` descendant when the file has no stream, cannot be decoded, or exceeds the decoded stream limit of the document.
