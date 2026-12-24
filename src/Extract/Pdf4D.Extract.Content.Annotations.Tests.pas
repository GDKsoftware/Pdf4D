// Copyright 2026 GDK Software
// Licensed under the Apache License, Version 2.0; see the LICENSE file.
unit Pdf4D.Extract.Content.Annotations.Tests;

{$EXCESSPRECISION OFF}

interface

uses
  System.Classes,
  System.SysUtils,
  System.Generics.Collections,
  DUnitX.TestFramework,
  Pdf4D.Api.Document.Interfaces,
  Pdf4D.Common.Defines,
  Pdf4D.Extract.Content.Interfaces,
  Pdf4D.Model.Field,
  Pdf4D.Tests.PdfBuilder;

type
  [TestFixture]
  [Category('Core')]
  TPdfContentAnnotationsTests = class
  private
    const Tolerance = 0.01;
    const LinksFile = 'generated/extract/links-widgets.pdf';

  private
    FReader: IPdfContentReader;
    FPages: TObjectList<TPdfPageContent>;
    FLog: TStringList;
    // The streams of the built documents; a document reads its stream until it is released
    FStreams: TObjectList<TStream>;
    FDocument: IPdfDocument;

    procedure RecordLog(const Level: TPdfLogLevel; const Message: string);
    // A document of one page (object 3, with the /Annots and /Contents 4 and a font F1) whose catalog holds CatalogExtra; the annotations
    // are the objects from 10 on
    class function PageBuilder(const PageExtra, CatalogExtra, Content, Annots: string): TTestPdfBuilder; static;
    function ReadBuilt(const Builder: TTestPdfBuilder; const Options: TPdfContentOptions): TPdfPageContent;
    function ReadPage(const PageIndex: Integer; const Options: TPdfContentOptions): TPdfPageContent;
    class function WordsOf(const Page: TPdfPageContent): TArray<string>; static;
    class function CoveredWords(const Page: TPdfPageContent; const Link: TPdfContentLink): string; static;
    procedure CheckWidget(const Widget: TPdfContentWidget; const FieldName: string; const Kind: TPdfFieldKind; const Value: string;
      const Left, Top, Width, Height: Double);

  public
    [Setup]
    procedure Setup;

    [TearDown]
    procedure TearDown;

    [Test]
    procedure TestLinkCoversWords;

    [Test]
    procedure TestLinkTargets;

    [Test]
    procedure TestLinkBoxIsInPageCoordinates;

    [Test]
    procedure TestNoWordsCoveredWithoutWordDetail;

    [Test]
    procedure TestWidgetsOnTheirPages;

    // The shown page is turned by 90 degrees and its CropBox has an offset
    [Test]
    procedure TestLinksOnARotatedPage;

    [Test]
    procedure TestLinkWithQuadPointsInSpecificationOrder;

    [Test]
    procedure TestWidgetWithAnInvalidParentIsPlacedThroughAnnots;

    [Test]
    procedure TestLinkWithAnUnknownDestinationIsLeftOut;

    [Test]
    procedure TestLinksPerPageAreLimited;

    [Test]
    procedure TestManyLinksOverManyWordsAreFast;

    [Test]
    procedure TestLinkBoxWithANonFiniteEdgeMatchesNoWord;

    [Test]
    procedure TestWordUnderManyQuadsIsCollectedOnce;

    [Test]
    procedure TestGridCellWithoutWordsCountsAsWork;

    [Test]
    procedure TestWordsOfLinksBeyondTheWordTestLimitAreNotListed;
  end;

implementation

uses
  System.Diagnostics,
  System.Math,
  System.Types,
  Pdf4D.Api.Document,
  Pdf4D.Api.Page.Interfaces,
  Pdf4D.Extract.Content,
  Pdf4D.Extract.Content.Annotations,
  Pdf4D.Tests.Corpus;

const
  Font = '<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>';
  // /Rotate 90 and a CropBox of 100 x 200 at (10, 20): a point (x, y) of the page is shown at (y - 20, x - 10)
  RotatedPage = '/MediaBox [0 0 300 300] /CropBox [10 20 110 220] /Rotate 90';

procedure TPdfContentAnnotationsTests.Setup;
begin
  FPages := TObjectList<TPdfPageContent>.Create;
  FLog := TStringList.Create;
  FStreams := TObjectList<TStream>.Create;
end;

