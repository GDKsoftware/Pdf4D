// Copyright 2026 GDK Software
// Licensed under the Apache License, Version 2.0; see the LICENSE file.
unit Pdf4D.Extract.Content.Annotations.Tests;

{$EXCESSPRECISION OFF}

interface

uses
  System.SysUtils,
  System.Generics.Collections,
  DUnitX.TestFramework,
  Pdf4D.Extract.Content.Interfaces,
  Pdf4D.Model.Field;

type
  [TestFixture]
  TPdfContentAnnotationsTests = class
  private
    const Tolerance = 0.01;
    const LinksFile = 'generated/extract/links-widgets.pdf';

  private
    FReader: IPdfContentReader;
    FPages: TObjectList<TPdfPageContent>;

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
  end;

implementation

uses
  Pdf4D.Api.Document,
  Pdf4D.Api.Page.Interfaces,
  Pdf4D.Extract.Content,
  Pdf4D.Tests.Corpus;

procedure TPdfContentAnnotationsTests.Setup;
begin
  FPages := TObjectList<TPdfPageContent>.Create;
end;

procedure TPdfContentAnnotationsTests.TearDown;
begin
  FPages.Free;
  FReader := nil;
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
  CheckWidget(FirstPage.Widgets[0], 'name', TPdfFieldKind.Text, 'Kees', 20, 280, 100, 20);
  CheckWidget(FirstPage.Widgets[1], 'agree', TPdfFieldKind.CheckBox, 'Yes', 20, 320, 20, 20);
  CheckWidget(FirstPage.Widgets[2], 'both', TPdfFieldKind.Text, 'shared', 200, 280, 100, 20);
  CheckWidget(FirstPage.Widgets[3], 'signature', TPdfFieldKind.Signature, '', 300, 60, 80, 40);

  // The second widget of the field has no /P and the CropBox of its page is [50 100 350 400]
  const SecondPage = ReadPage(1, TPdfContentOptions.Default);
  Assert.AreEqual(1, Integer(Length(SecondPage.Widgets)));
  CheckWidget(SecondPage.Widgets[0], 'both', TPdfFieldKind.Text, 'shared', 50, 120, 100, 30);
end;

end.
