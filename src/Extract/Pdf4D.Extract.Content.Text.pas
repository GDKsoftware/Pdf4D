// Copyright 2026 GDK Software
// Licensed under the Apache License, Version 2.0; see the LICENSE file.
unit Pdf4D.Extract.Content.Text;

{$EXCESSPRECISION OFF}

interface

uses
  System.Types,
  System.Generics.Collections,
  Pdf4D.Extract.Content.Interfaces,
  Pdf4D.Extract.PageSpace,
  Pdf4D.Text.Layout,
  Pdf4D.Text.PositionedText;

type
  // Internal. Nests the words, segments and lines of the text layout of a page into blocks (the paragraph starts of the stripper).
  TPdfContentTextBuilder = class
  private
    FPositioned: TPdfPositionedText;
    FSpace: TPdfPageSpace;
    FOptions: TPdfContentOptions;
    FLayout: TPdfPageLayout;
    // The first word and the first segment that no segment or line has taken yet; the layout lists them in the order of the text
    FNextWord: Integer;
    FNextSegment: Integer;

    constructor Create(const Positioned: TPdfPositionedText; const PageIndex: Integer; const Space: TPdfPageSpace; const Options: TPdfContentOptions);

    function BoxOf(const Item: TPdfLayoutItem): TRectF;
    function FontIndexOf(const Item: TPdfLayoutItem): Integer;
    function BuildWord(const Item: TPdfLayoutItem): TPdfContentWord;
    function BuildSegment(const Item: TPdfLayoutItem): TPdfContentSegment;
    function BuildLine(const Item: TPdfLayoutItem): TPdfContentLine;
    function BuildLines: TArray<TPdfContentLine>;
    // The index in ParagraphStarts of the last paragraph start at or before Start, -1 when there is none
    function ParagraphOf(const Start: Integer): Integer;
    function BlockStarts: TArray<Integer>;
    function BuildBlock(const Lines: TArray<TPdfContentLine>; const FirstLine, LastLine: Integer): TPdfContentBlock;
    function BuildBlocks: TArray<TPdfContentBlock>;

  public
    // The blocks of the text of a page, with the words only when Options.TextDetail is Words. Nothing for None and PlainText.
    class function Build(const Positioned: TPdfPositionedText; const PageIndex: Integer; const Space: TPdfPageSpace;
                         const Options: TPdfContentOptions): TArray<TPdfContentBlock>; static;

    // The smallest box that holds both, also when one of them has no width or no height
    class function UnionOf(const First, Second: TRectF): TRectF; static;
  end;

implementation

uses
  System.SysUtils,
  System.Math;

{ TPdfContentTextBuilder }

class function TPdfContentTextBuilder.Build(const Positioned: TPdfPositionedText; const PageIndex: Integer; const Space: TPdfPageSpace;
                                            const Options: TPdfContentOptions): TArray<TPdfContentBlock>;
begin
  const IsWanted = (Options.TextDetail in [TPdfTextDetail.Lines, TPdfTextDetail.Words]);
  if not IsWanted then
  begin
    Exit(nil);
  end;

  const Builder = TPdfContentTextBuilder.Create(Positioned, PageIndex, Space, Options);
  try
    Result := Builder.BuildBlocks;
  finally
    Builder.Free;
  end;
end;

constructor TPdfContentTextBuilder.Create(const Positioned: TPdfPositionedText; const PageIndex: Integer; const Space: TPdfPageSpace;
                                          const Options: TPdfContentOptions);
begin
  inherited Create;
  FPositioned := Positioned;
  FSpace := Space;
  FOptions := Options;
  FLayout := TPdfTextLayoutBuilder.Build(Positioned, PageIndex, TPdfLayoutOptions.Default);
end;

class function TPdfContentTextBuilder.UnionOf(const First, Second: TRectF): TRectF;
begin
  Result := TRectF.Create(Min(First.Left, Second.Left), Min(First.Top, Second.Top), Max(First.Right, Second.Right), Max(First.Bottom, Second.Bottom));
end;

function TPdfContentTextBuilder.BoxOf(const Item: TPdfLayoutItem): TRectF;
begin
  if Length(Item.Quads) = 0 then
  begin
    Exit(TRectF.Empty);
  end;

  Result := FSpace.BoundsOf(Item.Quads[0]);
end;

// The font of a word is the font of its first glyph; a character without a glyph (a separator) has none
function TPdfContentTextBuilder.FontIndexOf(const Item: TPdfLayoutItem): Integer;
begin
  for var Position := Item.Start - 1 to Item.Start + Item.Length - 2 do
  begin
    const Glyph = FPositioned.GlyphOfChar(Position);
    if Glyph >= 0 then
    begin
      Exit(FPositioned.Glyphs[Glyph].FontIndex);
    end;
  end;

  Result := -1;
end;

