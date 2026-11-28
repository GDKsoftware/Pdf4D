// Copyright 2026 GDK Software
// Licensed under the Apache License, Version 2.0; see the LICENSE file.
unit Pdf4D.Extract.Content;

{$EXCESSPRECISION OFF}

interface

uses
  Pdf4D.Api.Document.Interfaces,
  Pdf4D.Extract.Content.Interfaces;

type
  TPdfContent = class
  public
    // The reader keeps the document alive. The document must come from this library; anything else raises EArgumentException.
    class function Open(const Document: IPdfDocument; const Options: TPdfContentOptions): IPdfContentReader; static;
  end;

implementation

uses
  System.SysUtils,
  Pdf4D.Api.Attachment.Interfaces,
  Pdf4D.Api.DocumentModel.Interfaces,
  Pdf4D.Api.Field.Interfaces,
  Pdf4D.Api.Outline.Interfaces,
  Pdf4D.Api.Page.Interfaces,
  Pdf4D.Api.TextOptions,
  Pdf4D.Extract.Content.Annotations,
  Pdf4D.Extract.Content.Text,
  Pdf4D.Extract.GraphicsCollector,
  Pdf4D.Extract.Images,
  Pdf4D.Extract.Images.Interfaces,
  Pdf4D.Extract.PageSpace,
  Pdf4D.Model.EmbeddedFile;

type
  TPdfContentReader = class(TInterfacedObject, IPdfContentReader)
  private
    const FullTurn = 360;
    const RightAngle = 90;

  private
    FDocument: IPdfDocument;
    FOptions: TPdfContentOptions;
    FContent: TPdfDocumentContent;
    FWidgets: TPdfWidgetIndex;

    class function NormalizedRotation(const Rotation: Integer): Integer; static;
    class function PermissionsOf(const Permissions: IPdfPermissions): TPdfContentPermissions; static;
    class function OutlineOf(const Items: TArray<IPdfOutlineItem>): TArray<TPdfOutlineNode>; static;
    class function FieldsOf(const Fields: TArray<IPdfField>): TArray<TPdfFieldNode>; static;
    class function SubtypeOf(const ModelFile: TPDEmbeddedFile): string; static;

    procedure ReadInfo(const Content: TPdfDocumentContent);
    procedure ReadAttachments(const Content: TPdfDocumentContent);
    function BuildDocumentContent: TPdfDocumentContent;
    function TextOptionsOf(const PageIndex: Integer): TPdfTextOptions;
    procedure FillText(const Content: TPdfPageContent; const Page: IPdfPage);
    procedure FillTextWithBlocks(const Content: TPdfPageContent; const Page: IPdfPage);
    procedure FillPageFields(const Content: TPdfPageContent; const Page: IPdfPage);
    procedure FillAnnotations(const Content: TPdfPageContent; const Page: IPdfPage);
    function NewCollector(const Page: IPdfPage): TPdfGraphicsCollector;
    procedure FillGraphics(const Content: TPdfPageContent; const Page: IPdfPage);

  public
    constructor Create(const Document: IPdfDocument; const Options: TPdfContentOptions);
    destructor Destroy; override;

    function Options: TPdfContentOptions;
    function Document: TPdfDocumentContent;
    function ReadPage(const Index: Integer): TPdfPageContent;
    function GetEnumerator: TPdfPageContentEnumerator;
    function Images(const PageIndex: Integer): IPdfPageImages;
  end;

{ TPdfContent }

class function TPdfContent.Open(const Document: IPdfDocument; const Options: TPdfContentOptions): IPdfContentReader;
begin
  if not Assigned(Document) then
  begin
    raise EArgumentNilException.Create('Document');
  end;

  Result := TPdfContentReader.Create(Document, Options);
end;

{ TPdfContentReader }

constructor TPdfContentReader.Create(const Document: IPdfDocument; const Options: TPdfContentOptions);
begin
  inherited Create;
  if not Supports(Document, IPdfDocumentModel) then
  begin
    raise EArgumentException.Create('The document does not come from this library');
  end;

  FDocument := Document;
  FOptions := Options;
  FOptions.TextOptions.SortByPosition := True;
  FContent := BuildDocumentContent;
end;

destructor TPdfContentReader.Destroy;
begin
  FWidgets.Free;
  FContent.Free;
  inherited;
end;

function TPdfContentReader.Options: TPdfContentOptions;
begin
  Result := FOptions;
end;

function TPdfContentReader.Document: TPdfDocumentContent;
begin
  Result := FContent;
end;

class function TPdfContentReader.NormalizedRotation(const Rotation: Integer): Integer;
begin
  Result := ((Rotation mod FullTurn) + FullTurn) mod FullTurn;
  const IsRightAngle = ((Result mod RightAngle) = 0);
  if not IsRightAngle then
  begin
    Result := 0;
  end;