procedure TPdfContentAnnotationsTests.TearDown;
begin
  FPages.Free;
  FReader := nil;
  FDocument := nil;
  FStreams.Free;
  FLog.Free;
end;

procedure TPdfContentAnnotationsTests.RecordLog(const Level: TPdfLogLevel; const Message: string);
begin
  FLog.Add(Message);
end;

class function TPdfContentAnnotationsTests.PageBuilder(const PageExtra, CatalogExtra, Content, Annots: string): TTestPdfBuilder;
begin
  Result := TTestPdfBuilder.Create;
  Result.AddObject(1, '<< /Type /Catalog /Pages 2 0 R ' + CatalogExtra + ' >>');
  Result.AddObject(2, '<< /Type /Pages /Kids [3 0 R] /Count 1 >>');
  Result.AddObject(3, Format('<< /Type /Page /Parent 2 0 R %s /Resources << /Font << /F1 %s >> >> /Contents 4 0 R /Annots [%s] >>', [PageExtra, Font, Annots]));
  Result.AddStreamObject(4, '', TEncoding.ASCII.GetBytes(Content));
  Result.SetRoot(1);
end;

function TPdfContentAnnotationsTests.ReadBuilt(const Builder: TTestPdfBuilder; const Options: TPdfContentOptions): TPdfPageContent;
begin
  const Stream = TBytesStream.Create(Builder.Build(TXrefStyle.Table));
  FStreams.Add(Stream);
  var LoadOptions := TPdfLoadOptions.Default;
  LoadOptions.OnLog := Self.RecordLog;
  FDocument := TPdfDocument.Load(Stream, LoadOptions);
  FReader := TPdfContent.Open(FDocument, Options);
  Result := FReader.ReadPage(0);
  FPages.Add(Result);
end;

function TPdfContentAnnotationsTests.ReadPage(const PageIndex: Integer; const Options: TPdfContentOptions): TPdfPageContent;
begin
  if not Assigned(FReader) then
  begin
    FReader := TPdfContent.Open(TPdfDocument.Load(TCorpus.PdfPath(LinksFile)), Options);
  end;
  Result := FReader.ReadPage(PageIndex);
  FPages.Add(Result);
end;

// The words in the order that the word index of a link counts them
class function TPdfContentAnnotationsTests.WordsOf(const Page: TPdfPageContent): TArray<string>;
begin
  Result := nil;
  for var Block in Page.Blocks do
  begin
    for var Line in Block.Lines do
    begin
      for var Segment in Line.Segments do
      begin
        for var Word in Segment.Words do
        begin
          Result := Result + [Word.Text];
        end;
      end;
    end;
  end;
end;

class function TPdfContentAnnotationsTests.CoveredWords(const Page: TPdfPageContent; const Link: TPdfContentLink): string;
begin
  const Words = WordsOf(Page);
  Result := '';
  for var WordIndex in Link.WordIndexes do
  begin
    if Result <> '' then
    begin
      Result := Result + ',';
    end;
    Result := Result + Words[WordIndex];
  end;
end;

procedure TPdfContentAnnotationsTests.CheckWidget(const Widget: TPdfContentWidget; const FieldName: string; const Kind: TPdfFieldKind;
  const Value: string; const Left, Top, Width, Height: Double);
begin
  Assert.AreEqual(FieldName, Widget.FieldName, 'FieldName');
  Assert.AreEqual(Ord(Kind), Ord(Widget.Kind), 'Kind');
  Assert.AreEqual(Value, Widget.Value, 'Value');
  Assert.AreEqual(Left, Double(Widget.Box.Left), Tolerance, 'Left');
  Assert.AreEqual(Top, Double(Widget.Box.Top), Tolerance, 'Top');
  Assert.AreEqual(Width, Double(Widget.Box.Width), Tolerance, 'Width');
  Assert.AreEqual(Height, Double(Widget.Box.Height), Tolerance, 'Height');
end;

procedure TPdfContentAnnotationsTests.TestLinkCoversWords;
begin
  const Page = ReadPage(0, TPdfContentOptions.Default);

  Assert.AreEqual(3, Integer(Length(Page.Links)));
  Assert.AreEqual('Pdf4D', CoveredWords(Page, Page.Links[0]));
  Assert.AreEqual('Next', CoveredWords(Page, Page.Links[1]));
  Assert.AreEqual('Named,link', CoveredWords(Page, Page.Links[2]));
