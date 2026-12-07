# Pdf4D.Viewer.PasswordRetry

Source: [src/Viewer/Pdf4D.Viewer.PasswordRetry.pas](../../../src/Viewer/Pdf4D.Viewer.PasswordRetry.pas) · Package: `Pdf4D.Viewer`

Asks the user for a password when a viewer document fails to open because the password is wrong or missing, and opens the file again with the answer. Use it when your application wants a password prompt without handling the open failure itself.

## Types

| Type | Kind |
|---|---|
| [TPdfPasswordQuery](#tpdfpasswordquery) | reference |
| [TPdfPasswordRetry](#tpdfpasswordretry) | class |

## TPdfPasswordQuery

`reference` · [Pdf4D.Viewer.PasswordRetry.pas:18](../../../src/Viewer/Pdf4D.Viewer.PasswordRetry.pas#L18)

```delphi
TPdfPasswordQuery = reference to function(out Password: string): Boolean;
```

Callback that asks the user for the password of the document. Returns True with the answer in `Password`, or False when the user cancels.

## TPdfPasswordRetry

`class` · [Pdf4D.Viewer.PasswordRetry.pas:23](../../../src/Viewer/Pdf4D.Viewer.PasswordRetry.pas#L23)

```delphi
TPdfPasswordRetry = class
```

Asks for the password of a document that failed to open with an invalid password and opens the file again with the answer, at most `MaxPasswordAttempts` times; a cancel stops the questions. Only a file can be opened again, not a stream. The application creates and frees it; it does not own the document. UI thread only.

### Constructors

#### TPdfPasswordRetry.Create

```delphi
constructor Create(const Query: TPdfPasswordQuery);
```

[Pdf4D.Viewer.PasswordRetry.pas:37](../../../src/Viewer/Pdf4D.Viewer.PasswordRetry.pas#L37)

Creates a retry that asks through `Query`, enabled and without a document. Raises `EArgumentNilException` when `Query` is nil.

### Destructors

#### TPdfPasswordRetry.Destroy

```delphi
destructor Destroy; override;
```

[Pdf4D.Viewer.PasswordRetry.pas:38](../../../src/Viewer/Pdf4D.Viewer.PasswordRetry.pas#L38)

Frees the retry and detaches it from its document. The document itself is not freed.

### Methods

#### TPdfPasswordRetry.CanAsk

```delphi
function CanAsk: Boolean;
```

[Pdf4D.Viewer.PasswordRetry.pas:41](../../../src/Viewer/Pdf4D.Viewer.PasswordRetry.pas#L41)

Returns True when the retry is enabled, the document failed with an invalid password, fewer than `MaxPasswordAttempts` questions were asked and the document can be opened again.

### Properties

#### TPdfPasswordRetry.Document

```delphi
property Document: TPdf4DCustomDocument read GetDocument write SetDocument;
```

[Pdf4D.Viewer.PasswordRetry.pas:44](../../../src/Viewer/Pdf4D.Viewer.PasswordRetry.pas#L44)

The document the retry watches, through an internal link that follows its change notifications. Setting it resets `Attempts` to 0; nil when no document is attached.

#### TPdfPasswordRetry.IsEnabled

```delphi
property IsEnabled: Boolean read FIsEnabled write FIsEnabled;
```

[Pdf4D.Viewer.PasswordRetry.pas:46](../../../src/Viewer/Pdf4D.Viewer.PasswordRetry.pas#L46)

True when the retry asks for a password after a failed open. Default True; False means no questions.

#### TPdfPasswordRetry.Attempts

```delphi
property Attempts: Integer read FAttempts;
```

[Pdf4D.Viewer.PasswordRetry.pas:48](../../../src/Viewer/Pdf4D.Viewer.PasswordRetry.pas#L48)

Number of questions asked since the application opened the document, or since the last successful open. A cancel sets it to `MaxPasswordAttempts`, which stops further questions.

## Constants

### MaxPasswordAttempts

```delphi
MaxPasswordAttempts = 3;
```

[Pdf4D.Viewer.PasswordRetry.pas:14](../../../src/Viewer/Pdf4D.Viewer.PasswordRetry.pas#L14)

Maximum number of times `TPdfPasswordRetry` asks for a password for one open of the application. Its value is 3.
