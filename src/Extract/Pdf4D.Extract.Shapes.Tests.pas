// Copyright 2026 GDK Software
// Licensed under the Apache License, Version 2.0; see the LICENSE file.
unit Pdf4D.Extract.Shapes.Tests;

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
  Pdf4D.Tests.PdfBuilder;

type
  [TestFixture]
  [Category('Extended')]
  TPdfShapesTests = class
  private
    const Tolerance = 0.01;
    const ShapesFile = 'generated/extract/shapes.pdf';
    const ImagesFile = 'generated/extract/images-reuse.pdf';

  private
    FLog: TStringList;
    FReader: IPdfContentReader;
    FPages: TObjectList<TPdfPageContent>;
    // The streams of the built documents; a document reads its stream until it is released
    FStreams: TObjectList<TStream>;
    FDocument: IPdfDocument;

    // The shapes of a page of 400 x 200 (or the page that PageExtra describes) with the given content
    function ShapesOfContent(const Content: string; const PageExtra: string = '/MediaBox [0 0 400 200]'): TArray<TPdfContentShape>;
    procedure RecordLog(const Level: TPdfLogLevel; const Message: string);
    function GraphicsOptions: TPdfContentOptions;
    function ReadPage(const RelativePath: string; const PageIndex: Integer; const Options: TPdfContentOptions): TPdfPageContent;
    function CountLogLinesAbout(const Fragment: string): Integer;
    procedure CheckLine(const Shape: TPdfContentShape; const FromX, FromY, ToX, ToY, LineWidth: Double);
    procedure CheckRectangle(const Shape: TPdfContentShape; const Left, Top, Width, Height: Double; const IsStroked, IsFilled: Boolean);

  public
    [Setup]
    procedure Setup;

    [TearDown]
    procedure TearDown;

    [Test]
    procedure TestStrokedLinesBecomeLines;

    [Test]
    procedure TestRectanglesFilledAndStroked;

    [Test]
    procedure TestThinFilledRectIsLine;

    [Test]
    procedure TestClosedPathGivesItsClosingLine;

    [Test]
    procedure TestCurvedPathIsDropped;

    [Test]
    procedure TestType3GlyphsAreNoShapes;

    [Test]
    procedure TestShapeLimitPerPage;

    [Test]
    procedure TestShapesOnlyWhenAsked;

    [Test]
    procedure TestImagesInModelEqualImageApi;

    // A path that is only a clip, and a path that n ends, give nothing; a clip followed by a stroke is a shape
    [Test]
    procedure TestClipOnlyPathGivesNoShape;

    [Test]
    procedure TestPathEndedByNGivesNoShape;

    [Test]
    procedure TestClipThenStrokeIsAShape;

    [Test]
    procedure TestShapesUnderAScalingCtm;

    [Test]
    procedure TestRuleThresholdIsMeasuredAfterTheCtm;

    [Test]
    procedure TestShapesOnARotatedPageWithACropBoxOffset;

    [Test]
    procedure TestHugeLineWidthStaysFinite;

    // A shape whose place is not a finite number is left out, and the shapes after it are listed
    [Test]
    procedure TestShapeWithANonFiniteBoxIsLeftOut;

    // A record that is not filled in (limits of 0) gives the defaults, not an empty list
    [Test]
    procedure TestLimitsOfZeroMeanTheDefaults;
  end;

implementation

uses
  Pdf4D.Api.Document,
  Pdf4D.Extract.Content,
  Pdf4D.Extract.Images.Interfaces,
  Pdf4D.Extract.PageSpace,
  Pdf4D.Tests.Corpus;

procedure TPdfShapesTests.Setup;
begin
  FLog := TStringList.Create;
  FPages := TObjectList<TPdfPageContent>.Create;
  FStreams := TObjectList<TStream>.Create;
end;

procedure TPdfShapesTests.TearDown;
begin
  FPages.Free;
  FReader := nil;
  FDocument := nil;
  FStreams.Free;
  FLog.Free;
end;

