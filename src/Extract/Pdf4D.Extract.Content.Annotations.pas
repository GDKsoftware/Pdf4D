// Copyright 2026 GDK Software
// Licensed under the Apache License, Version 2.0; see the LICENSE file.
unit Pdf4D.Extract.Content.Annotations;

{$EXCESSPRECISION OFF}

interface

uses
  System.SysUtils,
  System.Types,
  System.Generics.Collections,
  Pdf4D.Api.Page.Interfaces,
  Pdf4D.Common.Log,
  Pdf4D.Common.Quad,
  Pdf4D.Cos.Dictionary,
  Pdf4D.Extract.Content.Interfaces,
  Pdf4D.Extract.PageSpace,
  Pdf4D.Model.Document,
  Pdf4D.Model.Field,
  Pdf4D.Model.Rectangle;

type
  // The four corners of a link quad in page coordinates, in the order around the quad whatever order the file lists them in
  TPdfCornerQuad = record
    Corners: array[0..3] of TPointF;
    Bounds: TRectF;

    class function Create(const Quad: TPdfQuad; const Space: TPdfPageSpace): TPdfCornerQuad; static;
    // Whether the point is on the same side of all four edges. A point on the boundary is inside.
    function Contains(const Point: TPointF): Boolean;
  end;

  // The centres of the words of a page in a grid, so that the words under a quad are found without a test of every word
  TPdfWordGrid = class
  private
    const MaxCellsPerSide = 256;

  private
    FCentres: TArray<TPointF>;
    FSide: Integer;
    FLeft: Double;
    FTop: Double;
    FCellWidth: Double;
    FCellHeight: Double;
    // The words of cell n are FCellWords[FCellStart[n] .. FCellStart[n + 1] - 1]
    FCellStart: TArray<Integer>;
    FCellWords: TArray<Integer>;
    // The words that CollectIn added since the last ForgetCollected
    FIsCollected: TArray<Boolean>;
    FWordTests: Int64;

    function CellOf(const Point: TPointF): Integer;
    function ColumnOf(const X: Double): Integer;
    function RowOf(const Y: Double): Integer;
    procedure FindExtent;
    procedure FillCells;

  public
    constructor Create(const WordBoxes: TArray<TRectF>);

    // Adds the index of every word whose centre lies in the quad to Hits, unless a call since the last ForgetCollected added it
    // already; the order is not defined
    procedure CollectIn(const Quad: TPdfCornerQuad; const Hits: TList<Integer>);
    // Makes the words of Hits, which CollectIn filled, new again for the next calls of CollectIn
    procedure ForgetCollected(const Hits: TList<Integer>);

    // The work that the quads cost: one for every grid cell that a call of CollectIn visited and one for every word in it
    property WordTests: Int64 read FWordTests;
  end;

  // The links of a page in page coordinates, with the words that they cover
  TPdfContentLinks = class
  private
    class function WordBoxesOf(const Blocks: TArray<TPdfContentBlock>): TArray<TRectF>; static;
    class function PageQuadsOf(const Link: TPdfLink; const Space: TPdfPageSpace): TArray<TPdfCornerQuad>; static;
    class function BoxOf(const Quads: TArray<TPdfCornerQuad>): TRectF; static;
    class function CoveredWordsOf(const Quads: TArray<TPdfCornerQuad>; const Grid: TPdfWordGrid): TArray<Integer>; static;
    class procedure LogLimit(const Page: IPdfPage; const Log: TPdfLog); static;
    class procedure LogWordTestLimit(const Page: IPdfPage; const Log: TPdfLog); static;

{$IFDEF PDF4D_TESTS}
    class var FWordTestLimitOverride: Int64;
{$ENDIF}

    class function GetWordTestLimit: Int64; static;
    class function IsOverWordTestLimit(const Grid: TPdfWordGrid): Boolean; static;

  public
    // The word index is the position in the depth-first order of Blocks, Lines, Segments and Words. A word belongs to a link when the
    // centre of its box lies in one of the quads of the link. A page lists at most MaxLinksPerPage links; for more annotations than that
    // the log gets one line. The quads of a page look at no more than WordTestLimit words and grid cells together: the link that goes over
    // it and the links after it are listed without words, with one line in the log. The log may be nil.
    class function Build(const Page: IPdfPage; const Space: TPdfPageSpace; const Blocks: TArray<TPdfContentBlock>;
                         const Log: TPdfLog): TArray<TPdfContentLink>; static;

