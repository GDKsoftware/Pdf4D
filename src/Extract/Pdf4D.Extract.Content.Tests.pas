// Copyright 2026 GDK Software
// Licensed under the Apache License, Version 2.0; see the LICENSE file.
unit Pdf4D.Extract.Content.Tests;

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
  [Category('Core')]
  TPdfContentTests = class
  private
    const Tolerance = 0.01;

  private
    // The streams of the built documents; a document reads its stream until it is released
    FStreams: TObjectList<TStream>;
    FDocument: IPdfDocument;
    FReader: IPdfContentReader;

    // Two pages: page 0 is 200 x 200 with the lines "Second" and "First" drawn in that order; page 1 has a CropBox of 100 x 200 at
    // (10, 20) and /Rotate 90. The catalog has an outline, a form, an attachment, XMP metadata and page labels.
    function BuiltDocument: IPdfDocument;
    function OpenReader(const Options: TPdfContentOptions): IPdfContentReader;
    procedure ReadPageTooHigh;
    procedure ReadPageNegative;
    procedure ImagesOfPageTooHigh;
    // A document of one empty page whose catalog has an outline (object 3 is the outline root)
    function OutlineBuilder: TTestPdfBuilder;
    function OpenBuilder(const Builder: TTestPdfBuilder): IPdfContentReader;
    class function DepthOf(const Nodes: TArray<TPdfOutlineNode>): Integer; static;

  public
    [Setup]
    procedure Setup;

    [TearDown]
    procedure TearDown;

    [Test]
    procedure TestDefaultOptions;

    [Test]
    procedure TestDocumentInfoAndVersion;

    [Test]
    procedure TestOutlineTreeWithPageIndexes;

    [Test]
    procedure TestFieldTree;

    [Test]
    procedure TestAttachmentsAreMetadataOnly;

    [Test]
    procedure TestPageSizeAndLabel;

    [Test]
    procedure TestEnumeratorHonoursPageRange;

    [Test]
    procedure TestEnumeratorFreesPreviousPage;

    [Test]
    procedure TestPageCopyOutlivesDocument;

    [Test]
    procedure TestPlainTextEqualsExtractTextSorted;

    [Test]
    procedure TestTextDetailNoneGivesNoText;

    [Test]
    procedure TestReadPageRejectsABadIndex;

    [Test]
    procedure TestCyclicOutlineTerminates;

    [Test]
    procedure TestOutlineWithRepeatedItemsIsReadOnce;

    [Test]
    procedure TestDeepOutlineIsCut;

    [Test]
    procedure TestCyclicFieldKidsTerminate;

    [Test]
    procedure TestFieldKidListedTwiceIsReadOnce;

    [Test]
    procedure TestImagesKeepsThePageAlive;

    [Test]
    procedure TestImagesRejectsABadIndex;
  end;

implementation

uses
  System.Types,
  System.Math,
  Pdf4D.Api.Document,
  Pdf4D.Common.Defines,
  Pdf4D.Api.TextOptions,
  Pdf4D.Extract.Content,
  Pdf4D.Extract.Images.Interfaces,
  Pdf4D.Model.Field,
  Pdf4D.Tests.Corpus;

const
  PageContent = 'BT /F1 12 Tf 20 100 Td (Second) Tj ET BT /F1 12 Tf 20 150 Td (First) Tj ET';
  Metadata = '<x:xmpmeta>12345</x:xmpmeta>';
  Font = '<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>';

procedure TPdfContentTests.Setup;
begin
  FStreams := TObjectList<TStream>.Create;
end;

procedure TPdfContentTests.TearDown;
begin
  FReader := nil;
  FDocument := nil;
  FStreams.Free;
end;

