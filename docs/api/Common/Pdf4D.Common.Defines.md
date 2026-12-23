# Pdf4D.Common.Defines

Source: [src/Common/Pdf4D.Common.Defines.pas](../../../src/Common/Pdf4D.Common.Defines.pas) · Package: `Pdf4D`

Holds the types that every part of Pdf4D shares: the exception classes, the log level and log callback, and `TPdfLoadOptions` with the limits of a load and their defaults. A user needs it to pass load options, to handle the exceptions of a load or a render, and to receive log messages.

## Types

| Type | Kind |
|---|---|
| [TPdfLogLevel](#tpdfloglevel) | enum |
| [EPdfException](#epdfexception) | exception |
| [EPdfParseException](#epdfparseexception) | exception |
| [EPdfInvalidPasswordException](#epdfinvalidpasswordexception) | exception |
| [EPdfUnsupportedFeatureException](#epdfunsupportedfeatureexception) | exception |
| [EPdfLimitExceededException](#epdflimitexceededexception) | exception |
| [EPdfFileException](#epdffileexception) | exception |
| [TPdfLogEvent](#tpdflogevent) | reference |
| [TPdfFailure](#tpdffailure) | record |
| [TPdfLoadOptions](#tpdfloadoptions) | record |

## TPdfLogLevel

`enum` · [Pdf4D.Common.Defines.pas:13](../../../src/Common/Pdf4D.Common.Defines.pas#L13)

```delphi
TPdfLogLevel = (Debug, Info, Warning, Error);
```

The severity of a message that the library passes to a `TPdfLogEvent`: `Debug`, `Info`, `Warning` or `Error`. The enum is scoped, so a value is written as `TPdfLogLevel.Warning`.

## EPdfException

`exception` · [Pdf4D.Common.Defines.pas:16](../../../src/Common/Pdf4D.Common.Defines.pas#L16)

```delphi
EPdfException = class(Exception);
```

The base class of every exception that Pdf4D raises for a document. A load that fails on the data of the file ends in an `EPdfException` descendant, so a caller needs one handler; an access violation, a bug in the library, stays as it is.

## EPdfParseException

`exception` · [Pdf4D.Common.Defines.pas:17](../../../src/Common/Pdf4D.Common.Defines.pas#L17)

```delphi
EPdfParseException = class(EPdfException);
```

Raised when the data of a file cannot be parsed. A load also turns a failure of the RTL on the file data into this class, with the class name and message of the original exception in its message.

## EPdfInvalidPasswordException

`exception` · [Pdf4D.Common.Defines.pas:18](../../../src/Common/Pdf4D.Common.Defines.pas#L18)

```delphi
EPdfInvalidPasswordException = class(EPdfException);
```

Raised when an encrypted document cannot be opened with the given password, because the password is incorrect or cannot be used.

## EPdfUnsupportedFeatureException

`exception` · [Pdf4D.Common.Defines.pas:19](../../../src/Common/Pdf4D.Common.Defines.pas#L19)

```delphi
EPdfUnsupportedFeatureException = class(EPdfException);
```

Raised for a feature that Pdf4D does not support, for example a stream with an image filter or an unknown filter that has to be decoded, or an unsupported crypt filter.

## EPdfLimitExceededException

`exception` · [Pdf4D.Common.Defines.pas:20](../../../src/Common/Pdf4D.Common.Defines.pas#L20)

```delphi
EPdfLimitExceededException = class(EPdfException);
```

Raised when the data goes over a limit of the library, for example a decoded stream larger than `TPdfLoadOptions.MaxDecodedStreamSize` or a render target over the pixel limit. Inside a page, a limit usually stops the page and is logged instead of reaching the caller.

## EPdfFileException

`exception` · [Pdf4D.Common.Defines.pas:22](../../../src/Common/Pdf4D.Common.Defines.pas#L22)

```delphi
EPdfFileException = class(EPdfException);
```

Raised by `TPdfDocument.Load` with a file name when the file cannot be opened: it does not exist, it is locked, or access is denied. The message names the file and the reason the RTL gave.

## TPdfLogEvent

`reference` · [Pdf4D.Common.Defines.pas:24](../../../src/Common/Pdf4D.Common.Defines.pas#L24)

```delphi
TPdfLogEvent = reference to procedure(const Level: TPdfLogLevel; const Message: string);
```

The callback that receives the log messages of a document, with their level. An exception that the callback raises is swallowed, so a failing callback never breaks a load or a render.

## TPdfFailure

`record` · [Pdf4D.Common.Defines.pas:26](../../../src/Common/Pdf4D.Common.Defines.pas#L26)

```delphi
TPdfFailure = record
```

Groups the class functions that sort an exception into a failure of the input data or a fatal failure of the library or the runtime. The library uses them to decide what to log, convert or pass on.

### Methods

#### TPdfFailure.IsInputFailure

```delphi
class function IsInputFailure(const Failure: Exception): Boolean; static;
```

[Pdf4D.Common.Defines.pas:30](../../../src/Common/Pdf4D.Common.Defines.pas#L30)

Returns True for an exception that comes from the data of a file and not from a mistake in the library: `EOutOfMemory`, `ERangeError`, `EIntOverflow`, `EStreamError` and `EMathError`. A load turns such a failure into an `EPdfParseException`.

#### TPdfFailure.IsFatal

```delphi
class function IsFatal(const Failure: Exception): Boolean; static;
```

[Pdf4D.Common.Defines.pas:33](../../../src/Common/Pdf4D.Common.Defines.pas#L33)

Returns True for an exception that no code may swallow: an `EExternal` that is no input failure (access violation, stack overflow), `EInvalidPointer` or `EAbort`. The library always passes such an exception on.

## TPdfLoadOptions

`record` · [Pdf4D.Common.Defines.pas:39](../../../src/Common/Pdf4D.Common.Defines.pas#L39)

```delphi
TPdfLoadOptions = record
```

The options of a load: the password and the limits that keep a hostile or broken file from using unbounded memory or time. A limit of 0 stands for its default, so `Default(TPdfLoadOptions)` with only a `Password` set loads like `TPdfLoadOptions.Default`. Start from one of the two and change the fields that need another value: a local `var Options: TPdfLoadOptions;` that is not initialised holds whatever was on the stack.

### Fields

#### TPdfLoadOptions.Password

```delphi
Password: string;
```

[Pdf4D.Common.Defines.pas:40](../../../src/Common/Pdf4D.Common.Defines.pas#L40)

The password of an encrypted document, as the user typed it; empty for none. A password that does not fit raises `EPdfInvalidPasswordException`.

#### TPdfLoadOptions.MaxDecodedStreamSize

```delphi
MaxDecodedStreamSize: Int64;
```

[Pdf4D.Common.Defines.pas:41](../../../src/Common/Pdf4D.Common.Defines.pas#L41)

The largest size in bytes that the decoded data of one stream may have. A stream that decodes to more raises `EPdfLimitExceededException`; the renderer also takes it into account for the pixels of a decoded image. Default `DefaultMaxDecodedStreamSize` (256 MiB).

#### TPdfLoadOptions.MaxNestingDepth

```delphi
MaxNestingDepth: Integer;
```

[Pdf4D.Common.Defines.pas:42](../../../src/Common/Pdf4D.Common.Defines.pas#L42)

The deepest nesting of arrays and dictionaries that the parser accepts; deeper nesting raises `EPdfParseException`. The value is clamped to `MaximumNestingDepth`. Default `DefaultMaxNestingDepth` (500).

#### TPdfLoadOptions.MaxFormXObjectDepth

```delphi
MaxFormXObjectDepth: Integer;
```

[Pdf4D.Common.Defines.pas:44](../../../src/Common/Pdf4D.Common.Defines.pas#L44)

The deepest nesting of form XObjects and Type 3 glyph procedures while a content stream runs. A form deeper than this is skipped with an error in the log. Default `DefaultMaxFormXObjectDepth` (50).

#### TPdfLoadOptions.MaxOperatorsPerPage

```delphi
MaxOperatorsPerPage: Int64;
```

[Pdf4D.Common.Defines.pas:46](../../../src/Common/Pdf4D.Common.Defines.pas#L46)

The number of operators that one page may execute, summed over its content streams and forms. Going over it stops the page with an error in the log; what was processed so far is kept. Default `DefaultMaxOperatorsPerPage` (10,000,000).

#### TPdfLoadOptions.MaxGlyphsPerPage

```delphi
MaxGlyphsPerPage: Integer;
```

[Pdf4D.Common.Defines.pas:48](../../../src/Common/Pdf4D.Common.Defines.pas#L48)

The number of glyphs that one page may show. Going over it stops the page with an error in the log; what was processed so far is kept. Default `DefaultMaxGlyphsPerPage` (2,000,000).

#### TPdfLoadOptions.MaxInlineImageSize

```delphi
MaxInlineImageSize: Integer;
```

[Pdf4D.Common.Defines.pas:50](../../../src/Common/Pdf4D.Common.Defines.pas#L50)

The largest size in bytes of the data of one inline image (between `ID` and `EI`). A larger inline image ends the content stream at that point, with an error in the log. Default `DefaultMaxInlineImageSize` (16 MiB).

#### TPdfLoadOptions.MaxGraphicsStateDepth

```delphi
MaxGraphicsStateDepth: Integer;
```

[Pdf4D.Common.Defines.pas:52](../../../src/Common/Pdf4D.Common.Defines.pas#L52)

The deepest stack of saved graphics states (`q` and `Q`). At the limit further `q` operators are ignored, with a warning in the log; a negative value counts as 1. Default `DefaultMaxGraphicsStateDepth` (4096).

#### TPdfLoadOptions.MaxToUnicodeMappings

```delphi
MaxToUnicodeMappings: Int64;
```

[Pdf4D.Common.Defines.pas:55](../../../src/Common/Pdf4D.Common.Defines.pas#L55)

The number of mappings (character, CID and CID range entries) that all ToUnicode CMaps of one document may add up to. A character mapping counts for every UTF-16 character of its text, at least one. A CMap that takes the total over the limit is dropped, and so is every ToUnicode CMap after it, with a warning in the log. Default `DefaultMaxToUnicodeMappings`.

#### TPdfLoadOptions.MaxContentBytesPerPage

```delphi
MaxContentBytesPerPage: Int64;
```

[Pdf4D.Common.Defines.pas:58](../../../src/Common/Pdf4D.Common.Defines.pas#L58)

The decoded bytes of content that one page may run: its content streams and every run of a form XObject, so a form drawn twice counts twice. Going over it stops the page or skips the rest of its content, with an error in the log. Default `DefaultMaxContentBytesPerPage` (256 MiB).

#### TPdfLoadOptions.OnLog

```delphi
OnLog: TPdfLogEvent;
```

[Pdf4D.Common.Defines.pas:59](../../../src/Common/Pdf4D.Common.Defines.pas#L59)

The callback that receives the log messages of the document; nil for no log. The document keeps it for its lifetime and an exception raised in it is swallowed.

### Methods

#### TPdfLoadOptions.Default

```delphi
class function Default: TPdfLoadOptions; static;
```

[Pdf4D.Common.Defines.pas:66](../../../src/Common/Pdf4D.Common.Defines.pas#L66)

Returns the options with an empty password, every limit at its `Default...` constant and `OnLog` nil.

#### TPdfLoadOptions.WithDefaultLimits

```delphi
function WithDefaultLimits: TPdfLoadOptions;
```

[Pdf4D.Common.Defines.pas:68](../../../src/Common/Pdf4D.Common.Defines.pas#L68)

Returns these options with every limit of 0 replaced by its value in `TPdfLoadOptions.Default`; the password, `OnLog` and the other limits stay as they are, a negative limit too. `TPdfDocument.Load` applies it to the options it is given, so a caller does not need to call it.

## Constants

### Pdf4DVersion

```delphi
Pdf4DVersion = '1.0.0';
```

[Pdf4D.Common.Defines.pas:73](../../../src/Common/Pdf4D.Common.Defines.pas#L73)

The version of the library as text. The JSON export names it in its `producer` entry.

### DefaultMaxDecodedStreamSize

```delphi
DefaultMaxDecodedStreamSize: Int64 = 256 * 1024 * 1024;
```

[Pdf4D.Common.Defines.pas:74](../../../src/Common/Pdf4D.Common.Defines.pas#L74)

The default of `TPdfLoadOptions.MaxDecodedStreamSize`: 256 MiB.

### DefaultMaxNestingDepth

```delphi
DefaultMaxNestingDepth = 500;
```

[Pdf4D.Common.Defines.pas:76](../../../src/Common/Pdf4D.Common.Defines.pas#L76)

The default of `TPdfLoadOptions.MaxNestingDepth`: 500, the same limit as `BaseParser.MAX_RECURSION_DEPTH` in PDFBox.

### MaximumNestingDepth

```delphi
MaximumNestingDepth = 2000;
```

[Pdf4D.Common.Defines.pas:78](../../../src/Common/Pdf4D.Common.Defines.pas#L78)

The upper bound of `TPdfLoadOptions.MaxNestingDepth`: a larger value of the caller is clamped to 2000. The parser recurses, and deeper nesting could overflow the stack.

### DefaultMaxFormXObjectDepth

```delphi
DefaultMaxFormXObjectDepth = 50;
```

[Pdf4D.Common.Defines.pas:80](../../../src/Common/Pdf4D.Common.Defines.pas#L80)

The default of `TPdfLoadOptions.MaxFormXObjectDepth`: 50, the same limit as `PDFStreamEngine` in PDFBox.

### DefaultMaxOperatorsPerPage

```delphi
DefaultMaxOperatorsPerPage: Int64 = 10000000;
```

[Pdf4D.Common.Defines.pas:81](../../../src/Common/Pdf4D.Common.Defines.pas#L81)

The default of `TPdfLoadOptions.MaxOperatorsPerPage`: 10,000,000 operators.

### DefaultMaxGlyphsPerPage

```delphi
DefaultMaxGlyphsPerPage = 2000000;
```

[Pdf4D.Common.Defines.pas:82](../../../src/Common/Pdf4D.Common.Defines.pas#L82)

The default of `TPdfLoadOptions.MaxGlyphsPerPage`: 2,000,000 glyphs.

### DefaultMaxInlineImageSize

```delphi
DefaultMaxInlineImageSize = 16 * 1024 * 1024;
```

[Pdf4D.Common.Defines.pas:83](../../../src/Common/Pdf4D.Common.Defines.pas#L83)

The default of `TPdfLoadOptions.MaxInlineImageSize`: 16 MiB.

### DefaultMaxGraphicsStateDepth

```delphi
DefaultMaxGraphicsStateDepth = 4096;
```

[Pdf4D.Common.Defines.pas:84](../../../src/Common/Pdf4D.Common.Defines.pas#L84)

The default of `TPdfLoadOptions.MaxGraphicsStateDepth`: 4096 saved states.

### DefaultMaxToUnicodeMappings

```delphi
DefaultMaxToUnicodeMappings: Int64 = 16777216;
```

[Pdf4D.Common.Defines.pas:86](../../../src/Common/Pdf4D.Common.Defines.pas#L86)

The default of `TPdfLoadOptions.MaxToUnicodeMappings`: 16,777,216 mappings, four times the limit of one CMap. A document of ordinary size is never near it.

### DefaultMaxContentBytesPerPage

```delphi
DefaultMaxContentBytesPerPage: Int64 = 256 * 1024 * 1024;
```

[Pdf4D.Common.Defines.pas:87](../../../src/Common/Pdf4D.Common.Defines.pas#L87)

The default of `TPdfLoadOptions.MaxContentBytesPerPage`: 256 MiB.

### MaxContentOperands

```delphi
MaxContentOperands = 65536;
```

[Pdf4D.Common.Defines.pas:89](../../../src/Common/Pdf4D.Common.Defines.pas#L89)

The number of operands before one operator, and of items in one array of a content stream, that the content stream engine keeps. What comes after is dropped, with a warning in the log. This limit is fixed.
