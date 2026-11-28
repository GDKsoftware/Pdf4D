// Copyright 2026 GDK Software
// Licensed under the Apache License, Version 2.0; see the LICENSE file.
unit Pdf4D.Extract.Content.Annotations;

{$EXCESSPRECISION OFF}

interface

uses
  System.Types,
  System.Generics.Collections,
  Pdf4D.Api.Page.Interfaces,
  Pdf4D.Cos.Dictionary,
  Pdf4D.Extract.Content.Interfaces,
  Pdf4D.Extract.PageSpace,
  Pdf4D.Model.Document,
  Pdf4D.Model.Field,
  Pdf4D.Model.Rectangle;

type
  // The links of a page in page coordinates, with the words that they cover
  TPdfContentLinks = class
  private
    class function WordBoxesOf(const Blocks: TArray<TPdfContentBlock>): TArray<TRectF>; static;
    class function PageQuadsOf(const Link: TPdfLink; const Space: TPdfPageSpace): TArray<TArray<TPointF>>; static;
    class function BoxOf(const Quads: TArray<TArray<TPointF>>): TRectF; static;
    class function QuadContains(const Corners: TArray<TPointF>; const Point: TPointF): Boolean; static;
    class function CoveredWordsOf(const Quads: TArray<TArray<TPointF>>; const WordBoxes: TArray<TRectF>): TArray<Integer>; static;

  public
    // The word index is the position in the depth-first order of Blocks, Lines, Segments and Words. A word belongs to a link when the
    // centre of its box lies in one of the quads of the link.
    class function Build(const Page: IPdfPage; const Space: TPdfPageSpace; const Blocks: TArray<TPdfContentBlock>): TArray<TPdfContentLink>; static;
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
  TPdfWidgetIndex = class
  private
    FDocument: TPDDocument;
    FPlaces: TObjectDictionary<Integer, TList<TPdfWidgetPlace>>;
    FPageOfAnnotation: TDictionary<TCosDictionary, Integer>;
    FIsBuilt: Boolean;

    procedure Build;
    procedure AddWidgetsOf(const Field: TPDField);
    procedure AddWidget(const Field: TPDField; const Widget: TCosDictionary);
    function TryFindPageIndex(const Widget: TCosDictionary; out PageIndex: Integer): Boolean;
    function TryFindPageFromParent(const Widget: TCosDictionary; out PageIndex: Integer): Boolean;
    function TryFindPageFromAnnotations(const Widget: TCosDictionary; out PageIndex: Integer): Boolean;
    procedure IndexAnnotationsOfPages;
    class function ValueOf(const Field: TPDField): string; static;

  public
    // The document is not owned and must outlive the index
    constructor Create(const Document: TPDDocument);
    destructor Destroy; override;

    function WidgetsOf(const PageIndex: Integer; const Space: TPdfPageSpace): TArray<TPdfContentWidget>;
  end;

implementation

uses
  System.SysUtils,
  System.Math,
  Pdf4D.Common.Defines,
  Pdf4D.Cos.Names,
  Pdf4D.Model.AcroForm,
  Pdf4D.Model.Annotation,
  Pdf4D.Model.Page;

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

class function TPdfContentLinks.PageQuadsOf(const Link: TPdfLink; const Space: TPdfPageSpace): TArray<TArray<TPointF>>;
begin
  SetLength(Result, Length(Link.Quads));
  for var Index := 0 to High(Link.Quads) do
  begin
    const Quad = Link.Quads[Index];
    Result[Index] := [Space.ToPage(Quad.P1), Space.ToPage(Quad.P2), Space.ToPage(Quad.P3), Space.ToPage(Quad.P4)];
  end;
end;

class function TPdfContentLinks.BoxOf(const Quads: TArray<TArray<TPointF>>): TRectF;
begin
  Result := TRectF.Create(0, 0, 0, 0);
  var IsFirst := True;
  for var Corners in Quads do
  begin
    for var Corner in Corners do
    begin
      if IsFirst then
      begin
        Result := TRectF.Create(Corner.X, Corner.Y, Corner.X, Corner.Y);
        IsFirst := False;
      end
      else
      begin
        Result := TRectF.Create(Min(Result.Left, Corner.X), Min(Result.Top, Corner.Y), Max(Result.Right, Corner.X), Max(Result.Bottom, Corner.Y));
      end;
    end;
  end;
end;

