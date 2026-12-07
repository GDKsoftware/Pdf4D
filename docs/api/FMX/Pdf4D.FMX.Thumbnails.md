# Pdf4D.FMX.Thumbnails

Source: [src/FMX/Pdf4D.FMX.Thumbnails.pas](../../../src/FMX/Pdf4D.FMX.Thumbnails.pas) · Package: `Pdf4D.FMX`

Holds the FMX control that shows the pages of a document as small pictures in a column. Add it beside a page view so the user can see and pick pages.

## Types

| Type | Kind |
|---|---|
| [TPdf4DThumbnails](#tpdf4dthumbnails) | class |

## TPdf4DThumbnails

`class` · [Pdf4D.FMX.Thumbnails.pas:27](../../../src/FMX/Pdf4D.FMX.Thumbnails.pas#L27)

```delphi
TPdf4DThumbnails = class(TPdfFmxViewControl, IPdfViewHost)
```

Shows the pages of the linked document as thumbnails in a column and marks the current page; clicking a thumbnail makes its page current. A thin shell around `TPdfThumbnailsController` that turns FMX input into controller calls and controller calls into a scroll bar and painting.

### Constructors

#### TPdf4DThumbnails.Create

```delphi
constructor Create(Owner: TComponent); override;
```

[Pdf4D.FMX.Thumbnails.pas:74](../../../src/FMX/Pdf4D.FMX.Thumbnails.pas#L74)

Creates the control with its controller, its font and a hidden vertical scroll bar on the right. `HitTest` is True, so the control takes mouse input.

### Destructors

#### TPdf4DThumbnails.Destroy

```delphi
destructor Destroy; override;
```

[Pdf4D.FMX.Thumbnails.pas:75](../../../src/FMX/Pdf4D.FMX.Thumbnails.pas#L75)

Detaches the control from its document, frees the controller and the font, and frees the control.

### Methods

#### TPdf4DThumbnails.HandleClick

```delphi
procedure HandleClick(const LocalPoint: TPointF);
```

[Pdf4D.FMX.Thumbnails.pas:78](../../../src/FMX/Pdf4D.FMX.Thumbnails.pas#L78)

Makes current the page whose thumbnail lies under `LocalPoint`, a local position in logical units. Does nothing when no document is linked or no thumbnail is there; the left mouse button calls it.

#### TPdf4DThumbnails.HandleWheel

```delphi
procedure HandleWheel(const WheelDelta: Integer);
```

[Pdf4D.FMX.Thumbnails.pas:80](../../../src/FMX/Pdf4D.FMX.Thumbnails.pas#L80)

Scrolls the column by `WheelDelta`: 120 per notch, positive for the wheel up, three lines of 40 logical units per notch. The mouse wheel calls it.

### Properties

#### TPdf4DThumbnails.Controller

```delphi
property Controller: TPdfThumbnailsController read FController;
```

[Pdf4D.FMX.Thumbnails.pas:83](../../../src/FMX/Pdf4D.FMX.Thumbnails.pas#L83)

The controller that lays out, renders and caches the thumbnails. The control owns it; it lives as long as the control.

#### TPdf4DThumbnails.VScrollBar

```delphi
property VScrollBar: TScrollBar read FVScrollBar;
```

[Pdf4D.FMX.Thumbnails.pas:84](../../../src/FMX/Pdf4D.FMX.Thumbnails.pas#L84)

The vertical scroll bar, shown only when the thumbnails do not fit. The control owns it and sets its values; it is not stored with the form.

#### TPdf4DThumbnails.Document

```delphi
property Document: TPdf4DCustomDocument read FDocument write SetDocument;
```

[Pdf4D.FMX.Thumbnails.pas:87](../../../src/FMX/Pdf4D.FMX.Thumbnails.pas#L87)

The document whose pages are shown; nil by default. When the document is freed the property becomes nil.

#### TPdf4DThumbnails.ThumbnailWidth

```delphi
property ThumbnailWidth: Integer read GetThumbnailWidth write SetThumbnailWidth default DefaultThumbnailWidth;
```

[Pdf4D.FMX.Thumbnails.pas:89](../../../src/FMX/Pdf4D.FMX.Thumbnails.pas#L89)

The width of a thumbnail in logical units; 120 by default. A value below 1 raises `EArgumentOutOfRangeException`.

#### TPdf4DThumbnails.SelectedColor

```delphi
property SelectedColor: TAlphaColor read GetSelectedColor write SetSelectedColor default $FF1E90FF;
```

[Pdf4D.FMX.Thumbnails.pas:91](../../../src/FMX/Pdf4D.FMX.Thumbnails.pas#L91)

The colour of the frame around the thumbnail of the current page; `$FF1E90FF` by default. Setting it repaints the control.

#### TPdf4DThumbnails.BackgroundColor

```delphi
property BackgroundColor: TAlphaColor read GetBackgroundColor write SetBackgroundColor default $FFE0E0E0;
```

[Pdf4D.FMX.Thumbnails.pas:93](../../../src/FMX/Pdf4D.FMX.Thumbnails.pas#L93)

The colour around and between the thumbnails; `$FFE0E0E0` by default. Setting it repaints the control.

### Inherited members made visible

`Align`, `Anchors`, `Enabled`, `Height`, `HitTest`, `Margins`, `Padding`, `Position`, `Size`, `Visible`, `Width`.