function TPdfShapesTests.ShapesOfContent(const Content, PageExtra: string): TArray<TPdfContentShape>;
begin
  const Builder = TTestPdfBuilder.Create;
  try
    Builder.AddObject(1, '<< /Type /Catalog /Pages 2 0 R >>');
    Builder.AddObject(2, '<< /Type /Pages /Kids [3 0 R] /Count 1 >>');
    Builder.AddObject(3, Format('<< /Type /Page /Parent 2 0 R %s /Resources << >> /Contents 4 0 R >>', [PageExtra]));
    Builder.AddStreamObject(4, '', TEncoding.ASCII.GetBytes(Content));
    Builder.SetRoot(1);

    const Stream = TBytesStream.Create(Builder.Build(TXrefStyle.Table));
    FStreams.Add(Stream);
    FDocument := TPdfDocument.Load(Stream, TPdfLoadOptions.Default);
    FReader := TPdfContent.Open(FDocument, GraphicsOptions);
    const Page = FReader.ReadPage(0);
    FPages.Add(Page);
    Result := Page.Shapes;
  finally
    Builder.Free;
  end;
end;

procedure TPdfShapesTests.RecordLog(const Level: TPdfLogLevel; const Message: string);
begin
  FLog.Add(Message);
end;

function TPdfShapesTests.GraphicsOptions: TPdfContentOptions;
begin
  Result := TPdfContentOptions.Default;
  Result.IncludeGraphics := True;
end;

function TPdfShapesTests.ReadPage(const RelativePath: string; const PageIndex: Integer; const Options: TPdfContentOptions): TPdfPageContent;
begin
  var LoadOptions := TPdfLoadOptions.Default;
  LoadOptions.OnLog := Self.RecordLog;
  FReader := TPdfContent.Open(TPdfDocument.Load(TCorpus.PdfPath(RelativePath), LoadOptions), Options);
  Result := FReader.ReadPage(PageIndex);
  FPages.Add(Result);
end;

function TPdfShapesTests.CountLogLinesAbout(const Fragment: string): Integer;
begin
  Result := 0;
  for var Line in FLog do
  begin
    if Line.Contains(Fragment) then
    begin
      Inc(Result);
    end;
  end;
end;

procedure TPdfShapesTests.CheckLine(const Shape: TPdfContentShape; const FromX, FromY, ToX, ToY, LineWidth: Double);
begin
  Assert.AreEqual(Ord(TPdfShapeKind.Line), Ord(Shape.Kind), 'Kind');
  Assert.AreEqual(FromX, Double(Shape.From.X), Tolerance, 'From.X');
  Assert.AreEqual(FromY, Double(Shape.From.Y), Tolerance, 'From.Y');
  Assert.AreEqual(ToX, Double(Shape.To_.X), Tolerance, 'To.X');
  Assert.AreEqual(ToY, Double(Shape.To_.Y), Tolerance, 'To.Y');
  Assert.AreEqual(LineWidth, Double(Shape.LineWidth), Tolerance, 'LineWidth');
end;

procedure TPdfShapesTests.CheckRectangle(const Shape: TPdfContentShape; const Left, Top, Width, Height: Double; const IsStroked, IsFilled: Boolean);
begin
  Assert.AreEqual(Ord(TPdfShapeKind.Rectangle), Ord(Shape.Kind), 'Kind');
  Assert.AreEqual(Left, Double(Shape.Box.Left), Tolerance, 'Left');
  Assert.AreEqual(Top, Double(Shape.Box.Top), Tolerance, 'Top');
  Assert.AreEqual(Width, Double(Shape.Box.Width), Tolerance, 'Width');
  Assert.AreEqual(Height, Double(Shape.Box.Height), Tolerance, 'Height');
  Assert.AreEqual(IsStroked, Shape.Stroked, 'Stroked');
  Assert.AreEqual(IsFilled, Shape.Filled, 'Filled');
end;