function TPdfContentTests.BuiltDocument: IPdfDocument;
begin
  const Builder = TTestPdfBuilder.Create;
  try
    Builder.AddObject(1, '<< /Type /Catalog /Pages 2 0 R /Outlines 5 0 R /AcroForm << /Fields [8 0 R 9 0 R] >> ' +
                         '/Names << /EmbeddedFiles << /Names [(a.xml) 11 0 R] >> >> /Metadata 13 0 R ' +
                         '/PageLabels << /Nums [0 << /S /r >>] >> >>');
    Builder.AddObject(2, '<< /Type /Pages /Kids [3 0 R 4 0 R] /Count 2 >>');
    Builder.AddObject(3, Format('<< /Type /Page /Parent 2 0 R /MediaBox [0 0 200 200] /Resources << /Font << /F1 %s >> >> /Contents 6 0 R >>', [Font]));
    Builder.AddObject(4, '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 300 300] /CropBox [10 20 110 220] /Rotate 90 /Resources << >> >>');
    Builder.AddObject(5, '<< /Type /Outlines /First 7 0 R /Last 7 0 R /Count 2 >>');
    Builder.AddStreamObject(6, '', TEncoding.ASCII.GetBytes(PageContent));
    Builder.AddObject(7, '<< /Title (Chapter) /Parent 5 0 R /Dest [4 0 R /Fit] /First 10 0 R /Last 10 0 R /Count 1 >>');
    Builder.AddObject(8, '<< /T (form) /Kids [12 0 R] >>');
    Builder.AddObject(9, '<< /FT /Btn /T (agree) /V /Yes >>');
    Builder.AddObject(10, '<< /Title (Section) /Parent 7 0 R /Dest [3 0 R /Fit] >>');
    Builder.AddObject(11, '<< /Type /Filespec /F (a.xml) /UF (a.xml) /Desc (An invoice) /EF << /F 14 0 R >> >>');
    Builder.AddObject(12, '<< /FT /Tx /T (name) /V (Anna) /Parent 8 0 R >>');
    Builder.AddStreamObject(13, '/Type /Metadata /Subtype /XML', TEncoding.ASCII.GetBytes(Metadata));
    Builder.AddStreamObject(14, '/Type /EmbeddedFile /Subtype /text#2Fxml /Params << /Size 4 >>', TEncoding.ASCII.GetBytes('<a/>'));
    Builder.AddObject(15, '<< /Title (Test Title) /Author (Anna) /CreationDate (D:20260102030405+01''00'') >>');
    Builder.SetRoot(1);
    Builder.TrailerExtra := '/Info 15 0 R';

    const Stream = TBytesStream.Create(Builder.Build(TXrefStyle.Table));
    FStreams.Add(Stream);
    FDocument := TPdfDocument.Load(Stream, TPdfLoadOptions.Default);
    Result := FDocument;
  finally
    Builder.Free;
  end;
end;

function TPdfContentTests.OpenReader(const Options: TPdfContentOptions): IPdfContentReader;
begin
  FReader := TPdfContent.Open(BuiltDocument, Options);
  Result := FReader;
end;

procedure TPdfContentTests.ReadPageTooHigh;
begin
  FReader.ReadPage(2).Free;
end;

procedure TPdfContentTests.ReadPageNegative;
begin
  FReader.ReadPage(-1).Free;
end;

procedure TPdfContentTests.ImagesOfPageTooHigh;
begin
  FReader.Images(2);
end;

function TPdfContentTests.OutlineBuilder: TTestPdfBuilder;
begin
  Result := TTestPdfBuilder.Create;
  Result.AddObject(1, '<< /Type /Catalog /Pages 2 0 R /Outlines 3 0 R >>');
  Result.AddObject(2, '<< /Type /Pages /Kids [5 0 R] /Count 1 >>');
  Result.AddObject(5, '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 200 200] /Resources << >> >>');
  Result.SetRoot(1);
end;

function TPdfContentTests.OpenBuilder(const Builder: TTestPdfBuilder): IPdfContentReader;
begin
  const Stream = TBytesStream.Create(Builder.Build(TXrefStyle.Table));
  FStreams.Add(Stream);
  FDocument := TPdfDocument.Load(Stream, TPdfLoadOptions.Default);
  FReader := TPdfContent.Open(FDocument, TPdfContentOptions.Default);
  Result := FReader;
end;

