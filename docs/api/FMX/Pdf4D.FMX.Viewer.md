# Pdf4D.FMX.Viewer

Source: [src/FMX/Pdf4D.FMX.Viewer.pas](../../../src/FMX/Pdf4D.FMX.Viewer.pas) · Package: `Pdf4D.FMX`

Holds the complete FMX viewer in one component: toolbar, search bar, side panel with thumbnails and outline, and page view. Use it when you want a ready viewer and do not need to arrange the parts yourself.

## Types

| Type | Kind |
|---|---|
| [TPdf4DViewerOption](#tpdf4dvieweroption) | enum |
| [TPdf4DViewerOptions](#tpdf4dvieweroptions) | set |
| [TPdf4DViewer](#tpdf4dviewer) | class |

## TPdf4DViewerOption

`enum` · [Pdf4D.FMX.Viewer.pas:32](../../../src/FMX/Pdf4D.FMX.Viewer.pas#L32)

```delphi
TPdf4DViewerOption = (Toolbar, Thumbnails, Outline, Search, Print);
```

A part of the viewer that `TPdf4DViewer.Options` can switch on or off. `Toolbar` shows the toolbar; `Thumbnails` the Pages tab; `Outline` the Bookmarks tab, shown only for a document with an outline; `Search` the search button, search bar and Ctrl+F; `Print` the print button and Ctrl+P.

## TPdf4DViewerOptions

`set` · [Pdf4D.FMX.Viewer.pas:33](../../../src/FMX/Pdf4D.FMX.Viewer.pas#L33)

```delphi
TPdf4DViewerOptions = set of TPdf4DViewerOption;
```

The set of viewer parts that `TPdf4DViewer.Options` shows. All parts by default.

## TPdf4DViewer

`class` · [Pdf4D.FMX.Viewer.pas:42](../../../src/FMX/Pdf4D.FMX.Viewer.pas#L42)

```delphi
TPdf4DViewer = class(TLayout)
```

The whole viewer in one `TLayout`: a toolbar on top, a search bar under it that stays hidden until Ctrl+F, a side panel at the left with thumbnails and outline, and the page view in the rest. Every part follows `Document`; the viewer creates and owns all parts.

### Constructors

#### TPdf4DViewer.Create

```delphi
constructor Create(Owner: TComponent); override;
```

[Pdf4D.FMX.Viewer.pas:100](../../../src/FMX/Pdf4D.FMX.Viewer.pas#L100)

Creates the viewer at 640 by 480 logical units with all options, its parts, the print dialog and the actions for Ctrl+F and Ctrl+P, which work only while the focus is inside the viewer.

### Destructors

#### TPdf4DViewer.Destroy

```delphi
destructor Destroy; override;
```

[Pdf4D.FMX.Viewer.pas:101](../../../src/FMX/Pdf4D.FMX.Viewer.pas#L101)

Frees the password retry and the document link, and then the viewer with all its parts.

### Properties

#### TPdf4DViewer.PageView

```delphi
property PageView: TPdf4DPageView read FPageView;
```

[Pdf4D.FMX.Viewer.pas:109](../../../src/FMX/Pdf4D.FMX.Viewer.pas#L109)

The page view of the viewer. The viewer creates and owns it; it is not stored with the form.

#### TPdf4DViewer.Toolbar

```delphi
property Toolbar: TPdf4DToolbar read FToolbar;
```

[Pdf4D.FMX.Viewer.pas:110](../../../src/FMX/Pdf4D.FMX.Viewer.pas#L110)

The toolbar of the viewer, linked to the page view, the search bar and the print dialog. The viewer creates and owns it.

#### TPdf4DViewer.Thumbnails

```delphi
property Thumbnails: TPdf4DThumbnails read FThumbnails;
```

[Pdf4D.FMX.Viewer.pas:111](../../../src/FMX/Pdf4D.FMX.Viewer.pas#L111)

The thumbnails on the Pages tab of the side panel. The viewer creates and owns them.

#### TPdf4DViewer.OutlineView

```delphi
property OutlineView: TPdf4DOutlineView read FOutlineView;
```

[Pdf4D.FMX.Viewer.pas:112](../../../src/FMX/Pdf4D.FMX.Viewer.pas#L112)

The outline tree on the Bookmarks tab of the side panel. The viewer creates and owns it.

#### TPdf4DViewer.SearchBar

```delphi
property SearchBar: TPdf4DSearchBar read FSearchBar;
```

[Pdf4D.FMX.Viewer.pas:113](../../../src/FMX/Pdf4D.FMX.Viewer.pas#L113)

The search bar under the toolbar; hidden until the search action shows it. The viewer creates and owns it.

#### TPdf4DViewer.PrintDialog

```delphi
property PrintDialog: TPdf4DPrintDialog read FPrintDialog;
```

[Pdf4D.FMX.Viewer.pas:114](../../../src/FMX/Pdf4D.FMX.Viewer.pas#L114)

The print dialog that the print button and Ctrl+P show. The viewer creates and owns it.

#### TPdf4DViewer.TabControl

```delphi
property TabControl: TTabControl read FTabControl;
```

[Pdf4D.FMX.Viewer.pas:116](../../../src/FMX/Pdf4D.FMX.Viewer.pas#L116)

The side panel with the Pages and Bookmarks tabs. It is hidden when neither tab is shown; the viewer owns it.

#### TPdf4DViewer.TabItemPages

```delphi
property TabItemPages: TTabItem read FTabItemPages;
```

[Pdf4D.FMX.Viewer.pas:117](../../../src/FMX/Pdf4D.FMX.Viewer.pas#L117)

The tab with the thumbnails; visible when `Options` holds `Thumbnails`. The viewer owns it.

#### TPdf4DViewer.TabItemBookmarks

```delphi
property TabItemBookmarks: TTabItem read FTabItemBookmarks;
```

[Pdf4D.FMX.Viewer.pas:118](../../../src/FMX/Pdf4D.FMX.Viewer.pas#L118)

The tab with the outline; visible when `Options` holds `Outline` and the document has an outline. The viewer owns it.

#### TPdf4DViewer.Splitter

```delphi
property Splitter: TSplitter read FSplitter;
```

[Pdf4D.FMX.Viewer.pas:119](../../../src/FMX/Pdf4D.FMX.Viewer.pas#L119)

The splitter between the side panel and the page view, with a minimum panel width of 80 logical units. It is visible with the side panel; the viewer owns it.

#### TPdf4DViewer.Document

```delphi
property Document: TPdf4DCustomDocument read FDocument write SetDocument;
```

[Pdf4D.FMX.Viewer.pas:122](../../../src/FMX/Pdf4D.FMX.Viewer.pas#L122)

The document that all parts of the viewer show; nil by default. Setting it links every part and the password retry; when the document is freed the property becomes nil.

#### TPdf4DViewer.Options

```delphi
property Options: TPdf4DViewerOptions read FOptions write SetOptions default [Low(TPdf4DViewerOption)..High(TPdf4DViewerOption)];
```

[Pdf4D.FMX.Viewer.pas:123](../../../src/FMX/Pdf4D.FMX.Viewer.pas#L123)

The parts of the viewer that are shown; all by default. Leaving out `Search` or `Print` also removes the toolbar button and the shortcut of that part.

#### TPdf4DViewer.SidePanelWidth

```delphi
property SidePanelWidth: Integer read GetSidePanelWidth write SetSidePanelWidth default 180;
```

[Pdf4D.FMX.Viewer.pas:125](../../../src/FMX/Pdf4D.FMX.Viewer.pas#L125)

The width of the side panel in logical units; 180 by default.

#### TPdf4DViewer.AskPassword

```delphi
property AskPassword: Boolean read GetAskPassword write SetAskPassword default True;
```

[Pdf4D.FMX.Viewer.pas:127](../../../src/FMX/Pdf4D.FMX.Viewer.pas#L127)

True when a document that fails to open for want of a password asks the user for it, at most three times; True by default. Only a document opened from a file can be opened again with the answer.

#### TPdf4DViewer.OnTextSelected

```delphi
property OnTextSelected: TPdfTextSelectedEvent read GetOnTextSelected write SetOnTextSelected;
```

[Pdf4D.FMX.Viewer.pas:129](../../../src/FMX/Pdf4D.FMX.Viewer.pas#L129)

The `OnTextSelected` event of the page view: occurs when the user selected text. `Sender` is the page view.

#### TPdf4DViewer.OnHoverChanged

```delphi
property OnHoverChanged: TPdfHoverChangedEvent read GetOnHoverChanged write SetOnHoverChanged;
```

[Pdf4D.FMX.Viewer.pas:130](../../../src/FMX/Pdf4D.FMX.Viewer.pas#L130)

The `OnHoverChanged` event of the page view: occurs when the text under the pointer changes. `Sender` is the page view.

#### TPdf4DViewer.OnLinkClick

```delphi
property OnLinkClick: TPdfLinkClickEvent read GetOnLinkClick write SetOnLinkClick;
```

[Pdf4D.FMX.Viewer.pas:131](../../../src/FMX/Pdf4D.FMX.Viewer.pas#L131)

The `OnLinkClick` event of the page view: occurs when the user clicks a link. `Sender` is the page view.