procedure TPdfShapesTests.TestStrokedLinesBecomeLines;
begin
  const Page = ReadPage(ShapesFile, 0, GraphicsOptions);

  Assert.AreEqual(6, Integer(Length(Page.Shapes)));
  CheckLine(Page.Shapes[0], 50, 100, 250, 100, 1);
  CheckLine(Page.Shapes[1], 50, 200, 250, 200, 1);
  CheckLine(Page.Shapes[2], 50, 100, 50, 200, 1);
  CheckLine(Page.Shapes[3], 250, 100, 250, 200, 1);
  CheckLine(Page.Shapes[4], 100, 300, 150, 300, 3);
  CheckLine(Page.Shapes[5], 150, 300, 150, 250, 3);
  for var Shape in Page.Shapes do
  begin
    Assert.IsTrue(Shape.Stroked, 'a line of a stroked path is stroked');
    Assert.IsFalse(Shape.Filled, 'a line of a stroked path is not filled');
  end;
end;

procedure TPdfShapesTests.TestRectanglesFilledAndStroked;
begin
  const Page = ReadPage(ShapesFile, 1, GraphicsOptions);

  CheckRectangle(Page.Shapes[0], 60, 300, 80, 40, True, False);
  Assert.AreEqual(2.0, Double(Page.Shapes[0].LineWidth), Tolerance, 'stroke width');
  CheckRectangle(Page.Shapes[1], 160, 300, 50, 40, False, True);
  CheckRectangle(Page.Shapes[2], 260, 300, 60, 40, True, True);
  Assert.AreEqual(3.0, Double(Page.Shapes[2].LineWidth), Tolerance, 'stroke width of the filled and stroked rectangle');
  // 1.6 pt is above the limit of a rule
  CheckRectangle(Page.Shapes[6], 30, 128.4, 100, 1.6, False, True);
end;

procedure TPdfShapesTests.TestThinFilledRectIsLine;
begin
  const Page = ReadPage(ShapesFile, 1, GraphicsOptions);

  // A horizontal rule of 0.5 pt, a vertical one of 1 pt and one of exactly 1.5 pt
  CheckLine(Page.Shapes[3], 20, 249.75, 220, 249.75, 0.5);
  CheckLine(Page.Shapes[4], 300.5, 300, 300.5, 200, 1);
  CheckLine(Page.Shapes[5], 30, 149.25, 130, 149.25, 1.5);
  Assert.IsTrue(Page.Shapes[3].Filled, 'a rule is filled');
  Assert.IsFalse(Page.Shapes[3].Stroked, 'a rule is not stroked');
end;

procedure TPdfShapesTests.TestClosedPathGivesItsClosingLine;
begin
  const Page = ReadPage(ShapesFile, 1, GraphicsOptions);

  Assert.AreEqual(10, Integer(Length(Page.Shapes)));
  CheckLine(Page.Shapes[7], 20, 380, 40, 380, 1);
  CheckLine(Page.Shapes[8], 40, 380, 40, 360, 1);
  CheckLine(Page.Shapes[9], 40, 360, 20, 380, 1);
  Assert.AreEqual(0, CountLogLinesAbout('without initial MoveTo'), 'h uses the current point of the path');
end;

procedure TPdfShapesTests.TestCurvedPathIsDropped;
begin
  const Page = ReadPage(ShapesFile, 2, GraphicsOptions);

  // Only the plain line is left: the curve, the lines before a curve and a rectangle in a path with a curve are all dropped
  Assert.AreEqual(1, Integer(Length(Page.Shapes)));
  CheckLine(Page.Shapes[0], 20, 20, 380, 20, 1);
  Assert.AreEqual(0, CountLogLinesAbout('without initial MoveTo'), 'curves and h use the current point of the path');
end;

procedure TPdfShapesTests.TestType3GlyphsAreNoShapes;
begin
  const Page = ReadPage(ShapesFile, 3, GraphicsOptions);

  Assert.AreEqual(1, Integer(Length(Page.Shapes)), 'only the line, not the squares of the glyphs');
  CheckLine(Page.Shapes[0], 20, 380, 100, 380, 1);
end;

