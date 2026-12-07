// Copyright 2026 GDK Software
// Licensed under the Apache License, Version 2.0; see the LICENSE file.
unit Pdf4D.Text.PositionStripper.Tests;

{$EXCESSPRECISION OFF}

interface

uses
  System.SysUtils,
  DUnitX.TestFramework,
  Pdf4D.Model.Document,
  Pdf4D.Model.Tests.Support,
  Pdf4D.Tests.PdfBuilder,
  Pdf4D.Text.PositionedText,
  Pdf4D.Text.PositionStripper;

type
  // Adds a character to every word of more than two characters, so that the text no longer matches the positions however it is measured
  TTrailingMarkStripper = class(TPdfPositionStripper)
  protected
    function HandleDirection(const Text: string): string; override;
  end;

  // Makes the protected spreading of characters reachable
  TProportionalCountsStripper = class(TPdfPositionStripper)
  public
    class function CountsOf(const CharCount, PositionCount: Integer): TArray<Integer>;
  end;

  [TestFixture]
  [Category('Extended')]
  TPdfPositionStripperTests = class
  private
    const OneLine = 'BT /F1 12 Tf 100 700 Td (Factuur) Tj 44.016 0 Td (2024-0815) Tj ET';
    const TwoParagraphs = 'BT /F1 12 Tf 100 700 Td (Para one) Tj 0 -60 Td (Para two) Tj ET';
    const TwoLines = 'BT /F1 12 Tf 100 700 Td (Line one) Tj 0 -14 Td (Line two) Tj ET';

  private
    FModels: TModelTestDocuments;
    FPositioned: TPdfPositionedText;

    function NewBuilder(const Content: string): TTestPdfBuilder;
    function NewTwoPageBuilder(const FirstContent, SecondContent: string; const Kids: string = '3 0 R 5 0 R'): TTestPdfBuilder;
    function NewLigatureBuilder(const Content, Mappings: string): TTestPdfBuilder;
    // One font per entry of Fonts, each as 'BaseFont|Flags|more descriptor entries' (/F1 is the first)
    function NewDescribedFontsBuilder(const Fonts: TArray<string>; const Content: string): TTestPdfBuilder;
    // The font of the glyph of the first occurrence of Character in the text
    function FontOf(const Character: Char): TPdfGlyphFont;
    function FontIndexOf(const Character: Char): Integer;
    // The text of the text stripper and of the position stripper of every corpus file must match, and the new members must hold together
    procedure CheckCorpusFile(const RelativePath: string);
    // The text of the text stripper and of the position stripper with the same options. The builder is freed.
    procedure ExtractBoth(const Builder: TTestPdfBuilder; const SortByPosition: Boolean; out Expected, Actual: string);
    // Extracts with the position stripper. The builder is freed.
    procedure Extract(const Builder: TTestPdfBuilder; const SortByPosition: Boolean = False); overload;
    // Extracts a document of the corpus with a stripper that the caller made and frees
    procedure Extract(const Stripper: TPdfPositionStripper; const Document: TPDDocument); overload;

  public
    [Setup]
    procedure Setup;

    [TearDown]
    procedure TearDown;

    [Test]
    procedure TestTextEqualsExtractText;

    [Test]
    procedure TestSeparatorsHaveNoGlyph;

    [Test]
    procedure TestLigatureMapsTwoCharsToOneGlyph;

    [Test]
    procedure TestSortedOutputMapsToRightGlyph;

    [Test]
    procedure TestAllahLigatureTakesTheCharactersOfItsGlyph;

    [Test]
    procedure TestWordThatDoesNotAddUpIsSpreadOverItsGlyphsAndLogged;

    [Test]
    procedure TestGlyphWithoutQuadGivesMinusOneAndKeepsText;

    [Test]
    procedure TestLocateActualTextHighlightsAllGlyphsOfTheSequence;

    [Test]
    procedure TestLocateSingleWord;

    [Test]
    procedure TestLocateAcrossLinesGivesQuadPerLine;

    [Test]
    procedure TestLocateAcrossPagesGivesFragmentPerPage;

    [Test]
    procedure TestLocateOnlySeparatorsIsEmpty;

    [Test]
    procedure TestLocateOutOfRangeRaises;

    [Test]
    procedure TestPageReferencedTwiceGivesPageIndexOfEachOccurrence;

    [Test]
    procedure TestSpreadingVeryLongWordDoesNotOverflow;

    [Test]
    procedure TestFontNameWithoutSubsetPrefix;

    [Test]
    procedure TestFontSizeInPoints;

    [Test]
    procedure TestBoldFromFlagsWeightAndName;

    [Test]
    procedure TestItalicFromAngleAndName;

    [Test]
    procedure TestFontSizeFollowsTheTextRenderingMatrix;

    [Test]
    procedure TestSizesThatRoundToTheSameHundredthShareAFont;

    [Test]
    procedure TestStandardBoldFontWithoutDescriptorIsBold;

    [Test]
    procedure TestSameFontSharesIndex;

    [Test]
    procedure TestManyParagraphStarts;

    [Test]
    procedure TestParagraphStartsOnTwoParagraphs;

    [Test]
    procedure TestParagraphStartsOnSecondPage;

    [Test]
    procedure TestParagraphStartsOnInvoice;

    [Test]
    procedure TestTextIsUnchanged;
  end;

