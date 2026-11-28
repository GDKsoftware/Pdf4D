// Copyright 2026 GDK Software
// Licensed under the Apache License, Version 2.0; see the LICENSE file.
unit Pdf4D.Extract.Content.Text.Tests;

{$EXCESSPRECISION OFF}

interface

uses
  System.Classes,
  System.SysUtils,
  System.Generics.Collections,
  DUnitX.TestFramework,
  Pdf4D.Api.Document.Interfaces,
  Pdf4D.Extract.Content.Interfaces,
  Pdf4D.Tests.PdfBuilder;

type
  [TestFixture]
  TPdfContentTextTests = class
  private
    const Tolerance = 0.01;
    const RotatedFile = 'generated/extract/text-rotated.pdf';
    const Lines = 'BT /F1 12 Tf 20 180 Td (First line of text) Tj 0 -14 Td (second line here: more) Tj 0 -14 Td (third) Tj ET ' +
                  'BT /F1 12 Tf 60 90 Td (A new paragraph) Tj 0 -14 Td (and its second line) Tj ET';

  private
    // The streams of the built documents; a document reads its stream until it is released
    FStreams: TObjectList<TStream>;
    FDocument: IPdfDocument;

    function BuiltDocument(const Content: string): IPdfDocument;
    function ReaderOf(const Document: IPdfDocument; const Detail: TPdfTextDetail): IPdfContentReader;
    function PageOf(const Document: IPdfDocument; const Detail: TPdfTextDetail; const Index: Integer = 0): TPdfPageContent;
    class function WordsOf(const Page: TPdfPageContent): TArray<TPdfContentWord>; static;
    class function LinesOf(const Page: TPdfPageContent): TArray<TPdfContentLine>; static;
    class function SegmentsOf(const Page: TPdfPageContent): TArray<TPdfContentSegment>; static;

  public
    [Setup]
    procedure Setup;

    [TearDown]
    procedure TearDown;

    [Test]
    procedure TestNestingIsComplete;

    [Test]
    procedure TestWordsAndLinesEqualTextLayout;

    [Test]
    procedure TestBlocksFollowParagraphStarts;

    [Test]
    procedure TestDetailLevels;

    [Test]
    procedure TestFontIndexOfWords;

    [Test]
    procedure TestQuadsOnlyWhenAsked;

    // The words LL, LR, UR and UL are at the corners of the CropBox; the word at the upper left of the shown page has the smallest Left + Top
    [Test]
    [TestCase('0', '0,UL')]
    [TestCase('90', '1,LL')]
    [TestCase('180', '2,LR')]
    [TestCase('270', '3,UR')]
    [TestCase('negative CropBox', '4,UL')]
    procedure TestRotatedPageWordBoxes(const PageIndex: Integer; const ExpectedFirstWord: string);

    [Test]
    procedure TestEmptyPageGivesEmptyContent;
  end;

implementation

uses
  System.Types,
  Pdf4D.Api.Document,
  Pdf4D.Common.Defines,
  Pdf4D.Extract.Content,
  Pdf4D.Tests.Corpus;

const
  Helvetica = '<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>';
  HelveticaBold = '<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica-Bold >>';

procedure TPdfContentTextTests.Setup;
begin
  FStreams := TObjectList<TStream>.Create;
end;

procedure TPdfContentTextTests.TearDown;
begin
  FDocument := nil;
  FStreams.Free;
end;