procedure TPdfShapesTests.TestShapeLimitPerPage;
begin
  var Options := GraphicsOptions;
  Options.MaxShapesPerPage := 50;
  const Limited = ReadPage(ShapesFile, 4, Options);
  Assert.AreEqual(50, Integer(Length(Limited.Shapes)));
  Assert.AreEqual(1, CountLogLinesAbout('shapes'), 'one log line for the page');

  FLog.Clear;
  const Full = ReadPage(ShapesFile, 4, GraphicsOptions);
  Assert.AreEqual(DefaultMaxShapesPerPage, Integer(Length(Full.Shapes)));
  Assert.AreEqual(1, CountLogLinesAbout('shapes'), 'one log line for the page');
end;

procedure TPdfShapesTests.TestShapesOnlyWhenAsked;
begin
  const Without = ReadPage(ShapesFile, 0, TPdfContentOptions.Default);
  Assert.AreEqual(0, Integer(Length(Without.Shapes)), 'IncludeGraphics is off by default');

  var ShapesOnly := GraphicsOptions;
  ShapesOnly.IncludeImages := False;
  const OnlyShapes = ReadPage(ImagesFile, 0, ShapesOnly);
  Assert.AreEqual(0, Integer(Length(OnlyShapes.Images)), 'no images without IncludeImages');

  const WithImages = ReadPage(ImagesFile, 0, TPdfContentOptions.Default);
  Assert.AreEqual(7, Integer(Length(WithImages.Images)), 'images with IncludeImages');
  Assert.AreEqual(0, Integer(Length(WithImages.Shapes)), 'still no shapes');
end;

procedure TPdfShapesTests.TestImagesInModelEqualImageApi;
begin
  const Page = ReadPage(ImagesFile, 0, GraphicsOptions);
  const Expected = FReader.Images(0).Images;

  Assert.AreEqual(Integer(Length(Expected)), Integer(Length(Page.Images)));
  for var Index := 0 to High(Expected) do
  begin
    const Left = Expected[Index];
    const Right = Page.Images[Index];
    Assert.AreEqual(Left.Index, Right.Index, 'Index');
    Assert.AreEqual(Double(Left.Box.Left), Double(Right.Box.Left), Tolerance, 'Left');
    Assert.AreEqual(Double(Left.Box.Top), Double(Right.Box.Top), Tolerance, 'Top');
    Assert.AreEqual(Double(Left.Box.Right), Double(Right.Box.Right), Tolerance, 'Right');
    Assert.AreEqual(Double(Left.Box.Bottom), Double(Right.Box.Bottom), Tolerance, 'Bottom');
    Assert.IsTrue(Left.Matrix.IsEqual(Right.Matrix), 'Matrix');
    Assert.AreEqual(Left.PixelWidth, Right.PixelWidth, 'PixelWidth');
    Assert.AreEqual(Left.ObjectNumber, Right.ObjectNumber, 'ObjectNumber');
    Assert.AreEqual(Left.IsInline, Right.IsInline, 'IsInline');
    Assert.AreEqual(string.Join(',', Left.Filters), string.Join(',', Right.Filters), 'Filters');
  end;
end;

procedure TPdfShapesTests.TestClipOnlyPathGivesNoShape;
begin
  Assert.AreEqual(0, Integer(Length(ShapesOfContent('20 20 100 50 re W n'))), 're W n only clips');
  Assert.AreEqual(1, Integer(Length(ShapesOfContent('q 20 20 100 50 re W n 30 30 40 10 re f Q'))), 'the rectangle after the clip is a shape');
end;

procedure TPdfShapesTests.TestPathEndedByNGivesNoShape;
begin
  const Shapes = ShapesOfContent('10 10 m 100 10 l n 10 50 m 100 50 l S');

  Assert.AreEqual(1, Integer(Length(Shapes)), 'only the path that is stroked');
  CheckLine(Shapes[0], 10, 150, 100, 150, 1);
end;

procedure TPdfShapesTests.TestClipThenStrokeIsAShape;
begin
  const Shapes = ShapesOfContent('20 20 100 50 re W S');

  Assert.AreEqual(1, Integer(Length(Shapes)), 'W does not take the path away from the stroke');
  CheckRectangle(Shapes[0], 20, 130, 100, 50, True, False);
end;

