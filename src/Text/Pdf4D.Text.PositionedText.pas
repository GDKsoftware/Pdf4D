// Copyright 2026 GDK Software
// Licensed under the Apache License, Version 2.0; see the LICENSE file.
unit Pdf4D.Text.PositionedText;

{$EXCESSPRECISION OFF}

interface

uses
  System.Generics.Collections,
  Pdf4D.Common.Quad,
  Pdf4D.Common.SharedInstance;

type
  // The font of a glyph, as far as a reader of the text needs it
  TPdfGlyphFont = record
    // The BaseFont without the ABCDEF+ subset prefix
    Name: string;
    // The size in points that the glyphs are drawn at: font size times the vertical scale of the text matrix and the CTM, rounded to 0.01
    Size: Single;
    // From /FontWeight of the font descriptor (600 or more) when it has one, else from ForceBold, else from the name (Bold, Black, Heavy)
    Bold: Boolean;
    // From the Italic flag and /ItalicAngle of the font descriptor (other than 0), else from the name (Italic, Oblique)
    Italic: Boolean;
  end;

  // The place of one glyph in the extracted text
  TPdfGlyphBox = record
    // 0-based
    PageIndex: Integer;
    // Global over the whole text: it increases at every line separator and at the start of every page
    LineIndex: Integer;
    // Global: one per word that the stripper wrote
    WordIndex: Integer;
    Quad: TPdfQuad;
    // TTextPosition.WidthOfSpace in user space units
    WidthOfSpace: Single;
    // The number of the ActualText sequence that replaced the text of this glyph (the glyphs of one sequence share it), 0 when there is none
    ActualTextSpan: Integer;
    // The index in TPdfPositionedText.Fonts, -1 when the font is unknown
    FontIndex: Integer;
  end;

  // The part of a located range that lies on one page
  TPdfLocatedRun = record
    PageIndex: Integer;
    Text: string;
    // One per line touched
    Quads: TArray<TPdfQuad>;
  end;

  // The text of a document with the glyph of every character. The positions are 1-based UTF-16 code units in Text.
  TPdfPositionedText = class
  private
    type
      // The first and last character (0-based) of a range that lie on one page
      TCharSpan = record
        First: Integer;
        Last: Integer;
      end;

      // The runs of all the glyphs of one ActualText sequence, without their text. Not changed once made.
      TSequenceRuns = class
      private
        FRuns: TArray<TPdfLocatedRun>;

      public
        constructor Create(const Runs: TArray<TPdfLocatedRun>);

        property Runs: TArray<TPdfLocatedRun> read FRuns;
      end;

  private
    FText: string;
    FGlyphs: TArray<TPdfGlyphBox>;
    FCharToGlyph: TArray<Integer>;
    FFonts: TArray<TPdfGlyphFont>;
    FParagraphStarts: TArray<Integer>;
    // The glyph indices of every ActualText sequence, ascending
    FSpanGlyphs: TObjectDictionary<Integer, TList<Integer>>;
    // The runs of an ActualText sequence, made by the first Locate that lies inside it. The cache has its own lock, so
    // Locate may still run on several threads.
    FSequenceRuns: TPdfSharedCache<Integer, TSequenceRuns>;
{$IFDEF PDF4D_TESTS}
    FIsSequenceReuseOff: Boolean;
    FLocateCount: Int64;
    FGlyphsVisited: Int64;
{$ENDIF}

    procedure IndexSpans;
    procedure GuardRange(const Start, Length: Integer);
    function IsRangeInsideOneSequence(const Start, Length: Integer; out ActualTextSpan: Integer): Boolean;
    // True unless a test switched the reuse off (IsSequenceReuseOff)
    function IsSequenceReuseOn: Boolean;
    function RunsOfSequence(const ActualTextSpan: Integer; const CharSpans: TDictionary<Integer, TCharSpan>): TArray<TPdfLocatedRun>;
    function RunsOfRange(const Start, Length: Integer; const CharSpans: TDictionary<Integer, TCharSpan>): TArray<TPdfLocatedRun>;
    function GlyphsOfRange(const Start, Length: Integer): TArray<Integer>;
    procedure AddActualTextGlyphs(const Found: TList<Integer>);
    function CharSpansPerPage(const Start, Length: Integer): TDictionary<Integer, TCharSpan>;
    function RunsOfGlyphs(const Glyphs: TArray<Integer>): TArray<TPdfLocatedRun>;
    function RunOfPage(const PageGlyphs: TArray<Integer>): TPdfLocatedRun;
    function QuadsOfLines(const PageGlyphs: TArray<Integer>): TArray<TPdfQuad>;
    function TextOfPage(const PageIndex: Integer; const CharSpans: TDictionary<Integer, TCharSpan>): string;

  public
    // CharToGlyph[I] is the glyph of character I (0-based), or -1 for a separator or a character without a quad
    // Fonts are the distinct fonts of the glyphs (TPdfGlyphBox.FontIndex points into it). ParagraphStarts are 1-based positions in Text, ascending.
    constructor Create(const Text: string; const Glyphs: TArray<TPdfGlyphBox>; const CharToGlyph: TArray<Integer>;
                       const Fonts: TArray<TPdfGlyphFont> = nil; const ParagraphStarts: TArray<Integer> = nil);
    destructor Destroy; override;

    // The glyph of character Index (0-based), or -1
    function GlyphOfChar(const Index: Integer): Integer;
    // Start is 1-based. A range that touches the text of an ActualText sequence includes all the glyphs of that sequence. Raises EArgumentOutOfRangeException when Start < 1, Length < 0 or Start + Length - 1 > Length(Text).
    function Locate(const Start, Length: Integer): TArray<TPdfLocatedRun>;
    // Whether every glyph of the range belongs to one and the same ActualText sequence, in ascending order. Locate gives the same
    // pages and quads for every such range of one sequence, so a caller can keep what it made of them. Raises as Locate does.
    function TryGetActualTextSpanOfRange(const Start, Length: Integer; out ActualTextSpan: Integer): Boolean;

    property Text: string read FText;
    property Glyphs: TArray<TPdfGlyphBox> read FGlyphs;
    // The distinct fonts, in order of first use
    property Fonts: TArray<TPdfGlyphFont> read FFonts;
    // The 1-based character positions in Text where a paragraph begins, ascending. The detection is heuristic, as in PDFBox.
    property ParagraphStarts: TArray<Integer> read FParagraphStarts;
{$IFDEF PDF4D_TESTS}
    // For tests only, compiled when PDF4D_TESTS is defined: makes Locate work out the runs of an ActualText sequence at every call
    property IsSequenceReuseOff: Boolean read FIsSequenceReuseOff write FIsSequenceReuseOff;
    // For tests only: the number of calls of Locate, and the number of glyphs whose quads it joined
    property LocateCount: Int64 read FLocateCount;
    property GlyphsVisited: Int64 read FGlyphsVisited;
{$ENDIF}
  end;

