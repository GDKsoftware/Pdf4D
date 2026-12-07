// Copyright 2026 GDK Software
// Licensed under the Apache License, Version 2.0; see the LICENSE file.
unit Pdf4D.Text.PositionStripper;

{$EXCESSPRECISION OFF}

interface

uses
  System.Types,
  System.SysUtils,
  System.Classes,
  System.Generics.Collections,
  Pdf4D.Common.Log,
  Pdf4D.Font.Descriptor,
  Pdf4D.Model.Document,
  Pdf4D.Font.Base,
  Pdf4D.Model.Page,
  Pdf4D.Text.PositionedText,
  Pdf4D.Text.Stripper,
  Pdf4D.Text.TextPosition;

type
  // Extracts the same text as TPdfTextStripper with the same options, and keeps the glyph of every character
  TPdfPositionStripper = class(TPdfTextStripper)
  private
    FPageIndex: Integer;
    FLineIndex: Integer;
    FWordIndex: Integer;
    FCropLowerLeft: TPointF;
    FLog: TPdfLog;
    FBuilder: TStringBuilder;
    FGlyphs: TList<TPdfGlyphBox>;
    FCharToGlyph: TList<Integer>;
    FFonts: TList<TPdfGlyphFont>;
    FParagraphStarts: TList<Integer>;
    // The index in FFonts of a font object at a size, so that the descriptor is read once per font and size
    FFontCache: TDictionary<string, Integer>;
    // The index in FFonts of a font description, so that equal fonts of different objects share an index
    FFontIndices: TDictionary<string, Integer>;

    class function WithoutSubsetPrefix(const BaseFont: string): string; static;
    class function DescribeFont(const Font: TPDFont; const Size: Single): TPdfGlyphFont; static;
    class function IsBold(const Name: string; const Descriptor: TPDFontDescriptor): Boolean; static;
    class function IsItalic(const Name: string; const Descriptor: TPDFontDescriptor): Boolean; static;
    class function EffectiveSizeOf(const Position: TTextPosition): Single; static;
    function FontIndexOf(const Position: TTextPosition): Integer;
    function ParagraphStartsWithin(const TextLength: Integer): TArray<Integer>;
    function AddFont(const Description: TPdfGlyphFont): Integer;
    procedure PadCharsTo(const Count: Integer);
    function AddGlyph(const Position: TTextPosition): Integer;
    procedure MapWord(const Text: string; const Positions: TArray<TTextPosition>);
    function CharCounts(const Text: string; const Positions: TArray<TTextPosition>): TArray<Integer>;
    function RawCounts(const Positions: TArray<TTextPosition>): TArray<Integer>;
    function NormalizedCounts(const Positions: TArray<TTextPosition>): TArray<Integer>;
    function NormalizedLengthAfter(const Previous: Char; const HasPrevious: Boolean; const Piece: string): Integer;
    class function Sum(const Counts: TArray<Integer>): Integer; static;

  protected
    class function ProportionalCounts(const CharCount, PositionCount: Integer): TArray<Integer>; static;

    procedure BeginPage(const Page: TPDPage); override;
    procedure WriteLineSeparator; override;
    procedure WriteParagraphStart; override;
    procedure WriteString(const Text: string; const TextPositions: TArray<TTextPosition>); override;

  public
    constructor Create;
    destructor Destroy; override;

    // The caller owns the result
    function Extract(const Document: TPDDocument): TPdfPositionedText;
  end;

implementation

uses
  System.StrUtils,
  System.Math,
  Pdf4D.Common.Quad,
  Pdf4D.Text.GlyphQuad;

const
  // "ABCDEF+": six capital letters and a plus sign mark a subset font
  SubsetPrefixLength = 6;
  BoldWeight = 600;
  // Sizes are kept in steps of 1 / SizeSteps pt, and a size beyond MaxReportedSize pt is cut
  SizeSteps = 100;
  MaxReportedSize = 1000000;

{ TPdfPositionStripper }

