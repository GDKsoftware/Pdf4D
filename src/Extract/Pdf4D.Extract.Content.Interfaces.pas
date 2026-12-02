// Copyright 2026 GDK Software
// Licensed under the Apache License, Version 2.0; see the LICENSE file.
unit Pdf4D.Extract.Content.Interfaces;

{$EXCESSPRECISION OFF}

interface

uses
  System.Types,
  System.SysUtils,
  Pdf4D.Api.Page.Interfaces,
  Pdf4D.Api.TextLayout.Interfaces,
  Pdf4D.Api.TextOptions,
  Pdf4D.Extract.Images.Interfaces,
  Pdf4D.Model.Field,
  Pdf4D.Text.PositionedText;

const
  // The shapes that one page lists; the ones after them are dropped
  DefaultMaxShapesPerPage = 100000;

type
  {$SCOPEDENUMS ON}
  // None: no text; PlainText: the Text of the page only; Lines: blocks, lines and segments; Words: the words as well
  TPdfTextDetail = (None, PlainText, Lines, Words);
  TPdfShapeKind = (Line, Rectangle);
  {$SCOPEDENUMS OFF}

  TPdfContentOptions = record
    TextDetail: TPdfTextDetail;
    // SortByPosition is forced to True; the page range comes from StartPage and EndPage of these options, not from the text options
    TextOptions: TPdfTextOptions;
    IncludeFonts: Boolean;
    IncludeQuads: Boolean;
    IncludeImages: Boolean;
    IncludeGraphics: Boolean;
    // 1-based and inclusive; 0 is the first and the last page
    StartPage: Integer;
    EndPage: Integer;
    // The limit of decoded pixels of an image, the most image placements and the most shapes that a page lists. A value of 0 or less means
    // the default, so that a record that is filled in field by field lists images and shapes
    MaxImagePixels: Int64;
    MaxImagesPerPage: Integer;
    MaxShapesPerPage: Integer;

    // Words, fonts on, quads off, images on, graphics off, all pages
    class function Default: TPdfContentOptions; static;

    // The 0-based range of pages that StartPage and EndPage select in a document of PageCount pages; empty when the last is before the first
    function FirstPageIndex: Integer;
    function LastPageIndex(const PageCount: Integer): Integer;
  end;

  TPdfContentFont = TPdfGlyphFont;

  TPdfContentWord = record
    Text: string;
    Box: TRectF;
    FontIndex: Integer;
    Quads: TArray<TPdfQuad>;
  end;

  TPdfContentSegment = record
    Text: string;
    Box: TRectF;
    Words: TArray<TPdfContentWord>;
  end;

  TPdfContentLine = record
    Text: string;
    Box: TRectF;
    Segments: TArray<TPdfContentSegment>;
  end;

  TPdfContentBlock = record
    Text: string;
    Box: TRectF;
    Lines: TArray<TPdfContentLine>;
  end;

  TPdfContentLink = record
    Kind: TPdfLinkKind;
    TargetPageIndex: Integer;
    Uri: string;
    Box: TRectF;
    WordIndexes: TArray<Integer>;
  end;

  TPdfContentWidget = record
    FieldName: string;
    Kind: TPdfFieldKind;
    Value: string;
    Box: TRectF;
  end;

  TPdfContentShape = record
    Kind: TPdfShapeKind;
    Box: TRectF;
    From, To_: TPointF;
    Stroked, Filled: Boolean;
    LineWidth: Single;
  end;

  // A copy of one page: it does not depend on the document. The word index of a link is the position in the depth-first order of
  // Blocks, Lines, Segments and Words.
  TPdfPageContent = class
  private
{$IFDEF PDF4D_TESTS}
    class var FLiveCount: Integer;
{$ENDIF}

  public
    Index: Integer;
    Label_: string;
    // Of the shown page: the CropBox after /Rotate
    Width: Single;
    Height: Single;
    // 0, 90, 180 or 270
    Rotation: Integer;
    Text: string;
    Fonts: TArray<TPdfContentFont>;
    Blocks: TArray<TPdfContentBlock>;
    // Filled when IncludeImages is set; the placements in the order of drawing. An image of an optional content layer that is switched
    // off is listed as well: the list says what the page content holds, not what is shown.
    Images: TArray<TPdfImageInfo>;
    // The links of the page; WordIndexes is empty unless the text detail is Words
    Links: TArray<TPdfContentLink>;
    // The widgets of the form fields that sit on this page, in the order of the field tree
    Widgets: TArray<TPdfContentWidget>;
    // Filled when IncludeGraphics is set; in the order of drawing, and, as the images, including the shapes of optional content layers
    // that are switched off. A stroked straight segment is a Line (From and To_), a filled or stroked rectangle is a Rectangle (Box), and a
    // filled rectangle with a smaller side up to 1.5 pt is a Line along its long axis whose LineWidth is that side. A Line has the box
    // of its end points in Box. A path with a curve gives nothing; nothing is taken from a Type 3 glyph.
    Shapes: TArray<TPdfContentShape>;