implementation

uses
  System.SysUtils,
  System.SyncObjs;

{ TPdfPositionedText.TSequenceRuns }

constructor TPdfPositionedText.TSequenceRuns.Create(const Runs: TArray<TPdfLocatedRun>);
begin
  inherited Create;
  FRuns := Runs;
end;

{ TPdfPositionedText }

constructor TPdfPositionedText.Create(const Text: string; const Glyphs: TArray<TPdfGlyphBox>; const CharToGlyph: TArray<Integer>;
                                      const Fonts: TArray<TPdfGlyphFont>; const ParagraphStarts: TArray<Integer>);
begin
  inherited Create;
  FText := Text;
  FGlyphs := Glyphs;
  FCharToGlyph := CharToGlyph;
  FFonts := Fonts;
  FParagraphStarts := ParagraphStarts;
  FSpanGlyphs := TObjectDictionary<Integer, TList<Integer>>.Create([doOwnsValues]);
  FSequenceRuns := TPdfSharedCache<Integer, TSequenceRuns>.Create;
  IndexSpans;
end;

destructor TPdfPositionedText.Destroy;
begin
  FSequenceRuns.Free;
  FSpanGlyphs.Free;
  inherited;
end;

// Made once here, not when needed, so that Locate changes no state and may run on several threads
procedure TPdfPositionedText.IndexSpans;
begin
  for var Index := 0 to High(FGlyphs) do
  begin
    const Span = FGlyphs[Index].ActualTextSpan;
    if Span = 0 then
    begin
      Continue;
    end;

    var Members: TList<Integer>;
    if not FSpanGlyphs.TryGetValue(Span, Members) then
    begin
      Members := TList<Integer>.Create;
      FSpanGlyphs.Add(Span, Members);
    end;
    Members.Add(Index);
  end;
