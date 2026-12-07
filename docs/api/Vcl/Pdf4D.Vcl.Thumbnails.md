# Pdf4D.Vcl.Thumbnails

Source: [src/Vcl/Pdf4D.Vcl.Thumbnails.pas](../../../src/Vcl/Pdf4D.Vcl.Thumbnails.pas) · Package: `Pdf4D.Vcl`

Holds `TPdf4DThumbnails`, the VCL control that shows the pages of a document as small pictures in a column. Link it to the same `TPdf4DDocument` as the page view to let users jump between pages.

## Types

| Type | Kind |
|---|---|
| [TPdf4DThumbnails](#tpdf4dthumbnails) | class |

## TPdf4DThumbnails

`class` · [Pdf4D.Vcl.Thumbnails.pas:29](../../../src/Vcl/Pdf4D.Vcl.Thumbnails.pas#L29)

```delphi
TPdf4DThumbnails = class(TPdfVclViewControl, IPdfViewHost)
```

A window that shows the pages of its `Document` as thumbnails in one column and frames the current page. It is a thin shell around `TPdfThumbnailsController`: it passes the size, scroll bar, mouse wheel and left clicks to the controller and paints what the controller draws. A left click on a thumbnail makes that page the current page.

### Constructors

#### TPdf4DThumbnails.Create

```delphi
constructor Create(Owner: TComponent); override;
```

[Pdf4D.Vcl.Thumbnails.pas:68](../../../src/Vcl/Pdf4D.Vcl.Thumbnails.pas#L68)

Creates the control at 150 x 200 pixels, double buffered, with `Color` `$00E0E0E0` and `SelectedColor` `DefaultSelectedTColor`, and creates the controller that it owns.

### Destructors

#### TPdf4DThumbnails.Destroy

```delphi
destructor Destroy; override;
```

[Pdf4D.Vcl.Thumbnails.pas:69](../../../src/Vcl/Pdf4D.Vcl.Thumbnails.pas#L69)

Detaches the document, destroys the window and then frees the controller.

### Properties

#### TPdf4DThumbnails.Controller

```delphi
property Controller: TPdfThumbnailsController read FController;
```

[Pdf4D.Vcl.Thumbnails.pas:72](../../../src/Vcl/Pdf4D.Vcl.Thumbnails.pas#L72)

The `TPdfThumbnailsController` that lays out, renders and caches the thumbnails. The control owns it and frees it on destroy; use it for settings that the control does not publish, such as `CacheBytes`.

#### TPdf4DThumbnails.Document

```delphi
property Document: TPdf4DCustomDocument read FDocument write SetDocument;
```

[Pdf4D.Vcl.Thumbnails.pas:75](../../../src/Vcl/Pdf4D.Vcl.Thumbnails.pas#L75)

The document whose pages the control shows; nil shows nothing. The control is told when the document is freed and then sets it to nil.

#### TPdf4DThumbnails.ThumbnailWidth

```delphi
property ThumbnailWidth: Integer read GetThumbnailWidth write SetThumbnailWidth default DefaultThumbnailWidth;
```

[Pdf4D.Vcl.Thumbnails.pas:77](../../../src/Vcl/Pdf4D.Vcl.Thumbnails.pas#L77)

The width of each thumbnail in logical pixels (96 per inch), scaled to the DPI of the window; default `DefaultThumbnailWidth` (120). The controller raises `EArgumentOutOfRangeException` for a value below 1.

#### TPdf4DThumbnails.SelectedColor

```delphi
property SelectedColor: TColor read FSelectedColor write SetSelectedColor default $00FF901E;
```

[Pdf4D.Vcl.Thumbnails.pas:79](../../../src/Vcl/Pdf4D.Vcl.Thumbnails.pas#L79)

The color of the frame around the thumbnail of the current page; default `$00FF901E` (`DefaultSelectedTColor`). Setting it repaints the control.

### Inherited members made visible

`Align`, `Anchors`, `Color`, `Font`, `Visible`.

## Constants

### DefaultSelectedTColor

```delphi
DefaultSelectedTColor: TColor = $00FF901E;
```

[Pdf4D.Vcl.Thumbnails.pas:23](../../../src/Vcl/Pdf4D.Vcl.Thumbnails.pas#L23)

The default `SelectedColor` of `TPdf4DThumbnails`, a blue (`$00FF901E` in BGR order, RGB 30, 144, 255). It matches `DefaultSelectedColor` of the thumbnails controller.