{$IFDEF PDF4D_TESTS}
    constructor Create;
    destructor Destroy; override;

    // For tests only, compiled when PDF4D_TESTS is defined: how many pages exist now
    class property LiveCount: Integer read FLiveCount;
{$ENDIF}
  end;

  TPdfOutlineNode = record
    Title: string;
    // False when the item has no destination, no page, or a broken destination
    HasPageIndex: Boolean;
    PageIndex: Integer;
    Children: TArray<TPdfOutlineNode>;
  end;

  TPdfFieldNode = record
    FullName: string;
    Kind: TPdfFieldKind;
    Value: string;
    Children: TArray<TPdfFieldNode>;
  end;

  // Metadata only: the data of the file is not part of the content
  TPdfAttachmentInfo = record
    FileName: string;
    Description: string;
    // False when the document states no size
    HasSize: Boolean;
    Size: Int64;
    // /Subtype of the embedded stream (the media type, with the slash as the file writes it); empty when there is none
    MimeSubtype: string;
  end;

  TPdfInfoEntry = record
    Key: string;
    Value: string;
  end;

  TPdfContentPermissions = record
    CanPrint: Boolean;
    CanModify: Boolean;
    CanExtractContent: Boolean;
    CanModifyAnnotations: Boolean;
    CanFillInForm: Boolean;
    CanExtractForAccessibility: Boolean;
    CanAssembleDocument: Boolean;
    CanPrintFaithful: Boolean;
    IsOwnerPermission: Boolean;
    Bits: Integer;
  end;

  // The data of the document as a whole; it does not depend on the document
  TPdfDocumentContent = class
  public
    Version: Single;
    IsEncrypted: Boolean;
    Permissions: TPdfContentPermissions;
    // In the order of the file
    Info: TArray<TPdfInfoEntry>;
    // The wall clock time of the date and its offset in minutes east of UTC
    HasCreationDate: Boolean;
    CreationDate: TDateTime;
    CreationOffsetMinutes: Integer;
    HasModificationDate: Boolean;
    ModificationDate: TDateTime;
    ModificationOffsetMinutes: Integer;
    // The size of the XMP metadata stream in bytes, 0 when there is none
    XmpSize: Integer;
    PageCount: Integer;
    Outline: TArray<TPdfOutlineNode>;
    Fields: TArray<TPdfFieldNode>;
    Attachments: TArray<TPdfAttachmentInfo>;
  end;

  IPdfContentReader = interface;

  // Hands out the pages First..Last of a reader. A page is freed when the enumerator moves on, and the last one when it is freed.
  TPdfPageContentEnumerator = class
  private
    FReader: IPdfContentReader;
    FNextIndex: Integer;
    FLastIndex: Integer;
    FCurrent: TPdfPageContent;

  public
    constructor Create(const Reader: IPdfContentReader; const FirstIndex, LastIndex: Integer);
    destructor Destroy; override;

    function MoveNext: Boolean;

    property Current: TPdfPageContent read FCurrent;
  end;

  IPdfContentReader = interface
    ['{B3D7F1A5-2C64-4E98-8A0B-5E1F9C7D3A26}']
    function Options: TPdfContentOptions;
    // Owned by the reader
    function Document: TPdfDocumentContent;
    // 0-based; the caller owns the result. EArgumentOutOfRangeException for an index outside the pages.
    function ReadPage(const Index: Integer): TPdfPageContent;
    function GetEnumerator: TPdfPageContentEnumerator;
    // The images of a page with their data, under the limits of the options. The result keeps the page, and so its document, alive.
    function Images(const PageIndex: Integer): IPdfPageImages;
  end;

implementation

uses
  System.Math,
  Pdf4D.Render.Options;

{ TPdfContentOptions }

class function TPdfContentOptions.Default: TPdfContentOptions;
begin
  Result.TextDetail := TPdfTextDetail.Words;
  Result.TextOptions := TPdfTextOptions.Default;
  Result.TextOptions.SortByPosition := True;
  Result.IncludeFonts := True;
  Result.IncludeQuads := False;
  Result.IncludeImages := True;
  Result.IncludeGraphics := False;
  Result.StartPage := 0;
  Result.EndPage := 0;
  Result.MaxImagePixels := DefaultMaxImagePixels;
  Result.MaxImagesPerPage := DefaultMaxImagesPerPage;
  Result.MaxShapesPerPage := DefaultMaxShapesPerPage;
end;

function TPdfContentOptions.FirstPageIndex: Integer;
begin
  Result := Max(StartPage, 1) - 1;
end;

function TPdfContentOptions.LastPageIndex(const PageCount: Integer): Integer;
begin
  const IsOpenEnded = ((EndPage < 1) or (EndPage > PageCount));
  if IsOpenEnded then
  begin
    Result := PageCount - 1;
  end
  else
  begin
    Result := EndPage - 1;
  end;
end;

{ TPdfPageContent }

{$IFDEF PDF4D_TESTS}
constructor TPdfPageContent.Create;
begin
  inherited Create;
  AtomicIncrement(FLiveCount);
end;

destructor TPdfPageContent.Destroy;
begin
  AtomicDecrement(FLiveCount);
  inherited;
end;
{$ENDIF}

{ TPdfPageContentEnumerator }

constructor TPdfPageContentEnumerator.Create(const Reader: IPdfContentReader; const FirstIndex, LastIndex: Integer);
begin
  inherited Create;
  FReader := Reader;
  FNextIndex := FirstIndex;
  FLastIndex := LastIndex;
end;

destructor TPdfPageContentEnumerator.Destroy;
begin
  FCurrent.Free;
  inherited;
end;

function TPdfPageContentEnumerator.MoveNext: Boolean;
begin
  FreeAndNil(FCurrent);

  Result := (FNextIndex <= FLastIndex);
  if Result then
  begin
    FCurrent := FReader.ReadPage(FNextIndex);
    Inc(FNextIndex);
  end;
end;

end.
