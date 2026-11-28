// Copyright 2026 GDK Software
// Licensed under the Apache License, Version 2.0; see the LICENSE file.
unit Pdf4D.Extract.Images;

interface

uses
  Pdf4D.Api.Page.Interfaces,
  Pdf4D.Extract.Images.Interfaces;

type
  TPdfImages = class
  public
    // The images of a page with their place. The result keeps the page, and so its document, alive. The page must come from this
    // library; anything else raises EArgumentException.
    class function OfPage(const Page: IPdfPage): IPdfPageImages; overload; static;
    // The same under the limits of the caller: the decoded pixels of an image (a larger one is read every Nth pixel) and the placements
    // that the page lists
    class function OfPage(const Page: IPdfPage; const MaxImagePixels: Int64; const MaxImagesPerPage: Integer): IPdfPageImages; overload; static;
  end;

implementation

uses
  System.SysUtils,
  Pdf4D.Api.DocumentModel.Interfaces,
  Pdf4D.Extract.GraphicsCollector,
  Pdf4D.Model.Page,
  Pdf4D.Render.Options;

type
  TPdfPageImages = class(TInterfacedObject, IPdfPageImages)
  private
    FPage: IPdfPage;
    FModelPage: IPdfPageModel;
    FImages: TArray<TPdfImageInfo>;
    FIsListed: Boolean;
    FMaxImagePixels: Int64;
    FMaxImagesPerPage: Integer;

    procedure List;
    function NewCollector: TPdfGraphicsCollector;
    // Walks the page again with the placements in Decode decoded
    function Decoded(const Decode: Integer): TArray<TPdfImageData>;
    procedure CheckIndex(const Index: Integer);

  public
    constructor Create(const Page: IPdfPage; const ModelPage: IPdfPageModel; const MaxImagePixels: Int64; const MaxImagesPerPage: Integer);

    function Images: TArray<TPdfImageInfo>;
    function GetData(const Index: Integer): TPdfImageData;
    function GetAllData: TArray<TPdfImageData>;
  end;

resourcestring
  DataNotAvailable = 'The image was not found again when its data was read';

{ TPdfImages }

class function TPdfImages.OfPage(const Page: IPdfPage): IPdfPageImages;
begin
  Result := OfPage(Page, DefaultMaxImagePixels, DefaultMaxImagesPerPage);
end;

class function TPdfImages.OfPage(const Page: IPdfPage; const MaxImagePixels: Int64; const MaxImagesPerPage: Integer): IPdfPageImages;
begin
  if not Assigned(Page) then
  begin
    raise EArgumentNilException.Create('Page');
  end;

  var ModelPage: IPdfPageModel;
  if not Supports(Page, IPdfPageModel, ModelPage) then
  begin
    raise EArgumentException.Create('The page does not come from this library');
  end;

  Result := TPdfPageImages.Create(Page, ModelPage, MaxImagePixels, MaxImagesPerPage);
end;

{ TPdfPageImages }

constructor TPdfPageImages.Create(const Page: IPdfPage; const ModelPage: IPdfPageModel; const MaxImagePixels: Int64; const MaxImagesPerPage: Integer);
begin
  inherited Create;
  FPage := Page;
  FModelPage := ModelPage;
  FMaxImagePixels := MaxImagePixels;
  FMaxImagesPerPage := MaxImagesPerPage;
end;

function TPdfPageImages.NewCollector: TPdfGraphicsCollector;
begin
  Result := TPdfGraphicsCollector.Create(FPage.Index);
  Result.MaxImagePixels := FMaxImagePixels;
  Result.MaxImages := FMaxImagesPerPage;
end;

procedure TPdfPageImages.List;
begin
  if FIsListed then
  begin
    Exit;
  end;

  const Collector = NewCollector;
  try
    Collector.ProcessPage(FModelPage.ModelPage);
    FImages := Collector.Images;
  finally
    Collector.Free;
  end;
  FIsListed := True;
end;

procedure TPdfPageImages.CheckIndex(const Index: Integer);
begin
  List;
  const IsInRange = ((Index >= 0) and (Index < Length(FImages)));
  if not IsInRange then
  begin
    raise EArgumentOutOfRangeException.CreateFmt('Image index %d is outside the %d images of the page', [Index, Length(FImages)]);
  end;
end;

function TPdfPageImages.Images: TArray<TPdfImageInfo>;
begin
  List;
  Result := Copy(FImages);
end;

function TPdfPageImages.Decoded(const Decode: Integer): TArray<TPdfImageData>;
begin
  const Collector = NewCollector;
  try
    // The listing walk has said that the page is over a limit; this one does not say it again
    Collector.LogsLimits := False;
    Collector.DecodeIndex := Decode;
    Collector.ProcessPage(FModelPage.ModelPage);
    Result := Collector.Data;
  finally
    Collector.Free;
  end;
end;

function TPdfPageImages.GetData(const Index: Integer): TPdfImageData;
begin
  CheckIndex(Index);
  const Data = Decoded(Index);
  if Index <= High(Data) then
  begin
    Exit(Data[Index]);
  end;

  Result := Default(TPdfImageData);
  Result.Format := TPdfImageDataFormat.None;
  Result.Error := DataNotAvailable;
end;

function TPdfPageImages.GetAllData: TArray<TPdfImageData>;
begin
  List;
  Result := Decoded(TPdfGraphicsCollector.DecodeAll);

  // The contract is one entry per listed image; a walk that ended early leaves the rest without data
  const DecodedCount = Length(Result);
  SetLength(Result, Length(FImages));
  for var Index := DecodedCount to High(Result) do
  begin
    Result[Index] := Default(TPdfImageData);
    Result[Index].Format := TPdfImageDataFormat.None;
    Result[Index].Error := DataNotAvailable;
  end;
end;

end.
