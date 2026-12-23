# Internal units

These units implement the library and are not meant to be called by users. Their interfaces can change between versions without notice. The public API is described in [README.md](README.md) of this folder.

The sections follow the layers of the library, from the bytes of a file up to rendering.

## Common

Shared helpers that every layer uses: floating point behaviour, paths, embedded resource data, shared instances and UTF-8 decoding.

| Unit | Description |
| --- | --- |
| [Pdf4D.Common.FloatGuard](../../src/Common/Pdf4D.Common.FloatGuard.pas) | `TPdfFloatGuard` masks all floating point exceptions for a stretch of code, so arithmetic gives Infinity or NaN as in Java. |
| [Pdf4D.Common.Path](../../src/Common/Pdf4D.Common.Path.pas) | `TPdfPath`, a path of lines and Bezier curves with Single coordinates, like `java.awt.geom.GeneralPath`. |
| [Pdf4D.Common.ResourceData](../../src/Common/Pdf4D.Common.ResourceData.pas) | `TPdfResourceData` reads the zlib-compressed RCDATA resources that hold the PDFBox and FontBox resource files as data. |
| [Pdf4D.Common.SharedInstance](../../src/Common/Pdf4D.Common.SharedInstance.pas) | `TPdfSharedInstance` and `TPdfSharedCache`: lazily made objects and keyed values that all threads share. |
| [Pdf4D.Common.Utf8](../../src/Common/Pdf4D.Common.Utf8.pas) | `TPdfUtf8`, own UTF-8 and UTF-16 decoders so that every platform decodes malformed input the same way. |

## IO

Random access to the bytes of a PDF file or buffer.

| Unit | Description |
| --- | --- |
| [Pdf4D.IO.RandomAccessRead](../../src/IO/Pdf4D.IO.RandomAccessRead.pas) | Port of PDFBox `RandomAccessRead`, `RandomAccessReadBuffer` and `RandomAccessReadBufferedFile`: `TRandomAccessRead` reads a source at any position. |

## Cos

The COS object model: the low-level PDF objects (names, numbers, strings, arrays, dictionaries, streams) and the document that holds them.

| Unit | Description |
| --- | --- |
| [Pdf4D.Cos.Base](../../src/Cos/Pdf4D.Cos.Base.pas) | Port of PDFBox `COSBase`: `TCosBase`, the abstract base class of all COS objects. |
| [Pdf4D.Cos.Boolean](../../src/Cos/Pdf4D.Cos.Boolean.pas) | Port of PDFBox `COSBoolean`: `TCosBoolean`, the PDF boolean object. |
| [Pdf4D.Cos.Dictionary](../../src/Cos/Pdf4D.Cos.Dictionary.pas) | Port of PDFBox `COSDictionary` and `COSStream`: `TCosDictionary` and `TCosStream`, which share a unit because of a type dependency. |
| [Pdf4D.Cos.Document](../../src/Cos/Pdf4D.Cos.Document.pas) | Port of PDFBox `COSDocument`: `TCosDocument`, the container of the COS objects of one loaded file. |
| [Pdf4D.Cos.Float](../../src/Cos/Pdf4D.Cos.Float.pas) | Port of PDFBox `COSFloat`: `TCosFloat`, a real number object, including the tolerant string constructor. |
| [Pdf4D.Cos.Integer](../../src/Cos/Pdf4D.Cos.Integer.pas) | Port of PDFBox `COSInteger`: `TCosInteger`, an integer object with the out-of-range markers of the parser. |
| [Pdf4D.Cos.Name](../../src/Cos/Pdf4D.Cos.Name.pas) | Port of PDFBox `COSName`: `TCosName`, a PDF name whose bytes decode as UTF-8 when lossless, otherwise ISO-8859-1. |
| [Pdf4D.Cos.Names](../../src/Cos/Pdf4D.Cos.Names.pas) | Port of the name constants of PDFBox `COSName`, collected in the record `TCosNames`. |
| [Pdf4D.Cos.Null](../../src/Cos/Pdf4D.Cos.Null.pas) | Port of PDFBox `COSNull`: `TCosNull`, the PDF null object. |
| [Pdf4D.Cos.Number](../../src/Cos/Pdf4D.Cos.Number.pas) | Port of PDFBox `COSNumber`: `TCosNumber`, the abstract base of integer and real number objects. |
| [Pdf4D.Cos.ObjectKey](../../src/Cos/Pdf4D.Cos.ObjectKey.pas) | Port of PDFBox `COSObjectKey`: `TCosObjectKey` (object and generation number) with its equality comparer. |
| [Pdf4D.Cos.PdfArray](../../src/Cos/Pdf4D.Cos.PdfArray.pas) | Port of PDFBox `COSArray`: `TCosArray`, the PDF array object. |
| [Pdf4D.Cos.PdfDocEncoding](../../src/Cos/Pdf4D.Cos.PdfDocEncoding.pas) | Port of PDFBox `PDFDocEncoding`: `TPdfDocEncoding` decodes strings in PDFDocEncoding. |
| [Pdf4D.Cos.PdfObject](../../src/Cos/Pdf4D.Cos.PdfObject.pas) | Port of PDFBox `COSObject`: `TCosObject`, the proxy of an indirect object of the document. |
| [Pdf4D.Cos.PdfString](../../src/Cos/Pdf4D.Cos.PdfString.pas) | Port of PDFBox `COSString`: `TCosString`, decoded by BOM as UTF-16BE, UTF-16LE, UTF-8 or PDFDocEncoding. |
| [Pdf4D.Cos.Resolver.Interfaces](../../src/Cos/Pdf4D.Cos.Resolver.Interfaces.pas) | Port of the object resolving part of PDFBox `ICOSParser`: `ICosObjectResolver` and its base class. |

## Filter

The stream filters that decode the data of COS streams, with the chain and factory that apply them.

| Unit | Description |
| --- | --- |
| [Pdf4D.Filter.ASCII85](../../src/Filter/Pdf4D.Filter.ASCII85.pas) | Port of PDFBox `ASCII85Filter` and `ASCII85InputStream`: `TASCII85Filter` decodes ASCII base-85 data. |
| [Pdf4D.Filter.ASCIIHex](../../src/Filter/Pdf4D.Filter.ASCIIHex.pas) | Port of PDFBox `ASCIIHexFilter`: `TASCIIHexFilter` decodes hexadecimal data. |
| [Pdf4D.Filter.Base](../../src/Filter/Pdf4D.Filter.Base.pas) | Port of the decoding part of PDFBox `Filter`: `TPdfFilter`, the stateless abstract base class of all filters. |
| [Pdf4D.Filter.ByteReader](../../src/Filter/Pdf4D.Filter.ByteReader.pas) | `TByteReader` reads a stream it does not own byte by byte through a buffer. |
| [Pdf4D.Filter.Chain](../../src/Filter/Pdf4D.Filter.Chain.pas) | Port of the decode loop of PDFBox `Filter` and `PDStream.createInputStream`: `TFilterChain` applies a stream's filters in order. |
| [Pdf4D.Filter.Factory](../../src/Filter/Pdf4D.Filter.Factory.pas) | Port of PDFBox `FilterFactory`: `TFilterFactory` gives the filter for a filter name. |
| [Pdf4D.Filter.Flate](../../src/Filter/Pdf4D.Filter.Flate.pas) | Port of PDFBox `FlateFilter` and `FlateFilterDecoderStream`: `TFlateFilter` decodes zlib/deflate data. |
| [Pdf4D.Filter.Identity](../../src/Filter/Pdf4D.Filter.Identity.pas) | Port of PDFBox `IdentityFilter` and `CryptFilter`: filters that pass data through, since decryption happens when a stream is read. |
| [Pdf4D.Filter.LimitedStream](../../src/Filter/Pdf4D.Filter.LimitedStream.pas) | `TLimitedStream` stops a decoder that produces more than a limit, so a small hostile stream cannot fill the memory. |
| [Pdf4D.Filter.LZW](../../src/Filter/Pdf4D.Filter.LZW.pas) | Port of PDFBox `LZWFilter`: `TLZWFilter` decodes LZW-compressed data. |
| [Pdf4D.Filter.Predictor](../../src/Filter/Pdf4D.Filter.Predictor.pas) | Port of PDFBox `Predictor`: `TPredictorStream` undoes the predictor of decoded data row by row. |
| [Pdf4D.Filter.RunLength](../../src/Filter/Pdf4D.Filter.RunLength.pas) | Port of PDFBox `RunLengthDecodeFilter`: `TRunLengthFilter` decodes run-length encoded data. |