class function TPdfContentTests.DepthOf(const Nodes: TArray<TPdfOutlineNode>): Integer;
begin
  Result := 0;
  var Level := Nodes;
  while Length(Level) > 0 do
  begin
    Inc(Result);
    Level := Level[0].Children;
  end;
end;

procedure TPdfContentTests.TestDefaultOptions;
begin
  const Options = TPdfContentOptions.Default;

  Assert.AreEqual(Ord(TPdfTextDetail.Words), Ord(Options.TextDetail));
  Assert.IsTrue(Options.TextOptions.SortByPosition, 'sorted');
  Assert.IsTrue(Options.IncludeFonts, 'fonts');
  Assert.IsFalse(Options.IncludeQuads, 'quads');
  Assert.IsTrue(Options.IncludeImages, 'images');
  Assert.IsFalse(Options.IncludeGraphics, 'graphics');
  Assert.AreEqual(0, Options.StartPage);
  Assert.AreEqual(0, Options.EndPage);
  Assert.AreEqual(Int64(64 * 1024 * 1024), Options.MaxImagePixels);
  Assert.AreEqual(100000, Options.MaxImagesPerPage);
  Assert.AreEqual(100000, Options.MaxShapesPerPage);
end;

procedure TPdfContentTests.TestDocumentInfoAndVersion;
begin
  const Document = OpenReader(TPdfContentOptions.Default).Document;

  Assert.AreEqual(1.7, Double(Document.Version), Tolerance);
  Assert.IsFalse(Document.IsEncrypted, 'IsEncrypted');
  Assert.IsTrue(Document.Permissions.CanPrint, 'CanPrint');
  Assert.AreEqual(2, Document.PageCount);
  Assert.AreEqual(Integer(Length(Metadata)), Document.XmpSize);

  Assert.AreEqual(3, Integer(Length(Document.Info)));
  Assert.AreEqual('Title', Document.Info[0].Key);
  Assert.AreEqual('Test Title', Document.Info[0].Value);
  Assert.AreEqual('Author', Document.Info[1].Key);
  Assert.AreEqual('Anna', Document.Info[1].Value);

  Assert.IsTrue(Document.HasCreationDate, 'HasCreationDate');
  Assert.AreEqual(EncodeDate(2026, 1, 2) + EncodeTime(3, 4, 5, 0), Document.CreationDate, 1 / SecsPerDay);
  Assert.AreEqual(60, Document.CreationOffsetMinutes);
  Assert.IsFalse(Document.HasModificationDate, 'HasModificationDate');
end;

procedure TPdfContentTests.TestOutlineTreeWithPageIndexes;
begin
  const Document = OpenReader(TPdfContentOptions.Default).Document;

  Assert.AreEqual(1, Integer(Length(Document.Outline)));
  Assert.AreEqual('Chapter', Document.Outline[0].Title);
  Assert.IsTrue(Document.Outline[0].HasPageIndex, 'chapter has a page');
  Assert.AreEqual(1, Document.Outline[0].PageIndex);

  Assert.AreEqual(1, Integer(Length(Document.Outline[0].Children)));
  Assert.AreEqual('Section', Document.Outline[0].Children[0].Title);
  Assert.AreEqual(0, Document.Outline[0].Children[0].PageIndex);
  Assert.AreEqual(0, Integer(Length(Document.Outline[0].Children[0].Children)));
end;

procedure TPdfContentTests.TestFieldTree;
begin
  const Document = OpenReader(TPdfContentOptions.Default).Document;

  Assert.AreEqual(2, Integer(Length(Document.Fields)));
  Assert.AreEqual('form', Document.Fields[0].FullName);
  Assert.AreEqual(Ord(TPdfFieldKind.NonTerminal), Ord(Document.Fields[0].Kind));
  Assert.AreEqual(1, Integer(Length(Document.Fields[0].Children)));
  Assert.AreEqual('form.name', Document.Fields[0].Children[0].FullName);
  Assert.AreEqual(Ord(TPdfFieldKind.Text), Ord(Document.Fields[0].Children[0].Kind));
  Assert.AreEqual('Anna', Document.Fields[0].Children[0].Value);

  Assert.AreEqual('agree', Document.Fields[1].FullName);
  Assert.AreEqual(Ord(TPdfFieldKind.CheckBox), Ord(Document.Fields[1].Kind));
  Assert.AreEqual('Yes', Document.Fields[1].Value);