{$IFDEF PDF4D_TESTS}
    // The most words and grid cells that the quads of the links of one page look at. Writable only when PDF4D_TESTS is defined (tests): set it to 0 to
    // restore the default MaxWordTestsPerPage. It is not thread-safe to change while a page is being read.
    class property WordTestLimit: Int64 read GetWordTestLimit write FWordTestLimitOverride;
{$ELSE}
    // The most words and grid cells that the quads of the links of one page look at: MaxWordTestsPerPage
    class property WordTestLimit: Int64 read GetWordTestLimit;
{$ENDIF}
  end;

  // A widget of a field before it is placed in the space of its page
  TPdfWidgetPlace = record
    FieldName: string;
    Kind: TPdfFieldKind;
    Value: string;
    Rect: TPdfRectangle;
  end;

  // The widgets of the form of a document by page. A widget is on the page that its /P names; a widget without a valid /P is on the page
  // whose /Annots lists it, and a widget that no page lists is left out. The index is made on first use and then reused for every page.
  // A widget or a page that cannot be read is left out (one log line for the document); the other widgets and pages are not affected.
  TPdfWidgetIndex = class
  private
    FDocument: TPDDocument;
    FPlaces: TObjectDictionary<Integer, TList<TPdfWidgetPlace>>;
    FPageOfAnnotation: TDictionary<TCosDictionary, Integer>;
    FIsBuilt: Boolean;
    FHasLoggedFailure: Boolean;

    procedure Build;
    procedure BuildFromFormFields;
    procedure LogFailure(const What: string; const Failure: Exception);
    procedure AddWidgetsOf(const Field: TPDField);
    procedure TryAddWidget(const Field: TPDField; const Widget: TCosDictionary);
    procedure AddWidget(const Field: TPDField; const Widget: TCosDictionary);
    function TryFindPageIndex(const Widget: TCosDictionary; out PageIndex: Integer): Boolean;
    function TryFindPageFromParent(const Widget: TCosDictionary; out PageIndex: Integer): Boolean;
    function TryFindPageFromAnnotations(const Widget: TCosDictionary; out PageIndex: Integer): Boolean;
    procedure IndexAnnotationsOfPages;
    procedure IndexAnnotationsOfPage(const PageIndex: Integer);
    class function ValueOf(const Field: TPDField): string; static;

  public
    // The document is not owned and must outlive the index
    constructor Create(const Document: TPDDocument);
    destructor Destroy; override;

    function WidgetsOf(const PageIndex: Integer; const Space: TPdfPageSpace): TArray<TPdfContentWidget>;
  end;

implementation

uses
  System.Math,
  Pdf4D.Common.Defines,
  Pdf4D.Cos.Names,
  Pdf4D.Cos.PdfArray,
  Pdf4D.Model.AcroForm,
  Pdf4D.Model.Annotation,
  Pdf4D.Model.Page;

const
  // The core reads this many annotations of a page and leaves the others out
  MaxLinksPerPage = DefaultMaxAnnotations;
  // The words and grid cells that the quads of the links of one page may look at together. A link looks at the grid cells under each
  // of its quads and at the words in them, so a page of ordinary links stays far below it.
  MaxWordTestsPerPage: Int64 = 100000000;
  CornerCount = 4;

{ TPdfCornerQuad }