## Codec

Image decoders for the CCITT fax and JPEG (DCT) compressions that images use.

| Unit | Description |
| --- | --- |
| [Pdf4D.Codec.CCITTFax](../../src/Codec/Pdf4D.Codec.CCITTFax.pas) | Port of PDFBox `CCITTFaxFilter` (decode) and `CCITTFaxDecoderStream`: `TCCITTFaxDecoder` decodes modified Huffman, Group 3 and Group 4 data. |
| [Pdf4D.Codec.Jpeg](../../src/Codec/Pdf4D.Codec.Jpeg.pas) | Port of `jpg.js` of pdf.js, with the fancy upsampling of libjpeg: `TJpegImage` decodes the JPEG (DCT) data of images. |

## Crypto

The ciphers that the security handler uses to decrypt encrypted documents.

| Unit | Description |
| --- | --- |
| [Pdf4D.Crypto.AES](../../src/Crypto/Pdf4D.Crypto.AES.pas) | `TAESCipher`, a plain round-based AES (FIPS-197) replacing `javax.crypto.Cipher` in CBC and ECB modes for PDFBox's security handlers. |
| [Pdf4D.Crypto.RC4](../../src/Crypto/Pdf4D.Crypto.RC4.pas) | `TRC4Cipher`, the RC4 (ARCFOUR) cipher that replaces `javax.crypto.Cipher` as used by PDFBox `SecurityHandler`. |

## Encryption

The read side of PDF encryption: the encryption dictionary, the standard security handler, permissions and password preparation.

| Unit | Description |
| --- | --- |
| [Pdf4D.Encryption.AccessPermission](../../src/Encryption/Pdf4D.Encryption.AccessPermission.pas) | Port of PDFBox `AccessPermission`: `TPdfAccessPermission`, the user's permissions as bits of the `/P` entry. |
| [Pdf4D.Encryption.Dictionary](../../src/Encryption/Pdf4D.Encryption.Dictionary.pas) | Port of PDFBox `PDEncryption` and `PDCryptFilterDictionary`, read side: views on the encryption dictionary and its crypt filters. |
| [Pdf4D.Encryption.SaslPrep](../../src/Encryption/Pdf4D.Encryption.SaslPrep.pas) | Port of PDFBox `SaslPrep`: `TPdfSaslPrep` applies SASLprep (RFC 4013) to the passwords of revision 6. |
| [Pdf4D.Encryption.SecurityHandler](../../src/Encryption/Pdf4D.Encryption.SecurityHandler.pas) | Port of the decrypting side of PDFBox `SecurityHandler`: `TSecurityHandler` decrypts strings and streams when they are read. |
| [Pdf4D.Encryption.StandardSecurityHandler](../../src/Encryption/Pdf4D.Encryption.StandardSecurityHandler.pas) | Port of the decrypting side of PDFBox `StandardSecurityHandler`: the password algorithms of ISO 32000-2 7.6.4 and 7.6.5. |
| [Pdf4D.Encryption.UnicodeData](../../src/Encryption/Pdf4D.Encryption.UnicodeData.pas) | Generated constants with Unicode 16.0.0 decomposition and composition-exclusion data for normalization, which the Delphi RTL lacks. |
| [Pdf4D.Encryption.UnicodeNormalization](../../src/Encryption/Pdf4D.Encryption.UnicodeNormalization.pas) | `TPdfUnicodeNormalizer`, an NFKC normalizer (UAX 15) that replaces `java.text.Normalizer` as used by PDFBox `SaslPrep`. |

## Parser

The parsers that turn file bytes into COS objects: header, cross-reference tables and streams, trailers, objects and content streams.

| Unit | Description |
| --- | --- |
| [Pdf4D.Parser.Base](../../src/Parser/Pdf4D.Parser.Base.pas) | Port of PDFBox `BaseParser`: `TBaseParser` turns bytes into direct COS objects. `TParsedBytesBudget` holds the bytes that the objects read from a file span against a limit. |
| [Pdf4D.Parser.BruteForce](../../src/Parser/Pdf4D.Parser.BruteForce.pas) | Port of PDFBox `BruteForceParser`: the last resort that searches the file for objects, xref sections and trailers. |
| [Pdf4D.Parser.ContentStream](../../src/Parser/Pdf4D.Parser.ContentStream.pas) | Port of PDFBox `PDFStreamParser`: `TPdfStreamParser` turns content stream bytes into operands and operators. |
| [Pdf4D.Parser.Cos](../../src/Parser/Pdf4D.Parser.Cos.pas) | Port of PDFBox `COSParser`: `TCosParser` loads the objects of a document on demand as the object resolver. |
| [Pdf4D.Parser.ObjectStream](../../src/Parser/Pdf4D.Parser.ObjectStream.pas) | Port of PDFBox `PDFObjectStreamParser`: `TObjectStreamParser` reads the objects of an object stream (`/Type /ObjStm`). |
| [Pdf4D.Parser.Pdf](../../src/Parser/Pdf4D.Parser.Pdf.pas) | Port of PDFBox `PDFParser`: `TPdfParser` loads the header, xref chain and trailer of a document. |
| [Pdf4D.Parser.Security.Interfaces](../../src/Parser/Pdf4D.Parser.Security.Interfaces.pas) | `ISecurityHandler`, the part of PDFBox's `SecurityHandler` that the parser uses, and the decryption preparer callback. |
| [Pdf4D.Parser.StreamObject](../../src/Parser/Pdf4D.Parser.StreamObject.pas) | Port of the stream part of PDFBox `COSParser` and `EndstreamFilterStream`: `TStreamObjectReader` reads the stream after a dictionary. |
| [Pdf4D.Parser.Xref](../../src/Parser/Pdf4D.Parser.Xref.pas) | Port of the xref methods of PDFBox `COSParser`: `TXrefParser` reads the chain of xref tables, xref streams and trailers. |
| [Pdf4D.Parser.XrefStream](../../src/Parser/Pdf4D.Parser.XrefStream.pas) | Port of PDFBox `PDFXrefStreamParser`: `TXrefStreamParser` reads the entries of a cross-reference stream. |
| [Pdf4D.Parser.XrefTrailerResolver](../../src/Parser/Pdf4D.Parser.XrefTrailerResolver.pas) | Port of PDFBox `XrefTrailerResolver`: resolves all xref sections and trailers into one table and one trailer via `/Prev`. |

## Content

The content stream engine that runs page and form content, with the operators that text extraction needs.