end;

procedure TPdfContentAnnotationsTests.TestLinkTargets;
begin
  const Page = ReadPage(0, TPdfContentOptions.Default);

  Assert.AreEqual(Ord(TPdfLinkKind.Uri), Ord(Page.Links[0].Kind));
  Assert.AreEqual('https://example.com/pdf4d', Page.Links[0].Uri);
  Assert.AreEqual(Ord(TPdfLinkKind.GoTo), Ord(Page.Links[1].Kind));
  Assert.AreEqual(1, Page.Links[1].TargetPageIndex);
  Assert.AreEqual(Ord(TPdfLinkKind.Other), Ord(Page.Links[2].Kind));

  const SecondPage = ReadPage(1, TPdfContentOptions.Default);
  Assert.AreEqual(0, Integer(Length(SecondPage.Links)), 'the second page has no links');
end;

procedure TPdfContentAnnotationsTests.TestLinkBoxIsInPageCoordinates;
begin
  const Page = ReadPage(0, TPdfContentOptions.Default);

  // /Rect [44 295 82 314] on a page of 400 high
  const Box = Page.Links[0].Box;
  Assert.AreEqual(44.0, Double(Box.Left), Tolerance, 'Left');
  Assert.AreEqual(86.0, Double(Box.Top), Tolerance, 'Top');
  Assert.AreEqual(82.0, Double(Box.Right), Tolerance, 'Right');
  Assert.AreEqual(105.0, Double(Box.Bottom), Tolerance, 'Bottom');
end;

procedure TPdfContentAnnotationsTests.TestNoWordsCoveredWithoutWordDetail;
begin
  var Options := TPdfContentOptions.Default;
  Options.TextDetail := TPdfTextDetail.Lines;
  const Page = ReadPage(0, Options);

  Assert.AreEqual(3, Integer(Length(Page.Links)), 'the links are listed whatever the text detail is');
  for var Link in Page.Links do
  begin
    Assert.AreEqual(0, Integer(Length(Link.WordIndexes)));
  end;
end;

procedure TPdfContentAnnotationsTests.TestWidgetsOnTheirPages;
begin
  const FirstPage = ReadPage(0, TPdfContentOptions.Default);
  // The orphan (no /P, no page lists it) and the field without a rectangle are left out
  Assert.AreEqual(4, Integer(Length(FirstPage.Widgets)));
  CheckWidget(FirstPage.Widgets[0], 'name', TPdfFieldKind.Text, 'Anna', 20, 280, 100, 20);
  CheckWidget(FirstPage.Widgets[1], 'agree', TPdfFieldKind.CheckBox, 'Yes', 20, 320, 20, 20);
  CheckWidget(FirstPage.Widgets[2], 'both', TPdfFieldKind.Text, 'shared', 200, 280, 100, 20);
  CheckWidget(FirstPage.Widgets[3], 'signature', TPdfFieldKind.Signature, '', 300, 60, 80, 40);

  // The second widget of the field has no /P and the CropBox of its page is [50 100 350 400]
  const SecondPage = ReadPage(1, TPdfContentOptions.Default);
  Assert.AreEqual(1, Integer(Length(SecondPage.Widgets)));
  CheckWidget(SecondPage.Widgets[0], 'both', TPdfFieldKind.Text, 'shared', 50, 120, 100, 30);
end;

procedure TPdfContentAnnotationsTests.TestLinksOnARotatedPage;
begin
  const Builder = PageBuilder(RotatedPage, '', 'BT /F1 12 Tf 30 100 Td (Hello) Tj ET BT /F1 12 Tf 30 40 Td (Far) Tj ET', '10 0 R');
  try
    Builder.AddObject(10, '<< /Type /Annot /Subtype /Link /Rect [20 90 120 120] /A << /S /URI /URI (http://x.example) >> >>');
    const Page = ReadBuilt(Builder, TPdfContentOptions.Default);

    Assert.AreEqual(1, Integer(Length(Page.Links)));
    Assert.AreEqual('Hello', CoveredWords(Page, Page.Links[0]), 'the words under the link on the shown page');
    // x' = y - 20 in 70..100 and y' = x - 10 in 10..110
    const Box = Page.Links[0].Box;
    Assert.AreEqual(70.0, Double(Box.Left), Tolerance, 'Left');
    Assert.AreEqual(10.0, Double(Box.Top), Tolerance, 'Top');
    Assert.AreEqual(100.0, Double(Box.Right), Tolerance, 'Right');
    Assert.AreEqual(110.0, Double(Box.Bottom), Tolerance, 'Bottom');
  finally
    Builder.Free;
  end;