// The corners are put in the order of their angle around the centre of the quad. The core gives them in the order of the files of real
// viewers (top left, top right, bottom left, bottom right), but a file that follows the specification lists them counterclockwise, and
// the side test needs the order around the quad.
class function TPdfCornerQuad.Create(const Quad: TPdfQuad; const Space: TPdfPageSpace): TPdfCornerQuad;
begin
  var Shown: array[0..3] of TPointF;
  Shown[0] := Space.ToPage(Quad.P1);
  Shown[1] := Space.ToPage(Quad.P2);
  Shown[2] := Space.ToPage(Quad.P3);
  Shown[3] := Space.ToPage(Quad.P4);

  var CentreX := 0.0;
  var CentreY := 0.0;
  for var Index := 0 to CornerCount - 1 do
  begin
    CentreX := CentreX + Shown[Index].X / CornerCount;
    CentreY := CentreY + Shown[Index].Y / CornerCount;
  end;

  var Angles: array[0..3] of Double;
  for var Index := 0 to CornerCount - 1 do
  begin
    Angles[Index] := ArcTan2(Shown[Index].Y - CentreY, Shown[Index].X - CentreX);
    Result.Corners[Index] := Shown[Index];
  end;

  // Insertion sort of four corners by angle
  for var Index := 1 to CornerCount - 1 do
  begin
    var Position := Index;
    while (Position > 0) and (Angles[Position - 1] > Angles[Position]) do
    begin
      const AngleBefore = Angles[Position - 1];
      Angles[Position - 1] := Angles[Position];
      Angles[Position] := AngleBefore;
      const CornerBefore = Result.Corners[Position - 1];
      Result.Corners[Position - 1] := Result.Corners[Position];
      Result.Corners[Position] := CornerBefore;
      Dec(Position);
    end;
  end;

  Result.Bounds := TRectF.Create(Result.Corners[0].X, Result.Corners[0].Y, Result.Corners[0].X, Result.Corners[0].Y);
  for var Index := 1 to CornerCount - 1 do
  begin
    Result.Bounds := TRectF.Create(Min(Result.Bounds.Left, Result.Corners[Index].X), Min(Result.Bounds.Top, Result.Corners[Index].Y),
                                   Max(Result.Bounds.Right, Result.Corners[Index].X), Max(Result.Bounds.Bottom, Result.Corners[Index].Y));
  end;
end;

function TPdfCornerQuad.Contains(const Point: TPointF): Boolean;
begin
  const IsInBounds = ((Point.X >= Bounds.Left) and (Point.X <= Bounds.Right) and (Point.Y >= Bounds.Top) and (Point.Y <= Bounds.Bottom));
  if not IsInBounds then
  begin
    Exit(False);
  end;

  var HasLeftTurn := False;
  var HasRightTurn := False;
  for var Index := 0 to CornerCount - 1 do
  begin
    const From = Corners[Index];
    const To_ = Corners[(Index + 1) mod CornerCount];
    const Cross = (To_.X - From.X) * (Point.Y - From.Y) - (To_.Y - From.Y) * (Point.X - From.X);
    HasLeftTurn := (HasLeftTurn or (Cross > 0));
    HasRightTurn := (HasRightTurn or (Cross < 0));
  end;
  Result := (not (HasLeftTurn and HasRightTurn));
end;

{ TPdfWordGrid }

constructor TPdfWordGrid.Create(const WordBoxes: TArray<TRectF>);
begin
  inherited Create;
  SetLength(FCentres, Length(WordBoxes));
  for var Index := 0 to High(WordBoxes) do
  begin
    const Box = WordBoxes[Index];
    FCentres[Index] := TPointF.Create((Box.Left + Box.Right) / 2, (Box.Top + Box.Bottom) / 2);
  end;

  SetLength(FIsCollected, Length(FCentres));
  FSide := EnsureRange(Trunc(Sqrt(Length(FCentres))), 1, MaxCellsPerSide);
  FindExtent;
  FillCells;
end;

function TPdfWordGrid.ColumnOf(const X: Double): Integer;
begin
  Result := Trunc(EnsureRange((X - FLeft) / FCellWidth, 0.0, FSide - 1.0));
end;

function TPdfWordGrid.RowOf(const Y: Double): Integer;
begin
  Result := Trunc(EnsureRange((Y - FTop) / FCellHeight, 0.0, FSide - 1.0));
end;

function TPdfWordGrid.CellOf(const Point: TPointF): Integer;
begin
  Result := RowOf(Point.Y) * FSide + ColumnOf(Point.X);