implementation

uses
  System.Math,
  Pdf4D.Api.Document,
  Pdf4D.Api.Document.Interfaces,
  Pdf4D.Common.Defines,
  Pdf4D.Tests.Corpus,
  Pdf4D.Tests.TextDocuments,
  Pdf4D.Text.Stripper;

const
  Tolerance = 0.001;
  MaxCorpusPages = 50;
  FirstDescriptorObject = 20;
  BasicDescriptor = '<< /Type /FontDescriptor /FontName /Test /Flags %s /FontBBox [0 0 1000 1000] /Ascent 800 /Descent -200 ' +
                    '/CapHeight 700 /StemV 80 /MissingWidth 500 %s >>';

{ TTrailingMarkStripper }

function TTrailingMarkStripper.HandleDirection(const Text: string): string;
begin
  Result := Text;
  if Length(Text) > 2 then
  begin
    Result := Text + '!';
  end;
end;

{ TProportionalCountsStripper }

class function TProportionalCountsStripper.CountsOf(const CharCount, PositionCount: Integer): TArray<Integer>;
begin
  Result := ProportionalCounts(CharCount, PositionCount);
end;

{ TPdfPositionStripperTests }

procedure TPdfPositionStripperTests.Setup;
begin
  FModels := TModelTestDocuments.Create;
end;

procedure TPdfPositionStripperTests.TearDown;
begin
  FreeAndNil(FPositioned);
  FModels.Free;
end;

function TPdfPositionStripperTests.NewBuilder(const Content: string): TTestPdfBuilder;
begin
  Result := TTextTestDocuments.NewBuilder(TTextTestDocuments.HelveticaF1, Content);
end;

function TPdfPositionStripperTests.NewTwoPageBuilder(const FirstContent, SecondContent: string; const Kids: string): TTestPdfBuilder;
begin
  const Resources = '/Resources << /Font << /F1 10 0 R >> >>';
  Result := TModelTestDocuments.NewBuilder(Format('<< /Type /Pages /Kids [%s] /Count 2 >>', [Kids]));
  try
    Result.AddObject(3, Format('<< /Type /Page /Parent 2 0 R /MediaBox [0 0 612 792] /Contents 4 0 R %s >>', [Resources]));
    Result.AddStreamObject(4, '', TEncoding.ASCII.GetBytes(FirstContent));
    Result.AddObject(5, Format('<< /Type /Page /Parent 2 0 R /MediaBox [0 0 612 792] /Contents 6 0 R %s >>', [Resources]));
    Result.AddStreamObject(6, '', TEncoding.ASCII.GetBytes(SecondContent));
    Result.AddObject(10, TTextTestDocuments.HelveticaF1);
  except
    Result.Free;
    raise;
  end;
end;

function TPdfPositionStripperTests.NewLigatureBuilder(const Content, Mappings: string): TTestPdfBuilder;
begin
  const CMap = 'begincmap 1 begincodespacerange <00> <FF> endcodespacerange ' + Format('%s endcmap', [Mappings]);
  Result := TTextTestDocuments.NewBuilder('<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica /ToUnicode 20 0 R >>', Content);
  try
    Result.AddStreamObject(20, '', TEncoding.ASCII.GetBytes(CMap));
  except
    Result.Free;
    raise;
  end;
end;

procedure TPdfPositionStripperTests.CheckCorpusFile(const RelativePath: string);
begin
  var Options := TPdfLoadOptions.Default;
  Options.Password := TCorpus.PasswordFor(RelativePath);
  var Document: IPdfDocument := nil;
  try
    Document := TPdfDocument.Load(TCorpus.PdfPath(RelativePath), Options);
  except
    on EPdfException do
    begin
      Exit;
    end;
  end;

  const Model = (Document as TPdfDocument).ModelDocument;
  const LastPage = Min(Document.PageCount, MaxCorpusPages);
  var Expected: string;
  const TextStripper = TPdfTextStripper.Create;
  try
    TextStripper.SortByPosition := True;
    TextStripper.StartPage := 1;
    TextStripper.EndPage := LastPage;
    try
      Expected := TextStripper.GetText(Model);
    except
      on EPdfException do
      begin
        Exit;
      end;
    end;
  finally
    TextStripper.Free;
  end;

  const PositionStripper = TPdfPositionStripper.Create;
  try
    PositionStripper.SortByPosition := True;
    PositionStripper.StartPage := 1;
    PositionStripper.EndPage := LastPage;
    const Positioned = PositionStripper.Extract(Model);
    try
      Assert.AreEqual(Expected, Positioned.Text, RelativePath + ': the text changed');

      var Previous := 0;
      for var Start in Positioned.ParagraphStarts do
      begin
        Assert.IsTrue((Start > Previous) and (Start <= Length(Positioned.Text)), Format('%s: paragraph start %d after %d', [RelativePath, Start, Previous]));
        Previous := Start;
      end;
      for var Glyph in Positioned.Glyphs do
      begin
        Assert.IsTrue((Glyph.FontIndex >= -1) and (Glyph.FontIndex < Length(Positioned.Fonts)), RelativePath + ': font index out of range');
      end;
    finally
      Positioned.Free;
    end;
  finally
    PositionStripper.Free;
  end;