constructor TPdfPositionStripper.Create;
begin
  inherited Create;
  FGlyphs := TList<TPdfGlyphBox>.Create;
  FCharToGlyph := TList<Integer>.Create;
  FFonts := TList<TPdfGlyphFont>.Create;
  FParagraphStarts := TList<Integer>.Create;
  FFontCache := TDictionary<string, Integer>.Create;
  FFontIndices := TDictionary<string, Integer>.Create;
end;

destructor TPdfPositionStripper.Destroy;
begin
  FFontIndices.Free;
  FFontCache.Free;
  FParagraphStarts.Free;
  FFonts.Free;
  FCharToGlyph.Free;
  FGlyphs.Free;
  inherited;
end;

function TPdfPositionStripper.Extract(const Document: TPDDocument): TPdfPositionedText;
begin
  FGlyphs.Clear;
  FCharToGlyph.Clear;
  FFonts.Clear;
  FParagraphStarts.Clear;
  FFontCache.Clear;
  FFontIndices.Clear;
  FPageIndex := -1;
  FLineIndex := -1;
  FWordIndex := -1;

  const Builder = TStringBuilder.Create;
  const Writer = TStringWriter.Create(Builder);
  try
    FBuilder := Builder;
    WriteText(Document, Writer);

    const Text = Builder.ToString;
    PadCharsTo(Length(Text));
    Result := TPdfPositionedText.Create(Text, FGlyphs.ToArray, FCharToGlyph.ToArray, FFonts.ToArray, ParagraphStartsWithin(Length(Text)));
  finally
    FBuilder := nil;
    FLog := nil;
    Writer.Free;
    Builder.Free;
  end;
end;

procedure TPdfPositionStripper.BeginPage(const Page: TPDPage);
begin
  inherited;
  FPageIndex := CurrentPageNo - 1;
  FCropLowerLeft := TPointF.Create(Page.CropBox.LowerLeftX, Page.CropBox.LowerLeftY);
  FLog := Page.Context.Log;
  Inc(FLineIndex);
end;

procedure TPdfPositionStripper.WriteLineSeparator;
begin
  inherited;
  Inc(FLineIndex);
end;

// Nothing extra is written: the start is only noted, as the position of the first character of the paragraph in the text
procedure TPdfPositionStripper.WriteParagraphStart;
begin
  inherited;

  const Start = FBuilder.Length + 1;
  if (FParagraphStarts.Count = 0) or (FParagraphStarts[FParagraphStarts.Count - 1] < Start) then
  begin
    FParagraphStarts.Add(Start);
  end;
end;

// A start at the end of the text (for instance the one that a last paragraph end opens) has no character. The starts ascend, so the ones
// that count are the first ones.
function TPdfPositionStripper.ParagraphStartsWithin(const TextLength: Integer): TArray<Integer>;
begin
  var Count := 0;
  while (Count < FParagraphStarts.Count) and (FParagraphStarts[Count] <= TextLength) do
  begin
    Inc(Count);
  end;

  SetLength(Result, Count);
  for var Index := 0 to Count - 1 do
  begin
    Result[Index] := FParagraphStarts[Index];
  end;
end;

procedure TPdfPositionStripper.WriteString(const Text: string; const TextPositions: TArray<TTextPosition>);
begin
  // What was written outside the words (separators, paragraph and page marks) has no glyph
  PadCharsTo(FBuilder.Length);
  Inc(FWordIndex);

  inherited;

  MapWord(Text, TextPositions);
  PadCharsTo(FBuilder.Length);
end;

class function TPdfPositionStripper.WithoutSubsetPrefix(const BaseFont: string): string;
begin
  const HasPrefix = (Length(BaseFont) > SubsetPrefixLength) and (BaseFont[SubsetPrefixLength + 1] = '+');
  if not HasPrefix then
  begin
    Exit(BaseFont);
  end;

  for var Index := 1 to SubsetPrefixLength do
  begin
    if not CharInSet(BaseFont[Index], ['A'..'Z']) then
    begin
      Exit(BaseFont);
    end;
  end;
  Result := Copy(BaseFont, SubsetPrefixLength + 2, MaxInt);