end;

// A centre that is not a number belongs to no cell and is never found
procedure TPdfWordGrid.FindExtent;
begin
  var Right := 0.0;
  var Bottom := 0.0;
  var IsFirst := True;
  for var Centre in FCentres do
  begin
    if IsNan(Centre.X) or IsNan(Centre.Y) or IsInfinite(Centre.X) or IsInfinite(Centre.Y) then
    begin
      Continue;
    end;

    if IsFirst then
    begin
      FLeft := Centre.X;
      FTop := Centre.Y;
      Right := Centre.X;
      Bottom := Centre.Y;
      IsFirst := False;
    end
    else
    begin
      FLeft := Min(FLeft, Centre.X);
      FTop := Min(FTop, Centre.Y);
      Right := Max(Right, Centre.X);
      Bottom := Max(Bottom, Centre.Y);
    end;
  end;

  FCellWidth := Max((Right - FLeft) / FSide, 1.0);
  FCellHeight := Max((Bottom - FTop) / FSide, 1.0);
end;

procedure TPdfWordGrid.FillCells;
begin
  const CellCount = FSide * FSide;
  SetLength(FCellStart, CellCount + 1);

  for var Centre in FCentres do
  begin
    if not (IsNan(Centre.X) or IsNan(Centre.Y) or IsInfinite(Centre.X) or IsInfinite(Centre.Y)) then
    begin
      Inc(FCellStart[CellOf(Centre) + 1]);
    end;
  end;
  for var Cell := 1 to CellCount do
  begin
    Inc(FCellStart[Cell], FCellStart[Cell - 1]);
  end;

  SetLength(FCellWords, FCellStart[CellCount]);
  var Fill: TArray<Integer> := Copy(FCellStart, 0, CellCount);
  for var Word := 0 to High(FCentres) do
  begin
    const Centre = FCentres[Word];
    if not (IsNan(Centre.X) or IsNan(Centre.Y) or IsInfinite(Centre.X) or IsInfinite(Centre.Y)) then
    begin
      const Cell = CellOf(Centre);
      FCellWords[Fill[Cell]] := Word;
      Inc(Fill[Cell]);
    end;
  end;
end;

procedure TPdfWordGrid.CollectIn(const Quad: TPdfCornerQuad; const Hits: TList<Integer>);
begin
  const Bounds = Quad.Bounds;
  const HasNonNumberEdge = (IsNan(Bounds.Left) or IsNan(Bounds.Top) or IsNan(Bounds.Right) or IsNan(Bounds.Bottom));
  const IsOutside = (HasNonNumberEdge or (Bounds.Right < FLeft) or (Bounds.Bottom < FTop));
  if IsOutside then
  begin
    Exit;
  end;

  const FirstColumn = ColumnOf(Bounds.Left);
  const LastColumn = ColumnOf(Bounds.Right);
  const FirstRow = RowOf(Bounds.Top);
  const LastRow = RowOf(Bounds.Bottom);
  for var Row := FirstRow to LastRow do
  begin
    for var Column := FirstColumn to LastColumn do
    begin
      const Cell = Row * FSide + Column;
      // The cell counts as well, so that a quad over cells without words costs what the walk over them costs
      Inc(FWordTests, 1 + FCellStart[Cell + 1] - FCellStart[Cell]);
      for var Position := FCellStart[Cell] to FCellStart[Cell + 1] - 1 do
      begin
        const Word = FCellWords[Position];
        // A word is added once, however many quads cover it: Hits never holds more than the words of the page
        if (not FIsCollected[Word]) and Quad.Contains(FCentres[Word]) then
        begin
          FIsCollected[Word] := True;
          Hits.Add(Word);
        end;
      end;
    end;
  end;
end;

procedure TPdfWordGrid.ForgetCollected(const Hits: TList<Integer>);
begin
  for var Word in Hits do
  begin
    FIsCollected[Word] := False;
  end;
end;

{ TPdfContentLinks }

