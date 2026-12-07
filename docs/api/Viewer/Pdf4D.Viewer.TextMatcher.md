# Pdf4D.Viewer.TextMatcher

Source: [src/Viewer/Pdf4D.Viewer.TextMatcher.pas](../../../src/Viewer/Pdf4D.Viewer.TextMatcher.pas) · Package: `Pdf4D.Viewer`

Finds every occurrence of a search query in a string of page text. The viewer search uses it; call it directly when you need the same matching rules on text you extracted yourself.

## Types

| Type | Kind |
|---|---|
| [TPdfTextMatch](#tpdftextmatch) | record |
| [TPdfTextMatcher](#tpdftextmatcher) | class |

## TPdfTextMatch

`record` · [Pdf4D.Viewer.TextMatcher.pas:11](../../../src/Viewer/Pdf4D.Viewer.TextMatcher.pas#L11)

```delphi
TPdfTextMatch = record
```

One match of a query in a text, as returned by `TPdfTextMatcher.FindAll`. Positions are 1-based and counted in UTF-16 code units.

### Fields

#### TPdfTextMatch.Start

```delphi
Start: Integer;
```

[Pdf4D.Viewer.TextMatcher.pas:12](../../../src/Viewer/Pdf4D.Viewer.TextMatcher.pas#L12)

1-based index of the first UTF-16 code unit of the match in the searched text.

#### TPdfTextMatch.Length

```delphi
Length: Integer;
```

[Pdf4D.Viewer.TextMatcher.pas:13](../../../src/Viewer/Pdf4D.Viewer.TextMatcher.pas#L13)

Number of UTF-16 code units the match covers in the searched text. It can differ from the query length, because one space in the query matches a whole run of whitespace.

## TPdfTextMatcher

`class` · [Pdf4D.Viewer.TextMatcher.pas:16](../../../src/Viewer/Pdf4D.Viewer.TextMatcher.pas#L16)

```delphi
TPdfTextMatcher = class
```

Static helper that searches text for a query. It holds no state; call its class functions without creating an instance.

### Methods

#### TPdfTextMatcher.FindAll

```delphi
class function FindAll(const Text, Query: string; const MatchCase: Boolean): TArray<TPdfTextMatch>; static;
```

[Pdf4D.Viewer.TextMatcher.pas:27](../../../src/Viewer/Pdf4D.Viewer.TextMatcher.pas#L27)

Returns every match of `Query` in `Text`, in order, without overlap. Whitespace runs in the query match any run of whitespace in the text; leading and trailing query whitespace is ignored, and a match never starts on whitespace. Without `MatchCase`, letters compare by the invariant upper case mapping. Returns an empty array for an empty or all-whitespace query.