end;

// A FontWeight in the descriptor decides (600 and more is bold, whatever the name says). Without one, ForceBold decides when it is set. The
// name decides when the descriptor gives no answer: /FontWeight is optional and /ForceBold is rarely set, so a font such as Arial-BoldMT
// (neither of them) stays bold. A weight of 0 is no answer.
class function TPdfPositionStripper.IsBold(const Name: string; const Descriptor: TPDFontDescriptor): Boolean;
begin
  if Assigned(Descriptor) then
  begin
    if Descriptor.FontWeight > 0 then
    begin
      Exit(Descriptor.FontWeight >= BoldWeight);
    end;
    if Descriptor.IsForceBold then
    begin
      Exit(True);
    end;
  end;
  Result := ContainsText(Name, 'Bold') or ContainsText(Name, 'Black') or ContainsText(Name, 'Heavy');
end;

// The Italic flag and a slanted /ItalicAngle say italic. An angle of 0 is no answer ('required' in the descriptor, and 0 in most of
// them), so the name decides then.
class function TPdfPositionStripper.IsItalic(const Name: string; const Descriptor: TPDFontDescriptor): Boolean;
begin
  if Assigned(Descriptor) and (Descriptor.IsItalic or (Descriptor.ItalicAngle <> 0)) then
  begin
    Exit(True);
  end;
  Result := ContainsText(Name, 'Italic') or ContainsText(Name, 'Oblique');
end;

// The size in points that the glyph is drawn at: the length of the vertical axis of its text rendering matrix, so font size, text matrix
// and CTM all count, and the horizontal scaling does not. Rounded to 0.01 pt, so that the fonts of a page do not grow with every glyph
// of a file that varies its matrices.
class function TPdfPositionStripper.EffectiveSizeOf(const Position: TTextPosition): Single;
begin
  const Scale = Abs(Double(Position.YScale));
  if IsNan(Scale) or IsInfinite(Scale) then
  begin
    Exit(0);
  end;

  Result := Round(Min(Scale, MaxReportedSize) * SizeSteps) / SizeSteps;
end;

class function TPdfPositionStripper.DescribeFont(const Font: TPDFont; const Size: Single): TPdfGlyphFont;
begin
  var Descriptor: TPDFontDescriptor := nil;
  Font.TryGetFontDescriptor(Descriptor);

  var BaseFont := Font.Name;
  if (BaseFont = '') and Assigned(Descriptor) then
  begin
    BaseFont := Descriptor.FontName;
  end;

  Result.Name := WithoutSubsetPrefix(BaseFont);
  Result.Size := Size;
  Result.Bold := IsBold(Result.Name, Descriptor);
  Result.Italic := IsItalic(Result.Name, Descriptor);
end;

function TPdfPositionStripper.AddFont(const Description: TPdfGlyphFont): Integer;
begin
  const Key = Format('%s|%.3f|%d|%d', [Description.Name, Double(Description.Size), Ord(Description.Bold), Ord(Description.Italic)]);
  if not FFontIndices.TryGetValue(Key, Result) then
  begin
    Result := FFonts.Add(Description);
    FFontIndices.Add(Key, Result);
  end;
end;

function TPdfPositionStripper.FontIndexOf(const Position: TTextPosition): Integer;
begin
  if not Assigned(Position.Font) then
  begin
    Exit(-1);
  end;

  const Size = EffectiveSizeOf(Position);
  const CacheKey = Format('%d|%.3f', [NativeInt(Position.Font), Double(Size)]);
  if not FFontCache.TryGetValue(CacheKey, Result) then
  begin
    Result := AddFont(DescribeFont(Position.Font, Size));
    FFontCache.Add(CacheKey, Result);
  end;
end;

procedure TPdfPositionStripper.PadCharsTo(const Count: Integer);
begin
  while FCharToGlyph.Count < Count do
  begin
    FCharToGlyph.Add(-1);
  end;
end;

