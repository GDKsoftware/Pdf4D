# Pdf4D.Viewer.Tiles

Source: [src/Viewer/Pdf4D.Viewer.Tiles.pas](../../../src/Viewer/Pdf4D.Viewer.Tiles.pas) · Package: `Pdf4D.Viewer`

Splits a rendered page into square tiles of `PdfTileSize` device pixels, and defines the key under which a tile is cached. The page view and thumbnails use it; you need it only when you build your own renderer on the viewer cache.

## Types

| Type | Kind |
|---|---|
| [TPdfTileKey](#tpdftilekey) | record |
| [TPdfTileGrid](#tpdftilegrid) | record |

## TPdfTileKey

`record` · [Pdf4D.Viewer.Tiles.pas:18](../../../src/Viewer/Pdf4D.Viewer.Tiles.pas#L18)

```delphi
TPdfTileKey = packed record
```

Identifies one rendered tile: page, view rotation, scale, column and row. It is a packed record without managed fields, so a `TDictionary` compares and hashes it as bytes.

### Fields

#### TPdfTileKey.PageIndex

```delphi
PageIndex: Integer;
```

[Pdf4D.Viewer.Tiles.pas:19](../../../src/Viewer/Pdf4D.Viewer.Tiles.pas#L19)

0-based index of the page the tile belongs to.

#### TPdfTileKey.ViewRotation

```delphi
ViewRotation: Integer;
```

[Pdf4D.Viewer.Tiles.pas:20](../../../src/Viewer/Pdf4D.Viewer.Tiles.pas#L20)

Rotation of the view in degrees (0, 90, 180 or 270) the tile was rendered for, on top of the rotation of the page.

#### TPdfTileKey.Scale

```delphi
Scale: Single;
```

[Pdf4D.Viewer.Tiles.pas:21](../../../src/Viewer/Pdf4D.Viewer.Tiles.pas#L21)

Device pixels per PDF point the tile was rendered at. Two scales that differ in any bit give different keys.

#### TPdfTileKey.Column,Row

```delphi
Column, Row: Integer;
```

[Pdf4D.Viewer.Tiles.pas:22](../../../src/Viewer/Pdf4D.Viewer.Tiles.pas#L22)

0-based position of the tile in the tile grid of the rendered page; column counts from the left, row from the top.

### Methods

#### TPdfTileKey.Create

```delphi
class function Create(const PageIndex, ViewRotation: Integer; const Scale: Single; const Column, Row: Integer): TPdfTileKey; static;
```

[Pdf4D.Viewer.Tiles.pas:24](../../../src/Viewer/Pdf4D.Viewer.Tiles.pas#L24)

Returns a key with the given page, view rotation, scale, column and row. It does not validate the values.

## TPdfTileGrid

`record` · [Pdf4D.Viewer.Tiles.pas:27](../../../src/Viewer/Pdf4D.Viewer.Tiles.pas#L27)

```delphi
TPdfTileGrid = record
```

Static helpers that map between a rendered page size in device pixels and its grid of tiles. It has no fields; call its class functions directly.

### Methods

#### TPdfTileGrid.TileRect

```delphi
class function TileRect(const PageSize: TSize; const Column, Row: Integer): TRect; static;
```

[Pdf4D.Viewer.Tiles.pas:29](../../../src/Viewer/Pdf4D.Viewer.Tiles.pas#L29)

Returns the device pixel rectangle of the tile at `Column` and `Row` on a page of `PageSize`, clipped to the page. Returns an empty rectangle for a tile outside the page.

#### TPdfTileGrid.TilesIn

```delphi
class function TilesIn(const PageSize: TSize; const Area: TRect): TArray<TPoint>; static;
```

[Pdf4D.Viewer.Tiles.pas:31](../../../src/Viewer/Pdf4D.Viewer.Tiles.pas#L31)

Returns the tiles that overlap `Area` inside a page of `PageSize`, row by row, with X the column and Y the row. Returns an empty array when the area misses the page; raises `EArgumentOutOfRangeException` when the tiles would not fit in one array.

## Constants

### PdfTileSize

```delphi
PdfTileSize = 256;
```

[Pdf4D.Viewer.Tiles.pas:14](../../../src/Viewer/Pdf4D.Viewer.Tiles.pas#L14)

Width and height of one tile in device pixels. Its value is 256; edge tiles of a page are smaller.