| Unit | Description |
| --- | --- |
| [Pdf4D.Content.GraphicsState](../../src/Content/Pdf4D.Content.GraphicsState.pas) | Port of PDFBox `PDGraphicsState` (without colour, clipping and line style), `PDTextState` and `RenderingMode`. |
| [Pdf4D.Content.Operator](../../src/Content/Pdf4D.Content.Operator.pas) | Port of PDFBox `Operator` and `OperatorName`: `TContentOperator` and the operator name constants. |
| [Pdf4D.Content.OperatorProcessor](../../src/Content/Pdf4D.Content.OperatorProcessor.pas) | Port of PDFBox `OperatorProcessor`, `MissingOperandException` and `EmptyGraphicsStackException`: the base class of operator processors. |
| [Pdf4D.Content.Operators.DrawObject](../../src/Content/Pdf4D.Content.Operators.DrawObject.pas) | Port of PDFBox `DrawObject`: the `Do` operator for text extraction, which skips images and runs forms. |
| [Pdf4D.Content.Operators.MarkedContent](../../src/Content/Pdf4D.Content.Operators.MarkedContent.pas) | Port of PDFBox `BeginMarkedContentSequence`, `BeginMarkedContentSequenceWithProperties` and `EndMarkedContentSequence`: the `BMC`, `BDC` and `EMC` operators. |
| [Pdf4D.Content.Operators.State](../../src/Content/Pdf4D.Content.Operators.State.pas) | Port of PDFBox `Save`, `Restore`, `Concatenate`, `SetGraphicsStateParameters` and `SetMatrix`: the `q`, `Q`, `cm`, `gs` and `Tm` operators. |
| [Pdf4D.Content.Operators.Text](../../src/Content/Pdf4D.Content.Operators.Text.pas) | Port of the PDFBox text operators (`contentstream/operator/text`): `BT`, `ET`, `Td`, `TD`, `T*`, `Tc` and the others. |
| [Pdf4D.Content.StreamEngine](../../src/Content/Pdf4D.Content.StreamEngine.pas) | Port of PDFBox `PDFStreamEngine`: `TPdfStreamEngine` runs content streams and enforces the limits against hostile content. |

## Model

The PD model: the document, catalog, pages, resources, navigation, forms, annotations and other high-level structures, read side only.

| Unit | Description |
| --- | --- |
| [Pdf4D.Model.AcroForm](../../src/Model/Pdf4D.Model.AcroForm.pas) | Port of PDFBox `PDAcroForm` and `PDFieldTree`, read side: `TPDAcroForm`, the interactive form that owns its fields. |
| [Pdf4D.Model.Annotation](../../src/Model/Pdf4D.Model.Annotation.pas) | Port of the read side of PDFBox `PDAnnotation`, `PDAnnotationLink`, `PDAppearanceDictionary` and `PDAppearanceEntry`: a view on an annotation dictionary. |
| [Pdf4D.Model.DateConverter](../../src/Model/Pdf4D.Model.DateConverter.pas) | Port of PDFBox `DateConverter` (`toCalendar`, `toISO8601`): `TDateConverter` reads PDF dates leniently with their UTC offset. |
| [Pdf4D.Model.Destination](../../src/Model/Pdf4D.Model.Destination.pas) | Port of PDFBox `PDDestination` and `PDPageDestination`, read side: `TPDDestination`, a destination resolved by the destination resolver. |
| [Pdf4D.Model.DestinationResolver](../../src/Model/Pdf4D.Model.DestinationResolver.pas) | Port of the destination lookup of PDFBox, including named destinations: `TPDDestinationResolver` finds the page a destination points to. |
| [Pdf4D.Model.Document](../../src/Model/Pdf4D.Model.Document.pas) | Port of PDFBox `PDDocument`, read side: `TPDDocument`, a loaded document that owns its `TCosDocument`. |
| [Pdf4D.Model.DocumentCatalog](../../src/Model/Pdf4D.Model.DocumentCatalog.pas) | Port of PDFBox `PDDocumentCatalog`, read side: `TPDDocumentCatalog`, the `/Root` with page tree, outline, form and destinations. |
| [Pdf4D.Model.DocumentContext](../../src/Model/Pdf4D.Model.DocumentContext.pas) | `TPDDocumentContext`, what the model objects of one document share: the log, the options and caches of fonts and other objects. |
| [Pdf4D.Model.DocumentInformation](../../src/Model/Pdf4D.Model.DocumentInformation.pas) | Port of PDFBox `PDDocumentInformation`, read side: `TPDDocumentInformation`, the `/Info` dictionary of the trailer. |
| [Pdf4D.Model.EmbeddedFile](../../src/Model/Pdf4D.Model.EmbeddedFile.pas) | Port of PDFBox `PDComplexFileSpecification`, `PDEmbeddedFile` and `PDEmbeddedFilesNameTreeNode`, read side: an embedded file entry. |
| [Pdf4D.Model.ExtendedGraphicsState](../../src/Model/Pdf4D.Model.ExtendedGraphicsState.pas) | Port of PDFBox `PDExtendedGraphicsState`, `BlendMode` (by name) and `PDFontSetting`: `TPDExtendedGraphicsState`, a view on an ExtGState dictionary. |
| [Pdf4D.Model.Field](../../src/Model/Pdf4D.Model.Field.pas) | Port of PDFBox `PDFieldFactory`, `PDField` and its subclasses, read side: one `TPDField` class with a kind per field type. |
| [Pdf4D.Model.FormXObject](../../src/Model/Pdf4D.Model.FormXObject.pas) | Port of PDFBox `PDFormXObject` and `PDTransparencyGroup`, read side: `TPDFormXObject`, a view on a form XObject stream. |
| [Pdf4D.Model.MarkedContent](../../src/Model/Pdf4D.Model.MarkedContent.pas) | Port of PDFBox `PDMarkedContent`, the part text extraction reads: the tag, identifier and actual text of a marked-content sequence. |
| [Pdf4D.Model.NameTree](../../src/Model/Pdf4D.Model.NameTree.pas) | Port of PDFBox `PDNameTreeNode`, read side: `TPDNameTreeNode`, a read-only name tree that keeps the leaves it has used. |
| [Pdf4D.Model.NumberTree](../../src/Model/Pdf4D.Model.NumberTree.pas) | Port of PDFBox `PDNumberTreeNode`, read side: `TPDNumberTreeNode`, a read-only number tree. |
| [Pdf4D.Model.OptionalContent](../../src/Model/Pdf4D.Model.OptionalContent.pas) | Port of PDFBox `PDOptionalContentProperties`, `PDOptionalContentGroup`, `PDOptionalContentMembershipDictionary` and `PDPropertyList`, read side. |
| [Pdf4D.Model.Outline](../../src/Model/Pdf4D.Model.Outline.pas) | Port of PDFBox `PDDocumentOutline`, read side: `TPDDocumentOutline`, the root of the bookmarks that owns all items. |
| [Pdf4D.Model.OutlineItem](../../src/Model/Pdf4D.Model.OutlineItem.pas) | Port of PDFBox `PDOutlineNode`, `PDOutlineItem` and `PDOutlineItemIterator`, read side, with a cycle-safe enumerator of children. |
| [Pdf4D.Model.Page](../../src/Model/Pdf4D.Model.Page.pas) | Port of PDFBox `PDPage`, read side: `TPDPage`, a page of the page tree, and the thread bead rectangle. |
| [Pdf4D.Model.PageLabels](../../src/Model/Pdf4D.Model.PageLabels.pas) | Port of PDFBox `PDPageLabels` and `PDPageLabelRange`, read side: the page labels of a document. |
| [Pdf4D.Model.PageTree](../../src/Model/Pdf4D.Model.PageTree.pas) | Port of PDFBox `PDPageTree`, read side: `TPDPageTree` builds the list of pages once by walking the `/Kids`. |
| [Pdf4D.Model.Resources](../../src/Model/Pdf4D.Model.Resources.pas) | Port of the read side of PDFBox `PDResources` that text extraction uses: a view on a resource dictionary. |
| [Pdf4D.Model.Signature](../../src/Model/Pdf4D.Model.Signature.pas) | Port of PDFBox `PDSignature`, read side: `TPDSignature`, a view on a signature dictionary that verifies nothing. |
| [Pdf4D.Model.TreeWalker](../../src/Model/Pdf4D.Model.TreeWalker.pas) | Port of the `/Kids` walk shared by PDFBox `PDNameTreeNode` and `PDNumberTreeNode`, without recursion and safe against cycles. |

## Resources

The data files that Pdf4D carries as resources: AFM metrics, CMaps, fonts, glyph lists, ICC profiles and Unicode tables.