procedure TPdfShapesTests.TestShapesUnderAScalingCtm;
begin
  // A line of 1 unit wide under a scale of 2 is 2 pt wide on the page
  const Shapes = ShapesOfContent('2 0 0 2 0 0 cm 1 w 10 10 m 60 10 l S');

  Assert.AreEqual(1, Integer(Length(Shapes)));
  CheckLine(Shapes[0], 20, 180, 120, 180, 2);
end;

procedure TPdfShapesTests.TestRuleThresholdIsMeasuredAfterTheCtm;
begin
  // 2 units high is above the limit of 1.5 pt, but under a scale of 0.5 it is 1 pt on the page: a rule
  const Scaled = ShapesOfContent('0.5 0 0 0.5 0 0 cm 0 0 400 2 re f');
  Assert.AreEqual(1, Integer(Length(Scaled)));
  Assert.AreEqual(Ord(TPdfShapeKind.Line), Ord(Scaled[0].Kind), 'a rule after the scale');
  Assert.AreEqual(1.0, Double(Scaled[0].LineWidth), Tolerance, 'the short side after the scale');

  const Plain = ShapesOfContent('0 0 400 2 re f');
  Assert.AreEqual(1, Integer(Length(Plain)));
  Assert.AreEqual(Ord(TPdfShapeKind.Rectangle), Ord(Plain[0].Kind), '2 pt is not a rule');
end;

// /Rotate 90 and a CropBox of 100 x 200 at (10, 20): a point (x, y) of the page is shown at (y - 20, x - 10)
procedure TPdfShapesTests.TestShapesOnARotatedPageWithACropBoxOffset;
begin
  const Shapes = ShapesOfContent('1 w 30 40 m 80 40 l S 30 100 50 20 re S', '/MediaBox [0 0 300 300] /CropBox [10 20 110 220] /Rotate 90');

  Assert.AreEqual(2, Integer(Length(Shapes)));
  CheckLine(Shapes[0], 20, 20, 20, 70, 1);
  CheckRectangle(Shapes[1], 80, 20, 20, 50, True, False);
end;

procedure TPdfShapesTests.TestHugeLineWidthStaysFinite;
begin
  const Shapes = ShapesOfContent('100000000000000000000 0 0 100000000000000000000 0 0 cm 100000000000000000000 w 1 1 m 2 1 l S');

  for var Shape in Shapes do
  begin
    Assert.IsFalse(Shape.LineWidth.IsInfinity or Shape.LineWidth.IsNan, 'the line width is a finite number');
  end;
end;

procedure TPdfShapesTests.TestShapeWithANonFiniteBoxIsLeftOut;
begin
  const Huge = '100000000000000000000 0 0 100000000000000000000 0 0 cm';
  const Shapes = ShapesOfContent(Format('q %s %s 0 0 10 10 re f Q 20 20 30 30 re f', [Huge, Huge]));

  Assert.IsTrue(Length(Shapes) >= 1, 'The rectangle after the huge one is listed');
  for var Shape in Shapes do
  begin
    Assert.IsTrue(TPdfPageSpace.IsFinite(Shape.Box), 'The box of a shape is finite');
  end;
  Assert.AreEqual(20.0, Double(Shapes[High(Shapes)].Box.Left), Tolerance, 'The last shape is the rectangle after Q');
end;

procedure TPdfShapesTests.TestLimitsOfZeroMeanTheDefaults;
begin
  var Options := Default(TPdfContentOptions);
  Options.IncludeImages := True;
  Options.IncludeGraphics := True;

  const Shapes = ReadPage(ShapesFile, 4, Options);
  Assert.AreEqual(DefaultMaxShapesPerPage, Integer(Length(Shapes.Shapes)), 'MaxShapesPerPage of 0 is the default');

  const Images = ReadPage(ImagesFile, 0, Options);
  Assert.AreEqual(7, Integer(Length(Images.Images)), 'MaxImagesPerPage of 0 is the default');
  Assert.IsFalse(FReader.Images(0).GetData(0).Downscaled, 'MaxImagePixels of 0 is the default');
end;

end.
