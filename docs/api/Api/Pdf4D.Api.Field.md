# Pdf4D.Api.Field

Source: [src/Api/Pdf4D.Api.Field.pas](../../../src/Api/Pdf4D.Api.Field.pas) · Package: `Pdf4D`

Holds `TPdfField`, the implementation of `IPdfField` over the field model. Library users work with `IPdfField` and do not need this unit directly.

## Types

| Type | Kind |
|---|---|
| [TPdfField](#tpdffield) | class |

## TPdfField

`class` · [Pdf4D.Api.Field.pas:15](../../../src/Api/Pdf4D.Api.Field.pas#L15)

```delphi
TPdfField = class(TInterfacedObject, IPdfField)
```

Implements `IPdfField` for one field of the AcroForm. It holds the document handle, which keeps the document alive, and does not own the model field. Members that read field data catch an `EPdfException`, log it and return an empty result.

### Constructors

#### TPdfField.Create

```delphi
constructor Create(const Handle: IPdfDocumentHandle; const Field: TPDField);
```

[Pdf4D.Api.Field.pas:23](../../../src/Api/Pdf4D.Api.Field.pas#L23)

Creates the API object for `Field` and keeps a reference to `Handle`. The form keeps owning the model field.

### Methods

#### TPdfField.Wrap

```delphi
class function Wrap(const Handle: IPdfDocumentHandle; const Fields: TArray<TPDField>): TArray<IPdfField>; static;
```

[Pdf4D.Api.Field.pas:26](../../../src/Api/Pdf4D.Api.Field.pas#L26)

Returns one `IPdfField` for each model field, in the same order. Returns an empty array when `Fields` is empty.

#### TPdfField.Kind

```delphi
function Kind: TPdfFieldKind;
```

[Pdf4D.Api.Field.pas:28](../../../src/Api/Pdf4D.Api.Field.pas#L28)

Returns the kind of the field as the model determined it.

#### TPdfField.Name

```delphi
function Name: string;
```

[Pdf4D.Api.Field.pas:29](../../../src/Api/Pdf4D.Api.Field.pas#L29)

Returns the partial name `/T`, or an empty string when there is none.

#### TPdfField.FullyQualifiedName

```delphi
function FullyQualifiedName: string;
```

[Pdf4D.Api.Field.pas:30](../../../src/Api/Pdf4D.Api.Field.pas#L30)

Returns the dot-joined partial names of the field and its parents, or an empty string when none has a name.

#### TPdfField.Value

```delphi
function Value: string;
```

[Pdf4D.Api.Field.pas:31](../../../src/Api/Pdf4D.Api.Field.pas#L31)

Returns the value of the field as text. An `EPdfException`, such as one for an `/Opt` or `/V` array that holds something else than strings, is logged and gives an empty string.

#### TPdfField.Values

```delphi
function Values: TArray<string>;
```

[Pdf4D.Api.Field.pas:32](../../../src/Api/Pdf4D.Api.Field.pas#L32)

Returns the `/V` of a choice field as separate strings, or an empty array for other kinds. An `EPdfException` is logged and gives an empty array.

#### TPdfField.Children

```delphi
function Children: TArray<IPdfField>;
```

[Pdf4D.Api.Field.pas:33](../../../src/Api/Pdf4D.Api.Field.pas#L33)

Returns the child fields as `IPdfField` objects. An `EPdfException` while building them is logged and gives an empty array.

#### TPdfField.Signature

```delphi
function Signature: IPdfSignature;
```

[Pdf4D.Api.Field.pas:34](../../../src/Api/Pdf4D.Api.Field.pas#L34)

Returns a new `IPdfSignature` for the signature dictionary of a signed signature field, or nil when there is none. An `EPdfException` is logged and gives nil.