| Unit | Description |
| --- | --- |
| [Pdf4D.Resources.Afm](../../src/Resources/Pdf4D.Resources.Afm.pas) | Port of the PDFBox `resources/afm` folder as data: `TPdfAfmResources`, the AFM files of the standard 14 fonts. |
| [Pdf4D.Resources.CMap](../../src/Resources/Pdf4D.Resources.CMap.pas) | Port of the FontBox `cmap` resources as data: `TPdfCMapResources`, the predefined CMaps. |
| [Pdf4D.Resources.Fonts](../../src/Resources/Pdf4D.Resources.Fonts.pas) | Port of the PDFBox `resources/ttf` folder as data: `TPdfFontResources`, the fonts that Pdf4D carries itself. |
| [Pdf4D.Resources.GlyphList](../../src/Resources/Pdf4D.Resources.GlyphList.pas) | Port of the PDFBox `resources/glyphlist` folder as data: `TPdfGlyphListResources`, the Adobe glyph lists. |
| [Pdf4D.Resources.Icc](../../src/Resources/Pdf4D.Resources.Icc.pas) | Port of the PDFBox `resources/icc` folder as data: `TPdfIccResources`, the ICC profiles that Pdf4D carries itself. |
| [Pdf4D.Resources.Unicode](../../src/Resources/Pdf4D.Resources.Unicode.pas) | `TPdfUnicodeResources`, the generated Unicode tables of PDFBox `PDFTextStripper` and `TextPosition` text extraction, as data. |

## FontBox

The port of Apache FontBox: parsers and models of font programs (TrueType, OpenType, CFF, Type 1, AFM) and CMaps.

| Unit | Description |
| --- | --- |
| [Pdf4D.FontBox.Afm](../../src/FontBox/Pdf4D.FontBox.Afm.pas) | Port of FontBox `FontMetrics`, `CharMetric`, `KernPair`, `Ligature`, `TrackKern`, `Composite` and `CompositePart`: the AFM font metrics model. |
| [Pdf4D.FontBox.AfmParser](../../src/FontBox/Pdf4D.FontBox.AfmParser.pas) | Port of FontBox `AFMParser`: `TAFMParser` parses the text of an Adobe Font Metrics file. |
| [Pdf4D.FontBox.BoundingBox](../../src/FontBox/Pdf4D.FontBox.BoundingBox.pas) | Port of FontBox `BoundingBox`: the `TBoundingBox` record. |
| [Pdf4D.FontBox.Cff.Charset](../../src/FontBox/Pdf4D.FontBox.Cff.Charset.pas) | Port of FontBox `CFFCharset` and its subclasses: charsets that map CFF glyph ids to SIDs, CIDs and glyph names. |
| [Pdf4D.FontBox.Cff.DataInput](../../src/FontBox/Pdf4D.FontBox.Cff.DataInput.pas) | Port of FontBox `DataInput` and `DataInputByteArray`: `TCFFDataInput` reads big-endian CFF data with bounds checks. |
| [Pdf4D.FontBox.Cff.Encoding](../../src/FontBox/Pdf4D.FontBox.Cff.Encoding.pas) | Port of FontBox `CFFEncoding`, `CFFStandardEncoding` and `CFFExpertEncoding`, plus the built-in encoding formats of `CFFParser`. |
| [Pdf4D.FontBox.Cff.Font](../../src/FontBox/Pdf4D.FontBox.Cff.Font.pas) | Port of FontBox `CFFFont`, `CFFType1Font`, `CFFCIDFont` and `FDSelect`: the fonts of a CFF font set. |
| [Pdf4D.FontBox.Cff.Parser](../../src/FontBox/Pdf4D.FontBox.Cff.Parser.pas) | Port of FontBox `CFFParser` and `CFFOperator`: `TCFFParser` reads the font set of CFF or OpenType CFF data. |
| [Pdf4D.FontBox.Cff.StandardStrings](../../src/FontBox/Pdf4D.FontBox.Cff.StandardStrings.pas) | Port of FontBox `CFFStandardString`: the standard strings of the CFF format. |
| [Pdf4D.FontBox.Cff.Type1FontUtil](../../src/FontBox/Pdf4D.FontBox.Cff.Type1FontUtil.pas) | Port of FontBox `Type1FontUtil`: hex coding and the eexec and charstring encryption of Type 1 font programs. |
| [Pdf4D.FontBox.CharStringPath](../../src/FontBox/Pdf4D.FontBox.CharStringPath.pas) | Port of the path part of FontBox `Type1CharString` and `Type2CharString`: `TCharStringPath` turns a charstring into a glyph outline. |
| [Pdf4D.FontBox.CharStringReaders](../../src/FontBox/Pdf4D.FontBox.CharStringReaders.pas) | Port of FontBox `Type1CharStringParser` and `Type2CharStringParser`: readers that turn charstring bytes into numbers and operators. |
| [Pdf4D.FontBox.CharStringWidth](../../src/FontBox/Pdf4D.FontBox.CharStringWidth.pas) | Port of the width handling of the FontBox charstring classes: `TCharStringWidth` reads the advance width from a charstring. |
| [Pdf4D.FontBox.CMap](../../src/FontBox/Pdf4D.FontBox.CMap.pas) | Port of FontBox `CMap`, `CodespaceRange`, `CIDRange` and `CMapStrings`: `TCMap` maps character codes to CIDs or Unicode. |
| [Pdf4D.FontBox.CMapParser](../../src/FontBox/Pdf4D.FontBox.CMapParser.pas) | Port of FontBox `CMapParser`: `TCMapParser` parses embedded and predefined CMaps. |
| [Pdf4D.FontBox.Encoding](../../src/FontBox/Pdf4D.FontBox.Encoding.pas) | Port of FontBox `Encoding`, `StandardEncoding`, `MacRomanEncoding` and `BuiltInEncoding`: the encoding vectors of font programs. |
| [Pdf4D.FontBox.FontBoxFont](../../src/FontBox/Pdf4D.FontBox.FontBoxFont.pas) | Port of FontBox `FontBoxFont`: `TFontBoxFont`, the abstract base of font programs, with outlines in glyph space. |
| [Pdf4D.FontBox.OpenType](../../src/FontBox/Pdf4D.FontBox.OpenType.pas) | Port of FontBox `OpenTypeFont`, `OTFParser` and `CFFTable`: OpenType fonts with glyf or CFF outlines. |
| [Pdf4D.FontBox.Pfb](../../src/FontBox/Pdf4D.FontBox.Pfb.pas) | Port of FontBox `PfbParser`: `TPfbParser` splits a PFB file into the clear text and binary parts of a Type 1 font. |
| [Pdf4D.FontBox.TrueType.Cmap](../../src/FontBox/Pdf4D.FontBox.TrueType.Cmap.pas) | Port of FontBox `CmapTable`, `CmapSubtable` and `CmapLookup`: the TrueType `cmap` table with its subtable formats. |
| [Pdf4D.FontBox.TrueType.Collection](../../src/FontBox/Pdf4D.FontBox.TrueType.Collection.pas) | Port of FontBox `TrueTypeCollection` and `TTCDataStream`: `TTrueTypeCollection` reads the fonts of a `ttcf` collection. |
| [Pdf4D.FontBox.TrueType.DataStream](../../src/FontBox/Pdf4D.FontBox.TrueType.DataStream.pas) | Port of FontBox `TTFDataStream` and its random access variants: the bounded data streams that TrueType fonts read from. |
| [Pdf4D.FontBox.TrueType.Font](../../src/FontBox/Pdf4D.FontBox.TrueType.Font.pas) | Port of FontBox `TrueTypeFont`: `TTrueTypeFont`, which owns its tables and its data stream. |
| [Pdf4D.FontBox.TrueType.Glyph](../../src/FontBox/Pdf4D.FontBox.TrueType.Glyph.pas) | Port of FontBox `IndexToLocationTable`, `GlyphTable`, `GlyphData`, the `Glyf*` descriptions and `GlyphRenderer`: TrueType glyph outlines. |
| [Pdf4D.FontBox.TrueType.Headers](../../src/FontBox/Pdf4D.FontBox.TrueType.Headers.pas) | Port of FontBox `FontHeaders`: what a font scan reads from a TrueType or OpenType font without parsing it fully. |
| [Pdf4D.FontBox.TrueType.Parser](../../src/FontBox/Pdf4D.FontBox.TrueType.Parser.pas) | Port of FontBox `TTFParser`: `TTTFParser` parses a TrueType font with glyf outlines and reads all its tables. |
| [Pdf4D.FontBox.TrueType.Post](../../src/FontBox/Pdf4D.FontBox.TrueType.Post.pas) | Port of FontBox `PostScriptTable` and `WGL4Names`: the `post` table and the 258 standard Macintosh glyph names. |
| [Pdf4D.FontBox.TrueType.Tables](../../src/FontBox/Pdf4D.FontBox.TrueType.Tables.pas) | Port of FontBox `TTFTable`, `HeaderTable`, `HorizontalHeaderTable`, `MaximumProfileTable`, `HorizontalMetricsTable`, `NamingTable` and `OS2WindowsMetricsTable`. |
| [Pdf4D.FontBox.TrueType.Vertical](../../src/FontBox/Pdf4D.FontBox.TrueType.Vertical.pas) | Port of FontBox `VerticalHeaderTable` and `VerticalMetricsTable`: the `vhea` and `vmtx` tables. |
| [Pdf4D.FontBox.Type1.Font](../../src/FontBox/Pdf4D.FontBox.Type1.Font.pas) | Port of FontBox `Type1Font`: `TType1Font`, an Adobe Type 1 font program. |
| [Pdf4D.FontBox.Type1.Lexer](../../src/FontBox/Pdf4D.FontBox.Type1.Lexer.pas) | Port of FontBox `Type1Lexer` and `Token`: `TType1Lexer` tokenizes the ASCII portions of a Type 1 font. |
| [Pdf4D.FontBox.Type1.Parser](../../src/FontBox/Pdf4D.FontBox.Type1.Parser.pas) | Port of FontBox `Type1Parser`: `TType1Parser` parses the ASCII and encrypted binary segments of a Type 1 font. |

