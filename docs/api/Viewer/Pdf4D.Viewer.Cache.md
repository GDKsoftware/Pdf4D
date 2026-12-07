# Pdf4D.Viewer.Cache

Source: [src/Viewer/Pdf4D.Viewer.Cache.pas](../../../src/Viewer/Pdf4D.Viewer.Cache.pas) · Package: `Pdf4D.Viewer`

Holds a generic least recently used cache bounded by a total cost. The viewer keeps rendered tiles and thumbnails in it; use it directly only when you build your own view.

## Types

| Type | Kind |
|---|---|
| [TPdfLruCache<TKey, TValue>](#tpdflrucachetkey-tvalue) | class |

## TPdfLruCache<TKey, TValue>

`class` · [Pdf4D.Viewer.Cache.pas:16](../../../src/Viewer/Pdf4D.Viewer.Cache.pas#L16)

```delphi
TPdfLruCache<TKey, TValue> = class
```

A cache bounded by the summed cost of its items; the least recently used items go first. Every operation except `RemoveWhere` and `Clear` is O(1). The cache does not free values that are objects. Not thread safe: UI thread only.

### Constructors

#### TPdfLruCache<TKey, TValue>.Create

```delphi
constructor Create(const MaxCost: Int64);
```

[Pdf4D.Viewer.Cache.pas:46](../../../src/Viewer/Pdf4D.Viewer.Cache.pas#L46)

Creates an empty cache that holds items up to a summed cost of `MaxCost`. Raises `EArgumentOutOfRangeException` when `MaxCost` is negative.

### Destructors

#### TPdfLruCache<TKey, TValue>.Destroy

```delphi
destructor Destroy; override;
```

[Pdf4D.Viewer.Cache.pas:47](../../../src/Viewer/Pdf4D.Viewer.Cache.pas#L47)

Removes all items and frees the cache. Values that are objects are not freed.

### Methods

#### TPdfLruCache<TKey, TValue>.Add

```delphi
procedure Add(const Key: TKey; const Value: TValue; const Cost: Int64);
```

[Pdf4D.Viewer.Cache.pas:50](../../../src/Viewer/Pdf4D.Viewer.Cache.pas#L50)

Adds the item as most recently used, replacing an item with the same key, then removes the least recently used items until `TotalCost` fits `MaxCost`. An item that costs more than `MaxCost` is not kept. Raises `EArgumentOutOfRangeException` for a negative cost.

#### TPdfLruCache<TKey, TValue>.TryGet

```delphi
function TryGet(const Key: TKey; out Value: TValue): Boolean;
```

[Pdf4D.Viewer.Cache.pas:52](../../../src/Viewer/Pdf4D.Viewer.Cache.pas#L52)

Returns True with the value of the key and marks the item as most recently used. Returns False and the default value when the key is not in the cache.

#### TPdfLruCache<TKey, TValue>.Contains

```delphi
function Contains(const Key: TKey): Boolean;
```

[Pdf4D.Viewer.Cache.pas:54](../../../src/Viewer/Pdf4D.Viewer.Cache.pas#L54)

Returns True when the key is in the cache. Does not mark the item as recently used.

#### TPdfLruCache<TKey, TValue>.Remove

```delphi
procedure Remove(const Key: TKey);
```

[Pdf4D.Viewer.Cache.pas:55](../../../src/Viewer/Pdf4D.Viewer.Cache.pas#L55)

Removes the item with this key and subtracts its cost. An unknown key does nothing.

#### TPdfLruCache<TKey, TValue>.RemoveWhere

```delphi
procedure RemoveWhere(const Predicate: TPredicate<TKey>);
```

[Pdf4D.Viewer.Cache.pas:56](../../../src/Viewer/Pdf4D.Viewer.Cache.pas#L56)

Removes every item whose key satisfies `Predicate`. Takes time in proportion to the number of items.

#### TPdfLruCache<TKey, TValue>.Clear

```delphi
procedure Clear;
```

[Pdf4D.Viewer.Cache.pas:57](../../../src/Viewer/Pdf4D.Viewer.Cache.pas#L57)

Removes all items and sets `TotalCost` to 0.

### Properties

#### TPdfLruCache<TKey, TValue>.MaxCost

```delphi
property MaxCost: Int64 read FMaxCost write SetMaxCost;
```

[Pdf4D.Viewer.Cache.pas:59](../../../src/Viewer/Pdf4D.Viewer.Cache.pas#L59)

Largest summed cost the cache keeps. Lowering it removes least recently used items until the total fits; setting a negative value raises `EArgumentOutOfRangeException`.

#### TPdfLruCache<TKey, TValue>.TotalCost

```delphi
property TotalCost: Int64 read FTotalCost;
```

[Pdf4D.Viewer.Cache.pas:60](../../../src/Viewer/Pdf4D.Viewer.Cache.pas#L60)

Summed cost of the items in the cache.

#### TPdfLruCache<TKey, TValue>.Count

```delphi
property Count: Integer read GetCount;
```

[Pdf4D.Viewer.Cache.pas:61](../../../src/Viewer/Pdf4D.Viewer.Cache.pas#L61)

Number of items in the cache.
