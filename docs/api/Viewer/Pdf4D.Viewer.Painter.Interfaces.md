# Pdf4D.Viewer.Painter.Interfaces

Source: [src/Viewer/Pdf4D.Viewer.Painter.Interfaces.pas](../../../src/Viewer/Pdf4D.Viewer.Painter.Interfaces.pas) · Package: `Pdf4D.Viewer`

Declares the interfaces between the framework-neutral viewer controllers and the VCL or FMX control that shows them. Implement them only when you put a page view or thumbnails controller in a control of your own; the Pdf4D components already do.

## Types

| Type | Kind |
|---|---|
| [IPdfViewImage](#ipdfviewimage) | interface |
| [IPdfViewPainter](#ipdfviewpainter) | interface |
| [IPdfViewHost](#ipdfviewhost) | interface |

## IPdfViewImage

`interface` · [Pdf4D.Viewer.Painter.Interfaces.pas:16](../../../src/Viewer/Pdf4D.Viewer.Painter.Interfaces.pas#L16)

```delphi
IPdfViewImage = interface
```

A picture that the framework shell made from a rendered bitmap and keeps in its own format, returned by `IPdfViewHost.CreateImage`. It is reference counted; the controllers keep it in their caches.

### Methods

#### IPdfViewImage.Width

```delphi
function Width: Integer;
```

[Pdf4D.Viewer.Painter.Interfaces.pas:18](../../../src/Viewer/Pdf4D.Viewer.Painter.Interfaces.pas#L18)

Returns the width of the picture in pixels.

#### IPdfViewImage.Height

```delphi
function Height: Integer;
```

[Pdf4D.Viewer.Painter.Interfaces.pas:19](../../../src/Viewer/Pdf4D.Viewer.Painter.Interfaces.pas#L19)

Returns the height of the picture in pixels.

## IPdfViewPainter

`interface` · [Pdf4D.Viewer.Painter.Interfaces.pas:23](../../../src/Viewer/Pdf4D.Viewer.Painter.Interfaces.pas#L23)

```delphi
IPdfViewPainter = interface
```

Draws in device pixels of the viewport. The framework shell implements it and passes it to the controller when the control paints; it is reference counted.

### Methods

#### IPdfViewPainter.FillRect

```delphi
procedure FillRect(const Rect: TRectF; const Color: TAlphaColor);
```

[Pdf4D.Viewer.Painter.Interfaces.pas:25](../../../src/Viewer/Pdf4D.Viewer.Painter.Interfaces.pas#L25)

Fills `Rect` with `Color`.

#### IPdfViewPainter.DrawImage

```delphi
procedure DrawImage(const Image: IPdfViewImage; const Source: TRect; const Dest: TRectF);
```

[Pdf4D.Viewer.Painter.Interfaces.pas:27](../../../src/Viewer/Pdf4D.Viewer.Painter.Interfaces.pas#L27)

Draws the `Source` pixels of `Image` into `Dest`, scaling when the sizes of `Source` and `Dest` differ.

#### IPdfViewPainter.FillPolygon

```delphi
procedure FillPolygon(const Points: TArray<TPointF>; const Color: TAlphaColor);
```

[Pdf4D.Viewer.Painter.Interfaces.pas:28](../../../src/Viewer/Pdf4D.Viewer.Painter.Interfaces.pas#L28)

Fills the polygon through `Points` with `Color`.

#### IPdfViewPainter.FramePolygon

```delphi
procedure FramePolygon(const Points: TArray<TPointF>; const Color: TAlphaColor; const Width: Single);
```

[Pdf4D.Viewer.Painter.Interfaces.pas:29](../../../src/Viewer/Pdf4D.Viewer.Painter.Interfaces.pas#L29)

Draws the outline of the closed polygon through `Points` with `Color`, `Width` pixels wide.

#### IPdfViewPainter.FillEllipse

```delphi
procedure FillEllipse(const Rect: TRectF; const Color: TAlphaColor);
```

[Pdf4D.Viewer.Painter.Interfaces.pas:30](../../../src/Viewer/Pdf4D.Viewer.Painter.Interfaces.pas#L30)

Fills the ellipse that fits `Rect` with `Color`.

#### IPdfViewPainter.FrameEllipse

```delphi
procedure FrameEllipse(const Rect: TRectF; const Color: TAlphaColor; const Width: Single);
```

[Pdf4D.Viewer.Painter.Interfaces.pas:31](../../../src/Viewer/Pdf4D.Viewer.Painter.Interfaces.pas#L31)

Draws the outline of the ellipse that fits `Rect` with `Color`, `Width` pixels wide.

#### IPdfViewPainter.DrawText

```delphi
procedure DrawText(const Text: string; const Rect: TRectF; const Color: TAlphaColor);
```

[Pdf4D.Viewer.Painter.Interfaces.pas:33](../../../src/Viewer/Pdf4D.Viewer.Painter.Interfaces.pas#L33)

Draws `Text` as one line, centred in `Rect`, in `Color` and the font of the control.

## IPdfViewHost

`interface` · [Pdf4D.Viewer.Painter.Interfaces.pas:37](../../../src/Viewer/Pdf4D.Viewer.Painter.Interfaces.pas#L37)

```delphi
IPdfViewHost = interface
```

What the controllers need from the control that shows them. The control implements it and passes itself to the controller; the controller calls it on the UI thread.

### Methods

#### IPdfViewHost.Invalidate

```delphi
procedure Invalidate(const Rect: TRect);
```

[Pdf4D.Viewer.Painter.Interfaces.pas:40](../../../src/Viewer/Pdf4D.Viewer.Painter.Interfaces.pas#L40)

Asks the control to repaint `Rect`, in viewport pixels.

#### IPdfViewHost.ScrollStateChanged

```delphi
procedure ScrollStateChanged;
```

[Pdf4D.Viewer.Painter.Interfaces.pas:42](../../../src/Viewer/Pdf4D.Viewer.Painter.Interfaces.pas#L42)

Tells the control that the content size or the scroll position changed, so it updates its scroll bars.

#### IPdfViewHost.CursorChanged

```delphi
procedure CursorChanged;
```

[Pdf4D.Viewer.Painter.Interfaces.pas:43](../../../src/Viewer/Pdf4D.Viewer.Painter.Interfaces.pas#L43)

Tells the control that the cursor kind of the controller changed, so it shows the matching mouse cursor.

#### IPdfViewHost.CreateImage

```delphi
function CreateImage(const Bitmap: TPdfBitmap): IPdfViewImage;
```

[Pdf4D.Viewer.Painter.Interfaces.pas:45](../../../src/Viewer/Pdf4D.Viewer.Painter.Interfaces.pas#L45)

Returns a picture in the format of the framework with a copy of the pixels of `Bitmap`. Called on the UI thread; the caller keeps ownership of `Bitmap`.