end;

function TPdfPositionedText.GlyphOfChar(const Index: Integer): Integer;
begin
  const IsInRange = ((Index >= 0) and (Index < System.Length(FCharToGlyph)));
  if not IsInRange then
  begin
    raise EArgumentOutOfRangeException.CreateFmt('The character index %d is outside the text of %d characters', [Index, System.Length(FCharToGlyph)]);
  end;

  Result := FCharToGlyph[Index];
end;

procedure TPdfPositionedText.GuardRange(const Start, Length: Integer);
begin
  const IsValid = ((Start >= 1) and (Length >= 0) and (Length <= System.Length(FText) - Start + 1));
  if not IsValid then
  begin
    raise EArgumentOutOfRangeException.CreateFmt('The range of %d characters from %d lies outside the text of %d characters',
                                                 [Length, Start, System.Length(FText)]);
  end;
end;

function TPdfPositionedText.GlyphsOfRange(const Start, Length: Integer): TArray<Integer>;
begin
  const Found = TList<Integer>.Create;
  try
    var Previous := -1;
    for var Index := Start - 1 to Start + Length - 2 do
    begin
      const Glyph = FCharToGlyph[Index];
      const IsNewGlyph = ((Glyph >= 0) and (Glyph <> Previous));
      if IsNewGlyph then
      begin
        Found.Add(Glyph);
        Previous := Glyph;
      end;
    end;

    AddActualTextGlyphs(Found);
    Result := Found.ToArray;
  finally
    Found.Free;
  end;
end;

// The text of an ActualText sequence sits on its first glyph, so a range that touches the sequence takes all its glyphs
procedure TPdfPositionedText.AddActualTextGlyphs(const Found: TList<Integer>);
begin
  const Spans = TDictionary<Integer, Boolean>.Create;
  const Known = TDictionary<Integer, Boolean>.Create;
  try
    for var Glyph in Found do
    begin
      const Span = FGlyphs[Glyph].ActualTextSpan;
      if Span <> 0 then
      begin
        Spans.AddOrSetValue(Span, True);
      end;
    end;

    if Spans.Count = 0 then
    begin
      Exit;
    end;

    for var Glyph in Found do
    begin
      Known.AddOrSetValue(Glyph, True);
    end;

    const CountBefore = Found.Count;
    for var Span in Spans.Keys do
    begin
      for var Glyph in FSpanGlyphs[Span] do
      begin
        if not Known.ContainsKey(Glyph) then
        begin
          Found.Add(Glyph);
        end;
      end;
    end;

    if Found.Count > CountBefore then
    begin
      Found.Sort;
    end;
  finally
    Known.Free;
    Spans.Free;
  end;
end;