end;

procedure TPdfContentTests.TestAttachmentsAreMetadataOnly;
begin
  const Document = OpenReader(TPdfContentOptions.Default).Document;

  Assert.AreEqual(1, Integer(Length(Document.Attachments)));
  Assert.AreEqual('a.xml', Document.Attachments[0].FileName);
  Assert.AreEqual('An invoice', Document.Attachments[0].Description);
  Assert.IsTrue(Document.Attachments[0].HasSize, 'HasSize');
  Assert.AreEqual(Int64(4), Document.Attachments[0].Size);
  Assert.AreEqual('text/xml', Document.Attachments[0].MimeSubtype);
end;

procedure TPdfContentTests.TestPageSizeAndLabel;
begin
  const Reader = OpenReader(TPdfContentOptions.Default);

  const Upright = Reader.ReadPage(0);
  try
    Assert.AreEqual(0, Upright.Index);
    Assert.AreEqual('i', Upright.Label_);
    Assert.AreEqual(200.0, Double(Upright.Width), Tolerance);
    Assert.AreEqual(200.0, Double(Upright.Height), Tolerance);
    Assert.AreEqual(0, Upright.Rotation);
  finally
    Upright.Free;
  end;

  // The CropBox is 100 x 200; at /Rotate 90 the shown page is 200 wide and 100 high
  const Rotated = Reader.ReadPage(1);
  try
    Assert.AreEqual(1, Rotated.Index);
    Assert.AreEqual('ii', Rotated.Label_);
    Assert.AreEqual(200.0, Double(Rotated.Width), Tolerance);
    Assert.AreEqual(100.0, Double(Rotated.Height), Tolerance);
    Assert.AreEqual(90, Rotated.Rotation);
  finally
    Rotated.Free;
  end;
end;

procedure TPdfContentTests.TestEnumeratorHonoursPageRange;
begin
  var Options := TPdfContentOptions.Default;
  const Reader = OpenReader(Options);
  var Seen := '';
  for var Page in Reader do
  begin
    Seen := Seen + Page.Index.ToString;
  end;
  Assert.AreEqual('01', Seen, 'all pages');

  FReader := nil;
  Options.StartPage := 2;
  Options.EndPage := 2;
  Seen := '';
  for var Page in OpenReader(Options) do
  begin
    Seen := Seen + Page.Index.ToString;
  end;
  Assert.AreEqual('1', Seen, 'page 2 only');

  FReader := nil;
  Options.StartPage := 2;
  Options.EndPage := 99;
  Seen := '';
  for var Page in OpenReader(Options) do
  begin
    Seen := Seen + Page.Index.ToString;
  end;
  Assert.AreEqual('1', Seen, 'an end beyond the last page stops at the last page');

  FReader := nil;
  Options.StartPage := 3;
  Options.EndPage := 0;
  Seen := '';
  for var Page in OpenReader(Options) do
  begin
    Seen := Seen + Page.Index.ToString;
  end;
  Assert.AreEqual('', Seen, 'a start beyond the last page gives nothing');
end;

procedure TPdfContentTests.TestEnumeratorFreesPreviousPage;
begin
  const Reader = OpenReader(TPdfContentOptions.Default);
  const Baseline = TPdfPageContent.LiveCount;

  var Highest := 0;
  var Pages := 0;
  for var Page in Reader do
  begin
    Inc(Pages);
    Highest := Max(Highest, TPdfPageContent.LiveCount - Baseline);
  end;

  Assert.AreEqual(2, Pages);
  Assert.AreEqual(1, Highest, 'at most one page is alive at a time');
  Assert.AreEqual(Baseline, TPdfPageContent.LiveCount, 'the last page is freed with the enumerator');
end;

