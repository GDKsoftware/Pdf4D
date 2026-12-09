# Pdf4D.Api.Document

Source: [src/Api/Pdf4D.Api.Document.pas](../../../src/Api/Pdf4D.Api.Document.pas) · Package: `Pdf4D`

Holds `TPdfDocument`, the entry point of the library: its `Load` functions open a PDF and return an `IPdfDocument`. Every program that reads a document uses this unit.

## Types

| Type | Kind |
|---|---|
| [TPdfDocument](#tpdfdocument) | class |

## TPdfDocument

`class` · [Pdf4D.Api.Document.pas:28](../../../src/Api/Pdf4D.Api.Document.pas#L28)

```delphi
TPdfDocument = class(TInterfacedObject, IPdfDocument, IPdfDocumentModel)
```

Implements `IPdfDocument` and `IPdfDocumentModel`. Create one only through `Load`; the result is reference counted and shares a document handle with every page, bookmark, field, signature and attachment it gives out.

### Methods

#### TPdfDocument.Load

```delphi
class function Load(const FileName: string): IPdfDocument; overload; static;
class function Load(const FileName: string; const Options: TPdfLoadOptions): IPdfDocument; overload; static;
class function Load(const Stream: TStream; const Options: TPdfLoadOptions): IPdfDocument; overload; static;
```

[Pdf4D.Api.Document.pas:40](../../../src/Api/Pdf4D.Api.Document.pas#L40), [Pdf4D.Api.Document.pas:41](../../../src/Api/Pdf4D.Api.Document.pas#L41), [Pdf4D.Api.Document.pas:44](../../../src/Api/Pdf4D.Api.Document.pas#L44)

Loads a document from a file or a stream, with `TPdfLoadOptions.Default` when no options are given. A limit of 0 in the options takes its default (`TPdfLoadOptions.WithDefaultLimits`). A file is opened for reading (others may read it too) and stays open until the last interface of the document is released; a file that cannot be opened raises `EPdfFileException`. A stream stays the property of the caller and must outlive the document; a nil stream raises `EArgumentNilException`.

#### TPdfDocument.PageCount

```delphi
function PageCount: Integer;
```

[Pdf4D.Api.Document.pas:46](../../../src/Api/Pdf4D.Api.Document.pas#L46)

Returns the number of pages in the page tree.

#### TPdfDocument.Pages

```delphi
function Pages: TArray<IPdfPage>;
```

[Pdf4D.Api.Document.pas:47](../../../src/Api/Pdf4D.Api.Document.pas#L47)

Returns a new `IPdfPage` for every page in the order of the page tree. Returns an empty array for a document without pages.

#### TPdfDocument.Page

```delphi
function Page(const Index: Integer): IPdfPage;
```

[Pdf4D.Api.Document.pas:48](../../../src/Api/Pdf4D.Api.Document.pas#L48)

Returns the page at the 0-based `Index`. Raises `EArgumentOutOfRangeException` when `Index` is outside `0..PageCount - 1`.

#### TPdfDocument.Version

```delphi
function Version: Single;
```

[Pdf4D.Api.Document.pas:49](../../../src/Api/Pdf4D.Api.Document.pas#L49)

Returns the version of the file header, or the `/Version` of the catalog when that is higher and the header says 1.4 or higher.

#### TPdfDocument.IsEncrypted

```delphi
function IsEncrypted: Boolean;
```

[Pdf4D.Api.Document.pas:50](../../../src/Api/Pdf4D.Api.Document.pas#L50)

True when the document has an encryption dictionary.

#### TPdfDocument.Permissions

```delphi
function Permissions: IPdfPermissions;
```

[Pdf4D.Api.Document.pas:51](../../../src/Api/Pdf4D.Api.Document.pas#L51)

Returns a new read-only copy of the access permissions of the current user. It stays valid after the document is released.

#### TPdfDocument.Info

```delphi
function Info: IPdfDocumentInfo;
```

[Pdf4D.Api.Document.pas:52](../../../src/Api/Pdf4D.Api.Document.pas#L52)

Returns a new `IPdfDocumentInfo` over the `/Info` dictionary. It holds the document handle, so it keeps the document alive.

#### TPdfDocument.XmpMetadata

```delphi
function XmpMetadata: TBytes;
```

[Pdf4D.Api.Document.pas:53](../../../src/Api/Pdf4D.Api.Document.pas#L53)

Returns the decoded XMP metadata stream of the catalog, or an empty array when there is none. Raises `EPdfLimitExceededException` for a stream over 2 GB and `EPdfParseException` when an input failure occurs while decoding.

#### TPdfDocument.Outline

```delphi
function Outline: TArray<IPdfOutlineItem>;
```

[Pdf4D.Api.Document.pas:54](../../../src/Api/Pdf4D.Api.Document.pas#L54)

Returns the top-level bookmarks of the outline, or an empty array when the catalog has no outline.

#### TPdfDocument.HasOutline

```delphi
function HasOutline: Boolean;
```

[Pdf4D.Api.Document.pas:55](../../../src/Api/Pdf4D.Api.Document.pas#L55)

True when the catalog has an outline with at least one child.

#### TPdfDocument.Fields

```delphi
function Fields: TArray<IPdfField>;
```

[Pdf4D.Api.Document.pas:56](../../../src/Api/Pdf4D.Api.Document.pas#L56)

Returns the top-level fields of the AcroForm, or an empty array when there is no form. An `EPdfException` while listing the fields is written to the log of the document and gives an empty array.

#### TPdfDocument.HasFields

```delphi
function HasFields: Boolean;
```

[Pdf4D.Api.Document.pas:57](../../../src/Api/Pdf4D.Api.Document.pas#L57)

True when the AcroForm has at least one field. An `EPdfException` while listing the fields is written to the log and gives False.

#### TPdfDocument.Attachments

```delphi
function Attachments: TArray<IPdfAttachment>;
```

[Pdf4D.Api.Document.pas:58](../../../src/Api/Pdf4D.Api.Document.pas#L58)

Returns the entries of the `/EmbeddedFiles` name tree as `IPdfAttachment` objects. Raises `EPdfParseException` when the tree has a bad key or value.

#### TPdfDocument.HasAttachments

```delphi
function HasAttachments: Boolean;
```

[Pdf4D.Api.Document.pas:59](../../../src/Api/Pdf4D.Api.Document.pas#L59)

True when the `/EmbeddedFiles` name tree has at least one entry. Raises like `Attachments` when the tree is broken.

#### TPdfDocument.Signatures

```delphi
function Signatures: TArray<IPdfSignature>;
```

[Pdf4D.Api.Document.pas:60](../../../src/Api/Pdf4D.Api.Document.pas#L60)

Returns the signature dictionaries of the signature fields, in field tree order. An `EPdfException` while reading the field tree is written to the log and gives an empty array.

#### TPdfDocument.HasSignature

```delphi
function HasSignature: Boolean;
```

[Pdf4D.Api.Document.pas:61](../../../src/Api/Pdf4D.Api.Document.pas#L61)

True when a signature field has a signature dictionary; stops at the first one. An `EPdfException` while reading the field tree is written to the log and gives False.

#### TPdfDocument.CosDocument

```delphi
function CosDocument: TCosDocument;
```

[Pdf4D.Api.Document.pas:62](../../../src/Api/Pdf4D.Api.Document.pas#L62)

Returns the COS document of the inner layer. The document owns it; it is valid only while an interface of this document is alive.

#### TPdfDocument.ExtractText

```delphi
function ExtractText: string; overload;
function ExtractText(const Options: TPdfTextOptions): string; overload;
```

[Pdf4D.Api.Document.pas:63](../../../src/Api/Pdf4D.Api.Document.pas#L63), [Pdf4D.Api.Document.pas:64](../../../src/Api/Pdf4D.Api.Document.pas#L64)

Returns the text of the selected pages, using `TPdfTextOptions.Default` when no options are given. Writes through `WriteText` into a string writer and raises the same exceptions.

#### TPdfDocument.WriteText

```delphi
procedure WriteText(const Writer: TTextWriter; const Options: TPdfTextOptions);
```

[Pdf4D.Api.Document.pas:65](../../../src/Api/Pdf4D.Api.Document.pas#L65)

Writes the extracted text to `Writer`. Raises `EArgumentNilException` for a nil `Writer`; an exception of `Writer` is re-raised as it was, and input failures such as `EOutOfMemory` become `EPdfParseException`.

#### TPdfDocument.ExtractTextWithPositions

```delphi
function ExtractTextWithPositions: IPdfPositionedText; overload;
function ExtractTextWithPositions(const Options: TPdfTextOptions): IPdfPositionedText; overload;
```

[Pdf4D.Api.Document.pas:66](../../../src/Api/Pdf4D.Api.Document.pas#L66), [Pdf4D.Api.Document.pas:67](../../../src/Api/Pdf4D.Api.Document.pas#L67)

Returns the text with the place of every character as an `IPdfPositionedText`, using `TPdfTextOptions.Default` when no options are given. Raises like `ExtractText`.

#### TPdfDocument.ModelDocument

```delphi
function ModelDocument: TPDDocument;
```

[Pdf4D.Api.Document.pas:71](../../../src/Api/Pdf4D.Api.Document.pas#L71)

Returns the document of the model layer, for code that needs more than the interfaces give. The handle owns it; it is valid as long as this document is.

#### TPdfDocument.ExtractPositioned

```delphi
function ExtractPositioned(const Options: TPdfTextOptions): TPdfPositionedText;
```

[Pdf4D.Api.Document.pas:72](../../../src/Api/Pdf4D.Api.Document.pas#L72)

Returns the positioned text object of the text layer for the pages that `Options` selects. The caller owns the result and must free it.
