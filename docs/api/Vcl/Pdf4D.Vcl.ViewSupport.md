# Pdf4D.Vcl.ViewSupport

Source: [src/Vcl/Pdf4D.Vcl.ViewSupport.pas](../../../src/Vcl/Pdf4D.Vcl.ViewSupport.pas) · Package: `Pdf4D.Vcl`

Holds the window base class and helpers that the VCL page view and thumbnails share. A user of the library rarely needs it directly; it matters when writing a new VCL view on top of a viewer controller.

## Types

| Type | Kind |
|---|---|
| [TPdfVclViewControl](#tpdfvclviewcontrol) | class |
| [TPdfVclViewSupport](#tpdfvclviewsupport) | class |

## TPdfVclViewControl

`class` · [Pdf4D.Vcl.ViewSupport.pas:19](../../../src/Vcl/Pdf4D.Vcl.ViewSupport.pas#L19)

```delphi
TPdfVclViewControl = class(TCustomControl)
```

The common base window of `TPdf4DPageView` and `TPdf4DThumbnails`. It remembers the pixels per inch of the last DPI change, passes the viewport to the controller after every change of scale, and invalidates a rectangle of the window for the controller. Its members are protected.

## TPdfVclViewSupport

`class` · [Pdf4D.Vcl.ViewSupport.pas:34](../../../src/Vcl/Pdf4D.Vcl.ViewSupport.pas#L34)

```delphi
TPdfVclViewSupport = class
```

A static helper class with the color and scroll bar code that the VCL page view and thumbnails share. It is never instantiated.

### Methods

#### TPdfVclViewSupport.ToAlphaColor

```delphi
class function ToAlphaColor(const Color: TColor; const Opacity: Byte): TAlphaColor; static;
```

[Pdf4D.Vcl.ViewSupport.pas:37](../../../src/Vcl/Pdf4D.Vcl.ViewSupport.pas#L37)

Returns `Color` as a `TAlphaColor` with `Opacity` as its alpha byte. System colors such as `clWindow` are resolved to RGB first through `ColorToRGB`.

#### TPdfVclViewSupport.ApplyScrollBar

```delphi
class procedure ApplyScrollBar(const Handle: HWND; const Bar, ContentLength, ViewLength, Position: Integer); static;
```

[Pdf4D.Vcl.ViewSupport.pas:39](../../../src/Vcl/Pdf4D.Vcl.ViewSupport.pas#L39)

Sets the range (0 to `ContentLength` - 1), the page size (`ViewLength`) and the position of scroll bar `Bar` of the window `Handle`, and redraws it. Windows hides a bar that has nothing to scroll.

#### TPdfVclViewSupport.TryScrollTarget

```delphi
class function TryScrollTarget(const Handle: HWND; const Bar, ScrollCode, LineStep: Integer; out Target: Integer): Boolean; static;
```

[Pdf4D.Vcl.ViewSupport.pas:41](../../../src/Vcl/Pdf4D.Vcl.ViewSupport.pas#L41)

Computes in `Target` the position that a `WM_HSCROLL` or `WM_VSCROLL` code moves scroll bar `Bar` to, clamped to the range of the bar. `LineStep` is the step in pixels for a line up or down; a page step uses the page size of the bar. Returns False for a code that moves nothing or when the bar info cannot be read.