class function TPdfContentLinks.WordBoxesOf(const Blocks: TArray<TPdfContentBlock>): TArray<TRectF>;
begin
  const Boxes = TList<TRectF>.Create;
  try
    for var Block in Blocks do
    begin
      for var Line in Block.Lines do
      begin
        for var Segment in Line.Segments do
        begin
          for var Word in Segment.Words do
          begin
            Boxes.Add(Word.Box);
          end;
        end;
      end;
    end;
    Result := Boxes.ToArray;
  finally
    Boxes.Free;
  end;
end;

class function TPdfContentLinks.PageQuadsOf(const Link: TPdfLink; const Space: TPdfPageSpace): TArray<TPdfCornerQuad>;
begin
  SetLength(Result, Length(Link.Quads));
  for var Index := 0 to High(Link.Quads) do
  begin
    Result[Index] := TPdfCornerQuad.Create(Link.Quads[Index], Space);
  end;
end;

class function TPdfContentLinks.BoxOf(const Quads: TArray<TPdfCornerQuad>): TRectF;
begin
  if Length(Quads) = 0 then
  begin
    Exit(TRectF.Create(0, 0, 0, 0));
  end;

  Result := Quads[0].Bounds;
  for var Quad in Quads do
  begin
    Result := TRectF.Create(Min(Result.Left, Quad.Bounds.Left), Min(Result.Top, Quad.Bounds.Top), Max(Result.Right, Quad.Bounds.Right),
                            Max(Result.Bottom, Quad.Bounds.Bottom));
  end;
end;

class function TPdfContentLinks.GetWordTestLimit: Int64;
begin
{$IFDEF PDF4D_TESTS}
  if FWordTestLimitOverride > 0 then
  begin
    Result := FWordTestLimitOverride;
    Exit;
  end;

{$ENDIF}
  Result := MaxWordTestsPerPage;
end;

class function TPdfContentLinks.IsOverWordTestLimit(const Grid: TPdfWordGrid): Boolean;
begin
  Result := (Grid.WordTests > WordTestLimit);
end;

// The words under the quads in the order of the word index, every word once. No words once the quads of the page have looked at
// WordTestLimit words and grid cells.
class function TPdfContentLinks.CoveredWordsOf(const Quads: TArray<TPdfCornerQuad>; const Grid: TPdfWordGrid): TArray<Integer>;
begin
  const Hits = TList<Integer>.Create;
  try
    for var Quad in Quads do
    begin
      if IsOverWordTestLimit(Grid) then
      begin
        Break;
      end;
      Grid.CollectIn(Quad, Hits);
    end;
    Grid.ForgetCollected(Hits);

    if IsOverWordTestLimit(Grid) then
    begin
      Exit(nil);
    end;
    Hits.Sort;
    Result := Hits.ToArray;
  finally
    Hits.Free;
  end;
end;

class procedure TPdfContentLinks.LogLimit(const Page: IPdfPage; const Log: TPdfLog);
begin
  var Annotations: TCosArray;
  const IsOverLimit = (Assigned(Log) and Page.CosObject.TryGetCosArray(TCosNames.Annots, Annotations) and (Annotations.Count > MaxLinksPerPage));
  if IsOverLimit then
  begin
    Log.Warning('The page has more than %d annotations: the links among the others are not listed', [MaxLinksPerPage]);
  end;
end;

class procedure TPdfContentLinks.LogWordTestLimit(const Page: IPdfPage; const Log: TPdfLog);
begin
  if Assigned(Log) then
  begin
    Log.Warning('The links of page %d cover too many words: the words of the other links are not listed', [Page.Index + 1]);
  end;
end;

class function TPdfContentLinks.Build(const Page: IPdfPage; const Space: TPdfPageSpace; const Blocks: TArray<TPdfContentBlock>;
                                      const Log: TPdfLog): TArray<TPdfContentLink>;