end;

function TPdfPositionStripperTests.NewDescribedFontsBuilder(const Fonts: TArray<string>; const Content: string): TTestPdfBuilder;
begin
  var Bodies: TArray<string> := [];
  for var Index := 0 to High(Fonts) do
  begin
    const Parts = Fonts[Index].Split(['|']);
    Bodies := Bodies + [Format('<< /Type /Font /Subtype /Type1 /BaseFont /%s /FontDescriptor %d 0 R >>', [Parts[0], FirstDescriptorObject + Index])];
  end;

  Result := TTextTestDocuments.NewBuilder(string.Join(TTextTestDocuments.Separator, Bodies), Content);
  try
    for var Index := 0 to High(Fonts) do
    begin
      const Parts = Fonts[Index].Split(['|']);
      Result.AddObject(FirstDescriptorObject + Index, Format(BasicDescriptor, [Parts[1], Parts[2]]));
    end;
  except
    Result.Free;
    raise;
  end;
end;

function TPdfPositionStripperTests.FontIndexOf(const Character: Char): Integer;
begin
  Result := FPositioned.Glyphs[FPositioned.GlyphOfChar(FPositioned.Text.IndexOf(Character))].FontIndex;
end;

function TPdfPositionStripperTests.FontOf(const Character: Char): TPdfGlyphFont;
begin
  const Glyph = FPositioned.GlyphOfChar(FPositioned.Text.IndexOf(Character));
  Assert.IsTrue(Glyph >= 0, Format('%s has a glyph', [Character]));
  const FontIndex = FPositioned.Glyphs[Glyph].FontIndex;
  Assert.IsTrue(FontIndex >= 0, Format('%s has a font', [Character]));
  Result := FPositioned.Fonts[FontIndex];
end;

procedure TPdfPositionStripperTests.ExtractBoth(const Builder: TTestPdfBuilder; const SortByPosition: Boolean; out Expected, Actual: string);
begin
  try
    const Document = FModels.Open(Builder);

    const TextStripper = TPdfTextStripper.Create;
    try
      TextStripper.SortByPosition := SortByPosition;
      Expected := TextStripper.GetText(Document);
    finally
      TextStripper.Free;
    end;

    const PositionStripper = TPdfPositionStripper.Create;
    try
      PositionStripper.SortByPosition := SortByPosition;
      const Positioned = PositionStripper.Extract(Document);
      try
        Actual := Positioned.Text;
      finally
        Positioned.Free;
      end;
    finally
      PositionStripper.Free;
    end;
  finally
    Builder.Free;
  end;
end;

procedure TPdfPositionStripperTests.Extract(const Builder: TTestPdfBuilder; const SortByPosition: Boolean);
begin
  FreeAndNil(FPositioned);
  try
    const Stripper = TPdfPositionStripper.Create;
    try
      Stripper.SortByPosition := SortByPosition;
      FPositioned := Stripper.Extract(FModels.Open(Builder));
    finally
      Stripper.Free;
    end;
  finally
    Builder.Free;
  end;
end;

procedure TPdfPositionStripperTests.Extract(const Stripper: TPdfPositionStripper; const Document: TPDDocument);
begin
  FreeAndNil(FPositioned);
  FPositioned := Stripper.Extract(Document);
end;

procedure TPdfPositionStripperTests.TestTextEqualsExtractText;
begin
  var Expected: string;
  var Actual: string;

  ExtractBoth(NewBuilder(OneLine), False, Expected, Actual);
  Assert.AreEqual(Expected, Actual, 'one line');

  ExtractBoth(NewTwoPageBuilder(TwoParagraphs, TwoParagraphs), False, Expected, Actual);
  Assert.AreEqual(Expected, Actual, 'two pages with two paragraphs');

  ExtractBoth(NewBuilder('BT /F1 12 Tf 300 700 Td (Zeta) Tj ET BT /F1 12 Tf 100 700 Td (Alpha) Tj 0 -30 Td (Beta) Tj ET'), True, Expected, Actual);
  Assert.AreEqual(Expected, Actual, 'sorted');