procedure TPdfContentTests.TestPageCopyOutlivesDocument;
begin
  var Page := OpenReader(TPdfContentOptions.Default).ReadPage(0);
  try
    FReader := nil;
    FDocument := nil;

    Assert.AreEqual('i', Page.Label_);
    Assert.AreEqual(200.0, Double(Page.Width), Tolerance);
    Assert.IsTrue(Page.Text.Contains('First'), 'text');
  finally
    Page.Free;
  end;
end;

procedure TPdfContentTests.TestPlainTextEqualsExtractTextSorted;
begin
  const Reader = OpenReader(TPdfContentOptions.Default);

  var TextOptions := TPdfTextOptions.Default;
  TextOptions.SortByPosition := True;
  TextOptions.StartPage := 1;
  TextOptions.EndPage := 1;
  const Expected = FDocument.ExtractText(TextOptions);

  const Page = Reader.ReadPage(0);
  try
    Assert.AreEqual(Expected, Page.Text);
    const FirstAt = Pos('First', Page.Text);
    const SecondAt = Pos('Second', Page.Text);
    Assert.IsTrue((FirstAt > 0) and (FirstAt < SecondAt), 'the upper line comes first although it was drawn last');
  finally
    Page.Free;
  end;
end;

procedure TPdfContentTests.TestTextDetailNoneGivesNoText;
begin
  var Options := TPdfContentOptions.Default;
  Options.TextDetail := TPdfTextDetail.None;

  const Page = OpenReader(Options).ReadPage(0);
  try
    Assert.AreEqual('', Page.Text);
    Assert.AreEqual(200.0, Double(Page.Width), Tolerance);
  finally
    Page.Free;
  end;
end;

procedure TPdfContentTests.TestReadPageRejectsABadIndex;
begin
  OpenReader(TPdfContentOptions.Default);

  Assert.WillRaise(ReadPageTooHigh, EArgumentOutOfRangeException);
  Assert.WillRaise(ReadPageNegative, EArgumentOutOfRangeException);
end;

procedure TPdfContentTests.TestCyclicOutlineTerminates;
begin
  // The item 4 is its own first child
  const Builder = OutlineBuilder;
  try
    Builder.AddObject(3, '<< /Type /Outlines /First 4 0 R /Last 4 0 R >>');
    Builder.AddObject(4, '<< /Title (A) /Parent 3 0 R /First 4 0 R /Last 4 0 R >>');
    const Document = OpenBuilder(Builder).Document;

    Assert.AreEqual(1, Integer(Length(Document.Outline)));
    Assert.AreEqual('A', Document.Outline[0].Title);
    Assert.AreEqual(0, Integer(Length(Document.Outline[0].Children)), 'the repeated item is dropped');
  finally
    Builder.Free;
  end;
end;

procedure TPdfContentTests.TestOutlineWithRepeatedItemsIsReadOnce;
begin
  // A has the children B and C, and both have A as their first child: without a visited set the walk grows with 2 ^ depth
  const Builder = OutlineBuilder;
  try
    Builder.AddObject(3, '<< /Type /Outlines /First 4 0 R /Last 4 0 R >>');
    Builder.AddObject(4, '<< /Title (A) /Parent 3 0 R /First 6 0 R /Last 7 0 R >>');
    Builder.AddObject(6, '<< /Title (B) /Parent 4 0 R /Next 7 0 R /First 4 0 R /Last 4 0 R >>');
    Builder.AddObject(7, '<< /Title (C) /Parent 4 0 R /First 4 0 R /Last 4 0 R >>');
    const Document = OpenBuilder(Builder).Document;

    Assert.AreEqual(1, Integer(Length(Document.Outline)));
    Assert.AreEqual(2, Integer(Length(Document.Outline[0].Children)));
    Assert.AreEqual(0, Integer(Length(Document.Outline[0].Children[0].Children)));
    Assert.AreEqual(0, Integer(Length(Document.Outline[0].Children[1].Children)));
  finally
    Builder.Free;
  end;
end;