begin
  const Links = Page.Links;
  LogLimit(Page, Log);

  const Grid = TPdfWordGrid.Create(WordBoxesOf(Blocks));
  try
    SetLength(Result, Min(Length(Links), MaxLinksPerPage));
    var Count := 0;
    for var Index := 0 to High(Result) do
    begin
      const Quads = PageQuadsOf(Links[Index], Space);
      const Box = BoxOf(Quads);
      // The boxes of the model are finite: a link whose box is not is left out
      if TPdfPageSpace.IsFinite(Box) then
      begin
        Result[Count].Kind := Links[Index].Kind;
        Result[Count].TargetPageIndex := Links[Index].TargetPageIndex;
        Result[Count].Uri := Links[Index].Uri;
        Result[Count].Box := Box;
        Result[Count].WordIndexes := CoveredWordsOf(Quads, Grid);
        Inc(Count);
      end;
    end;
    SetLength(Result, Count);

    if IsOverWordTestLimit(Grid) then
    begin
      LogWordTestLimit(Page, Log);
    end;
  finally
    Grid.Free;
  end;
end;

{ TPdfWidgetIndex }

constructor TPdfWidgetIndex.Create(const Document: TPDDocument);
begin
  inherited Create;
  FDocument := Document;
  FPlaces := TObjectDictionary<Integer, TList<TPdfWidgetPlace>>.Create([doOwnsValues]);
end;

destructor TPdfWidgetIndex.Destroy;
begin
  FPageOfAnnotation.Free;
  FPlaces.Free;
  inherited;
end;

// A value that cannot be read (a damaged field) is an empty value, as the public field interface has it
class function TPdfWidgetIndex.ValueOf(const Field: TPDField): string;
begin
  try
    Result := Field.ValueAsString;
  except
    on Failure: Exception do
    begin
      if TPdfFailure.IsFatal(Failure) then
      begin
        raise;
      end;
      Result := '';
    end;
  end;
end;

procedure TPdfWidgetIndex.LogFailure(const What: string; const Failure: Exception);
begin
  if TPdfFailure.IsFatal(Failure) then
  begin
    raise Failure;
  end;

  const Log = FDocument.Context.Log;
  if Assigned(Log) and not FHasLoggedFailure then
  begin
    Log.Warning('%s cannot be read and is left out of the widgets: %s', [What, Failure.Message]);
  end;
  FHasLoggedFailure := True;
end;

// The annotations of a page that cannot be read are not indexed; the widgets of the other pages are
procedure TPdfWidgetIndex.IndexAnnotationsOfPage(const PageIndex: Integer);
begin
  try
    const Annotations = FDocument.Pages.Get(PageIndex).Annotations;
    try
      for var Annotation in Annotations do
      begin
        FPageOfAnnotation.TryAdd(Annotation.CosObject, PageIndex);
      end;
    finally
      Annotations.Free;
    end;
  except
    on Failure: Exception do
    begin
      LogFailure(Format('The annotations of page %d', [PageIndex + 1]), Failure);
    end;
  end;
end;

procedure TPdfWidgetIndex.IndexAnnotationsOfPages;
begin
  if Assigned(FPageOfAnnotation) then
  begin
    Exit;
  end;

  FPageOfAnnotation := TDictionary<TCosDictionary, Integer>.Create;
  try
    for var PageIndex := 0 to FDocument.Pages.EnumeratedCount - 1 do
    begin
      IndexAnnotationsOfPage(PageIndex);
    end;
  except
    // No half-made map stays behind: a next use makes it again
    FreeAndNil(FPageOfAnnotation);
    raise;
  end;
end;

function TPdfWidgetIndex.TryFindPageFromParent(const Widget: TCosDictionary; out PageIndex: Integer): Boolean;
begin
  PageIndex := 0;
  var Parent: TCosDictionary;
  if not Widget.TryGetCosDictionary(TCosNames.P, Parent) then
  begin
    Exit(False);
  end;

  try
    PageIndex := FDocument.Pages.IndexOf(Parent);
    Result := True;
  except
    on Failure: EPdfParseException do
    begin
      // The /P of the widget names no page of the tree: the annotations of the pages tell
      Result := False;
    end;
  end;
end;

function TPdfWidgetIndex.TryFindPageFromAnnotations(const Widget: TCosDictionary; out PageIndex: Integer): Boolean;
begin
  IndexAnnotationsOfPages;
  Result := FPageOfAnnotation.TryGetValue(Widget, PageIndex);
end;