end;

// The specification lists the points of a quad counterclockwise; the order of Acrobat is top left, top right, bottom left, bottom right
procedure TPdfContentAnnotationsTests.TestLinkWithQuadPointsInSpecificationOrder;
begin
  const Builder = PageBuilder(RotatedPage, '', 'BT /F1 12 Tf 30 100 Td (Hello) Tj ET BT /F1 12 Tf 30 40 Td (Far) Tj ET', '10 0 R');
  try
    Builder.AddObject(10, '<< /Type /Annot /Subtype /Link /Rect [20 30 120 55] /QuadPoints [20 30 120 30 120 55 20 55] ' +
                          '/A << /S /URI /URI (http://x.example) >> >>');
    const Page = ReadBuilt(Builder, TPdfContentOptions.Default);

    Assert.AreEqual(1, Integer(Length(Page.Links)));
    Assert.AreEqual('Far', CoveredWords(Page, Page.Links[0]), 'a quad in the order of the specification covers its words');
  finally
    Builder.Free;
  end;
end;

procedure TPdfContentAnnotationsTests.TestWidgetWithAnInvalidParentIsPlacedThroughAnnots;
begin
  // The /P of both widgets is the catalog, which is no page; the first one is listed in /Annots of the page, the second one is not
  const Builder = PageBuilder('/MediaBox [0 0 200 200]', '/AcroForm << /Fields [10 0 R 11 0 R] >>', 'BT /F1 12 Tf 30 100 Td (Hello) Tj ET', '10 0 R');
  try
    Builder.AddObject(10, '<< /Type /Annot /Subtype /Widget /FT /Tx /T (listed) /V (a) /Rect [20 20 80 40] /P 1 0 R >>');
    Builder.AddObject(11, '<< /Type /Annot /Subtype /Widget /FT /Tx /T (orphan) /V (b) /Rect [20 60 80 80] /P 1 0 R >>');
    const Page = ReadBuilt(Builder, TPdfContentOptions.Default);

    Assert.AreEqual(1, Integer(Length(Page.Widgets)), 'only the widget that the page lists');
    CheckWidget(Page.Widgets[0], 'listed', TPdfFieldKind.Text, 'a', 20, 160, 60, 20);
    Assert.AreEqual('Hello', Page.Text.Trim, 'the text of the page is still read');
  finally
    Builder.Free;
  end;
end;

procedure TPdfContentAnnotationsTests.TestLinkWithAnUnknownDestinationIsLeftOut;
begin
  const Builder = PageBuilder('/MediaBox [0 0 200 200]', '', 'BT /F1 12 Tf 30 100 Td (Hello) Tj ET', '10 0 R 11 0 R');
  try
    Builder.AddObject(10, '<< /Type /Annot /Subtype /Link /Rect [20 90 120 120] /Dest [9 0 R /Fit] >>');
    Builder.AddObject(11, '<< /Type /Annot /Subtype /Link /Rect [20 90 120 120] /A << /S /URI /URI (http://x.example) >> >>');
    const Page = ReadBuilt(Builder, TPdfContentOptions.Default);

    Assert.AreEqual(1, Integer(Length(Page.Links)), 'the link to no page is skipped, the other one stays');
    Assert.AreEqual('http://x.example', Page.Links[0].Uri);
    Assert.AreEqual('Hello', Page.Text.Trim);
  finally
    Builder.Free;
  end;
end;

procedure TPdfContentAnnotationsTests.TestLinksPerPageAreLimited;
begin
  const LinkCount = 10001;
  var Refs := '';
  const Builder = PageBuilder('/MediaBox [0 0 200 200]', '', 'BT /F1 12 Tf 30 100 Td (Hello) Tj ET', '');
  try
    for var Index := 0 to LinkCount - 1 do
    begin
      Builder.AddObject(10 + Index, '<< /Type /Annot /Subtype /Link /Rect [20 90 120 120] /A << /S /URI /URI (http://x.example) >> >>');
      Refs := Refs + Format('%d 0 R ', [10 + Index]);
    end;
    Builder.AddObject(3, Format('<< /Type /Page /Parent 2 0 R /MediaBox [0 0 200 200] /Resources << /Font << /F1 %s >> >> /Contents 4 0 R /Annots [%s] >>',
                                [Font, Refs]));
    const Page = ReadBuilt(Builder, TPdfContentOptions.Default);

    Assert.AreEqual(10000, Integer(Length(Page.Links)), 'at most 10 000 links are listed');
    var LogLines := 0;
    for var Line in FLog do
    begin
      if Line.Contains('links') then
      begin
        Inc(LogLines);
      end;
    end;
    Assert.AreEqual(1, LogLines, 'one log line for the page');
  finally
    Builder.Free;
  end;
