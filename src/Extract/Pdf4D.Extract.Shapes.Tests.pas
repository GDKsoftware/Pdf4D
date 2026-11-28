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
  Pdf4D.Common.Defines,
  Pdf4D.Extract.Content.Interfaces;

type
  [TestFixture]
  TPdfShapesTests = class
  private
    const Tolerance = 0.01;
    const ShapesFile = 'generated/extract/shapes.pdf';
    const ImagesFile = 'generated/extract/images-reuse.pdf';

  private
    FLog: TStringList;
    FReader: IPdfContentReader;
    FPages: TObjectList<TPdfPageContent>;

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
  end;

implementation

uses
  Pdf4D.Api.Document,
  Pdf4D.Extract.Content,
  Pdf4D.Extract.Images.Interfaces,
  Pdf4D.Tests.Corpus;

procedure TPdfShapesTests.Setup;
begin
  FLog := TStringList.Create;
  FPages := TObjectList<TPdfPageContent>.Create;
end;

procedure TPdfShapesTests.TearDown;
begin
  FPages.Free;
  FReader := nil;
  FLog.Free;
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

end.