function TPdfContentTextTests.BuiltDocument(const Content: string): IPdfDocument;
begin
  const Builder = TTestPdfBuilder.Create;
  try
    Builder.AddObject(1, '<< /Type /Catalog /Pages 2 0 R >>');
    Builder.AddObject(2, '<< /Type /Pages /Kids [3 0 R] /Count 1 >>');
    Builder.AddObject(3, Format('<< /Type /Page /Parent 2 0 R /MediaBox [0 0 300 200] /Resources << /Font << /F1 %s /F2 %s >> >> /Contents 4 0 R >>',
                                [Helvetica, HelveticaBold]));
    Builder.AddStreamObject(4, '', TEncoding.ASCII.GetBytes(Content));
    Builder.SetRoot(1);

    const Stream = TBytesStream.Create(Builder.Build(TXrefStyle.Table));
    FStreams.Add(Stream);
    FDocument := TPdfDocument.Load(Stream, TPdfLoadOptions.Default);
    Result := FDocument;
  finally
    Builder.Free;
  end;
end;

function TPdfContentTextTests.ReaderOf(const Document: IPdfDocument; const Detail: TPdfTextDetail): IPdfContentReader;
begin
  var Options := TPdfContentOptions.Default;
  Options.TextDetail := Detail;
  Result := TPdfContent.Open(Document, Options);
end;

function TPdfContentTextTests.PageOf(const Document: IPdfDocument; const Detail: TPdfTextDetail; const Index: Integer): TPdfPageContent;
begin
  Result := ReaderOf(Document, Detail).ReadPage(Index);
end;

class function TPdfContentTextTests.LinesOf(const Page: TPdfPageContent): TArray<TPdfContentLine>;
begin
  Result := nil;
  for var Block in Page.Blocks do
  begin
    Result := Result + Block.Lines;
  end;
end;

class function TPdfContentTextTests.SegmentsOf(const Page: TPdfPageContent): TArray<TPdfContentSegment>;
begin
  Result := nil;
  for var Line in LinesOf(Page) do
  begin
    Result := Result + Line.Segments;
  end;
end;

class function TPdfContentTextTests.WordsOf(const Page: TPdfPageContent): TArray<TPdfContentWord>;
begin
  Result := nil;
  for var Segment in SegmentsOf(Page) do
  begin
    Result := Result + Segment.Words;
  end;
end;

procedure TPdfContentTextTests.TestNestingIsComplete;
begin
  const Document = BuiltDocument(Lines);
  const Layout = Document.Page(0).TextLayout;
  const Page = PageOf(Document, TPdfTextDetail.Words);
  try
    const Words = WordsOf(Page);
    Assert.IsTrue(Length(Layout.Words) > 5, 'the text has words');
    Assert.AreEqual(Integer(Length(Layout.Words)), Integer(Length(Words)), 'every layout word appears exactly once');
    for var Position := 0 to High(Words) do
    begin
      Assert.AreEqual(Layout.Words[Position].Text, Words[Position].Text, Format('word %d', [Position]));
    end;

    Assert.AreEqual(Integer(Length(Layout.Segments)), Integer(Length(SegmentsOf(Page))), 'segments');
    Assert.AreEqual(Integer(Length(Layout.Lines)), Integer(Length(LinesOf(Page))), 'lines');

    for var Line in LinesOf(Page) do
    begin
      Assert.IsTrue(Length(Line.Segments) > 0, 'a line has segments');
      for var Segment in Line.Segments do
      begin
        Assert.IsTrue(Length(Segment.Words) > 0, 'a segment has words');
        for var Word in Segment.Words do
        begin
          Assert.IsTrue(Word.Box.Left >= Segment.Box.Left - Tolerance, 'word inside segment (left)');
          Assert.IsTrue(Word.Box.Right <= Segment.Box.Right + Tolerance, 'word inside segment (right)');
          Assert.IsTrue(Word.Box.Top >= Segment.Box.Top - Tolerance, 'word inside segment (top)');
          Assert.IsTrue(Word.Box.Bottom <= Segment.Box.Bottom + Tolerance, 'word inside segment (bottom)');
        end;
        Assert.IsTrue(Segment.Box.Left >= Line.Box.Left - Tolerance, 'segment inside line');
        Assert.IsTrue(Segment.Box.Right <= Line.Box.Right + Tolerance, 'segment inside line');
      end;
    end;
  finally
    Page.Free;
  end;