end;

procedure TPdfPositionStripperTests.TestSeparatorsHaveNoGlyph;
begin
  Extract(NewBuilder(OneLine));

  const SpaceIndex = FPositioned.Text.IndexOf(' ');

  Assert.AreEqual<Integer>(7, SpaceIndex);
  Assert.AreEqual<Integer>(-1, FPositioned.GlyphOfChar(SpaceIndex));
  for var Index := 0 to SpaceIndex - 1 do
  begin
    Assert.IsTrue(FPositioned.GlyphOfChar(Index) >= 0, Format('character %d has a glyph', [Index]));
  end;
  for var Index := SpaceIndex + 1 to SpaceIndex + 9 do
  begin
    Assert.IsTrue(FPositioned.GlyphOfChar(Index) >= 0, Format('character %d has a glyph', [Index]));
  end;
end;

procedure TPdfPositionStripperTests.TestLigatureMapsTwoCharsToOneGlyph;
begin
  Extract(NewLigatureBuilder('BT /F1 12 Tf 100 700 Td (AB) Tj ET', '2 beginbfchar <41> <FB01> <42> <0042> endbfchar'));

  Assert.IsTrue(FPositioned.Text.StartsWith('fiB'), 'the text starts with fiB');
  Assert.IsTrue(FPositioned.GlyphOfChar(0) >= 0);
  Assert.AreEqual<Integer>(FPositioned.GlyphOfChar(0), FPositioned.GlyphOfChar(1));
  Assert.AreNotEqual<Integer>(FPositioned.GlyphOfChar(1), FPositioned.GlyphOfChar(2));
end;

procedure TPdfPositionStripperTests.TestSortedOutputMapsToRightGlyph;
begin
  Extract(NewBuilder('BT /F1 12 Tf 300 700 Td (Zeta) Tj ET BT /F1 12 Tf 100 700 Td (Alpha) Tj ET'), True);

  Assert.IsTrue(FPositioned.Text.StartsWith('Alpha'), 'the sorted text starts with Alpha');
  const FirstGlyph = FPositioned.Glyphs[FPositioned.GlyphOfChar(0)];
  Assert.AreEqual(Double(100), Double(FirstGlyph.Quad.P1.X), Tolerance);
  for var Glyph in FPositioned.Glyphs do
  begin
    Assert.IsTrue(Glyph.Quad.P1.X >= FirstGlyph.Quad.P1.X - Tolerance, 'no glyph lies left of the first one');
  end;
end;

