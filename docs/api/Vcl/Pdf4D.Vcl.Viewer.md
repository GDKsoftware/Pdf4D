# Pdf4D.Vcl.Viewer

Source: [src/Vcl/Pdf4D.Vcl.Viewer.pas](../../../src/Vcl/Pdf4D.Vcl.Viewer.pas) · Package: `Pdf4D.Vcl`

Holds `TPdf4DViewer`, the complete VCL viewer in one component, and the options that choose its parts. Use it when a standard viewer is enough: drop it on a form and link it to a `TPdf4DDocument`.

## Types

| Type | Kind |
|---|---|
| [TPdf4DViewerOption](#tpdf4dvieweroption) | enum |
| [TPdf4DViewerOptions](#tpdf4dvieweroptions) | set |
| [TPdf4DViewer](#tpdf4dviewer) | class |

## TPdf4DViewerOption

`enum` · [Pdf4D.Vcl.Viewer.pas:30](../../../src/Vcl/Pdf4D.Vcl.Viewer.pas#L30)

```delphi
TPdf4DViewerOption = (Toolbar, Thumbnails, Outline, Search, Print);
```

A part of `TPdf4DViewer` that `Options` can switch off. `Toolbar` shows the toolbar; `Thumbnails` and `Outline` the Pages and Bookmarks tabs of the side panel; `Search` the search button, the search bar and Ctrl+F; `Print` the print button and Ctrl+P.

## TPdf4DViewerOptions

`set` · [Pdf4D.Vcl.Viewer.pas:31](../../../src/Vcl/Pdf4D.Vcl.Viewer.pas#L31)

```delphi
TPdf4DViewerOptions = set of TPdf4DViewerOption;
```

The set of parts that `TPdf4DViewer` shows; see `TPdf4DViewerOption`. The default of `Options` is all parts.

## TPdf4DViewer

`class` · [Pdf4D.Vcl.Viewer.pas:40](../../../src/Vcl/Pdf4D.Vcl.Viewer.pas#L40)

```delphi
TPdf4DViewer = class(TCustomPanel)
```

A panel that holds a whole viewer: a toolbar on top, a search bar under it that stays hidden until Ctrl+F, a side panel at the left with Pages (thumbnails) and Bookmarks (outline) tabs, and the page view in the rest. Every part follows `Document`. The viewer creates and owns all parts as subcomponents; a form designer cannot drop other controls into it.

### Constructors

#### TPdf4DViewer.Create

```delphi
constructor Create(Owner: TComponent); override;
```

[Pdf4D.Vcl.Viewer.pas:99](../../../src/Vcl/Pdf4D.Vcl.Viewer.pas#L99)

Creates the viewer at 640 x 480 pixels with all `Options`, its parts, a print dialog, and an action list with the search (Ctrl+F) and print (Ctrl+P) actions, which work only while the focus is inside the viewer. The tabs of the side panel are made when the viewer gets its window.

### Destructors

#### TPdf4DViewer.Destroy

```delphi
destructor Destroy; override;
```

[Pdf4D.Vcl.Viewer.pas:100](../../../src/Vcl/Pdf4D.Vcl.Viewer.pas#L100)

Frees the password retry and the document link, and destroys the viewer with all its parts.

### Properties

#### TPdf4DViewer.PageView

```delphi
property PageView: TPdf4DPageView read FPageView;
```

[Pdf4D.Vcl.Viewer.pas:108](../../../src/Vcl/Pdf4D.Vcl.Viewer.pas#L108)

The page view of the viewer. Made by the constructor and owned by the viewer; use it for settings that the viewer does not publish, such as the zoom mode or colors.

#### TPdf4DViewer.Toolbar

```delphi
property Toolbar: TPdf4DToolbar read FToolbar;
```

[Pdf4D.Vcl.Viewer.pas:109](../../../src/Vcl/Pdf4D.Vcl.Viewer.pas#L109)

The toolbar at the top of the viewer. Made by the constructor and owned by the viewer; hidden when `Options` leaves out `Toolbar`.

#### TPdf4DViewer.Thumbnails

```delphi
property Thumbnails: TPdf4DThumbnails read FThumbnails;
```

[Pdf4D.Vcl.Viewer.pas:110](../../../src/Vcl/Pdf4D.Vcl.Viewer.pas#L110)

The thumbnails on the Pages tab of the side panel. Made by the constructor and owned by the viewer.

#### TPdf4DViewer.OutlineView

```delphi
property OutlineView: TPdf4DOutlineView read FOutlineView;
```

[Pdf4D.Vcl.Viewer.pas:111](../../../src/Vcl/Pdf4D.Vcl.Viewer.pas#L111)

The outline tree on the Bookmarks tab of the side panel. Made by the constructor and owned by the viewer.

#### TPdf4DViewer.SearchBar

```delphi
property SearchBar: TPdf4DSearchBar read FSearchBar;
```

[Pdf4D.Vcl.Viewer.pas:112](../../../src/Vcl/Pdf4D.Vcl.Viewer.pas#L112)

The search bar under the toolbar, hidden until the search action shows it. Made by the constructor and owned by the viewer.

#### TPdf4DViewer.PrintDialog

```delphi
property PrintDialog: TPdf4DPrintDialog read FPrintDialog;
```

[Pdf4D.Vcl.Viewer.pas:113](../../../src/Vcl/Pdf4D.Vcl.Viewer.pas#L113)

The print dialog that the print button and Ctrl+P show; it keeps the choices of the user between prints. Made by the constructor and owned by the viewer.

#### TPdf4DViewer.SidePanel

```delphi
property SidePanel: TPanel read FSidePanel;
```

[Pdf4D.Vcl.Viewer.pas:115](../../../src/Vcl/Pdf4D.Vcl.Viewer.pas#L115)

The panel at the left that holds the page control with the thumbnails and outline tabs. It is hidden when neither tab is shown. Owned by the viewer.

#### TPdf4DViewer.PageControl

```delphi
property PageControl: TPageControl read FPageControl;
```

[Pdf4D.Vcl.Viewer.pas:116](../../../src/Vcl/Pdf4D.Vcl.Viewer.pas#L116)

The page control inside the side panel with the Pages and Bookmarks tabs. Owned by the viewer.

#### TPdf4DViewer.TabSheetPages

```delphi
property TabSheetPages: TTabSheet read FTabSheetPages;
```

[Pdf4D.Vcl.Viewer.pas:117](../../../src/Vcl/Pdf4D.Vcl.Viewer.pas#L117)

The Pages tab with the thumbnails; visible when `Options` holds `Thumbnails`. Nil until the viewer has its window; owned by the viewer.

#### TPdf4DViewer.TabSheetBookmarks

```delphi
property TabSheetBookmarks: TTabSheet read FTabSheetBookmarks;
```

[Pdf4D.Vcl.Viewer.pas:118](../../../src/Vcl/Pdf4D.Vcl.Viewer.pas#L118)

The Bookmarks tab with the outline; visible when `Options` holds `Outline` and the document has an outline. Nil until the viewer has its window; owned by the viewer.

#### TPdf4DViewer.Document

```delphi
property Document: TPdf4DCustomDocument read FDocument write SetDocument;
```

[Pdf4D.Vcl.Viewer.pas:121](../../../src/Vcl/Pdf4D.Vcl.Viewer.pas#L121)

The document that all parts of the viewer show. The viewer passes it to its page view, toolbar, thumbnails, outline, search bar, print dialog and actions, and is told when it is freed.

#### TPdf4DViewer.Options

```delphi
property Options: TPdf4DViewerOptions read FOptions write SetOptions default [Low(TPdf4DViewerOption)..High(TPdf4DViewerOption)];
```

[Pdf4D.Vcl.Viewer.pas:122](../../../src/Vcl/Pdf4D.Vcl.Viewer.pas#L122)

The parts that the viewer shows; default all of them. A change takes effect once the viewer has its window.

#### TPdf4DViewer.SidePanelWidth

```delphi
property SidePanelWidth: Integer read GetSidePanelWidth write SetSidePanelWidth default 180;
```

[Pdf4D.Vcl.Viewer.pas:124](../../../src/Vcl/Pdf4D.Vcl.Viewer.pas#L124)

The width of the side panel in pixels of the viewer, like `Width`; default 180. A form loaded from a .dfm scales it with the rest; a value set in code is not scaled.

#### TPdf4DViewer.AskPassword

```delphi
property AskPassword: Boolean read GetAskPassword write SetAskPassword default True;
```

[Pdf4D.Vcl.Viewer.pas:126](../../../src/Vcl/Pdf4D.Vcl.Viewer.pas#L126)

True when a file that fails to open for want of a password makes the viewer ask the user for it, at most three times; a cancel stops the questions. Default True. A document opened from a stream cannot be retried.

#### TPdf4DViewer.OnTextSelected

```delphi
property OnTextSelected: TPdfTextSelectedEvent read GetOnTextSelected write SetOnTextSelected;
```

[Pdf4D.Vcl.Viewer.pas:128](../../../src/Vcl/Pdf4D.Vcl.Viewer.pas#L128)

The `OnTextSelected` event of the page view; its `Sender` is the page view. Occurs when the user selects text with a click or a drag.

#### TPdf4DViewer.OnHoverChanged

```delphi
property OnHoverChanged: TPdfHoverChangedEvent read GetOnHoverChanged write SetOnHoverChanged;
```

[Pdf4D.Vcl.Viewer.pas:129](../../../src/Vcl/Pdf4D.Vcl.Viewer.pas#L129)

The `OnHoverChanged` event of the page view; its `Sender` is the page view. Occurs when the text segment under the mouse pointer changes.

#### TPdf4DViewer.OnLinkClick

```delphi
property OnLinkClick: TPdfLinkClickEvent read GetOnLinkClick write SetOnLinkClick;
```

[Pdf4D.Vcl.Viewer.pas:130](../../../src/Vcl/Pdf4D.Vcl.Viewer.pas#L130)

The `OnLinkClick` event of the page view; its `Sender` is the page view. Occurs when the user clicks a link, before an internal link is followed.

### Inherited members made visible

`Align`, `Anchors`, `TabOrder`, `Visible`.