// A glyph that lies wholly before the quad so far, further than half its own width, starts a quad of its own: it belongs to another
// run of the line, such as a text piece that was drawn later but lies to the left. Glyphs that touch the quad extend it, which keeps
// right-to-left text in logical order together.
function TPdfPositionedText.QuadsOfLines(const PageGlyphs: TArray<Integer>): TArray<TPdfQuad>;
begin
  const Quads = TList<TPdfQuad>.Create;
  try
    var Line := -1;
    var LineQuad: TPdfQuad;
    for var Glyph in PageGlyphs do
    begin
      const Box = FGlyphs[Glyph];
      const IsSameLine = (Quads.Count > 0) and (Box.LineIndex = Line);
      const IsBackAwayFromLine = (IsSameLine and (LineQuad.GapBefore(Box.Quad) > Box.Quad.BaselineLength / 2));
      if IsSameLine and not IsBackAwayFromLine then
      begin
        LineQuad := LineQuad.Extend(Box.Quad);
        Quads[Quads.Count - 1] := LineQuad;
      end
      else
      begin
        Line := Box.LineIndex;
        LineQuad := Box.Quad;
        Quads.Add(LineQuad);
      end;
    end;

    Result := Quads.ToArray;
  finally
    Quads.Free;
  end;
end;

// One pass over the range, so that a long range costs no more per page than a short one
function TPdfPositionedText.CharSpansPerPage(const Start, Length: Integer): TDictionary<Integer, TCharSpan>;
begin
  Result := TDictionary<Integer, TCharSpan>.Create;
  try
    for var Index := Start - 1 to Start + Length - 2 do
    begin
      const Glyph = FCharToGlyph[Index];
      if Glyph < 0 then
      begin
        Continue;
      end;

      const PageIndex = FGlyphs[Glyph].PageIndex;
      var CharSpan: TCharSpan;
      if not Result.TryGetValue(PageIndex, CharSpan) then
      begin
        CharSpan.First := Index;
      end;
      CharSpan.Last := Index;
      Result.AddOrSetValue(PageIndex, CharSpan);
    end;
  except
    Result.Free;
    raise;
  end;
end;

function TPdfPositionedText.RunOfPage(const PageGlyphs: TArray<Integer>): TPdfLocatedRun;
begin
  Result.PageIndex := FGlyphs[PageGlyphs[0]].PageIndex;
  Result.Quads := QuadsOfLines(PageGlyphs);
  Result.Text := '';
end;

// A page can hold glyphs of the range without holding one of its characters, when an ActualText sequence runs over a page end
function TPdfPositionedText.TextOfPage(const PageIndex: Integer; const CharSpans: TDictionary<Integer, TCharSpan>): string;
begin
  Result := '';
  var CharSpan: TCharSpan;
  if CharSpans.TryGetValue(PageIndex, CharSpan) then
  begin
    Result := Copy(FText, CharSpan.First + 1, CharSpan.Last - CharSpan.First + 1);
  end;
end;

// A run for every stretch of glyphs that lie on one page, without its text
function TPdfPositionedText.RunsOfGlyphs(const Glyphs: TArray<Integer>): TArray<TPdfLocatedRun>;
begin
{$IFDEF PDF4D_TESTS}
  TInterlocked.Add(FGlyphsVisited, System.Length(Glyphs));
{$ENDIF}
  const Runs = TList<TPdfLocatedRun>.Create;
  const PageGlyphs = TList<Integer>.Create;
  try
    for var Glyph in Glyphs do
    begin
      const IsOtherPage = (PageGlyphs.Count > 0) and (FGlyphs[Glyph].PageIndex <> FGlyphs[PageGlyphs[0]].PageIndex);
      if IsOtherPage then
      begin
        Runs.Add(RunOfPage(PageGlyphs.ToArray));
        PageGlyphs.Clear;
      end;
      PageGlyphs.Add(Glyph);
    end;

    if PageGlyphs.Count > 0 then
    begin
      Runs.Add(RunOfPage(PageGlyphs.ToArray));
    end;
    Result := Runs.ToArray;
  finally
    PageGlyphs.Free;
    Runs.Free;
  end;
end;

