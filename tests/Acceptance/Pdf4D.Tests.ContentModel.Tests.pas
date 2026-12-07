// Copyright 2026 GDK Software
// Licensed under the Apache License, Version 2.0; see the LICENSE file.
unit Pdf4D.Tests.ContentModel.Tests;

interface

uses
  DUnitX.TestFramework,
  Pdf4D.Api.TextLayout.Interfaces,
  Pdf4D.Api.TextOptions,
  Pdf4D.Api.Document.Interfaces,
  Pdf4D.Extract.Content.Interfaces;

type
  // The content model over the corpus
  [TestFixture]
  [Category('Corpus')]
  TContentModelTests = class
  strict private
    const MaxPagesPerFile = 25;

  strict private
    class procedure CheckPage(const RelativePath: string; const Layout: IPdfTextLayout; const Page: TPdfPageContent); static;
    class function PageTextOptions(const Options: TPdfContentOptions; const PageIndex: Integer): TPdfTextOptions; static;

  public
    // The words, segments and lines of the model are those of IPdfPage.TextLayout, on every page that has a layout, and the text of a page is what ExtractText gives for that page
    [Test]
    [TestCaseProvider('Pdf4DCorpus')]
    procedure TestModelTextEqualsTextLayoutOverCorpus(const RelativePath: string);
  end;

implementation

uses
  System.SysUtils,
  System.Math,
  Pdf4D.Api.Document,
  Pdf4D.Common.Defines,
  Pdf4D.Extract.Content,
  Pdf4D.Tests.Corpus;

{ TContentModelTests }

// The options that give the text of one page, sorted by position, as ExtractText of the whole document would
class function TContentModelTests.PageTextOptions(const Options: TPdfContentOptions; const PageIndex: Integer): TPdfTextOptions;
begin
  Result := Options.TextOptions;
  Result.SortByPosition := True;
  Result.StartPage := PageIndex + 1;
  Result.EndPage := PageIndex + 1;
  Result.StartBookmark := nil;
  Result.EndBookmark := nil;
end;

class procedure TContentModelTests.CheckPage(const RelativePath: string; const Layout: IPdfTextLayout; const Page: TPdfPageContent);
begin
  const Place = Format('%s page %d', [RelativePath, Page.Index]);
  Assert.AreEqual(Layout.Text, Page.Text, Place + ' text');

  var WordCount := 0;
  var SegmentCount := 0;
  var LineCount := 0;
  for var Block in Page.Blocks do
  begin
    for var Line in Block.Lines do
    begin
      Assert.IsTrue(LineCount < Length(Layout.Lines), Place + ' more lines than the layout');
      Assert.AreEqual(Layout.Lines[LineCount].Text, Line.Text, Format('%s line %d', [Place, LineCount]));
      Inc(LineCount);
      for var Segment in Line.Segments do
      begin
        Assert.IsTrue(SegmentCount < Length(Layout.Segments), Place + ' more segments than the layout');
        Assert.AreEqual(Layout.Segments[SegmentCount].Text, Segment.Text, Format('%s segment %d', [Place, SegmentCount]));
        Inc(SegmentCount);
        for var Word in Segment.Words do
        begin
          Assert.IsTrue(WordCount < Length(Layout.Words), Place + ' more words than the layout');
          Assert.AreEqual(Layout.Words[WordCount].Text, Word.Text, Format('%s word %d', [Place, WordCount]));
          Inc(WordCount);
        end;
      end;
    end;
  end;

  Assert.AreEqual(Integer(Length(Layout.Lines)), LineCount, Place + ' lines');
  Assert.AreEqual(Integer(Length(Layout.Segments)), SegmentCount, Place + ' segments');
  Assert.AreEqual(Integer(Length(Layout.Words)), WordCount, Place + ' words');
end;

procedure TContentModelTests.TestModelTextEqualsTextLayoutOverCorpus(const RelativePath: string);
begin
  if RelativePath = '' then
  begin
    Assert.Fail('The corpus was not found: set PDF4D_CORPUS or run the test program below the tests folder');
  end;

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

  const Reader = TPdfContent.Open(Document, TPdfContentOptions.Default);
  const PageCount = Document.PageCount;
  for var Index := 0 to Min(PageCount, MaxPagesPerFile) - 1 do
  begin
    var Layout: IPdfTextLayout := nil;
    try
      Layout := Document.Page(Index).TextLayout;
    except
      on EPdfException do
      begin
        Continue;
      end;
    end;

    const Page = Reader.ReadPage(Index);
    try
      CheckPage(RelativePath, Layout, Page);
      Assert.AreEqual(Document.ExtractText(PageTextOptions(Reader.Options, Index)), Page.Text, Format('%s page %d text equals ExtractText', [RelativePath, Index]));
    finally
      Page.Free;
    end;
  end;
end;

end.
