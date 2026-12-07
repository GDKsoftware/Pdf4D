# Pdf4D.Viewer.PageText

Source: [src/Viewer/Pdf4D.Viewer.PageText.pas](../../../src/Viewer/Pdf4D.Viewer.PageText.pas) · Package: `Pdf4D.Viewer`

Holds the text and links of one page as the viewer uses them for hover, hit testing and selection. You meet it when you work with the page text that a viewer session delivers, for example to select words yourself.

## Types

| Type | Kind |
|---|---|
| [IPdfPageText](#ipdfpagetext) | interface |
| [TPdfPageText](#tpdfpagetext) | class |

## IPdfPageText

`interface` · [Pdf4D.Viewer.PageText.pas:19](../../../src/Viewer/Pdf4D.Viewer.PageText.pas#L19)

```delphi
IPdfPageText = interface
```

Immutable snapshot of the words, segments, lines and links of one page, made on the worker of a session; safe to share between threads. It is reference counted. The arrays it returns are its own: a caller must not change them, because a dynamic array is not copied on write.

### Methods

#### IPdfPageText.PageIndex

```delphi
function PageIndex: Integer;
```

[Pdf4D.Viewer.PageText.pas:21](../../../src/Viewer/Pdf4D.Viewer.PageText.pas#L21)

Returns the 0-based index of the page the text belongs to.

#### IPdfPageText.IsEmpty

```delphi
function IsEmpty: Boolean;
```

[Pdf4D.Viewer.PageText.pas:23](../../../src/Viewer/Pdf4D.Viewer.PageText.pas#L23)

Returns True when the page has no words, as for a scanned page or a page whose text could not be read.

#### IPdfPageText.Words

```delphi
function Words: TArray<TPdfTextFragment>;
```

[Pdf4D.Viewer.PageText.pas:25](../../../src/Viewer/Pdf4D.Viewer.PageText.pas#L25)

Returns the words of the page in reading order, with their quads in PDF user space. Returns an empty array for a page without text.

#### IPdfPageText.Segments

```delphi
function Segments: TArray<TPdfTextFragment>;
```

[Pdf4D.Viewer.PageText.pas:26](../../../src/Viewer/Pdf4D.Viewer.PageText.pas#L26)

Returns the text segments of the page, in the order of the text layout, with their quads in PDF user space.

#### IPdfPageText.Lines

```delphi
function Lines: TArray<TPdfTextFragment>;
```

[Pdf4D.Viewer.PageText.pas:27](../../../src/Viewer/Pdf4D.Viewer.PageText.pas#L27)

Returns the text lines of the page, in the order of the text layout, with their quads in PDF user space.

#### IPdfPageText.Links

```delphi
function Links: TArray<TPdfLink>;
```

[Pdf4D.Viewer.PageText.pas:28](../../../src/Viewer/Pdf4D.Viewer.PageText.pas#L28)

Returns the link annotations of the page, in /Annots order, with their quads in PDF user space.

#### IPdfPageText.TryFindSegmentAt

```delphi
function TryFindSegmentAt(const Point: TPointF; out Segment: TPdfTextFragment): Boolean;
```

[Pdf4D.Viewer.PageText.pas:30](../../../src/Viewer/Pdf4D.Viewer.PageText.pas#L30)

Returns True with the segment that has a quad containing `Point`, in PDF user space. Returns False and an empty fragment when no segment is there.

#### IPdfPageText.TryFindWordAt

```delphi
function TryFindWordAt(const Point: TPointF; out WordIndex: Integer): Boolean;
```

[Pdf4D.Viewer.PageText.pas:31](../../../src/Viewer/Pdf4D.Viewer.PageText.pas#L31)

Returns True with the index in `Words` of the word that has a quad containing `Point`, in PDF user space. Returns False and -1 when no word is there.

#### IPdfPageText.TryFindNearestWord

```delphi
function TryFindNearestWord(const Point: TPointF; out WordIndex: Integer): Boolean;
```

[Pdf4D.Viewer.PageText.pas:33](../../../src/Viewer/Pdf4D.Viewer.PageText.pas#L33)

Returns True with the index in `Words` of the word nearest to `Point`, in PDF user space; a word that contains the point is at distance 0. Returns False and -1 only when `IsEmpty`.

#### IPdfPageText.TryFindLinkAt

```delphi
function TryFindLinkAt(const Point: TPointF; out Link: TPdfLink): Boolean;
```

[Pdf4D.Viewer.PageText.pas:35](../../../src/Viewer/Pdf4D.Viewer.PageText.pas#L35)

Returns True with the link that has a quad containing `Point`, in PDF user space; when links overlap, the last one in /Annots order wins. Returns False and an empty link when none is there.

#### IPdfPageText.Select

```delphi
function Select(const AnchorWord, FocusWord: Integer; const Kind: TPdfSelectionKind): TPdfTextSelection;
```

[Pdf4D.Viewer.PageText.pas:37](../../../src/Viewer/Pdf4D.Viewer.PageText.pas#L37)

Returns the selection of the words from `Min(AnchorWord, FocusWord)` to `Max(AnchorWord, FocusWord)`, with one quad per line and the text joined by spaces and line breaks. Raises `EArgumentOutOfRangeException` for an index outside `Words`.

#### IPdfPageText.SelectAll

```delphi
function SelectAll: TPdfTextSelection;
```

[Pdf4D.Viewer.PageText.pas:38](../../../src/Viewer/Pdf4D.Viewer.PageText.pas#L38)

Returns a selection of all words of the page, of kind `Drag`. For an empty page the selection has no text and no quads.

## TPdfPageText

`class` · [Pdf4D.Viewer.PageText.pas:41](../../../src/Viewer/Pdf4D.Viewer.PageText.pas#L41)

```delphi
TPdfPageText = class(TInterfacedObject, IPdfPageText)
```

Implements `IPdfPageText` from a text layout and the links of a page. The viewer session creates it on its worker; use it through the interface, which is reference counted.

### Constructors

#### TPdfPageText.Create

```delphi
constructor Create(const Layout: IPdfTextLayout; const Links: TArray<TPdfLink>);
```

[Pdf4D.Viewer.PageText.pas:83](../../../src/Viewer/Pdf4D.Viewer.PageText.pas#L83)

Creates a snapshot of the words, segments and lines of `Layout` and of `Links`. Copies everything, quads included, and keeps no reference to `Layout`.

### Methods

#### TPdfPageText.Empty

```delphi
class function Empty(const PageIndex: Integer): IPdfPageText; static;
```

[Pdf4D.Viewer.PageText.pas:85](../../../src/Viewer/Pdf4D.Viewer.PageText.pas#L85)

Returns a page text without words, segments, lines or links for the 0-based page `PageIndex`. The session gives it when the text of a page could not be read.

#### TPdfPageText.PageIndex

```delphi
function PageIndex: Integer;
```

[Pdf4D.Viewer.PageText.pas:87](../../../src/Viewer/Pdf4D.Viewer.PageText.pas#L87)

Returns the 0-based index of the page the text belongs to.

#### TPdfPageText.IsEmpty

```delphi
function IsEmpty: Boolean;
```

[Pdf4D.Viewer.PageText.pas:88](../../../src/Viewer/Pdf4D.Viewer.PageText.pas#L88)

Returns True when the page has no words.

#### TPdfPageText.Words

```delphi
function Words: TArray<TPdfTextFragment>;
```

[Pdf4D.Viewer.PageText.pas:89](../../../src/Viewer/Pdf4D.Viewer.PageText.pas#L89)

Returns the words of the page in reading order. The array is the internal one; do not change it.

#### TPdfPageText.Segments

```delphi
function Segments: TArray<TPdfTextFragment>;
```

[Pdf4D.Viewer.PageText.pas:90](../../../src/Viewer/Pdf4D.Viewer.PageText.pas#L90)

Returns the text segments of the page. The array is the internal one; do not change it.

#### TPdfPageText.Lines

```delphi
function Lines: TArray<TPdfTextFragment>;
```

[Pdf4D.Viewer.PageText.pas:91](../../../src/Viewer/Pdf4D.Viewer.PageText.pas#L91)

Returns the text lines of the page. The array is the internal one; do not change it.

#### TPdfPageText.Links

```delphi
function Links: TArray<TPdfLink>;
```

[Pdf4D.Viewer.PageText.pas:92](../../../src/Viewer/Pdf4D.Viewer.PageText.pas#L92)

Returns the links of the page in /Annots order. The array is the internal one; do not change it.

#### TPdfPageText.TryFindSegmentAt

```delphi
function TryFindSegmentAt(const Point: TPointF; out Segment: TPdfTextFragment): Boolean;
```

[Pdf4D.Viewer.PageText.pas:93](../../../src/Viewer/Pdf4D.Viewer.PageText.pas#L93)

Returns True with the segment that has a quad containing `Point`, in PDF user space. Returns False and an empty fragment otherwise.

#### TPdfPageText.TryFindWordAt

```delphi
function TryFindWordAt(const Point: TPointF; out WordIndex: Integer): Boolean;
```

[Pdf4D.Viewer.PageText.pas:94](../../../src/Viewer/Pdf4D.Viewer.PageText.pas#L94)

Returns True with the index of the word that has a quad containing `Point`, in PDF user space. Returns False and -1 otherwise.

#### TPdfPageText.TryFindNearestWord

```delphi
function TryFindNearestWord(const Point: TPointF; out WordIndex: Integer): Boolean;
```

[Pdf4D.Viewer.PageText.pas:95](../../../src/Viewer/Pdf4D.Viewer.PageText.pas#L95)

Returns True with the index of the word nearest to `Point`, in PDF user space. Returns False and -1 only when the page has no words.

#### TPdfPageText.TryFindLinkAt

```delphi
function TryFindLinkAt(const Point: TPointF; out Link: TPdfLink): Boolean;
```

[Pdf4D.Viewer.PageText.pas:96](../../../src/Viewer/Pdf4D.Viewer.PageText.pas#L96)

Returns True with the link under `Point`, in PDF user space; the last link in /Annots order wins. Returns False and an empty link otherwise.

#### TPdfPageText.Select

```delphi
function Select(const AnchorWord, FocusWord: Integer; const Kind: TPdfSelectionKind): TPdfTextSelection;
```

[Pdf4D.Viewer.PageText.pas:97](../../../src/Viewer/Pdf4D.Viewer.PageText.pas#L97)

Returns the selection of the words between `AnchorWord` and `FocusWord`, both included, with one quad per line. Raises `EArgumentOutOfRangeException` for an index outside the words.

#### TPdfPageText.SelectAll

```delphi
function SelectAll: TPdfTextSelection;
```

[Pdf4D.Viewer.PageText.pas:98](../../../src/Viewer/Pdf4D.Viewer.PageText.pas#L98)

Returns a `Drag` selection of all words of the page; empty text and no quads when the page has no words.