end;

procedure TPdfContentAnnotationsTests.TestManyLinksOverManyWordsAreFast;
begin
  const WordsPerLine = 50;
  const LineCount = 100;
  const LinkCount = 10000;
  var Content := '';
  for var Row := 0 to LineCount - 1 do
  begin
    Content := Content + Format('BT /F1 8 Tf 10 %d Td ', [1990 - Row * 19]);
    for var Column := 1 to WordsPerLine do
    begin
      Content := Content + Format('(w%d) Tj 30 0 Td ', [Column]);
    end;
    Content := Content + 'ET ';
  end;

  const Builder = PageBuilder('/MediaBox [0 0 2000 2000]', '', Content, '');
  try
    var Refs := '';
    for var Index := 0 to LinkCount - 1 do
    begin
      const Left = (Index mod 60) * 25;
      Builder.AddObject(10 + Index, Format('<< /Type /Annot /Subtype /Link /Rect [%d 0 %d 2000] /A << /S /URI /URI (http://x.example) >> >>', [Left, Left + 40]));
      Refs := Refs + Format('%d 0 R ', [10 + Index]);
    end;
    Builder.AddObject(3, Format('<< /Type /Page /Parent 2 0 R /MediaBox [0 0 2000 2000] /Resources << /Font << /F1 %s >> >> /Contents 4 0 R /Annots [%s] >>',
                                [Font, Refs]));

    const Stopwatch = TStopwatch.StartNew;
    const Page = ReadBuilt(Builder, TPdfContentOptions.Default);
    Stopwatch.Stop;

    Assert.AreEqual(LinkCount, Integer(Length(Page.Links)));
    Assert.IsTrue(Length(Page.Links[0].WordIndexes) > 0, 'the first link covers words');
    Assert.IsTrue(Stopwatch.ElapsedMilliseconds < 20000, Format('%d links over %d words took %d ms', [LinkCount, WordsPerLine * LineCount, Stopwatch.ElapsedMilliseconds]));
  finally
    Builder.Free;
  end;
end;

procedure TPdfContentAnnotationsTests.TestLinkBoxWithANonFiniteEdgeMatchesNoWord;
begin
  const Words: TArray<TRectF> = [TRectF.Create(0, 0, 10, 10), TRectF.Create(20, 20, 30, 30)];
  const Grid = TPdfWordGrid.Create(Words);
  const Hits = TList<Integer>.Create;
  try
    var Quad: TPdfCornerQuad;
    Quad.Corners[0] := TPointF.Create(0, 0);
    Quad.Corners[1] := TPointF.Create(30, 0);
    Quad.Corners[2] := TPointF.Create(30, 30);
    Quad.Corners[3] := TPointF.Create(0, 30);

    for var Edge := 0 to 1 do
    begin
      Quad.Bounds := TRectF.Create(0, 0, 30, 30);
      if Edge = 0 then
      begin
        Quad.Bounds.Right := NaN;
      end
      else
      begin
        Quad.Bounds.Bottom := NaN;
      end;

      Grid.CollectIn(Quad, Hits);
    end;

    Assert.AreEqual(0, Integer(Hits.Count), 'a quad whose box has a non-finite edge matches no word');
  finally
    Hits.Free;
    Grid.Free;
  end;
end;