function TPdfPositionStripper.AddGlyph(const Position: TTextPosition): Integer;
begin
  Result := -1;
  var Quad: TPdfQuad;
  if not TGlyphQuad.TryCreate(Position, FCropLowerLeft, Quad) then
  begin
    Exit;
  end;

  var Box: TPdfGlyphBox;
  Box.PageIndex := FPageIndex;
  Box.LineIndex := FLineIndex;
  Box.WordIndex := FWordIndex;
  Box.Quad := Quad;
  Box.WidthOfSpace := Position.WidthOfSpace;
  Box.ActualTextSpan := Position.ActualTextSpan;
  Box.FontIndex := FontIndexOf(Position);
  Result := FGlyphs.Add(Box);
end;

procedure TPdfPositionStripper.MapWord(const Text: string; const Positions: TArray<TTextPosition>);
begin
  const Counts = CharCounts(Text, Positions);
  for var Index := 0 to High(Positions) do
  begin
    const Glyph = AddGlyph(Positions[Index]);
    for var Character := 1 to Counts[Index] do
    begin
      FCharToGlyph.Add(Glyph);
    end;
  end;
end;

// How many characters of Text come from each position. Where the normalisation of the word changes the length, the positions
// are measured one by one; when even that does not add up, the characters are spread evenly.
function TPdfPositionStripper.CharCounts(const Text: string; const Positions: TArray<TTextPosition>): TArray<Integer>;
begin
  const Raw = RawCounts(Positions);
  if Sum(Raw) = Length(Text) then
  begin
    Exit(Raw);
  end;

  const Normalized = NormalizedCounts(Positions);
  if Sum(Normalized) = Length(Text) then
  begin
    Exit(Normalized);
  end;

  if Assigned(FLog) then
  begin
    FLog.Debug('The characters of a word do not add up to its positions, they are spread evenly (%d characters, %d positions)',
               [Length(Text), Length(Positions)]);
  end;
  Result := ProportionalCounts(Length(Text), Length(Positions));
end;

function TPdfPositionStripper.RawCounts(const Positions: TArray<TTextPosition>): TArray<Integer>;
begin
  SetLength(Result, Length(Positions));
  for var Index := 0 to High(Positions) do
  begin
    Result[Index] := Length(Positions[Index].VisuallyOrderedUnicode);
  end;
end;

function TPdfPositionStripper.NormalizedCounts(const Positions: TArray<TTextPosition>): TArray<Integer>;
begin
  SetLength(Result, Length(Positions));
  var Previous := #0;
  var HasPrevious := False;
  for var Index := 0 to High(Positions) do
  begin
    const Piece = Positions[Index].VisuallyOrderedUnicode;
    Result[Index] := NormalizedLengthAfter(Previous, HasPrevious, Piece);
    if Piece <> '' then
    begin
      Previous := Piece[Length(Piece)];
      HasPrevious := True;
    end;
  end;
end;

// The normalisation of a character can depend on the character before it, so that one is normalised along and left out
function TPdfPositionStripper.NormalizedLengthAfter(const Previous: Char; const HasPrevious: Boolean; const Piece: string): Integer;
begin
  if not HasPrevious then
  begin
    Exit(Length(NormalizeWord(Piece)));
  end;

  const WithPrevious = Length(NormalizeWord(Previous + Piece));
  const PreviousOnly = Length(NormalizeWord(Previous));
  Result := WithPrevious - PreviousOnly;
end;

class function TPdfPositionStripper.ProportionalCounts(const CharCount, PositionCount: Integer): TArray<Integer>;
begin
  Result := nil;
  SetLength(Result, PositionCount);
  if PositionCount = 0 then
  begin
    Exit;
  end;

  for var Character := 0 to CharCount - 1 do
  begin
    const Owner = Int64(Character) * PositionCount div CharCount;
    Inc(Result[Owner]);
  end;
end;

class function TPdfPositionStripper.Sum(const Counts: TArray<Integer>): Integer;
begin
  Result := 0;
  for var Count in Counts do
  begin
    Inc(Result, Count);
  end;
end;

end.