## Font

The PDF font layer: font dictionaries of every type, encodings, glyph lists, CMaps and the mapping of non-embedded fonts to system fonts.

| Unit | Description |
| --- | --- |
| [Pdf4D.Font.Base](../../src/Font/Pdf4D.Font.Base.pas) | Port of PDFBox `PDFont` and `PDFontLike`: `TPDFont`, the abstract font with its dictionary, widths and ToUnicode CMap. |
| [Pdf4D.Font.CIDFont](../../src/Font/Pdf4D.Font.CIDFont.pas) | Port of PDFBox `PDCIDFont`: `TPDCIDFont`, the abstract descendant CID font with its `/W` widths. |
| [Pdf4D.Font.CIDFontType0](../../src/Font/Pdf4D.Font.CIDFontType0.pas) | Port of PDFBox `PDCIDFontType0`: `TPDCIDFontType0`, a CID-keyed font with CFF outlines. |
| [Pdf4D.Font.CIDFontType2](../../src/Font/Pdf4D.Font.CIDFontType2.pas) | Port of PDFBox `PDCIDFontType2`: `TPDCIDFontType2`, a CID-keyed TrueType or OpenType font. |
| [Pdf4D.Font.CMapManager](../../src/Font/Pdf4D.Font.CMapManager.pas) | Port of PDFBox `CMapManager`: `TCMapManager` parses the predefined CMaps once and shares them. |
| [Pdf4D.Font.Descriptor](../../src/Font/Pdf4D.Font.Descriptor.pas) | Port of PDFBox `PDFontDescriptor`, `PDPanose`, `PDPanoseClassification`, `PDCIDSystemInfo` and `CIDSystemInfo`, read side. |
| [Pdf4D.Font.DirFinder](../../src/Font/Pdf4D.Font.DirFinder.pas) | Port of FontBox `FontDirFinder` and its platform variants and `FontFileFinder`: a bounded search for the font files of the machine. |
| [Pdf4D.Font.Encoding](../../src/Font/Pdf4D.Font.Encoding.pas) | Port of PDFBox `Encoding`, `DictionaryEncoding`, `BuiltInEncoding` and `Type1Encoding`: encoding vectors from codes to glyph names. |
| [Pdf4D.Font.Encoding.Tables](../../src/Font/Pdf4D.Font.Encoding.Tables.pas) | Port of the PDFBox predefined encodings: Standard, WinAnsi, MacRoman, MacOSRoman, MacExpert, Symbol and ZapfDingbats. |
| [Pdf4D.Font.Factory](../../src/Font/Pdf4D.Font.Factory.pas) | Port of PDFBox `PDFontFactory` and the font cache of `PDResources.getFont`: makes the right font class for a font dictionary. |
| [Pdf4D.Font.FileSystemProvider](../../src/Font/Pdf4D.Font.FileSystemProvider.pas) | Port of PDFBox `FileSystemFontProvider`: the fonts in the font folders of the machine, without a cache on disk. |
| [Pdf4D.Font.GlyphList](../../src/Font/Pdf4D.Font.GlyphList.pas) | Port of PDFBox `GlyphList`: `TGlyphList` maps glyph names to Unicode character sequences. |
| [Pdf4D.Font.Mapper](../../src/Font/Pdf4D.Font.Mapper.pas) | Port of PDFBox `FontMapper`, `FontMapping`, `CIDFontMapping` and `FontMappers`: the interface and global instance that find non-embedded fonts. |
| [Pdf4D.Font.MapperImpl](../../src/Font/Pdf4D.Font.MapperImpl.pas) | Port of PDFBox `FontMapperImpl`: `TFontMapperImpl` finds non-embedded fonts through a font provider, with LiberationSans as last resort. |
| [Pdf4D.Font.Provider](../../src/Font/Pdf4D.Font.Provider.pas) | Port of PDFBox `FontInfo`, `FontProvider` and `FontFormat`: the font provider interface and the information about a found font. |
| [Pdf4D.Font.Simple](../../src/Font/Pdf4D.Font.Simple.pas) | Port of PDFBox `PDSimpleFont` and `UniUtil`: `TPDSimpleFont`, the base of one-byte fonts with encoding and Unicode mapping. |
| [Pdf4D.Font.Standard14](../../src/Font/Pdf4D.Font.Standard14.pas) | Port of the names and metrics of PDFBox `Standard14Fonts`: the AFM metrics of the standard 14 fonts, parsed on first use. |
| [Pdf4D.Font.TrueType](../../src/Font/Pdf4D.Font.TrueType.pas) | Port of PDFBox `PDTrueTypeFont`: `TPDTrueTypeFont`, an embedded `/FontFile2` font or a substitute from the font mapper. |
| [Pdf4D.Font.Type0](../../src/Font/Pdf4D.Font.Type0.pas) | Port of PDFBox `PDType0Font`, without embedding: `TPDType0Font`, a composite font with a CMap and a descendant CID font. |
| [Pdf4D.Font.Type1](../../src/Font/Pdf4D.Font.Type1.pas) | Port of PDFBox `PDType1Font` and `PDMMType1Font`: Type 1 and MMType1 fonts, embedded, standard 14 or mapped. |
| [Pdf4D.Font.Type1C](../../src/Font/Pdf4D.Font.Type1C.pas) | Port of PDFBox `PDType1CFont`: `TPDType1CFont`, a Type 1 font with a `/FontFile3` CFF or OpenType program. |
| [Pdf4D.Font.Type3](../../src/Font/Pdf4D.Font.Type3.pas) | Port of PDFBox `PDType3Font` and `PDType3CharProc`: `TPDType3Font`, a font whose glyphs are content streams. |