function TPdfPositionedText.RunsOfRange(const Start, Length: Integer; const CharSpans: TDictionary<Integer, TCharSpan>): TArray<TPdfLocatedRun>;
begin
  const Glyphs = GlyphsOfRange(Start, Length);
  Result := RunsOfGlyphs(Glyphs);
  for var Index := 0 to High(Result) do
  begin
    Result[Index].Text := TextOfPage(Result[Index].PageIndex, CharSpans);
  end;
end;

// The glyphs of a range inside one sequence are, once the sequence is added, the glyphs of the sequence (IndexSpans keeps them
// ascending), whatever the range. Their runs are made once and every call gets its own copy of the quads.
function TPdfPositionedText.RunsOfSequence(const ActualTextSpan: Integer; const CharSpans: TDictionary<Integer, TCharSpan>): TArray<TPdfLocatedRun>;
begin
  const Sequence = FSequenceRuns.GetOrAdd(ActualTextSpan,
    function(Key: Integer): TSequenceRuns
    begin
      const Glyphs = FSpanGlyphs[Key].ToArray;
      const Runs = RunsOfGlyphs(Glyphs);
      Result := TSequenceRuns.Create(Runs);
    end);

  const Shared = Sequence.Runs;
  SetLength(Result, System.Length(Shared));
  for var Index := 0 to High(Shared) do
  begin
    Result[Index].PageIndex := Shared[Index].PageIndex;
    Result[Index].Quads := Copy(Shared[Index].Quads);
    Result[Index].Text := TextOfPage(Shared[Index].PageIndex, CharSpans);
  end;
end;

function TPdfPositionedText.IsRangeInsideOneSequence(const Start, Length: Integer; out ActualTextSpan: Integer): Boolean;
begin
  ActualTextSpan := 0;
  var Previous := -1;
  for var Index := Start - 1 to Start + Length - 2 do
  begin
    const Glyph = FCharToGlyph[Index];
    const IsNewGlyph = ((Glyph >= 0) and (Glyph <> Previous));
    if IsNewGlyph then
    begin
      const GlyphSpan = FGlyphs[Glyph].ActualTextSpan;
      const IsSameSequence = ((GlyphSpan <> 0) and ((ActualTextSpan = 0) or (GlyphSpan = ActualTextSpan)));
      // Glyphs that do not ascend can hold one glyph twice, and Locate then counts it twice
      const StaysInsideSequence = (IsSameSequence and (Glyph > Previous));
      if not StaysInsideSequence then
      begin
        ActualTextSpan := 0;
        Exit(False);
      end;

      ActualTextSpan := GlyphSpan;
      Previous := Glyph;
    end;
  end;

  Result := (ActualTextSpan <> 0);
end;

function TPdfPositionedText.TryGetActualTextSpanOfRange(const Start, Length: Integer; out ActualTextSpan: Integer): Boolean;
begin
  GuardRange(Start, Length);

  Result := IsRangeInsideOneSequence(Start, Length, ActualTextSpan);
end;

function TPdfPositionedText.IsSequenceReuseOn: Boolean;
begin
{$IFDEF PDF4D_TESTS}
  Result := not FIsSequenceReuseOff;
{$ELSE}
  Result := True;
{$ENDIF}
end;

function TPdfPositionedText.Locate(const Start, Length: Integer): TArray<TPdfLocatedRun>;
begin
  GuardRange(Start, Length);
{$IFDEF PDF4D_TESTS}
  TInterlocked.Increment(FLocateCount);
{$ENDIF}

  const CharSpans = CharSpansPerPage(Start, Length);
  try
    var ActualTextSpan: Integer;
    const IsInsideSequence = IsRangeInsideOneSequence(Start, Length, ActualTextSpan);
    if IsInsideSequence and IsSequenceReuseOn then
    begin
      Result := RunsOfSequence(ActualTextSpan, CharSpans);
    end
    else
    begin
      Result := RunsOfRange(Start, Length, CharSpans);
    end;
  finally
    CharSpans.Free;
  end;
end;

end.