end;

procedure TPdfContentTextTests.TestWordsAndLinesEqualTextLayout;
begin
  const Document = BuiltDocument(Lines);
  const Layout = Document.Page(0).TextLayout;
  const Page = PageOf(Document, TPdfTextDetail.Words);
  try
    Assert.AreEqual(Layout.Text, Page.Text, 'page text');

    const Words = WordsOf(Page);
    for var Position := 0 to High(Layout.Words) do
    begin
      Assert.AreEqual(Layout.Words[Position].Text, Words[Position].Text, Format('word %d', [Position]));
    end;

    const PageLines = LinesOf(Page);
    for var Position := 0 to High(Layout.Lines) do
    begin
      Assert.AreEqual(Layout.Lines[Position].Text, PageLines[Position].Text, Format('line %d', [Position]));
    end;

    const PageSegments = SegmentsOf(Page);
    for var Position := 0 to High(Layout.Segments) do
    begin
      Assert.AreEqual(Layout.Segments[Position].Text, PageSegments[Position].Text, Format('segment %d', [Position]));
    end;
  finally
    Page.Free;
  end;
end;

procedure TPdfContentTextTests.TestBlocksFollowParagraphStarts;
begin
  const Document = BuiltDocument(Lines);
  const Page = PageOf(Document, TPdfTextDetail.Words);
  try
    Assert.AreEqual(2, Integer(Length(Page.Blocks)), 'two paragraphs');
    Assert.AreEqual(3, Integer(Length(Page.Blocks[0].Lines)), 'lines of the first block');
    Assert.AreEqual(2, Integer(Length(Page.Blocks[1].Lines)), 'lines of the second block');
    Assert.IsTrue(Page.Blocks[0].Text.StartsWith('First line of text'), Page.Blocks[0].Text);
    Assert.IsTrue(Page.Blocks[1].Text.StartsWith('A new paragraph'), Page.Blocks[1].Text);
    Assert.IsTrue(Page.Blocks[0].Box.Bottom <= Page.Blocks[1].Box.Top + Tolerance, 'the blocks lie one below the other');
  finally
    Page.Free;
  end;
end;

procedure TPdfContentTextTests.TestDetailLevels;
begin
  const Document = BuiltDocument(Lines);

  const Plain = PageOf(Document, TPdfTextDetail.PlainText);
  try
    Assert.IsTrue(Plain.Text.Contains('third'), 'plain text');
    Assert.AreEqual(0, Integer(Length(Plain.Blocks)), 'PlainText has no blocks');
    Assert.AreEqual(0, Integer(Length(Plain.Fonts)), 'PlainText has no fonts');
  finally
    Plain.Free;
  end;

  const WithLines = PageOf(Document, TPdfTextDetail.Lines);
  try
    Assert.IsTrue(Length(WithLines.Blocks) > 0, 'Lines has blocks');
    Assert.IsTrue(Length(SegmentsOf(WithLines)) > 0, 'Lines has segments');
    Assert.AreEqual(0, Integer(Length(WordsOf(WithLines))), 'Lines has no words');
    Assert.AreEqual(Plain.Text, WithLines.Text, 'the same page text');
    Assert.IsTrue(SegmentsOf(WithLines)[0].Box.Width > 0, 'a segment has a box without its words');
  finally
    WithLines.Free;
  end;

  const WithWords = PageOf(Document, TPdfTextDetail.Words);
  try
    Assert.IsTrue(Length(WordsOf(WithWords)) > 0, 'Words has words');
    Assert.AreEqual(Plain.Text, WithWords.Text, 'the same page text');
  finally
    WithWords.Free;
  end;
end;