end;

class function TPdfContentReader.PermissionsOf(const Permissions: IPdfPermissions): TPdfContentPermissions;
begin
  Result.CanPrint := Permissions.CanPrint;
  Result.CanModify := Permissions.CanModify;
  Result.CanExtractContent := Permissions.CanExtractContent;
  Result.CanModifyAnnotations := Permissions.CanModifyAnnotations;
  Result.CanFillInForm := Permissions.CanFillInForm;
  Result.CanExtractForAccessibility := Permissions.CanExtractForAccessibility;
  Result.CanAssembleDocument := Permissions.CanAssembleDocument;
  Result.CanPrintFaithful := Permissions.CanPrintFaithful;
  Result.IsOwnerPermission := Permissions.IsOwnerPermission;
  Result.Bits := Permissions.Bits;
end;

class function TPdfContentReader.OutlineOf(const Items: TArray<IPdfOutlineItem>): TArray<TPdfOutlineNode>;
begin
  SetLength(Result, Length(Items));
  for var Position := 0 to High(Items) do
  begin
    const Item = Items[Position];
    Result[Position].Title := Item.Title;
    Result[Position].PageIndex := 0;
    Result[Position].HasPageIndex := Item.TryGetPageIndex(Result[Position].PageIndex);
    Result[Position].Children := OutlineOf(Item.Children);
  end;
end;

class function TPdfContentReader.FieldsOf(const Fields: TArray<IPdfField>): TArray<TPdfFieldNode>;
begin
  SetLength(Result, Length(Fields));
  for var Position := 0 to High(Fields) do
  begin
    const Field = Fields[Position];
    Result[Position].FullName := Field.FullyQualifiedName;
    Result[Position].Kind := Field.Kind;
    Result[Position].Value := Field.Value;
    Result[Position].Children := FieldsOf(Field.Children);
  end;
end;

// The public IPdfAttachment has no media type; the model reads it from the stream of the file
class function TPdfContentReader.SubtypeOf(const ModelFile: TPDEmbeddedFile): string;
begin
  if not ModelFile.TryGetSubtype(Result) then
  begin
    Result := '';
  end;
end;

procedure TPdfContentReader.ReadInfo(const Content: TPdfDocumentContent);
begin
  const Info = FDocument.Info;
  for var Key in Info.Keys do
  begin
    var Entry: TPdfInfoEntry;
    Entry.Key := Key;
    if not Info.TryGetValue(Key, Entry.Value) then
    begin
      Entry.Value := '';
    end;
    Content.Info := Content.Info + [Entry];
  end;

  Content.HasCreationDate := Info.TryGetCreationDate(Content.CreationDate, Content.CreationOffsetMinutes);
  Content.HasModificationDate := Info.TryGetModificationDate(Content.ModificationDate, Content.ModificationOffsetMinutes);
end;

procedure TPdfContentReader.ReadAttachments(const Content: TPdfDocumentContent);
begin
  const Attachments = FDocument.Attachments;
  const ModelFiles = (FDocument as IPdfDocumentModel).ModelDocument.GetEmbeddedFiles;

  SetLength(Content.Attachments, Length(Attachments));
  for var Position := 0 to High(Attachments) do
  begin
    const Attachment = Attachments[Position];
    Content.Attachments[Position].FileName := Attachment.FileName;
    Content.Attachments[Position].Description := Attachment.Description;
    Content.Attachments[Position].Size := 0;
    Content.Attachments[Position].HasSize := Attachment.TryGetSize(Content.Attachments[Position].Size);
    // Both lists come from the same name tree, in the same order
    Content.Attachments[Position].MimeSubtype := SubtypeOf(ModelFiles[Position]);
  end;
end;

function TPdfContentReader.BuildDocumentContent: TPdfDocumentContent;
begin
  Result := TPdfDocumentContent.Create;
  try
    Result.Version := FDocument.Version;
    Result.IsEncrypted := FDocument.IsEncrypted;
    Result.Permissions := PermissionsOf(FDocument.Permissions);
    Result.PageCount := FDocument.PageCount;
    Result.XmpSize := Length(FDocument.XmpMetadata);
    ReadInfo(Result);
    Result.Outline := OutlineOf(FDocument.Outline);
    Result.Fields := FieldsOf(FDocument.Fields);
    ReadAttachments(Result);
  except
    Result.Free;
    raise;
  end;
end;

// The options of the text of one page: SortByPosition set, so that the text equals what ExtractText gives for that page
function TPdfContentReader.TextOptionsOf(const PageIndex: Integer): TPdfTextOptions;
begin
  Result := FOptions.TextOptions;
  Result.StartPage := PageIndex + 1;
  Result.EndPage := PageIndex + 1;
  Result.StartBookmark := nil;
  Result.EndBookmark := nil;