procedure TPdfContentAnnotationsTests.TestWordUnderManyQuadsIsCollectedOnce;
begin
  const QuadCount = 50;
  const Words: TArray<TRectF> = [TRectF.Create(0, 0, 10, 10), TRectF.Create(20, 20, 30, 30)];
  const Grid = TPdfWordGrid.Create(Words);
  const Hits = TList<Integer>.Create;
  try
    var Quad: TPdfCornerQuad;
    Quad.Corners[0] := TPointF.Create(0, 0);
    Quad.Corners[1] := TPointF.Create(30, 0);
    Quad.Corners[2] := TPointF.Create(30, 30);
    Quad.Corners[3] := TPointF.Create(0, 30);
    Quad.Bounds := TRectF.Create(0, 0, 30, 30);

    for var Index := 1 to QuadCount do
    begin
      Grid.CollectIn(Quad, Hits);
    end;

    Assert.AreEqual(2, Integer(Hits.Count), 'every word is listed once, however many quads cover it');

    Grid.ForgetCollected(Hits);
    Hits.Clear;
    Grid.CollectIn(Quad, Hits);

    Assert.AreEqual(2, Integer(Hits.Count), 'the next link finds the words again');
  finally
    Hits.Free;
    Grid.Free;
  end;
end;

procedure TPdfContentAnnotationsTests.TestGridCellWithoutWordsCountsAsWork;
begin
  // Four words give two by two cells: three words in the first cell, one in the last, none in the other two
  const Words: TArray<TRectF> = [TRectF.Create(0, 0, 0, 0), TRectF.Create(0, 0, 0, 0), TRectF.Create(0, 0, 0, 0), TRectF.Create(100, 100, 100, 100)];
  const Grid = TPdfWordGrid.Create(Words);
  const Hits = TList<Integer>.Create;
  try
    var Quad: TPdfCornerQuad;
    Quad.Corners[0] := TPointF.Create(60, 10);
    Quad.Corners[1] := TPointF.Create(90, 10);
    Quad.Corners[2] := TPointF.Create(90, 40);
    Quad.Corners[3] := TPointF.Create(60, 40);
    Quad.Bounds := TRectF.Create(60, 10, 90, 40);

    Grid.CollectIn(Quad, Hits);

    Assert.AreEqual(0, Integer(Hits.Count));
    Assert.AreEqual<Int64>(1, Grid.WordTests, 'the one cell under the quad');

    Quad.Corners[0] := TPointF.Create(0, 0);
    Quad.Corners[1] := TPointF.Create(100, 0);
    Quad.Corners[2] := TPointF.Create(100, 100);
    Quad.Corners[3] := TPointF.Create(0, 100);
    Quad.Bounds := TRectF.Create(0, 0, 100, 100);

    Grid.CollectIn(Quad, Hits);

    Assert.AreEqual(4, Integer(Hits.Count));
    Assert.AreEqual<Int64>(1 + 4 + 4, Grid.WordTests, 'four cells and four words more');
  finally
    Hits.Free;
    Grid.Free;
  end;
end;

procedure TPdfContentAnnotationsTests.TestWordsOfLinksBeyondTheWordTestLimitAreNotListed;
begin
  // The page has two words in one grid cell, so every link looks at one cell and two words: the second link reaches the limit, the
  // third passes it
  const LinkCount = 4;
  const Builder = PageBuilder('/MediaBox [0 0 200 200]', '', 'BT /F1 12 Tf 30 100 Td (Hello) Tj ET BT /F1 12 Tf 30 40 Td (Far) Tj ET',
                              '10 0 R 11 0 R 12 0 R 13 0 R');
  TPdfContentLinks.WordTestLimit := 6;
  try
    for var Index := 0 to LinkCount - 1 do
    begin
      Builder.AddObject(10 + Index, '<< /Type /Annot /Subtype /Link /Rect [0 0 200 200] /A << /S /URI /URI (http://x.example) >> >>');
    end;
    const Page = ReadBuilt(Builder, TPdfContentOptions.Default);

    Assert.AreEqual(LinkCount, Integer(Length(Page.Links)), 'every link is listed');
    Assert.AreEqual(2, Integer(Length(Page.Links[0].WordIndexes)));
    Assert.AreEqual(2, Integer(Length(Page.Links[1].WordIndexes)), 'a link that reaches the limit keeps its words');
    Assert.AreEqual(0, Integer(Length(Page.Links[2].WordIndexes)));
    Assert.AreEqual(0, Integer(Length(Page.Links[3].WordIndexes)));
    var LogLines := 0;
    for var Line in FLog do
    begin
      if Line.Contains('cover too many words') then
      begin
        Inc(LogLines);
      end;
    end;
    Assert.AreEqual(1, LogLines, 'one log line for the page');
  finally
    TPdfContentLinks.WordTestLimit := 0;
    Builder.Free;
  end;
end;

end.