function TPdfWidgetIndex.TryFindPageIndex(const Widget: TCosDictionary; out PageIndex: Integer): Boolean;
begin
  Result := (TryFindPageFromParent(Widget, PageIndex) or TryFindPageFromAnnotations(Widget, PageIndex));
end;

procedure TPdfWidgetIndex.AddWidget(const Field: TPDField; const Widget: TCosDictionary);
begin
  const Annotation = TPDAnnotation.Create(Widget);
  try
    var PageIndex: Integer;
    if not (Annotation.HasRect and TryFindPageIndex(Widget, PageIndex)) then
    begin
      Exit;
    end;

    var Place: TPdfWidgetPlace;
    Place.FieldName := Field.FullyQualifiedName;
    Place.Kind := Field.Kind;
    Place.Value := ValueOf(Field);
    Place.Rect := Annotation.Rect;

    var OnPage: TList<TPdfWidgetPlace>;
    if not FPlaces.TryGetValue(PageIndex, OnPage) then
    begin
      OnPage := TList<TPdfWidgetPlace>.Create;
      FPlaces.Add(PageIndex, OnPage);
    end;
    OnPage.Add(Place);
  finally
    Annotation.Free;
  end;
end;

procedure TPdfWidgetIndex.TryAddWidget(const Field: TPDField; const Widget: TCosDictionary);
begin
  try
    AddWidget(Field, Widget);
  except
    on Failure: Exception do
    begin
      LogFailure('A widget', Failure);
    end;
  end;
end;

procedure TPdfWidgetIndex.AddWidgetsOf(const Field: TPDField);
begin
  var Widgets: TArray<TCosDictionary>;
  try
    Widgets := Field.Widgets;
  except
    on Failure: Exception do
    begin
      LogFailure('The widgets of a field', Failure);
      Exit;
    end;
  end;

  for var Widget in Widgets do
  begin
    TryAddWidget(Field, Widget);
  end;
end;

procedure TPdfWidgetIndex.BuildFromFormFields;
begin
  var Form: TPDAcroForm;
  if FDocument.Catalog.TryGetAcroForm(Form) then
  begin
    for var Field in Form.GetFieldTree do
    begin
      if Field.Kind <> TPdfFieldKind.NonTerminal then
      begin
        AddWidgetsOf(Field);
      end;
    end;
  end;
end;

// A widget or a page that cannot be read is left out. When the field tree itself cannot be walked no page has widgets, so that a page
// does not depend on the order in which the pages are read.
procedure TPdfWidgetIndex.Build;
begin
  try
    BuildFromFormFields;
  except
    on Failure: Exception do
    begin
      LogFailure('The form', Failure);
      FPlaces.Clear;
    end;
  end;
  FIsBuilt := True;
end;

function TPdfWidgetIndex.WidgetsOf(const PageIndex: Integer; const Space: TPdfPageSpace): TArray<TPdfContentWidget>;
begin
  if not FIsBuilt then
  begin
    Build;
  end;

  var OnPage: TList<TPdfWidgetPlace>;
  if not FPlaces.TryGetValue(PageIndex, OnPage) then
  begin
    Exit(nil);
  end;

  SetLength(Result, OnPage.Count);
  var Count := 0;
  for var Place in OnPage do
  begin
    const Box = Space.BoundsOf([TPointF.Create(Place.Rect.LowerLeftX, Place.Rect.LowerLeftY),
                                TPointF.Create(Place.Rect.UpperRightX, Place.Rect.LowerLeftY),
                                TPointF.Create(Place.Rect.UpperRightX, Place.Rect.UpperRightY),
                                TPointF.Create(Place.Rect.LowerLeftX, Place.Rect.UpperRightY)]);
    // The boxes of the model are finite: a widget whose box is not is left out
    if TPdfPageSpace.IsFinite(Box) then
    begin
      Result[Count].FieldName := Place.FieldName;
      Result[Count].Kind := Place.Kind;
      Result[Count].Value := Place.Value;
      Result[Count].Box := Box;
      Inc(Count);
    end;
  end;
  SetLength(Result, Count);
end;

end.
