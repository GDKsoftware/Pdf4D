# Pdf4D.FMX.ViewSupport

Source: [src/FMX/Pdf4D.FMX.ViewSupport.pas](../../../src/FMX/Pdf4D.FMX.ViewSupport.pas) · Package: `Pdf4D.FMX`

Holds the shared base of the FMX page view and thumbnails control and a helper that makes their scroll bars. You need it only when you derive a control of your own from these classes.

## Types

| Type | Kind |
|---|---|
| [TPdfFmxViewControl](#tpdffmxviewcontrol) | class |
| [TPdfFmxViewSupport](#tpdffmxviewsupport) | class |

## TPdfFmxViewControl

`class` · [Pdf4D.FMX.ViewSupport.pas:20](../../../src/FMX/Pdf4D.FMX.ViewSupport.pas#L20)

```delphi
TPdfFmxViewControl = class(TControl)
```

The abstract base control of `TPdf4DPageView` and `TPdf4DThumbnails`. FMX works in logical units and the controllers in device pixels, so it tracks the scale of the form that shows it and converts lengths and positions; a scale change of its own form calls `UpdateViewport` and repaints.

### Constructors

#### TPdfFmxViewControl.Create

```delphi
constructor Create(Owner: TComponent); override;
```

[Pdf4D.FMX.ViewSupport.pas:46](../../../src/FMX/Pdf4D.FMX.ViewSupport.pas#L46)

Creates the control with a scale of 1 and subscribes it to `TScaleChangedMessage`, so it follows a change of the form scale.

### Destructors

#### TPdfFmxViewControl.Destroy

```delphi
destructor Destroy; override;
```

[Pdf4D.FMX.ViewSupport.pas:47](../../../src/FMX/Pdf4D.FMX.ViewSupport.pas#L47)

Unsubscribes the control from `TScaleChangedMessage` and frees it.

## TPdfFmxViewSupport

`class` · [Pdf4D.FMX.ViewSupport.pas:51](../../../src/FMX/Pdf4D.FMX.ViewSupport.pas#L51)

```delphi
TPdfFmxViewSupport = class
```

A static helper class for the scroll bars of the page view and the thumbnails. It is never instantiated.

### Methods

#### TPdfFmxViewSupport.NewScrollBar

```delphi
class function NewScrollBar(const Control: TControl; const Orientation: TOrientation; const Align: TAlignLayout; const Size, SmallChange: Single; const OnChange: TNotifyEvent): TScrollBar; static;
```

[Pdf4D.FMX.ViewSupport.pas:54](../../../src/FMX/Pdf4D.FMX.ViewSupport.pas#L54)

Creates a hidden, locked `TScrollBar` owned by and parented to `Control`, with `Stored` False so it is not saved with the form. `Size` is its thickness in logical units; `Orientation`, `Align`, `SmallChange` and `OnChange` are set as given.