end;

procedure TPdfContentReader.FillText(const Content: TPdfPageContent; const Page: IPdfPage);
begin
  case FOptions.TextDetail of
    TPdfTextDetail.None      : Content.Text := '';
    TPdfTextDetail.PlainText : Content.Text := FDocument.ExtractText(TextOptionsOf(Page.Index));
    TPdfTextDetail.Lines,
    TPdfTextDetail.Words     : FillTextWithBlocks(Content, Page);
  else
    raise ENotSupportedException.CreateFmt('Unsupported text detail: %d', [Ord(FOptions.TextDetail)]);
  end;
end;

procedure TPdfContentReader.FillTextWithBlocks(const Content: TPdfPageContent; const Page: IPdfPage);
begin
  const Positioned = (FDocument as IPdfDocumentModel).ExtractPositioned(TextOptionsOf(Page.Index));
  try
    const Space = TPdfPageSpace.Create(Page.CropBox, Page.Rotation);
    Content.Text := Positioned.Text;
    Content.Blocks := TPdfContentTextBuilder.Build(Positioned, Page.Index, Space, FOptions);
    if (FOptions.TextDetail = TPdfTextDetail.Words) and FOptions.IncludeFonts then
    begin
      Content.Fonts := Copy(Positioned.Fonts);
    end;
  finally
    Positioned.Free;
  end;
end;

procedure TPdfContentReader.FillPageFields(const Content: TPdfPageContent; const Page: IPdfPage);
begin
  const Space = TPdfPageSpace.Create(Page.CropBox, Page.Rotation);
  Content.Index := Page.Index;
  Content.Label_ := Page.Label_;
  Content.Width := Space.Width;
  Content.Height := Space.Height;
  Content.Rotation := NormalizedRotation(Page.Rotation);
end;

procedure TPdfContentReader.FillAnnotations(const Content: TPdfPageContent; const Page: IPdfPage);
begin
  if not Assigned(FWidgets) then
  begin
    FWidgets := TPdfWidgetIndex.Create((FDocument as IPdfDocumentModel).ModelDocument);
  end;

  const Space = TPdfPageSpace.Create(Page.CropBox, Page.Rotation);
  Content.Links := TPdfContentLinks.Build(Page, Space, Content.Blocks);
  Content.Widgets := FWidgets.WidgetsOf(Page.Index, Space);
end;

function TPdfContentReader.NewCollector(const Page: IPdfPage): TPdfGraphicsCollector;
begin
  Result := TPdfGraphicsCollector.Create(Page.Index);
  Result.CollectImages := FOptions.IncludeImages;
  Result.CollectShapes := FOptions.IncludeGraphics;
  Result.MaxImagePixels := FOptions.MaxImagePixels;
  Result.MaxImages := FOptions.MaxImagesPerPage;
  Result.MaxShapes := FOptions.MaxShapesPerPage;
end;

// One walk of the page gives the images and the shapes, so the limits are reached, and logged, once for the page
procedure TPdfContentReader.FillGraphics(const Content: TPdfPageContent; const Page: IPdfPage);
begin
  if not (FOptions.IncludeImages or FOptions.IncludeGraphics) then
  begin
    Exit;
  end;

  var ModelPage: IPdfPageModel;
  if not Supports(Page, IPdfPageModel, ModelPage) then
  begin
    raise EArgumentException.Create('The page does not come from this library');
  end;

  const Collector = NewCollector(Page);
  try
    Collector.ProcessPage(ModelPage.ModelPage);
    if FOptions.IncludeImages then
    begin
      Content.Images := Collector.Images;
    end;
    if FOptions.IncludeGraphics then
    begin
      Content.Shapes := Collector.Shapes;
    end;
  finally
    Collector.Free;
  end;
end;

function TPdfContentReader.ReadPage(const Index: Integer): TPdfPageContent;
begin
  const Page = FDocument.Page(Index);

  Result := TPdfPageContent.Create;
  try
    FillPageFields(Result, Page);
    FillText(Result, Page);
    FillAnnotations(Result, Page);
    FillGraphics(Result, Page);
  except
    Result.Free;
    raise;
  end;
end;

function TPdfContentReader.GetEnumerator: TPdfPageContentEnumerator;
begin
  Result := TPdfPageContentEnumerator.Create(Self, FOptions.FirstPageIndex, FOptions.LastPageIndex(FContent.PageCount));
end;

function TPdfContentReader.Images(const PageIndex: Integer): IPdfPageImages;
begin
  Result := TPdfImages.OfPage(FDocument.Page(PageIndex), FOptions.MaxImagePixels, FOptions.MaxImagesPerPage);
end;

end.
