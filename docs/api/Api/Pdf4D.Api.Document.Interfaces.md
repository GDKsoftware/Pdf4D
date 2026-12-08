# Pdf4D.Api.Document.Interfaces

Source: [src/Api/Pdf4D.Api.Document.Interfaces.pas](../../../src/Api/Pdf4D.Api.Document.Interfaces.pas) · Package: `Pdf4D`

Declares the main interfaces of the library: `IPdfDocument`, its metadata `IPdfDocumentInfo` and its `IPdfPermissions`. Every program that reads a PDF works with these; `TPdfDocument.Load` returns the `IPdfDocument`.

## Types

| Type | Kind |
|---|---|
| [IPdfPermissions](#ipdfpermissions) | interface |
| [IPdfDocumentInfo](#ipdfdocumentinfo) | interface |
| [IPdfDocument](#ipdfdocument) | interface |

## IPdfPermissions

`interface` · [Pdf4D.Api.Document.Interfaces.pas:22](../../../src/Api/Pdf4D.Api.Document.Interfaces.pas#L22)

```delphi
IPdfPermissions = interface
```

What the current user may do with the document: a read-only copy of the permission bits of the encryption dictionary. A document without encryption gives all permissions. The copy does not depend on the document and stays valid after the document is released.

### Methods

#### IPdfPermissions.CanPrint

```delphi
function CanPrint: Boolean;
```

[Pdf4D.Api.Document.Interfaces.pas:25](../../../src/Api/Pdf4D.Api.Document.Interfaces.pas#L25)

True when bit 3 of `/P` is set: the user may print the document. Full-quality printing also needs `CanPrintFaithful`.

#### IPdfPermissions.CanModify

```delphi
function CanModify: Boolean;
```

[Pdf4D.Api.Document.Interfaces.pas:26](../../../src/Api/Pdf4D.Api.Document.Interfaces.pas#L26)

True when bit 4 of `/P` is set: the user may modify the content of the document.

#### IPdfPermissions.CanExtractContent

```delphi
function CanExtractContent: Boolean;
```

[Pdf4D.Api.Document.Interfaces.pas:28](../../../src/Api/Pdf4D.Api.Document.Interfaces.pas#L28)

True when bit 5 of `/P` is set: the user may copy or extract text and graphics. Text extraction in `IPdfDocument` does not check this bit; respecting it is up to the caller.

#### IPdfPermissions.CanModifyAnnotations

```delphi
function CanModifyAnnotations: Boolean;
```

[Pdf4D.Api.Document.Interfaces.pas:29](../../../src/Api/Pdf4D.Api.Document.Interfaces.pas#L29)

True when bit 6 of `/P` is set: the user may add or modify annotations and fill in form fields.

#### IPdfPermissions.CanFillInForm

```delphi
function CanFillInForm: Boolean;
```

[Pdf4D.Api.Document.Interfaces.pas:30](../../../src/Api/Pdf4D.Api.Document.Interfaces.pas#L30)

True when bit 9 of `/P` is set: the user may fill in existing form fields, including signature fields.

#### IPdfPermissions.CanExtractForAccessibility

```delphi
function CanExtractForAccessibility: Boolean;
```

[Pdf4D.Api.Document.Interfaces.pas:31](../../../src/Api/Pdf4D.Api.Document.Interfaces.pas#L31)

True when bit 10 of `/P` is set: the user may extract text and graphics for accessibility purposes.

#### IPdfPermissions.CanAssembleDocument

```delphi
function CanAssembleDocument: Boolean;
```

[Pdf4D.Api.Document.Interfaces.pas:32](../../../src/Api/Pdf4D.Api.Document.Interfaces.pas#L32)

True when bit 11 of `/P` is set: the user may assemble the document (insert, rotate or delete pages, create bookmarks).

#### IPdfPermissions.CanPrintFaithful

```delphi
function CanPrintFaithful: Boolean;
```

[Pdf4D.Api.Document.Interfaces.pas:33](../../../src/Api/Pdf4D.Api.Document.Interfaces.pas#L33)

True when bit 12 of `/P` is set: the user may print the document at full quality.

#### IPdfPermissions.IsOwnerPermission

```delphi
function IsOwnerPermission: Boolean;
```

[Pdf4D.Api.Document.Interfaces.pas:34](../../../src/Api/Pdf4D.Api.Document.Interfaces.pas#L34)

True when all eight `Can*` permissions are granted, as for a document without encryption.

#### IPdfPermissions.Bits

```delphi
function Bits: Integer;
```

[Pdf4D.Api.Document.Interfaces.pas:36](../../../src/Api/Pdf4D.Api.Document.Interfaces.pas#L36)

Returns the permission bits as the `/P` entry of the encryption dictionary holds them, as a signed 32-bit value.

## IPdfDocumentInfo

`interface` · [Pdf4D.Api.Document.Interfaces.pas:40](../../../src/Api/Pdf4D.Api.Document.Interfaces.pas#L40)

```delphi
IPdfDocumentInfo = interface
```

The document information dictionary (`/Info`) of the trailer. Get it from `IPdfDocument.Info`; the interface is reference counted and keeps its document alive. A document without `/Info` gives empty values.

### Methods

#### IPdfDocumentInfo.Title

```delphi
function Title: string;
```

[Pdf4D.Api.Document.Interfaces.pas:43](../../../src/Api/Pdf4D.Api.Document.Interfaces.pas#L43)

Returns the `/Title` entry. Returns an empty string when the entry is missing or is no string.

#### IPdfDocumentInfo.Author

```delphi
function Author: string;
```

[Pdf4D.Api.Document.Interfaces.pas:44](../../../src/Api/Pdf4D.Api.Document.Interfaces.pas#L44)

Returns the `/Author` entry. Returns an empty string when the entry is missing or is no string.

#### IPdfDocumentInfo.Subject

```delphi
function Subject: string;
```

[Pdf4D.Api.Document.Interfaces.pas:45](../../../src/Api/Pdf4D.Api.Document.Interfaces.pas#L45)

Returns the `/Subject` entry. Returns an empty string when the entry is missing or is no string.

#### IPdfDocumentInfo.Keywords

```delphi
function Keywords: string;
```

[Pdf4D.Api.Document.Interfaces.pas:46](../../../src/Api/Pdf4D.Api.Document.Interfaces.pas#L46)

Returns the `/Keywords` entry as one string. Returns an empty string when the entry is missing or is no string.

#### IPdfDocumentInfo.Creator

```delphi
function Creator: string;
```

[Pdf4D.Api.Document.Interfaces.pas:47](../../../src/Api/Pdf4D.Api.Document.Interfaces.pas#L47)

Returns the `/Creator` entry, the application that created the original document. Returns an empty string when the entry is missing or is no string.

#### IPdfDocumentInfo.Producer

```delphi
function Producer: string;
```

[Pdf4D.Api.Document.Interfaces.pas:48](../../../src/Api/Pdf4D.Api.Document.Interfaces.pas#L48)

Returns the `/Producer` entry, the application that converted the document to PDF. Returns an empty string when the entry is missing or is no string.

#### IPdfDocumentInfo.TryGetCreationDate

```delphi
function TryGetCreationDate(out Value: TDateTime): Boolean; overload;
function TryGetCreationDate(out Value: TDateTime; out OffsetMinutes: Integer): Boolean; overload;
```

[Pdf4D.Api.Document.Interfaces.pas:50](../../../src/Api/Pdf4D.Api.Document.Interfaces.pas#L50), [Pdf4D.Api.Document.Interfaces.pas:54](../../../src/Api/Pdf4D.Api.Document.Interfaces.pas#L54)

Gets the `/CreationDate` entry as the wall clock time of the date. The overload with `OffsetMinutes` also gives the time zone offset in minutes east of UTC (+01:00 is 60), so that `Value` minus the offset is UTC. Returns False when the entry is missing or is no date.

#### IPdfDocumentInfo.TryGetModificationDate

```delphi
function TryGetModificationDate(out Value: TDateTime): Boolean; overload;
function TryGetModificationDate(out Value: TDateTime; out OffsetMinutes: Integer): Boolean; overload;
```

[Pdf4D.Api.Document.Interfaces.pas:51](../../../src/Api/Pdf4D.Api.Document.Interfaces.pas#L51), [Pdf4D.Api.Document.Interfaces.pas:55](../../../src/Api/Pdf4D.Api.Document.Interfaces.pas#L55)

Gets the `/ModDate` entry as the wall clock time of the date. The overload with `OffsetMinutes` also gives the time zone offset in minutes east of UTC, so that `Value` minus the offset is UTC. Returns False when the entry is missing or is no date.

#### IPdfDocumentInfo.Keys

```delphi
function Keys: TArray<string>;
```

[Pdf4D.Api.Document.Interfaces.pas:57](../../../src/Api/Pdf4D.Api.Document.Interfaces.pas#L57)

Returns all keys of the `/Info` dictionary in the order of the file, without the leading slash. PDFBox sorts these keys; sort the result to get the same order.

#### IPdfDocumentInfo.TryGetValue

```delphi
function TryGetValue(const Key: string; out Value: string): Boolean;
```

[Pdf4D.Api.Document.Interfaces.pas:58](../../../src/Api/Pdf4D.Api.Document.Interfaces.pas#L58)

Gets the string stored under `Key`, for any key including custom ones. Returns False when there is no string under the key, which tells a missing entry apart from an empty one.

## IPdfDocument

`interface` · [Pdf4D.Api.Document.Interfaces.pas:67](../../../src/Api/Pdf4D.Api.Document.Interfaces.pas#L67)

```delphi
IPdfDocument = interface
```

A loaded PDF document, returned by `TPdfDocument.Load`. It is reference counted and lives as long as any interface that came from it, such as a page, bookmark, field, signature or attachment. Input problems raise `EPdfException` descendants; invalid arguments raise `EArgument*` exceptions.

### Methods

#### IPdfDocument.PageCount

```delphi
function PageCount: Integer;
```

[Pdf4D.Api.Document.Interfaces.pas:70](../../../src/Api/Pdf4D.Api.Document.Interfaces.pas#L70)

Returns the number of pages in the page tree.

#### IPdfDocument.Pages

```delphi
function Pages: TArray<IPdfPage>;
```

[Pdf4D.Api.Document.Interfaces.pas:71](../../../src/Api/Pdf4D.Api.Document.Interfaces.pas#L71)

Returns a new `IPdfPage` for every page, in the order of the page tree. Returns an empty array for a document without pages.

#### IPdfDocument.Page

```delphi
function Page(const Index: Integer): IPdfPage;
```

[Pdf4D.Api.Document.Interfaces.pas:73](../../../src/Api/Pdf4D.Api.Document.Interfaces.pas#L73)

Returns the page at the 0-based `Index`. Raises `EArgumentOutOfRangeException` when `Index` is outside `0..PageCount - 1`.

#### IPdfDocument.Version

```delphi
function Version: Single;
```

[Pdf4D.Api.Document.Interfaces.pas:75](../../../src/Api/Pdf4D.Api.Document.Interfaces.pas#L75)

Returns the PDF version, such as 1.7. It is the version of the file header, or the `/Version` of the catalog when that is higher; the catalog is only consulted when the header says 1.4 or higher.

#### IPdfDocument.IsEncrypted

```delphi
function IsEncrypted: Boolean;
```

[Pdf4D.Api.Document.Interfaces.pas:76](../../../src/Api/Pdf4D.Api.Document.Interfaces.pas#L76)

True when the document has an encryption dictionary. The password for an encrypted document is given in `TPdfLoadOptions.Password`.

#### IPdfDocument.Permissions

```delphi
function Permissions: IPdfPermissions;
```

[Pdf4D.Api.Document.Interfaces.pas:77](../../../src/Api/Pdf4D.Api.Document.Interfaces.pas#L77)

Returns a new copy of the permissions of the current user. A document without encryption gives all permissions.

#### IPdfDocument.Info

```delphi
function Info: IPdfDocumentInfo;
```

[Pdf4D.Api.Document.Interfaces.pas:79](../../../src/Api/Pdf4D.Api.Document.Interfaces.pas#L79)

Returns the document information dictionary as an `IPdfDocumentInfo`. A document without `/Info` gives an object whose entries are all empty.

#### IPdfDocument.XmpMetadata

```delphi
function XmpMetadata: TBytes;
```

[Pdf4D.Api.Document.Interfaces.pas:81](../../../src/Api/Pdf4D.Api.Document.Interfaces.pas#L81)

Returns the decoded bytes of the XMP metadata stream of the catalog. Returns an empty array when there is none; raises an `EPdfException` descendant when the stream cannot be decoded.

#### IPdfDocument.Outline

```delphi
function Outline: TArray<IPdfOutlineItem>;
```

[Pdf4D.Api.Document.Interfaces.pas:84](../../../src/Api/Pdf4D.Api.Document.Interfaces.pas#L84)

Returns the top-level bookmarks of the document outline, in the order of the file. Returns an empty array when the document has no outline.

#### IPdfDocument.HasOutline

```delphi
function HasOutline: Boolean;
```

[Pdf4D.Api.Document.Interfaces.pas:86](../../../src/Api/Pdf4D.Api.Document.Interfaces.pas#L86)

True when the document has an outline with at least one top-level bookmark, so when `Outline` is not empty. Cheaper than calling `Outline`.

#### IPdfDocument.Fields

```delphi
function Fields: TArray<IPdfField>;
```

[Pdf4D.Api.Document.Interfaces.pas:89](../../../src/Api/Pdf4D.Api.Document.Interfaces.pas#L89)

Returns the top-level fields of the interactive form (AcroForm). Returns an empty array when there is no form; a form whose field list cannot be built is logged and also gives an empty array.

#### IPdfDocument.HasFields

```delphi
function HasFields: Boolean;
```

[Pdf4D.Api.Document.Interfaces.pas:91](../../../src/Api/Pdf4D.Api.Document.Interfaces.pas#L91)

True when the interactive form has at least one top-level field, so when `Fields` is not empty. A form whose field list cannot be built is logged and gives False.

#### IPdfDocument.Attachments

```delphi
function Attachments: TArray<IPdfAttachment>;
```

[Pdf4D.Api.Document.Interfaces.pas:93](../../../src/Api/Pdf4D.Api.Document.Interfaces.pas#L93)

Returns the files embedded in the `/EmbeddedFiles` name tree, in the order of the tree, including entries without a stream. Returns an empty array when there are none; raises `EPdfParseException` when the tree has a bad key or value.

#### IPdfDocument.HasAttachments

```delphi
function HasAttachments: Boolean;
```

[Pdf4D.Api.Document.Interfaces.pas:95](../../../src/Api/Pdf4D.Api.Document.Interfaces.pas#L95)

True when the `/EmbeddedFiles` name tree holds at least one entry, so when `Attachments` is not empty. Raises like `Attachments` when the tree is broken.

#### IPdfDocument.Signatures

```delphi
function Signatures: TArray<IPdfSignature>;
```

[Pdf4D.Api.Document.Interfaces.pas:100](../../../src/Api/Pdf4D.Api.Document.Interfaces.pas#L100)

Returns the signature dictionary (`/V`) of every signature field that has one, in the order of the field tree. Returns an empty array when the document is not signed or has no form; a field tree that cannot be built is logged and gives an empty array. Nothing is verified.

#### IPdfDocument.HasSignature

```delphi
function HasSignature: Boolean;
```

[Pdf4D.Api.Document.Interfaces.pas:102](../../../src/Api/Pdf4D.Api.Document.Interfaces.pas#L102)

True when at least one signature field has a signature dictionary, so when `Signatures` is not empty; it stops at the first signed field. A field tree that cannot be built is logged and gives False. Nothing is verified.

#### IPdfDocument.ExtractText

```delphi
function ExtractText: string; overload;
function ExtractText(const Options: TPdfTextOptions): string; overload;
```

[Pdf4D.Api.Document.Interfaces.pas:107](../../../src/Api/Pdf4D.Api.Document.Interfaces.pas#L107), [Pdf4D.Api.Document.Interfaces.pas:108](../../../src/Api/Pdf4D.Api.Document.Interfaces.pas#L108)

Returns the text of the pages as PDFBox's `PDFTextStripper` writes it, with `TPdfTextOptions.Default` or the given options. Right-to-left text comes in file order because there is no bidi pass. Raises `EArgumentException` for a bookmark in the options that is not of this document. Like `PDFTextStripper` it does not check `Permissions.CanExtractContent`: the application decides whether the user may extract the text (see the README).

#### IPdfDocument.WriteText

```delphi
procedure WriteText(const Writer: TTextWriter; const Options: TPdfTextOptions);
```

[Pdf4D.Api.Document.Interfaces.pas:110](../../../src/Api/Pdf4D.Api.Document.Interfaces.pas#L110)

Writes the same text as `ExtractText` to `Writer` instead of returning it. Raises `EArgumentNilException` when `Writer` is nil; an exception raised by `Writer` is re-raised as it was, not as a PDF failure.

#### IPdfDocument.ExtractTextWithPositions

```delphi
function ExtractTextWithPositions: IPdfPositionedText; overload;
function ExtractTextWithPositions(const Options: TPdfTextOptions): IPdfPositionedText; overload;
```

[Pdf4D.Api.Document.Interfaces.pas:113](../../../src/Api/Pdf4D.Api.Document.Interfaces.pas#L113), [Pdf4D.Api.Document.Interfaces.pas:114](../../../src/Api/Pdf4D.Api.Document.Interfaces.pas#L114)

Returns the same text as `ExtractText` with the same options, together with the place of every character on its page. Raises the same exceptions as `ExtractText`.

#### IPdfDocument.CosDocument

```delphi
function CosDocument: TCosDocument;
```

[Pdf4D.Api.Document.Interfaces.pas:118](../../../src/Api/Pdf4D.Api.Document.Interfaces.pas#L118)

Returns the low-level COS document of the inner layer, for access beyond these interfaces. The document owns it; it and every object from it stay valid only while an interface of this document is alive.
