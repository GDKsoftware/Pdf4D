# Pdf4D.Viewer.Overlay

Source: [src/Viewer/Pdf4D.Viewer.Overlay.pas](../../../src/Viewer/Pdf4D.Viewer.Overlay.pas) · Package: `Pdf4D.Viewer`

Holds the list of overlays of one document: shapes in PDF user space that the views draw over a page. You reach it through the viewer document when you want to mark regions such as highlights on a page.

## Types

| Type | Kind |
|---|---|
| [TPdfOverlayList](#tpdfoverlaylist) | class |

## TPdfOverlayList

`class` · [Pdf4D.Viewer.Overlay.pas:18](../../../src/Viewer/Pdf4D.Viewer.Overlay.pas#L18)

```delphi
TPdfOverlayList = class
```

The overlays of one document, each with an Id, a page, quads in PDF user space, a style and a color. The owner creates it with callbacks that report the document state; it owns its items. Use it on the UI thread only.

### Constructors

#### TPdfOverlayList.Create

```delphi
constructor Create(const IsOpen: TFunc<Boolean>; const PageCount: TFunc<Integer>; const OnChanged: TProc);
```

[Pdf4D.Viewer.Overlay.pas:31](../../../src/Viewer/Pdf4D.Viewer.Overlay.pas#L31)

Creates an empty list. `IsOpen` and `PageCount` are called to check the current document on every `Add`; `OnChanged` is called after `Add`, `Remove` or `Clear` changed the list and may be nil.

### Destructors

#### TPdfOverlayList.Destroy

```delphi
destructor Destroy; override;
```

[Pdf4D.Viewer.Overlay.pas:32](../../../src/Viewer/Pdf4D.Viewer.Overlay.pas#L32)

Frees the list and its items.

### Methods

#### TPdfOverlayList.Add

```delphi
function Add(const PageIndex: Integer; const Quads: TArray<TPdfQuad>; const Style: TPdfOverlayStyle; const Color: TAlphaColor): Integer;
```

[Pdf4D.Viewer.Overlay.pas:36](../../../src/Viewer/Pdf4D.Viewer.Overlay.pas#L36)

Adds an overlay on the 0-based page `PageIndex` and returns its new Id; Ids start at 1 and are never reused by the list. The quads are copied. Raises `EInvalidOpException` when the document is not open, `EArgumentOutOfRangeException` for a page outside it and `EArgumentException` for no quads or a quad that is not finite.

#### TPdfOverlayList.Remove

```delphi
procedure Remove(const Id: Integer);
```

[Pdf4D.Viewer.Overlay.pas:38](../../../src/Viewer/Pdf4D.Viewer.Overlay.pas#L38)

Removes the overlay with this Id and calls `OnChanged`. An unknown Id does nothing.

#### TPdfOverlayList.Clear

```delphi
procedure Clear;
```

[Pdf4D.Viewer.Overlay.pas:39](../../../src/Viewer/Pdf4D.Viewer.Overlay.pas#L39)

Removes all overlays and calls `OnChanged`. On an empty list it does nothing and does not call `OnChanged`.

#### TPdfOverlayList.Items

```delphi
function Items: TArray<TPdfOverlay>;
```

[Pdf4D.Viewer.Overlay.pas:40](../../../src/Viewer/Pdf4D.Viewer.Overlay.pas#L40)

Returns a copy of all overlays in the order they were added.

#### TPdfOverlayList.OnPage

```delphi
function OnPage(const PageIndex: Integer): TArray<TPdfOverlay>;
```

[Pdf4D.Viewer.Overlay.pas:41](../../../src/Viewer/Pdf4D.Viewer.Overlay.pas#L41)

Returns the overlays on the 0-based page `PageIndex`, in the order they were added. Returns an empty array when the page has none.