## Graphics

Colour spaces, ICC colour conversion, functions, images, patterns, shadings, soft masks and the graphics state that the renderer uses.

| Unit | Description |
| --- | --- |
| [Pdf4D.Graphics.Color.Cie](../../src/Graphics/Pdf4D.Graphics.Color.Cie.pas) | Port of PDFBox `PDCIEBasedColorSpace`, `PDCalGray`, `PDCalRGB`, `PDLab`, `PDTristimulus` and `PDGamma`: the CIE-based colour spaces. |
| [Pdf4D.Graphics.Color.Device](../../src/Graphics/Pdf4D.Graphics.Color.Device.pas) | Port of PDFBox `PDDeviceGray`, `PDDeviceRGB` and `PDDeviceCMYK`: the shared device colour spaces, with CMYK through an ICC profile. |
| [Pdf4D.Graphics.Color.Factory](../../src/Graphics/Pdf4D.Graphics.Color.Factory.pas) | Port of `PDColorSpace.create` and the colour space part of `PDResources.getColorSpace`: `TPDColorSpaceFactory` builds colour spaces. |
| [Pdf4D.Graphics.Color.IccBased](../../src/Graphics/Pdf4D.Graphics.Color.IccBased.pas) | Port of PDFBox `PDICCBased`: `TPDICCBased`, the `[/ICCBased stream]` colour space with fallback to its alternate. |
| [Pdf4D.Graphics.Color](../../src/Graphics/Pdf4D.Graphics.Color.pas) | Port of PDFBox `PDColorSpace` and `PDColor`: the abstract colour space, a colour, an sRGB value and an image raster. |
| [Pdf4D.Graphics.Color.Pattern](../../src/Graphics/Pdf4D.Graphics.Color.Pattern.pas) | Port of PDFBox `PDPattern` as the plain `/Pattern` name: `TPDPattern`, the shared colour space of coloured patterns. |
| [Pdf4D.Graphics.Color.Special](../../src/Graphics/Pdf4D.Graphics.Color.Special.pas) | Port of PDFBox `PDPattern` (array form), `PDIndexed`, `PDSeparation`, `PDDeviceN`, `PDDeviceNAttributes` and `PDDeviceNProcess`: the special colour spaces. |
| [Pdf4D.Graphics.Function](../../src/Graphics/Pdf4D.Graphics.Function.pas) | Port of PDFBox `PDFunction` and the function types 0, 2, 3, 4 and identity: PDF functions from numbers to numbers. |
| [Pdf4D.Graphics.Function.PostScript](../../src/Graphics/Pdf4D.Graphics.Function.PostScript.pas) | Port of the PDFBox type 4 function classes `Parser`, `InstructionSequence`, `ExecutionContext` and `Operators`: the PostScript calculator. |
| [Pdf4D.Graphics.Icc.Profile](../../src/Graphics/Pdf4D.Graphics.Icc.Profile.pas) | Not a PDFBox port: an ICC profile parser written from ICC.1:2010 that decodes what the conversion to sRGB needs. |
| [Pdf4D.Graphics.Icc.Transform](../../src/Graphics/Pdf4D.Graphics.Icc.Transform.pas) | Not a PDFBox port: `TIccTransform` converts device values of an ICC profile to sRGB, interpolating the CLUT as Little CMS does. |
| [Pdf4D.Graphics.Image](../../src/Graphics/Pdf4D.Graphics.Image.pas) | Port of PDFBox `PDImage`, `PDImageXObject` and `PDInlineImage`: image XObjects and inline images with their masks. |
| [Pdf4D.Graphics.Image.SampledReader](../../src/Graphics/Pdf4D.Graphics.Image.SampledReader.pas) | Port of PDFBox `SampledImageReader`: `TSampledImageReader` turns decoded image samples into RGB, colour-key masks and stencils. |
| [Pdf4D.Graphics.LineDash](../../src/Graphics/Pdf4D.Graphics.LineDash.pas) | Port of PDFBox `PDLineDashPattern`: `TPDLineDashPattern`, an immutable line dash pattern value. |
| [Pdf4D.Graphics.Pattern](../../src/Graphics/Pdf4D.Graphics.Pattern.pas) | Port of PDFBox `PDTilingPattern` and `PDAbstractPattern`, read side: `TPDTilingPattern`, a view on a tiling pattern stream. |
| [Pdf4D.Graphics.Shading](../../src/Graphics/Pdf4D.Graphics.Shading.pas) | Port of PDFBox `PDShading`, shading types 1 to 7 and `PDShadingPattern`: shading dictionaries and shading patterns. |
| [Pdf4D.Graphics.SoftMask](../../src/Graphics/Pdf4D.Graphics.SoftMask.pas) | Port of PDFBox `PDSoftMask`: `TPDSoftMask`, an immutable soft mask shared by the graphics state and its clones. |
| [Pdf4D.Graphics.State](../../src/Graphics/Pdf4D.Graphics.State.pas) | Port of the rest of PDFBox `PDGraphicsState`: `TPdfRenderGraphicsState` adds colour, line style, clipping, blending and alpha. |

## Text

Text extraction: the legacy stream engine, text positions, sorting, the PDFBox text stripper and the layout and position helpers built on it.

| Unit | Description |
| --- | --- |
| [Pdf4D.Text.ChunkedSortedList](../../src/Text/Pdf4D.Text.ChunkedSortedList.pas) | `TChunkedSortedList`, a chunked sorted sequence that replaces the `TreeMap` and `TreeSet` that `PDFTextStripper` uses for overlap detection. |
| [Pdf4D.Text.GlyphQuad](../../src/Text/Pdf4D.Text.GlyphQuad.pas) | `TGlyphQuad`, the quad of one glyph in PDF user space, from the font's descent to its ascent. |
| [Pdf4D.Text.IterativeMergeSort](../../src/Text/Pdf4D.Text.IterativeMergeSort.pas) | Port of PDFBox `IterativeMergeSort`: a stable bottom-up merge sort that tolerates non-transitive comparisons. |
| [Pdf4D.Text.Layout](../../src/Text/Pdf4D.Text.Layout.pas) | `TPdfTextLayoutBuilder` groups the positioned text of a page into words, segments and lines with their quads. |
| [Pdf4D.Text.LegacyStreamEngine](../../src/Text/Pdf4D.Text.LegacyStreamEngine.pas) | Port of PDFBox `LegacyPDFStreamEngine`: the deliberately inexact text calculations that `PDFTextStripper` still depends on. |
| [Pdf4D.Text.OverlapColumn](../../src/Text/Pdf4D.Text.OverlapColumn.pas) | Port of the `characterListMapping` of PDFBox `PDFTextStripper`: the positions used to suppress duplicate overlapping text. |
| [Pdf4D.Text.PositionedText](../../src/Text/Pdf4D.Text.PositionedText.pas) | `TPdfPositionedText`, the text of a document with the glyph box and font of every character. |
| [Pdf4D.Text.PositionStripper](../../src/Text/Pdf4D.Text.PositionStripper.pas) | `TPdfPositionStripper` extracts the same text as `TPdfTextStripper` and keeps the glyph of every character. |
| [Pdf4D.Text.Stripper](../../src/Text/Pdf4D.Text.Stripper.pas) | Port of PDFBox `PDFTextStripper`: pages, articles, actual text, and the lines, words, paragraphs and normalisation of the text. |
| [Pdf4D.Text.TextPosition](../../src/Text/Pdf4D.Text.TextPosition.pas) | Port of PDFBox `TextPosition`: `TTextPosition`, the position of one glyph with the legacy width and height rules. |
| [Pdf4D.Text.TextPositionComparator](../../src/Text/Pdf4D.Text.TextPositionComparator.pas) | Port of PDFBox `TextPositionComparator`: sorts text by direction, then top to bottom and left to right. |
| [Pdf4D.Text.TimSort](../../src/Text/Pdf4D.Text.TimSort.pas) | `TTimSort`, an independent TimSort implementation that reproduces the comparison sequence of Java's `Collections.sort` for PDFBox's text order. |
| [Pdf4D.Text.UnicodeTables](../../src/Text/Pdf4D.Text.UnicodeTables.pas) | Port of the Unicode data that PDFBox `PDFTextStripper.normalizeWord` and `TextPosition` take from the JDK, as shared tables. |

