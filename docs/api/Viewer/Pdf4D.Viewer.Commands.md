# Pdf4D.Viewer.Commands

Source: [src/Viewer/Pdf4D.Viewer.Commands.pas](../../../src/Viewer/Pdf4D.Viewer.Commands.pas) · Package: `Pdf4D.Viewer`

Holds the framework-independent logic of the viewer commands and the zoom and page number fields. The VCL and FMX actions and toolbars use it to decide when a command is enabled or checked and what it does.

## Types

| Type | Kind |
|---|---|
| [TPdfViewerCommand](#tpdfviewercommand) | enum |
| [TPdfZoomText](#tpdfzoomtext) | record |
| [TPdfViewerCommands](#tpdfviewercommands) | class |

## TPdfViewerCommand

`enum` · [Pdf4D.Viewer.Commands.pas:16](../../../src/Viewer/Pdf4D.Viewer.Commands.pas#L16)

```delphi
TPdfViewerCommand = (FirstPage, PriorPage, NextPage, LastPage, ZoomIn, ZoomOut, ZoomFitWidth, ZoomFitPage, RotateClockwise, RotateCounterclockwise, Copy, Print, Search);
```

The commands of a viewer: page navigation, zoom and fit modes, rotation, copy, print and search. `Copy`, `Print` and `Search` need the clipboard, a dialog or a search bar, so the framework runs them itself.

## TPdfZoomText

`record` · [Pdf4D.Viewer.Commands.pas:21](../../../src/Viewer/Pdf4D.Viewer.Commands.pas#L21)

```delphi
TPdfZoomText = record
```

Converts between a zoom and its text in a zoom list: the name of a fit mode, or a percentage. Has only class methods.

### Methods

#### TPdfZoomText.Items

```delphi
class function Items: TArray<string>; static;
```

[Pdf4D.Viewer.Commands.pas:27](../../../src/Viewer/Pdf4D.Viewer.Commands.pas#L27)

Returns the items of a zoom list: 'Fit width' and 'Fit page' first, then the percentages of `PdfZoomSteps` with a '%' sign.

#### TPdfZoomText.IndexOf

```delphi
class function IndexOf(const Mode: TPdfZoomMode; const Zoom: Single): Integer; static;
```

[Pdf4D.Viewer.Commands.pas:29](../../../src/Viewer/Pdf4D.Viewer.Commands.pas#L29)

Returns the position of a zoom in `Items`. Returns -1 for a `Factor` zoom whose rounded percentage is not one of the steps; raises `ENotSupportedException` for an unknown mode.

#### TPdfZoomText.Format

```delphi
class function Format(const Mode: TPdfZoomMode; const Zoom: Single): string; static;
```

[Pdf4D.Viewer.Commands.pas:31](../../../src/Viewer/Pdf4D.Viewer.Commands.pas#L31)

Returns 'Fit width', 'Fit page', or the zoom factor as a whole percentage such as '125%'. Raises `ENotSupportedException` for an unknown mode.

#### TPdfZoomText.TryParse

```delphi
class function TryParse(const Text: string; out Mode: TPdfZoomMode; out Zoom: Single): Boolean; static;
```

[Pdf4D.Viewer.Commands.pas:34](../../../src/Viewer/Pdf4D.Viewer.Commands.pas#L34)

Reads the name of a fit mode (case insensitive) or a percentage above zero, with or without '%'; spaces around it do not count. For a percentage `Mode` is `Factor` and `Zoom` the factor; returns False for any other text.

## TPdfViewerCommands

`class` · [Pdf4D.Viewer.Commands.pas:39](../../../src/Viewer/Pdf4D.Viewer.Commands.pas#L39)

```delphi
TPdfViewerCommands = class
```

When the commands of a viewer apply and what they do, for the actions and toolbars of every framework. `Document` is the document a command works on; `Controller` is the page view of the zoom, rotate and copy commands and may be nil for the others. Has only class methods.

### Methods

#### TPdfViewerCommands.IsOpen

```delphi
class function IsOpen(const Document: TPdf4DCustomDocument): Boolean; static;
```

[Pdf4D.Viewer.Commands.pas:41](../../../src/Viewer/Pdf4D.Viewer.Commands.pas#L41)

Returns True when `Document` is assigned and its state is `Open`.

#### TPdfViewerCommands.CanExecute

```delphi
class function CanExecute(const Command: TPdfViewerCommand; const Document: TPdf4DCustomDocument; const Controller: TPdfPageViewController): Boolean; static;
```

[Pdf4D.Viewer.Commands.pas:42](../../../src/Viewer/Pdf4D.Viewer.Commands.pas#L42)

Returns whether a command applies now. All need an open document; page navigation needs a page to move to, zoom and rotate need a `Controller`, Copy needs a selection and `CanCopy`, Print needs `CanPrint`.

#### TPdfViewerCommands.IsChecked

```delphi
class function IsChecked(const Command: TPdfViewerCommand; const Controller: TPdfPageViewController): Boolean; static;
```

[Pdf4D.Viewer.Commands.pas:45](../../../src/Viewer/Pdf4D.Viewer.Commands.pas#L45)

Returns True for `ZoomFitWidth` or `ZoomFitPage` while the page view has that zoom mode. False for every other command and when `Controller` is nil.

#### TPdfViewerCommands.Execute

```delphi
class procedure Execute(const Command: TPdfViewerCommand; const Document: TPdf4DCustomDocument; const Controller: TPdfPageViewController); static;
```

[Pdf4D.Viewer.Commands.pas:48](../../../src/Viewer/Pdf4D.Viewer.Commands.pas#L48)

Runs a navigation, zoom or rotate command on the document or the page view. Raises `EPdfViewerException` for Copy, Print and Search, which the framework runs, and `EInvalidOpException` when `CanExecute` is False.

#### TPdfViewerCommands.PageNumberText

```delphi
class function PageNumberText(const Document: TPdf4DCustomDocument): string; static;
```

[Pdf4D.Viewer.Commands.pas:52](../../../src/Viewer/Pdf4D.Viewer.Commands.pas#L52)

Returns the 1-based number of the current page for the page number field. Empty while the document is not open.

#### TPdfViewerCommands.PageCountText

```delphi
class function PageCountText(const Document: TPdf4DCustomDocument): string; static;
```

[Pdf4D.Viewer.Commands.pas:54](../../../src/Viewer/Pdf4D.Viewer.Commands.pas#L54)

Returns the text after the page number field, such as ' / 3'. Shows 0 pages while the document is not open.

#### TPdfViewerCommands.TryGoToPageNumber

```delphi
class function TryGoToPageNumber(const Document: TPdf4DCustomDocument; const Text: string): Boolean; static;
```

[Pdf4D.Viewer.Commands.pas:56](../../../src/Viewer/Pdf4D.Viewer.Commands.pas#L56)

Makes the page with this 1-based number the current page; spaces around the text do not count. Returns False, and changes nothing, for a text that is not a page of the open document.