procedure TPdfContentTextTests.TestFontIndexOfWords;
begin
  const Document = BuiltDocument('BT /F1 12 Tf 20 100 Td (Plain) Tj /F2 12 Tf ( Heavy) Tj ET');
  const Page = PageOf(Document, TPdfTextDetail.Words);
  try
    Assert.AreEqual(2, Integer(Length(Page.Fonts)), 'two distinct fonts');
    const Words = WordsOf(Page);
    Assert.AreEqual(2, Integer(Length(Words)));
    Assert.AreEqual('Helvetica', Page.Fonts[Words[0].FontIndex].Name);
    Assert.IsFalse(Page.Fonts[Words[0].FontIndex].Bold, 'plain is not bold');
    Assert.AreEqual('Helvetica-Bold', Page.Fonts[Words[1].FontIndex].Name);
    Assert.IsTrue(Page.Fonts[Words[1].FontIndex].Bold, 'heavy is bold');
  finally
    Page.Free;
  end;

  var Options := TPdfContentOptions.Default;
  Options.IncludeFonts := False;
  const WithoutFonts = TPdfContent.Open(Document, Options).ReadPage(0);
  try
    Assert.AreEqual(0, Integer(Length(WithoutFonts.Fonts)), 'no fonts when not asked');
    Assert.AreEqual(-1, WordsOf(WithoutFonts)[0].FontIndex, 'no font index when not asked');
  finally
    WithoutFonts.Free;
  end;
end;

procedure TPdfContentTextTests.TestQuadsOnlyWhenAsked;
begin
  const Document = BuiltDocument(Lines);

  const Without = PageOf(Document, TPdfTextDetail.Words);
  try
    for var Word in WordsOf(Without) do
    begin
      Assert.AreEqual(0, Integer(Length(Word.Quads)), 'no quads by default');
    end;
  finally
    Without.Free;
  end;

  var Options := TPdfContentOptions.Default;
  Options.IncludeQuads := True;
  const WithQuads = TPdfContent.Open(Document, Options).ReadPage(0);
  try
    for var Word in WordsOf(WithQuads) do
    begin
      Assert.AreEqual(1, Integer(Length(Word.Quads)), 'one quad per word');
    end;
  finally
    WithQuads.Free;
  end;
end;

procedure TPdfContentTextTests.TestRotatedPageWordBoxes(const PageIndex: Integer; const ExpectedFirstWord: string);
begin
  FDocument := TPdfDocument.Load(TCorpus.PdfPath(RotatedFile), TPdfLoadOptions.Default);
  const Page = PageOf(FDocument, TPdfTextDetail.Words, PageIndex);
  try
    const Words = WordsOf(Page);
    Assert.AreEqual(4, Integer(Length(Words)), 'four words');

    var UpperLeft := Words[0];
    for var Word in Words do
    begin
      Assert.IsTrue(Word.Box.Left >= -Tolerance, Format('%s left', [Word.Text]));
      Assert.IsTrue(Word.Box.Top >= -Tolerance, Format('%s top', [Word.Text]));
      Assert.IsTrue(Word.Box.Right <= Page.Width + Tolerance, Format('%s right', [Word.Text]));
      Assert.IsTrue(Word.Box.Bottom <= Page.Height + Tolerance, Format('%s bottom', [Word.Text]));
      if (Word.Box.Left + Word.Box.Top) < (UpperLeft.Box.Left + UpperLeft.Box.Top) then
      begin
        UpperLeft := Word;
      end;
    end;
    Assert.AreEqual(ExpectedFirstWord, UpperLeft.Text, 'the word at the upper left of the shown page');
  finally
    Page.Free;
  end;
end;

procedure TPdfContentTextTests.TestEmptyPageGivesEmptyContent;
begin
  const Page = PageOf(BuiltDocument(' '), TPdfTextDetail.Words);
  try
    Assert.AreEqual(0, Integer(Length(Page.Blocks)), 'no blocks');
    Assert.AreEqual(0, Integer(Length(Page.Fonts)), 'no fonts');
    Assert.AreEqual('', Page.Text.Trim);
  finally
    Page.Free;
  end;
end;

end.