## Render

The page renderer: the graphics stream engine, the page drawer with its operators, shadings, tiling patterns, soft masks, groups and clipping.

| Unit | Description |
| --- | --- |
| [Pdf4D.Render.ClipPath](../../src/Render/Pdf4D.Render.ClipPath.pas) | `TPdfClipPath`, a link of a reference-counted clip chain that owns its path and keeps its parent alive. |
| [Pdf4D.Render.GlyphCache](../../src/Render/Pdf4D.Render.GlyphCache.pas) | Port of PDFBox `GlyphCache` with a size bound: `TPdfGlyphCache` keeps the glyph outlines a renderer has drawn, per font and code. |
| [Pdf4D.Render.GraphicsEngine](../../src/Render/Pdf4D.Render.GraphicsEngine.pas) | Port of PDFBox `PDFGraphicsStreamEngine`: `TPdfGraphicsEngine` reports the paths, painting and clipping a page draws. |
| [Pdf4D.Render.GroupDevice](../../src/Render/Pdf4D.Render.GroupDevice.pas) | Port of PDFBox `GroupGraphics`: `TPdfGroupDevice`, the device a transparency group is drawn on, with image and alpha layers. |
| [Pdf4D.Render.ImageScaler](../../src/Render/Pdf4D.Render.ImageScaler.pas) | `TPdfImageScaler`, an independent area-averaging image downscaler following Java's `Image.SCALE_SMOOTH` as PDFBox's `PageDrawer` uses it. |
| [Pdf4D.Render.Operators.Color](../../src/Render/Pdf4D.Render.Operators.Color.pas) | Port of the PDFBox colour operators (`contentstream/operator/color`): `SC`, `SCN`, `sc`, `scn` and the others. |
| [Pdf4D.Render.Operators.Image](../../src/Render/Pdf4D.Render.Operators.Image.pas) | Port of the image part of PDFBox `DrawObject` and of `BeginInlineImage`: the `Do` and `BI` operators for rendering. |
| [Pdf4D.Render.Operators.Path](../../src/Render/Pdf4D.Render.Operators.Path.pas) | Port of the PDFBox path operators (`contentstream/operator/graphics`): `re`, `W`, `W*`, `s`, `b`, `b*` and the others. |
| [Pdf4D.Render.Operators.State](../../src/Render/Pdf4D.Render.Operators.State.pas) | Port of the PDFBox state operators, `PDExtendedGraphicsState.copyIntoGraphicsState` and `RenderingIntent`: `i`, `J`, `d`, `j`, `M`, `w` and others. |
| [Pdf4D.Render.OptionalContent](../../src/Render/Pdf4D.Render.OptionalContent.pas) | Port of the optional content checks of PDFBox `PageDrawer` and `PDFRenderer.isGroupEnabled`: decides whether optional content is hidden. |
| [Pdf4D.Render.PageDrawer](../../src/Render/Pdf4D.Render.PageDrawer.pas) | Port of PDFBox `PageDrawer` and parts of `PDFStreamEngine`: `TPdfPageDrawer` draws one page, its annotations and optional content on a device. |
| [Pdf4D.Render.Shading.Axial](../../src/Render/Pdf4D.Render.Shading.Axial.pas) | Port of PDFBox `AxialShadingContext`: the pixel colours of a type 2 (axial) shading. |
| [Pdf4D.Render.Shading.Context](../../src/Render/Pdf4D.Render.Shading.Context.pas) | Port of PDFBox `ShadingContext` and `ShadingPaint`: the abstract shading context, the shading budget of a page and the rasterizer. |
| [Pdf4D.Render.Shading.Function](../../src/Render/Pdf4D.Render.Shading.Function.pas) | Port of PDFBox `Type1ShadingContext`: the pixel colours of a type 1 (function-based) shading. |
| [Pdf4D.Render.Shading.Patch](../../src/Render/Pdf4D.Render.Shading.Patch.pas) | Port of PDFBox `PatchMeshesShadingContext`, `Type6ShadingContext`, `Type7ShadingContext`, `CoonsPatch` and `TensorPatch`: patch mesh shadings. |
| [Pdf4D.Render.Shading.Radial](../../src/Render/Pdf4D.Render.Shading.Radial.pas) | Port of PDFBox `RadialShadingContext`: the pixel colours of a type 3 (radial) shading. |
| [Pdf4D.Render.Shading.Triangle](../../src/Render/Pdf4D.Render.Shading.Triangle.pas) | Port of PDFBox `GouraudShadingContext`, `Type4ShadingContext`, `Type5ShadingContext` and `ShadedTriangle`: triangle mesh shadings and mesh data reading. |
| [Pdf4D.Render.SoftMaskPaint](../../src/Render/Pdf4D.Render.SoftMaskPaint.pas) | Port of `applySoftMaskToPaint` and `applyTransferFunction` of PDFBox `PageDrawer` and of `SoftMask`: builds soft masks and image transfers. |
| [Pdf4D.Render.StrokeNormalizer](../../src/Render/Pdf4D.Render.StrokeNormalizer.pas) | `TPdfStrokeNormalizer` snaps stroke end points to pixel centres, as Java2D's default stroke normalization does under PDFBox. |
| [Pdf4D.Render.TilingPaint](../../src/Render/Pdf4D.Render.TilingPaint.pas) | Port of PDFBox `TilingPaint` and `TilingPaintFactory`: the cell bitmap of a tiling pattern and a bounded cache of paints. |

## Render/Native

The native rasterizer: a port of tiny-skia v0.12.0 (paths, strokes, edges, scan conversion, raster pipeline, pixmaps) and the device built on it.