function TPdfContentTextBuilder.BuildWord(const Item: TPdfLayoutItem): TPdfContentWord;
begin
  Result.Text := Item.Text;
  Result.Box := BoxOf(Item);
  Result.FontIndex := -1;
  Result.Quads := nil;

  // Below the level of words only the box of a word is needed, for the box of its segment
  const IsKept = (FOptions.TextDetail = TPdfTextDetail.Words);
  if IsKept and FOptions.IncludeFonts then
  begin
    Result.FontIndex := FontIndexOf(Item);
  end;
  if IsKept and FOptions.IncludeQuads then
  begin
    Result.Quads := Copy(Item.Quads);
  end;
end;

function TPdfContentTextBuilder.BuildSegment(const Item: TPdfLayoutItem): TPdfContentSegment;
begin
  Result.Text := Item.Text;

  const LastCharacter = Item.Start + Item.Length - 1;
  const Words = TList<TPdfContentWord>.Create;
  try
    while (FNextWord < Length(FLayout.Words)) and (FLayout.Words[FNextWord].Start <= LastCharacter) do
    begin
      Words.Add(BuildWord(FLayout.Words[FNextWord]));
      Inc(FNextWord);
    end;
    Result.Words := Words.ToArray;
  finally
    Words.Free;
  end;

  Result.Box := BoxOf(Item);
  if Length(Result.Words) > 0 then
  begin
    Result.Box := Result.Words[0].Box;
    for var Word in Result.Words do
    begin
      Result.Box := UnionOf(Result.Box, Word.Box);
    end;
  end;

  // The words gave the box; they stay out of the result below the level of words
  if FOptions.TextDetail <> TPdfTextDetail.Words then
  begin
    Result.Words := nil;
  end;
end;

function TPdfContentTextBuilder.BuildLine(const Item: TPdfLayoutItem): TPdfContentLine;
begin
  Result.Text := Item.Text;

  const LastCharacter = Item.Start + Item.Length - 1;
  const Segments = TList<TPdfContentSegment>.Create;
  try
    while (FNextSegment < Length(FLayout.Segments)) and (FLayout.Segments[FNextSegment].Start <= LastCharacter) do
    begin
      Segments.Add(BuildSegment(FLayout.Segments[FNextSegment]));
      Inc(FNextSegment);
    end;
    Result.Segments := Segments.ToArray;
  finally
    Segments.Free;
  end;

  Result.Box := BoxOf(Item);
  if Length(Result.Segments) > 0 then
  begin
    Result.Box := Result.Segments[0].Box;
    for var Segment in Result.Segments do
    begin
      Result.Box := UnionOf(Result.Box, Segment.Box);
    end;
  end;
end;

function TPdfContentTextBuilder.BuildLines: TArray<TPdfContentLine>;
begin
  FNextWord := 0;
  FNextSegment := 0;

  SetLength(Result, Length(FLayout.Lines));
  for var Position := 0 to High(Result) do
  begin
    Result[Position] := BuildLine(FLayout.Lines[Position]);
  end;
end;

function TPdfContentTextBuilder.ParagraphOf(const Start: Integer): Integer;
begin
  // Not found: Result is where Start would be inserted, so the paragraph before it is the one that holds Start
  const IsParagraphStart = TArray.BinarySearch<Integer>(FPositioned.ParagraphStarts, Start, Result);
  if not IsParagraphStart then
  begin
    Dec(Result);
  end;
end;

// The first line of every block. Lines before the first paragraph start make a block of their own, so a text without paragraph starts is
// one block.
function TPdfContentTextBuilder.BlockStarts: TArray<Integer>;
begin
  const Starts = TList<Integer>.Create;
  try
    var Previous := -2;
    for var Position := 0 to High(FLayout.Lines) do
    begin
      const Paragraph = ParagraphOf(FLayout.Lines[Position].Start);
      if Paragraph <> Previous then
      begin
        Starts.Add(Position);
        Previous := Paragraph;
      end;
    end;
    Result := Starts.ToArray;
  finally
    Starts.Free;
  end;
end;

function TPdfContentTextBuilder.BuildBlock(const Lines: TArray<TPdfContentLine>; const FirstLine, LastLine: Integer): TPdfContentBlock;
begin
  const First = FLayout.Lines[FirstLine];
  const Last = FLayout.Lines[LastLine];
  Result.Text := Copy(FPositioned.Text, First.Start, Last.Start + Last.Length - First.Start);
  Result.Lines := Copy(Lines, FirstLine, LastLine - FirstLine + 1);

  Result.Box := Lines[FirstLine].Box;
  for var Position := FirstLine + 1 to LastLine do
  begin
    Result.Box := UnionOf(Result.Box, Lines[Position].Box);
  end;
end;

function TPdfContentTextBuilder.BuildBlocks: TArray<TPdfContentBlock>;
begin
  const Lines = BuildLines;
  const Starts = BlockStarts;

  SetLength(Result, Length(Starts));
  for var Position := 0 to High(Starts) do
  begin
    const IsLast = (Position = High(Starts));
    var LastLine := High(Lines);
    if not IsLast then
    begin
      LastLine := Starts[Position + 1] - 1;
    end;
    Result[Position] := BuildBlock(Lines, Starts[Position], LastLine);
  end;
end;

end.