// The quad has four corners in turn; the point lies inside when it is on one side of every edge, whichever way the quad turns
class function TPdfContentLinks.QuadContains(const Corners: TArray<TPointF>; const Point: TPointF): Boolean;
begin
  const Bounds = BoxOf([Corners]);
  const IsInBounds = ((Point.X >= Bounds.Left) and (Point.X <= Bounds.Right) and (Point.Y >= Bounds.Top) and (Point.Y <= Bounds.Bottom));
  if not IsInBounds then
  begin
    Exit(False);
  end;

  var HasLeftTurn := False;
  var HasRightTurn := False;
  for var Index := 0 to High(Corners) do
  begin
    const From = Corners[Index];
    const To_ = Corners[(Index + 1) mod Length(Corners)];
    const Cross = (To_.X - From.X) * (Point.Y - From.Y) - (To_.Y - From.Y) * (Point.X - From.X);
    HasLeftTurn := (HasLeftTurn or (Cross > 0));
    HasRightTurn := (HasRightTurn or (Cross < 0));
  end;
  Result := (not (HasLeftTurn and HasRightTurn));
end;

class function TPdfContentLinks.CoveredWordsOf(const Quads: TArray<TArray<TPointF>>; const WordBoxes: TArray<TRectF>): TArray<Integer>;
begin
  Result := nil;
  for var WordIndex := 0 to High(WordBoxes) do
  begin
    const Box = WordBoxes[WordIndex];
    const Centre = TPointF.Create((Box.Left + Box.Right) / 2, (Box.Top + Box.Bottom) / 2);
    for var Corners in Quads do
    begin
      if QuadContains(Corners, Centre) then
      begin
        Result := Result + [WordIndex];
        Break;
      end;
    end;
  end;
end;

class function TPdfContentLinks.Build(const Page: IPdfPage; const Space: TPdfPageSpace; const Blocks: TArray<TPdfContentBlock>): TArray<TPdfContentLink>;
begin
  const Links = Page.Links;
  const WordBoxes = WordBoxesOf(Blocks);

  SetLength(Result, Length(Links));
  for var Index := 0 to High(Links) do
  begin
    const Quads = PageQuadsOf(Links[Index], Space);
    Result[Index].Kind := Links[Index].Kind;
    Result[Index].TargetPageIndex := Links[Index].TargetPageIndex;
    Result[Index].Uri := Links[Index].Uri;
    Result[Index].Box := BoxOf(Quads);
    Result[Index].WordIndexes := CoveredWordsOf(Quads, WordBoxes);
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

procedure TPdfWidgetIndex.IndexAnnotationsOfPages;
begin
  if Assigned(FPageOfAnnotation) then
  begin
    Exit;
  end;

  FPageOfAnnotation := TDictionary<TCosDictionary, Integer>.Create;
  const Pages = FDocument.Pages;
  for var PageIndex := 0 to Pages.EnumeratedCount - 1 do
  begin
    const Annotations = Pages.Get(PageIndex).Annotations;
    try
      for var Annotation in Annotations do
      begin
        FPageOfAnnotation.TryAdd(Annotation.CosObject, PageIndex);
      end;
    finally
      Annotations.Free;
    end;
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

procedure TPdfWidgetIndex.AddWidgetsOf(const Field: TPDField);
begin
  for var Widget in Field.Widgets do
  begin
    AddWidget(Field, Widget);
  end;
end;

procedure TPdfWidgetIndex.Build;
begin
  FIsBuilt := True;
  var Form: TPDAcroForm;
  if not FDocument.Catalog.TryGetAcroForm(Form) then
  begin
    Exit;
  end;

  for var Field in Form.GetFieldTree do
  begin
    if Field.Kind <> TPdfFieldKind.NonTerminal then
    begin
      AddWidgetsOf(Field);
    end;
  end;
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
  for var Index := 0 to OnPage.Count - 1 do
  begin
    const Place = OnPage[Index];
    Result[Index].FieldName := Place.FieldName;
    Result[Index].Kind := Place.Kind;
    Result[Index].Value := Place.Value;
    Result[Index].Box := Space.BoundsOf([TPointF.Create(Place.Rect.LowerLeftX, Place.Rect.LowerLeftY),
                                         TPointF.Create(Place.Rect.UpperRightX, Place.Rect.LowerLeftY),
                                         TPointF.Create(Place.Rect.UpperRightX, Place.Rect.UpperRightY),
                                         TPointF.Create(Place.Rect.LowerLeftX, Place.Rect.UpperRightY)]);
  end;
end;

end.
