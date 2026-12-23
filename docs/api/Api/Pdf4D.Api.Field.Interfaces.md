# Pdf4D.Api.Field.Interfaces

Source: [src/Api/Pdf4D.Api.Field.Interfaces.pas](../../../src/Api/Pdf4D.Api.Field.Interfaces.pas) · Package: `Pdf4D`

Declares `IPdfField`, the public view of a field of the interactive form (AcroForm). Use it to read form fields and their values through `IPdfDocument.Fields`.

## Types

| Type | Kind |
|---|---|
| [IPdfField](#ipdffield) | interface |

## IPdfField

`interface` · [Pdf4D.Api.Field.Interfaces.pas:18](../../../src/Api/Pdf4D.Api.Field.Interfaces.pas#L18)

```delphi
IPdfField = interface
```

A field of the interactive form, terminal or not. The document creates it; the interface is reference counted and keeps its document alive. Broken field data does not break the document: the member gives an empty result and the problem goes to the log.

### Methods

#### IPdfField.Kind

```delphi
function Kind: TPdfFieldKind;
```

[Pdf4D.Api.Field.Interfaces.pas:21](../../../src/Api/Pdf4D.Api.Field.Interfaces.pas#L21)

Returns the kind of the field: text, check box, radio button, push button, combo box, list box, signature, or `NonTerminal` for a field that only groups other fields.

#### IPdfField.Name

```delphi
function Name: string;
```

[Pdf4D.Api.Field.Interfaces.pas:23](../../../src/Api/Pdf4D.Api.Field.Interfaces.pas#L23)

Returns the partial name of the field (`/T`). Returns an empty string when the field has no `/T`.

#### IPdfField.FullyQualifiedName

```delphi
function FullyQualifiedName: string;
```

[Pdf4D.Api.Field.Interfaces.pas:24](../../../src/Api/Pdf4D.Api.Field.Interfaces.pas#L24)

Returns the partial names of the field and its parents joined with a dot, such as `address.city`. Returns an empty string when none of them has a name.

#### IPdfField.Value

```delphi
function Value: string;
```

[Pdf4D.Api.Field.Interfaces.pas:27](../../../src/Api/Pdf4D.Api.Field.Interfaces.pas#L27)

Returns the value as text. A text field gives its `/V`, a check box or radio button its on value or `Off`, a combo box or list box its values as `[a, b]`; a push button, a signature field and a non-terminal field give an empty string.

#### IPdfField.Values

```delphi
function Values: TArray<string>;
```

[Pdf4D.Api.Field.Interfaces.pas:29](../../../src/Api/Pdf4D.Api.Field.Interfaces.pas#L29)

Returns the `/V` of a combo box or list box as separate strings, from the field itself and not inherited. Returns an empty array for other kinds, for a field without `/V`, and for broken data.

#### IPdfField.Children

```delphi
function Children: TArray<IPdfField>;
```

[Pdf4D.Api.Field.Interfaces.pas:31](../../../src/Api/Pdf4D.Api.Field.Interfaces.pas#L31)

Returns the child fields of a non-terminal field. Returns an empty array for a terminal field and when the children cannot be read. A kid that is a field of the form already (listed twice, or below another field as well) is left out, with one line in the log for the form, and a form gives at most 100,000 fields.

#### IPdfField.Signature

```delphi
function Signature: IPdfSignature;
```

[Pdf4D.Api.Field.Interfaces.pas:34](../../../src/Api/Pdf4D.Api.Field.Interfaces.pas#L34)

Returns the signature dictionary (`/V`) of a signed signature field. Returns nil for another kind of field and for a signature field without `/V` or whose `/V` is no dictionary. Nothing is verified.