procedure TPdfPositionStripperTests.TestAllahLigatureTakesTheCharactersOfItsGlyph;
begin
  Extract(NewLigatureBuilder('BT /F1 12 Tf 100 700 Td (AB) Tj ET', '2 beginbfchar <41> <0627> <42> <FDF2> endbfchar'));

  Assert.IsTrue(FPositioned.Text.StartsWith(#$0627#$0644#$0644#$0647), 'the Allah ligature is written as lam lam heh after the alef');
  const AlefGlyph = FPositioned.GlyphOfChar(0);
  const LigatureGlyph = FPositioned.GlyphOfChar(1);
  Assert.IsTrue(AlefGlyph >= 0);
  Assert.AreNotEqual<Integer>(AlefGlyph, LigatureGlyph);
  Assert.AreEqual<Integer>(LigatureGlyph, FPositioned.GlyphOfChar(2));
  Assert.AreEqual<Integer>(LigatureGlyph, FPositioned.GlyphOfChar(3));
  Assert.IsFalse(FModels.HasLogLine('spread evenly'), 'the characters were attributed exactly');
end;

procedure TPdfPositionStripperTests.TestWordThatDoesNotAddUpIsSpreadOverItsGlyphsAndLogged;
begin
  const Builder = NewBuilder('BT /F1 12 Tf 100 700 Td (A) Tj (B) Tj (C) Tj ET');
  try
    const Stripper = TTrailingMarkStripper.Create;
    try
      FPositioned := Stripper.Extract(FModels.Open(Builder));
    finally
      Stripper.Free;
    end;
  finally
    Builder.Free;
  end;

  Assert.IsTrue(FPositioned.Text.StartsWith('ABC!'));
  const FirstGlyph = FPositioned.GlyphOfChar(0);
  const SecondGlyph = FPositioned.GlyphOfChar(2);
  const ThirdGlyph = FPositioned.GlyphOfChar(3);
  Assert.IsTrue(FirstGlyph >= 0);
  Assert.AreNotEqual<Integer>(FirstGlyph, SecondGlyph);
  Assert.AreNotEqual<Integer>(SecondGlyph, ThirdGlyph);
  Assert.AreEqual<Integer>(FirstGlyph, FPositioned.GlyphOfChar(1));
  Assert.IsTrue(FModels.HasLogLine('spread evenly'), 'the debug line is logged');
end;

procedure TPdfPositionStripperTests.TestGlyphWithoutQuadGivesMinusOneAndKeepsText;
begin
  const Content = 'BT /F1 12 Tf 100 700 Td (A) Tj 0 0 0 0 150 700 Tm (B) Tj ET';
  var Expected: string;
  var Actual: string;
  ExtractBoth(NewBuilder(Content), False, Expected, Actual);
  Assert.AreEqual(Expected, Actual, 'the text does not change');

  Extract(NewBuilder(Content));

  const BIndex = FPositioned.Text.IndexOf('B');
  Assert.IsTrue(BIndex > 0, 'the text has the B');
  Assert.IsTrue(FPositioned.GlyphOfChar(0) >= 0);
  Assert.AreEqual<Integer>(-1, FPositioned.GlyphOfChar(BIndex));
end;

procedure TPdfPositionStripperTests.TestLocateActualTextHighlightsAllGlyphsOfTheSequence;
begin
  Extract(NewBuilder('BT /F1 12 Tf 100 700 Td /Span <</ActualText (XY)>> BDC (AB) Tj EMC ET'));

  Assert.IsTrue(FPositioned.Text.StartsWith('XY'), 'the text is the actual text');
  const Runs = FPositioned.Locate(2, 1);

  Assert.AreEqual<Integer>(1, Length(Runs));
  Assert.AreEqual('Y', Runs[0].Text);
  Assert.AreEqual<Integer>(1, Length(Runs[0].Quads));
  Assert.AreEqual(Double(100), Double(Runs[0].Quads[0].P1.X), Tolerance);
  Assert.AreEqual(Double(116.008), Double(Runs[0].Quads[0].P2.X), Tolerance);
end;

procedure TPdfPositionStripperTests.TestLocateSingleWord;
begin
  Extract(NewBuilder(OneLine));

  const Runs = FPositioned.Locate(Pos('2024-0815', FPositioned.Text), 9);

  Assert.AreEqual<Integer>(1, Length(Runs));
  Assert.AreEqual<Integer>(0, Runs[0].PageIndex);
  Assert.AreEqual('2024-0815', Runs[0].Text);
  Assert.AreEqual<Integer>(1, Length(Runs[0].Quads));
  Assert.AreEqual(Double(144.016), Double(Runs[0].Quads[0].P1.X), Tolerance);
end;

procedure TPdfPositionStripperTests.TestLocateAcrossLinesGivesQuadPerLine;
begin
  Extract(NewBuilder(TwoLines));

  const Start = Pos('one', FPositioned.Text);
  const Finish = Pos('Line two', FPositioned.Text) + Length('Line two');

  const Runs = FPositioned.Locate(Start, Finish - Start);

  Assert.AreEqual<Integer>(1, Length(Runs));
  Assert.AreEqual<Integer>(2, Length(Runs[0].Quads));
  Assert.IsTrue(Runs[0].Quads[1].P1.Y < Runs[0].Quads[0].P1.Y, 'the second line lies below the first');
end;

procedure TPdfPositionStripperTests.TestLocateAcrossPagesGivesFragmentPerPage;
begin
  Extract(NewTwoPageBuilder('BT /F1 12 Tf 100 700 Td (First page) Tj ET', 'BT /F1 12 Tf 100 700 Td (Second page) Tj ET'));

  const Start = Pos('page', FPositioned.Text);
  const Finish = Pos('Second', FPositioned.Text) + Length('Second');

  const Runs = FPositioned.Locate(Start, Finish - Start);

  Assert.AreEqual<Integer>(2, Length(Runs));
  Assert.AreEqual<Integer>(0, Runs[0].PageIndex);
  Assert.AreEqual('page', Runs[0].Text);
  Assert.AreEqual<Integer>(1, Runs[1].PageIndex);
  Assert.AreEqual('Second', Runs[1].Text);
end;

procedure TPdfPositionStripperTests.TestLocateOnlySeparatorsIsEmpty;
begin
  Extract(NewBuilder(TwoLines));

  const Start = Pos('one', FPositioned.Text) + Length('one');

  const Runs = FPositioned.Locate(Start, 1);

  Assert.AreEqual<Integer>(0, Length(Runs));
end;

procedure TPdfPositionStripperTests.TestLocateOutOfRangeRaises;
begin
  Extract(NewBuilder(OneLine));

  Assert.WillRaise(
    procedure
    begin
      FPositioned.Locate(0, 1);
    end,
    EArgumentOutOfRangeException);
  Assert.WillRaise(
    procedure
    begin
      FPositioned.Locate(1, -1);
    end,
    EArgumentOutOfRangeException);
  Assert.WillRaise(
    procedure
    begin
      FPositioned.Locate(Length(FPositioned.Text), 2);
    end,
    EArgumentOutOfRangeException);
end;

procedure TPdfPositionStripperTests.TestPageReferencedTwiceGivesPageIndexOfEachOccurrence;
begin
  Extract(NewTwoPageBuilder('BT /F1 12 Tf 100 700 Td (Same page) Tj ET', 'BT /F1 12 Tf 100 700 Td (Unused) Tj ET', '3 0 R 3 0 R'));

  Assert.AreEqual<Integer>(2, Length(FPositioned.Text.Split(['Same page'], TStringSplitOptions.None)) - 1, 'the page is read twice');
  Assert.AreEqual<Integer>(0, FPositioned.Glyphs[0].PageIndex);
  Assert.AreEqual<Integer>(1, FPositioned.Glyphs[High(FPositioned.Glyphs)].PageIndex);
end;

procedure TPdfPositionStripperTests.TestFontNameWithoutSubsetPrefix;
begin
  Extract(NewDescribedFontsBuilder(['ABCDEF+Foo-Regular|32|', 'Plain|32|', 'abcdef+Lower|32|', 'ABCDE+Short|32|'],
                                   'BT /F1 12 Tf 100 700 Td (A) Tj /F2 12 Tf (B) Tj /F3 12 Tf (C) Tj /F4 12 Tf (D) Tj ET'));

  Assert.AreEqual('Foo-Regular', FontOf('A').Name, 'the subset prefix is removed');
  Assert.AreEqual('Plain', FontOf('B').Name, 'a name without prefix stays');
  Assert.AreEqual('abcdef+Lower', FontOf('C').Name, 'a lower case prefix is no subset prefix');
  Assert.AreEqual('ABCDE+Short', FontOf('D').Name, 'a prefix of five letters is no subset prefix');
end;

procedure TPdfPositionStripperTests.TestFontSizeInPoints;
begin
  Extract(NewBuilder('BT /F1 12 Tf 100 700 Td (A) Tj ET BT /F1 1 Tf 10 0 0 10 100 600 Tm (B) Tj ET'), True);

  Assert.AreEqual(Double(12), Double(FontOf('A').Size), Tolerance, 'Tf size');
  Assert.AreEqual(Double(10), Double(FontOf('B').Size), Tolerance, 'size of 1 in a matrix that scales by 10');
  Assert.AreEqual('Helvetica', FontOf('A').Name);
end;

// The size is the vertical scale of the text rendering matrix, in points: font size, text matrix and CTM, but not the horizontal scaling
procedure TPdfPositionStripperTests.TestFontSizeFollowsTheTextRenderingMatrix;
begin
  Extract(NewBuilder('BT /F1 10.5 Tf 100 700 Td (A) Tj ET ' +
                     'q 0.5 0 0 0.5 0 0 cm BT /F1 24 Tf 100 600 Td (B) Tj ET Q ' +
                     'BT /F1 12 Tf 50 Tz 100 500 Td (C) Tj ET ' +
                     'BT /F1 1 Tf 0 12 -12 0 100 400 Tm (D) Tj ET'), True);

  Assert.AreEqual(Double(10.5), Double(FontOf('A').Size), Tolerance, 'a fractional size');
  Assert.AreEqual(Double(12), Double(FontOf('B').Size), Tolerance, 'a size of 24 under a CTM that halves it');
  Assert.AreEqual(Double(12), Double(FontOf('C').Size), Tolerance, 'the horizontal scaling does not change the size');
  Assert.AreEqual(Double(12), Double(FontOf('D').Size), Tolerance, 'rotated text has its size');
end;

procedure TPdfPositionStripperTests.TestSizesThatRoundToTheSameHundredthShareAFont;
begin
  Extract(NewBuilder('BT /F1 10.001 Tf 100 700 Td (A) Tj /F1 10.004 Tf (B) Tj /F1 10.02 Tf (C) Tj ET'));

  Assert.AreEqual<Integer>(2, Length(FPositioned.Fonts), 'the sizes are compared to 0.01 pt');
  Assert.AreEqual<Integer>(FontIndexOf('A'), FontIndexOf('B'));
  Assert.AreNotEqual<Integer>(FontIndexOf('A'), FontIndexOf('C'));
  Assert.AreEqual(Double(10), Double(FontOf('A').Size), 0.0001, 'the size is the rounded one');
end;

procedure TPdfPositionStripperTests.TestStandardBoldFontWithoutDescriptorIsBold;
begin
  Extract(TTextTestDocuments.NewBuilder('<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica-Bold >>' + TTextTestDocuments.Separator +
                                        '<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica-Oblique >>',
                                        'BT /F1 12 Tf 100 700 Td (A) Tj /F2 12 Tf (B) Tj ET'));

  Assert.IsTrue(FontOf('A').Bold, 'Helvetica-Bold: the name decides without a descriptor that answers');
  Assert.IsTrue(FontOf('B').Italic, 'Helvetica-Oblique');
  Assert.IsFalse(FontOf('B').Bold);
end;

procedure TPdfPositionStripperTests.TestBoldFromFlagsWeightAndName;
begin
  // 262176 is Flags 32 (nonsymbolic) plus ForceBold (bit 19)
  Extract(NewDescribedFontsBuilder(['Regular|32|/FontWeight 400', 'Forced|262176|', 'Weighty|32|/FontWeight 700', 'Named-Bold|32|', 'Dark-Black|32|',
                                    'Thick-Heavy|32|', 'Named-BOLD|32|', 'Arial-BoldMT|32|', 'Light-Bold|32|/FontWeight 300',
                                    'Weighty-Bold|32|/FontWeight 700'],
                                   'BT /F1 12 Tf 100 700 Td (A) Tj /F2 12 Tf (B) Tj /F3 12 Tf (C) Tj /F4 12 Tf (D) Tj /F5 12 Tf (E) Tj /F6 12 Tf (F) Tj ' +
                                   '/F7 12 Tf (G) Tj /F8 12 Tf (H) Tj /F9 12 Tf (I) Tj /F10 12 Tf (J) Tj ET'));

  Assert.IsFalse(FontOf('A').Bold, 'weight 400 is not bold');
  Assert.IsTrue(FontOf('B').Bold, 'ForceBold flag');
  Assert.IsTrue(FontOf('C').Bold, 'FontWeight 700');
  Assert.IsTrue(FontOf('D').Bold, 'name Bold');
  Assert.IsTrue(FontOf('E').Bold, 'name Black');
  Assert.IsTrue(FontOf('F').Bold, 'name Heavy');
  Assert.IsTrue(FontOf('G').Bold, 'name in other case');
  Assert.IsTrue(FontOf('H').Bold, 'Arial-BoldMT has no weight and no ForceBold: the name decides');
  Assert.IsFalse(FontOf('I').Bold, 'a weight of 300 in the descriptor wins over the name');
  Assert.IsTrue(FontOf('J').Bold, 'a weight of 700 and the name agree');
  for var Character in 'ABCDEFGHIJ' do
  begin
    Assert.IsFalse(FontOf(Character).Italic, Format('%s is not italic', [Character]));
  end;
end;

procedure TPdfPositionStripperTests.TestItalicFromAngleAndName;
begin
  // 96 is Flags 32 (nonsymbolic) plus Italic (bit 7)
  Extract(NewDescribedFontsBuilder(['Upright|32|/ItalicAngle 0', 'Flagged|96|/ItalicAngle 0', 'Slanted|32|/ItalicAngle -12', 'Named-Italic|32|',
                                    'Named-Oblique|32|'],
                                   'BT /F1 12 Tf 100 700 Td (A) Tj /F2 12 Tf (B) Tj /F3 12 Tf (C) Tj /F4 12 Tf (D) Tj /F5 12 Tf (E) Tj ET'));

  Assert.IsFalse(FontOf('A').Italic, 'upright');
  Assert.IsTrue(FontOf('B').Italic, 'Italic flag');
  Assert.IsTrue(FontOf('C').Italic, 'ItalicAngle -12');
  Assert.IsTrue(FontOf('D').Italic, 'name Italic');
  Assert.IsTrue(FontOf('E').Italic, 'name Oblique');
  for var Character in 'ABCDE' do
  begin
    Assert.IsFalse(FontOf(Character).Bold, Format('%s is not bold', [Character]));
  end;
end;

procedure TPdfPositionStripperTests.TestSameFontSharesIndex;
begin
  Extract(NewBuilder('BT /F1 12 Tf 100 700 Td (A) Tj (B) Tj /F1 10 Tf (C) Tj /F1 12 Tf (D) Tj ET'));

  Assert.AreEqual<Integer>(2, Length(FPositioned.Fonts), 'two distinct fonts: the same typeface in two sizes');
  Assert.AreEqual(Double(12), Double(FPositioned.Fonts[0].Size), Tolerance, 'in order of first use');
  Assert.AreEqual(Double(10), Double(FPositioned.Fonts[1].Size), Tolerance);

  Assert.AreEqual<Integer>(0, FontIndexOf('A'));
  Assert.AreEqual<Integer>(0, FontIndexOf('B'));
  Assert.AreEqual<Integer>(1, FontIndexOf('C'));
  Assert.AreEqual<Integer>(0, FontIndexOf('D'));
end;

// A paragraph per line: every line is 60 points below the one before it; the pages are 792 high, so 12 lines per page
procedure TPdfPositionStripperTests.TestManyParagraphStarts;
begin
  const LinesPerPage = 12;
  var Content := 'BT /F1 12 Tf 100 750 Td ';
  for var Line := 0 to LinesPerPage - 1 do
  begin
    Content := Content + Format('(P%d) Tj 0 -60 Td ', [Line]);
  end;
  Content := Content + 'ET';
  Extract(NewTwoPageBuilder(Content, Content));

  const Starts = FPositioned.ParagraphStarts;
  Assert.AreEqual<Integer>(2 * LinesPerPage, Length(Starts), 'a paragraph per line');
  for var Index := 0 to High(Starts) do
  begin
    Assert.IsTrue((Starts[Index] >= 1) and (Starts[Index] <= Length(FPositioned.Text)), Format('start %d is inside the text', [Index]));
    Assert.IsTrue((Index = 0) or (Starts[Index] > Starts[Index - 1]), Format('start %d is after start %d', [Index, Index - 1]));
  end;
end;

procedure TPdfPositionStripperTests.TestParagraphStartsOnTwoParagraphs;
begin
  Extract(NewBuilder(TwoParagraphs));

  Assert.AreEqual<Integer>(2, Length(FPositioned.ParagraphStarts), 'a gap of 60 points starts a paragraph');
  Assert.AreEqual<Integer>(1, FPositioned.ParagraphStarts[0]);
  Assert.AreEqual<Integer>(Pos('Para two', FPositioned.Text), FPositioned.ParagraphStarts[1]);
end;

procedure TPdfPositionStripperTests.TestParagraphStartsOnSecondPage;
begin
  Extract(NewTwoPageBuilder('BT /F1 12 Tf 100 700 Td (First page) Tj ET', 'BT /F1 12 Tf 100 700 Td (Second page) Tj ET'));

  Assert.AreEqual<Integer>(2, Length(FPositioned.ParagraphStarts), 'every page starts a paragraph');
  Assert.AreEqual<Integer>(1, FPositioned.ParagraphStarts[0]);
  Assert.AreEqual<Integer>(Pos('Second page', FPositioned.Text), FPositioned.ParagraphStarts[1]);
end;

// The expected paragraph starts were read from the sorted text of the Edge invoice (ExtractText with SortByPosition on), which is
// the order of the position stripper. The sorting joins the two columns of the header, so the text starts with
// 'INVOICE Invoice number ...'. A paragraph starts where the paragraph heuristic of the stripper fires: the first line of the page, the
// address of the seller, the address of the customer, the header of the table, every row of the table, the totals, the payment line and
// the terms. The other lines (such as the invoice date) continue the paragraph before them. The heuristic is that of PDFBox and the list
// was read from the output, so this test pins what Pdf4D finds today; it is not derived from the PDFBox rules.
procedure TPdfPositionStripperTests.TestParagraphStartsOnInvoice;
begin
  const Beginnings: TArray<string> = ['INVOICE Invoice number', 'Quillon Harbor Trading Ltd Due date', 'Bill to', 'Item Description Qty', 'A-100 Cedar',
                                      'A-205 Copper', 'B-310 Garden', 'B-415 Pruning', 'C-020 Seed', 'S-001 Freight', 'Subtotal', 'VAT 21%',
                                      'Total due (EUR)', 'Please pay within', 'This invoice is entirely'];

  const Document = TPdfDocument.Load(TCorpus.PdfPath('generated/invoices/edge-print.pdf'), TPdfLoadOptions.Default);
  const Stripper = TPdfPositionStripper.Create;
  try
    Stripper.SortByPosition := True;
    Extract(Stripper, (Document as TPdfDocument).ModelDocument);
  finally
    Stripper.Free;
  end;

  Assert.AreEqual<Integer>(Length(Beginnings), Length(FPositioned.ParagraphStarts), 'the number of paragraphs');
  for var Index := 0 to High(Beginnings) do
  begin
    Assert.AreEqual<Integer>(Pos(Beginnings[Index], FPositioned.Text), FPositioned.ParagraphStarts[Index], Beginnings[Index]);
  end;
  Assert.AreEqual<Integer>(1, FPositioned.ParagraphStarts[0], 'the first character starts the first paragraph');
end;

procedure TPdfPositionStripperTests.TestTextIsUnchanged;
begin
  for var RelativePath in TCorpus.Files do
  begin
    CheckCorpusFile(RelativePath);
  end;
end;

procedure TPdfPositionStripperTests.TestSpreadingVeryLongWordDoesNotOverflow;
begin
  const Count = 70000;

  const Counts = TProportionalCountsStripper.CountsOf(Count, Count);

  Assert.AreEqual<Integer>(Count, Length(Counts));
  for var Index := 0 to High(Counts) do
  begin
    if Counts[Index] <> 1 then
    begin
      Assert.Fail(Format('position %d got %d characters', [Index, Counts[Index]]));
    end;
  end;
end;

end.