| Unit | Description |
| --- | --- |
| [Pdf4D.Render.Native.AlphaRuns](../../src/Render/Native/Pdf4D.Render.Native.AlphaRuns.pas) | Port of tiny-skia `alpha_runs.rs`: `TTsAlphaRuns`, a sparse run-length encoded array of supersampled coverage values. |
| [Pdf4D.Render.Native.BlendMode](../../src/Render/Native/Pdf4D.Render.Native.BlendMode.pas) | Port of tiny-skia `blend_mode.rs`: the `TTsBlendMode` enumeration in tiny-skia's order. |
| [Pdf4D.Render.Native.Blitter](../../src/Render/Native/Pdf4D.Render.Native.Blitter.pas) | Port of tiny-skia `blitter.rs`: `TTsBlitter`, the abstract base that writes spans and masks to a destination. |
| [Pdf4D.Render.Native.ClipMask](../../src/Render/Native/Pdf4D.Render.Native.ClipMask.pas) | `TTsClipMask` applies a device's clip chain as Java2D does, keeping rectangles and masks per level of the chain. |
| [Pdf4D.Render.Native.Color](../../src/Render/Native/Pdf4D.Render.Native.Color.pas) | Port of tiny-skia `color.rs` (linear colour space only): 8-bit and floating point RGBA colours, plain and premultiplied. |
| [Pdf4D.Render.Native.Conversion](../../src/Render/Native/Pdf4D.Render.Native.Conversion.pas) | `TTsConversion` translates the Pdf4D device types into the types of the tiny-skia port, rejecting input it cannot draw. |
| [Pdf4D.Render.Native.Dash](../../src/Render/Native/Pdf4D.Render.Native.Dash.pas) | Port of tiny-skia `dash.rs`: `TTsStrokeDash` and the dashing of paths, and `TTsDashMeasure`, the limit of the segments that measure a dashed path. |
| [Pdf4D.Render.Native.Device](../../src/Render/Native/Pdf4D.Render.Native.Device.pas) | `TPdfNativeDevice`, a raster device on a `TPdfBitmap` drawn by the tiny-skia painter port, with clips and soft masks. |
| [Pdf4D.Render.Native.Edge](../../src/Render/Native/Pdf4D.Render.Native.Edge.pas) | Port of tiny-skia `edge.rs`: the line, quadratic and cubic edges of scan conversion. |
| [Pdf4D.Render.Native.EdgeBuilder](../../src/Render/Native/Pdf4D.Render.Native.EdgeBuilder.pas) | Port of tiny-skia `edge_builder.rs`: `TTsBasicEdgeBuilder` turns a path into a list of edges. |
| [Pdf4D.Render.Native.EdgeClipper](../../src/Render/Native/Pdf4D.Render.Native.EdgeClipper.pas) | Port of tiny-skia `edge_clipper.rs`, `line_clipper.rs` and the `PathEdge` iterator of `edge_builder.rs`: clipping of path segments. |
| [Pdf4D.Render.Native.FixedPoint](../../src/Render/Native/Pdf4D.Render.Native.FixedPoint.pas) | Port of tiny-skia `fixed_point.rs`: the 26.6, 24.8 and 16.16 fixed point types. |
| [Pdf4D.Render.Native.Geometry](../../src/Render/Native/Pdf4D.Render.Native.Geometry.pas) | Port of tiny-skia `Point`, `rect.rs`, `size.rs` and `geom.rs`: points, sizes and integer and float rectangles. |
| [Pdf4D.Render.Native.Mask](../../src/Render/Native/Pdf4D.Render.Native.Mask.pas) | Port of tiny-skia `mask.rs` without PNG: `TTsMask`, an alpha or luminance mask, and its sub-mask reference. |
| [Pdf4D.Render.Native.Painter](../../src/Render/Native/Pdf4D.Render.Native.Painter.pas) | Port of tiny-skia `painter.rs` and the drawing methods of `mask.rs`: filling and stroking paths and drawing pixmaps. |
| [Pdf4D.Render.Native.Path](../../src/Render/Native/Pdf4D.Render.Native.Path.pas) | Port of tiny-skia `path.rs` and `path_builder.rs`: `TTsPath`, its segment iterator and `TTsPathBuilder`. |
| [Pdf4D.Render.Native.Path64](../../src/Render/Native/Pdf4D.Render.Native.Path64.pas) | Port of tiny-skia `path64`: double precision points, quads, cubics and line-cubic intersections. |
| [Pdf4D.Render.Native.PathGeometry](../../src/Render/Native/Pdf4D.Render.Native.PathGeometry.pas) | Port of the two tiny-skia `path_geometry.rs` files: the geometry helpers for quadratic and cubic curves. |
| [Pdf4D.Render.Native.Pipeline.Blitter](../../src/Render/Native/Pdf4D.Render.Native.Pipeline.Blitter.pas) | Port of tiny-skia `pipeline/blitter.rs`: `TTsRasterPipelineBlitter`, the blitter that draws through the raster pipeline. |
| [Pdf4D.Render.Native.Pipeline.Context](../../src/Render/Native/Pdf4D.Render.Native.Pipeline.Context.pas) | Port of the contexts of tiny-skia `pipeline/mod.rs`: the mask, sampler, colour and tile contexts, plus a Decal spread mode. |
| [Pdf4D.Render.Native.Pipeline.Highp](../../src/Render/Native/Pdf4D.Render.Native.Pipeline.Highp.pas) | Port of tiny-skia `pipeline/highp.rs`: the high precision floating point pipeline stages, plus Pdf4D's DecalXY and CheckDecalMask stages. |
| [Pdf4D.Render.Native.Pipeline.Lowp](../../src/Render/Native/Pdf4D.Render.Native.Pipeline.Lowp.pas) | Port of tiny-skia `pipeline/lowp.rs`: the low precision 16-bit pipeline stages. |
| [Pdf4D.Render.Native.Pipeline](../../src/Render/Native/Pdf4D.Render.Native.Pipeline.pas) | Port of tiny-skia `pipeline/mod.rs`: `TTsRasterPipeline` and the builder that chooses the low or high precision pipeline. |
| [Pdf4D.Render.Native.Pixmap](../../src/Render/Native/Pdf4D.Render.Native.Pixmap.pas) | Port of tiny-skia `pixmap.rs` without PNG: `TTsPixmap`, pixmap references and sub-pixmaps. |
| [Pdf4D.Render.Native.Scalar](../../src/Render/Native/Pdf4D.Render.Native.Scalar.pas) | Port of tiny-skia `scalar.rs`, `floating_point.rs` and `math.rs`: helpers giving Rust's f32 and integer semantics, and checked float types. |
| [Pdf4D.Render.Native.Scan.AntiAlias](../../src/Render/Native/Pdf4D.Render.Native.Scan.AntiAlias.pas) | Port of tiny-skia `scan/path_aa.rs`: anti-aliased path filling with the supersampling `TTsSuperBlitter`. |
| [Pdf4D.Render.Native.Scan.Hairline](../../src/Render/Native/Pdf4D.Render.Native.Scan.Hairline.pas) | Port of tiny-skia `scan/hairline.rs`: scan conversion of hairlines without anti-aliasing. |
| [Pdf4D.Render.Native.Scan.HairlineAntiAlias](../../src/Render/Native/Pdf4D.Render.Native.Scan.HairlineAntiAlias.pas) | Port of tiny-skia `scan/hairline_aa.rs`: scan conversion of anti-aliased hairlines. |
| [Pdf4D.Render.Native.Scan](../../src/Render/Native/Pdf4D.Render.Native.Scan.pas) | Port of tiny-skia `scan/mod.rs` and `scan/path.rs`: the fill rules and non-anti-aliased path scan conversion. |
| [Pdf4D.Render.Native.Shader](../../src/Render/Native/Pdf4D.Render.Native.Shader.pas) | Port of tiny-skia `shaders/mod.rs` (solid colour and pattern), `shaders/pattern.rs` and `Paint`: shaders and paints. |
| [Pdf4D.Render.Native.Stage](../../src/Render/Native/Pdf4D.Render.Native.Stage.pas) | Port of the `Stage` enumeration of tiny-skia `pipeline/mod.rs`: the stages of the raster pipeline. |
| [Pdf4D.Render.Native.Stroker](../../src/Render/Native/Pdf4D.Render.Native.Stroker.pas) | Port of tiny-skia `stroker.rs`: line caps, line joins, stroke properties and the conversion of a stroke into a fill path. |
| [Pdf4D.Render.Native.Transform](../../src/Render/Native/Pdf4D.Render.Native.Transform.pas) | Port of tiny-skia `transform.rs` and the rectangle transforms of `rect.rs`: `TTsTransform`, an affine transformation. |
| [Pdf4D.Render.Native.Wide](../../src/Render/Native/Pdf4D.Render.Native.Wide.pas) | Port of tiny-skia `wide`: the SIMD-like lane types `f32x4`, `i32x8`, `u16x16` and the others, in plain Pascal. |

## Render/Skia

An alternative raster device that draws through Delphi's `System.Skia`.

| Unit | Description |
| --- | --- |
| [Pdf4D.Render.Skia.Convert](../../src/Render/Skia/Pdf4D.Render.Skia.Convert.pas) | `TPdfSkiaConvert` translates Pdf4D device types into `System.Skia` types, using only the API Delphi 12 and 13 share. |
| [Pdf4D.Render.Skia.Device](../../src/Render/Skia/Pdf4D.Render.Skia.Device.pas) | `TPdfSkiaDevice`, a raster device on a premultiplied RGBA Skia surface that runs every Skia call inside `TPdfFloatGuard`. |