procedure TPdfContentTests.TestDeepOutlineIsCut;
begin
  const ChainLength = 10000;
  const FirstItem = 10;
  const Builder = OutlineBuilder;
  try
    Builder.AddObject(3, Format('<< /Type /Outlines /First %d 0 R /Last %d 0 R >>', [FirstItem, FirstItem]));
    for var Position := 0 to ChainLength - 1 do
    begin
      const Number = FirstItem + Position;
      if Position < ChainLength - 1 then
      begin
        Builder.AddObject(Number, Format('<< /Title (Level %d) /First %d 0 R /Last %d 0 R >>', [Position, Number + 1, Number + 1]));
      end
      else
      begin
        Builder.AddObject(Number, Format('<< /Title (Level %d) >>', [Position]));
      end;
    end;
    const Document = OpenBuilder(Builder).Document;

    Assert.AreEqual(256, DepthOf(Document.Outline), 'the outline is cut at the depth limit');
    Assert.AreEqual('Level 0', Document.Outline[0].Title);
  finally
    Builder.Free;
  end;
end;

procedure TPdfContentTests.TestCyclicFieldKidsTerminate;
begin
  const Builder = TTestPdfBuilder.Create;
  try
    Builder.AddObject(1, '<< /Type /Catalog /Pages 2 0 R /AcroForm << /Fields [3 0 R] >> >>');
    Builder.AddObject(2, '<< /Type /Pages /Kids [5 0 R] /Count 1 >>');
    Builder.AddObject(3, '<< /T (loop) /Kids [3 0 R] >>');
    Builder.AddObject(5, '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 200 200] /Resources << >> >>');
    Builder.SetRoot(1);
    const Document = OpenBuilder(Builder).Document;

    Assert.IsTrue(Length(Document.Fields) <= 1, 'the field tree is read');
  finally
    Builder.Free;
  end;
end;

procedure TPdfContentTests.TestFieldKidListedTwiceIsReadOnce;
begin
  // Every level that lists its kid twice would double the nodes: 4095 of them for these levels
  const Levels = 11;
  const FirstField = 10;
  const Builder = TTestPdfBuilder.Create;
  try
    Builder.AddObject(1, Format('<< /Type /Catalog /Pages 2 0 R /AcroForm << /Fields [%d 0 R] >> >>', [FirstField]));
    Builder.AddObject(2, '<< /Type /Pages /Kids [5 0 R] /Count 1 >>');
    Builder.AddObject(5, '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 200 200] /Resources << >> >>');
    for var Level := 0 to Levels - 1 do
    begin
      const Next = FirstField + Level + 1;
      Builder.AddObject(FirstField + Level, Format('<< /T (n) /Kids [%d 0 R %d 0 R] >>', [Next, Next]));
    end;
    Builder.AddObject(FirstField + Levels, '<< /T (end) /FT /Tx >>');
    Builder.SetRoot(1);
    const Document = OpenBuilder(Builder).Document;

    var Nodes := Document.Fields;
    var Depth := 0;
    while Length(Nodes) > 0 do
    begin
      Assert.AreEqual(1, Integer(Length(Nodes)), Format('level %d lists its field once', [Depth]));
      Inc(Depth);
      Nodes := Nodes[0].Children;
    end;
    Assert.AreEqual(Levels + 1, Depth);
  finally
    Builder.Free;
  end;
end;

procedure TPdfContentTests.TestImagesKeepsThePageAlive;
begin
  // images-reuse.pdf page 0 has seven placements
  FDocument := TPdfDocument.Load(TCorpus.PdfPath('generated/extract/images-reuse.pdf'), TPdfLoadOptions.Default);
  var Images := TPdfContent.Open(FDocument, TPdfContentOptions.Default).Images(0);
  FDocument := nil;

  Assert.AreEqual(7, Integer(Length(Images.Images)));
  Assert.AreNotEqual(Ord(TPdfImageDataFormat.None), Ord(Images.GetData(0).Format), 'the data is read after the document is released');
end;

procedure TPdfContentTests.TestImagesRejectsABadIndex;
begin
  OpenReader(TPdfContentOptions.Default);

  Assert.WillRaise(ImagesOfPageTooHigh, EArgumentOutOfRangeException);
end;

end.
