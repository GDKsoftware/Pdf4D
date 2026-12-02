// Copyright 2026 GDK Software
// Licensed under the Apache License, Version 2.0; see the LICENSE file.
unit Pdf4D.Extract.Json;

{$EXCESSPRECISION OFF}

interface

uses
  System.Classes,
  Pdf4D.Api.Document.Interfaces,
  Pdf4D.Extract.Content.Interfaces;

type
  TPdfJsonOptions = record
    Content: TPdfContentOptions;
    // The image data of the first placement of every image, as base64; the data of a page is held while that page is written
    IncludeImageData: Boolean;
    IncludeAttachmentData: Boolean;
    IncludeXmp: Boolean;
    Indented: Boolean;

    // The default content options; the image data, the attachment data and the XMP are off, and the text is not indented
    class function Default: TPdfJsonOptions; static;
  end;

{$IFDEF PDF4D_TESTS}
  // For tests only: wraps the reader of an export, so that a test can make a page or its image data fail
  TPdfJsonReaderHook = function(const Reader: IPdfContentReader): IPdfContentReader;
{$ENDIF}

  // Writes the content model of a document as JSON, following docs/json-schema.md: UTF-8 without a byte order mark, one page at a time.
  TPdfJsonExporter = class
  public
{$IFDEF PDF4D_TESTS}
    class var ReaderHook: TPdfJsonReaderHook;

{$ENDIF}
    // The pages are written one by one and the stream is flushed after every page. A page that cannot be read gives an entry with an
    // "error"; the export goes on with the next page. When the export fails in another way, the exception reaches the caller and the
    // stream holds an incomplete document: it is not closed, so it does not parse.
    class procedure Export(const Document: IPdfDocument; const Stream: TStream; const Options: TPdfJsonOptions); overload; static;
    class function Export(const Document: IPdfDocument; const Options: TPdfJsonOptions): string; overload; static;
    class function Export(const Document: IPdfDocument): string; overload; static;
  end;

implementation

uses
  System.SysUtils,
  System.Math,
  System.Types,
  System.NetEncoding,
  System.JSON.Types,
  System.JSON.Writers,
  System.Generics.Collections,
  Pdf4D.Api.Attachment.Interfaces,
  Pdf4D.Api.Page.Interfaces,
  Pdf4D.Common.Defines,
  Pdf4D.Common.Matrix,
  Pdf4D.Common.Quad,
  Pdf4D.Extract.Content,
  Pdf4D.Extract.Images.Interfaces,
  Pdf4D.Extract.Json.Text,
  Pdf4D.Model.Field;

type
  // Between the text writer and the stream of the caller. After Abandon the writes go nowhere: the JSON writer closes the containers that
  // are open when it is freed, and after a failure that must not give the caller a document that looks complete (or raise a second time).
  TPdfJsonSinkStream = class(TStream)
  private
    FTarget: TStream;
    FIsAbandoned: Boolean;

  public
    constructor Create(const Target: TStream);

    procedure Abandon;

    function Read(var Buffer; Count: Longint): Longint; override;
    function Write(const Buffer; Count: Longint): Longint; override;
    function Seek(const Offset: Int64; Origin: TSeekOrigin): Int64; override;
  end;

  TPdfJsonWriter = class
  private
    // The text writer collects its output up to this size; the stream is written when a page is done
    const BufferSize = 64 * 1024;
    // The bytes of one piece of base64 text; a multiple of 3, so that the pieces join without padding
    const Base64ChunkBytes = 3 * 16 * 1024;
    const SchemaVersion = '1.0';
    const ProducerName = 'Pdf4D ' + Pdf4DVersion;
    const NoDataText = 'The image has no data';
    const MismatchText = 'The image data does not match the image placements of the page';
    // Every text of the JSON is a constant: the file does not depend on the language of the user interface
    const PageNotReadableText = 'The page cannot be read: %s';
    // The keys of the Info dictionary that have a place of their own: the text ones, and the dates that are written as creationDate and modificationDate
    const TextInfoKeys: array[0..5] of string = ('Title', 'Author', 'Subject', 'Keywords', 'Creator', 'Producer');
    const DateInfoKeys: array[0..1] of string = ('CreationDate', 'ModDate');

  private
    FDocument: IPdfDocument;
    FReader: IPdfContentReader;
    FOptions: TPdfJsonOptions;
    FEncoding: TEncoding;
    FStreamWriter: TStreamWriter;
    FJson: TJsonTextWriter;
    FBase64: TBase64Encoding;
    // The keys ("12 0") of the images whose data is written; a key whose data failed is not in it, so that a later placement can carry the data
    FImageKeys: TDictionary<string, Boolean>;

    class function TextDetailName(const Detail: TPdfTextDetail): string; static;
    class function FieldKindName(const Kind: TPdfFieldKind): string; static;
    class function LinkKindName(const Kind: TPdfLinkKind): string; static;
    class function ShapeKindName(const Kind: TPdfShapeKind): string; static;
    class function LastPartOf(const FullName: string): string; static;
    class function IsOneOf(const Key: string; const Keys: array of string): Boolean; static;
    class function FailedData(const Count: Integer; const Reason: string): TArray<TPdfImageData>; static;

    procedure WriteText(const Name, Value: string);
    procedure WriteFlag(const Name: string; const Value: Boolean);
    procedure WriteInteger(const Name: string; const Value: Int64);
    procedure WriteNumber(const Name: string; const Value: Double);
    procedure WriteNumberValue(const Value: Double);
    procedure WriteBox(const Name: string; const Box: TRectF);
    procedure WritePoint(const Name: string; const Point: TPointF);
    procedure WriteBytes(const Name: string; const Bytes: TBytes);

    procedure WriteOptions;
    procedure WriteDocument;
    procedure WritePermissions;
    procedure WriteInfo;
    procedure WriteInfoDates;
    procedure WriteCustomInfo;
    procedure WriteXmp;
    procedure WriteOutline;
    procedure WriteOutlineNodes(const Nodes: TArray<TPdfOutlineNode>);
    procedure WriteFields;
    procedure WriteFieldNodes(const Nodes: TArray<TPdfFieldNode>);
    procedure WriteAttachments;
    procedure WriteAttachment(const Info: TPdfAttachmentInfo; const Position: Integer; const Files: TArray<IPdfAttachment>);
    function HasInfo: Boolean;
    function AttachmentFiles: TArray<IPdfAttachment>;
    function AttachmentDataOf(const Position: Integer; const Files: TArray<IPdfAttachment>; out Data: TBytes): Boolean;

    procedure WritePages;
    procedure WritePageOrError(const PageIndex: Integer);
    procedure WriteFailedPage(const PageIndex: Integer; const Reason: string);
    procedure WritePage(const Page: TPdfPageContent);
    procedure WriteFonts(const Page: TPdfPageContent);
    procedure WriteBlocks(const Page: TPdfPageContent);
    procedure WriteBlock(const Block: TPdfContentBlock; const Page: TPdfPageContent);
    procedure WriteLine(const Line: TPdfContentLine; const Page: TPdfPageContent);
    procedure WriteSegment(const Segment: TPdfContentSegment; const Page: TPdfPageContent);
    procedure WriteWord(const Word: TPdfContentWord; const Page: TPdfPageContent);
    procedure WriteQuads(const Quads: TArray<TPdfQuad>);
    procedure WriteImages(const Page: TPdfPageContent);
    procedure WriteImage(const Info: TPdfImageInfo; const Data: TArray<TPdfImageData>);
    procedure WriteImageData(const Key: string; const Data: TPdfImageData);
    procedure WriteMatrix(const Matrix: TPdfMatrix);
    procedure WriteLinks(const Page: TPdfPageContent);
    procedure WriteWidgets(const Page: TPdfPageContent);
    procedure WriteShapes(const Page: TPdfPageContent);
    function ImageDataOf(const Page: TPdfPageContent): TArray<TPdfImageData>;
    function ObjectKeyOf(const Info: TPdfImageInfo): string;
    function NeedsImageData(const Page: TPdfPageContent): Boolean;
    function IsDataWritten(const Key: string): Boolean;

  public
    constructor Create(const Document: IPdfDocument; const Stream: TStream; const Options: TPdfJsonOptions);
    destructor Destroy; override;

    procedure Write;
  end;

{ TPdfJsonSinkStream }

constructor TPdfJsonSinkStream.Create(const Target: TStream);
begin
  inherited Create;
  FTarget := Target;
end;

procedure TPdfJsonSinkStream.Abandon;
begin
  FIsAbandoned := True;
end;

function TPdfJsonSinkStream.Read(var Buffer; Count: Longint): Longint;
begin
  Result := FTarget.Read(Buffer, Count);
end;

function TPdfJsonSinkStream.Write(const Buffer; Count: Longint): Longint;
begin
  if FIsAbandoned then
  begin
    Exit(Count);
  end;
  Result := FTarget.Write(Buffer, Count);
end;

function TPdfJsonSinkStream.Seek(const Offset: Int64; Origin: TSeekOrigin): Int64;
begin
  Result := FTarget.Seek(Offset, Origin);
end;

{ TPdfJsonOptions }

class function TPdfJsonOptions.Default: TPdfJsonOptions;
begin
  Result.Content := TPdfContentOptions.Default;
  Result.IncludeImageData := False;
  Result.IncludeAttachmentData := False;
  Result.IncludeXmp := False;
  Result.Indented := False;
end;

{ TPdfJsonExporter }

class procedure TPdfJsonExporter.Export(const Document: IPdfDocument; const Stream: TStream; const Options: TPdfJsonOptions);
begin
  if not Assigned(Stream) then
  begin
    raise EArgumentNilException.Create('Stream');
  end;

  const Sink = TPdfJsonSinkStream.Create(Stream);
  try
    const Writer = TPdfJsonWriter.Create(Document, Sink, Options);
    try
      try
        Writer.Write;
      except
        // What the writer finishes when it is freed must not reach the stream
        Sink.Abandon;
        raise;
      end;
    finally
      Writer.Free;
    end;
  finally
    Sink.Free;
  end;
end;

class function TPdfJsonExporter.Export(const Document: IPdfDocument; const Options: TPdfJsonOptions): string;
begin
  const Stream = TBytesStream.Create;
  try
    Export(Document, Stream, Options);
    Result := TEncoding.UTF8.GetString(Stream.Bytes, 0, Stream.Size);
  finally
    Stream.Free;
  end;
end;

class function TPdfJsonExporter.Export(const Document: IPdfDocument): string;
begin
  Result := Export(Document, TPdfJsonOptions.Default);
end;

{ TPdfJsonWriter }

constructor TPdfJsonWriter.Create(const Document: IPdfDocument; const Stream: TStream; const Options: TPdfJsonOptions);
begin
  inherited Create;
  FDocument := Document;
  FOptions := Options;
  FReader := TPdfContent.Open(Document, Options.Content);
{$IFDEF PDF4D_TESTS}
  if Assigned(TPdfJsonExporter.ReaderHook) then
  begin
    FReader := TPdfJsonExporter.ReaderHook(FReader);
  end;
{$ENDIF}
  // No byte order mark
  FEncoding := TUTF8Encoding.Create(False);
  FStreamWriter := TStreamWriter.Create(Stream, FEncoding, BufferSize);
  // The stream is written when the buffer is full and after every page, not after every token
  FStreamWriter.AutoFlush := False;
  // The line break of the indented text is a line feed on every platform, as in the text values
  FStreamWriter.NewLine := #10;
  FJson := TJsonTextWriter.Create(FStreamWriter, False);
  if Options.Indented then
  begin
    FJson.Formatting := TJsonFormatting.Indented;
  end;
  FBase64 := TBase64Encoding.Create(0);
  FImageKeys := TDictionary<string, Boolean>.Create;
end;

destructor TPdfJsonWriter.Destroy;
begin
  FImageKeys.Free;
  FBase64.Free;
  FJson.Free;
  FStreamWriter.Free;
  FEncoding.Free;
  inherited;
end;

class function TPdfJsonWriter.TextDetailName(const Detail: TPdfTextDetail): string;
begin
  case Detail of
    TPdfTextDetail.None      : Result := 'none';
    TPdfTextDetail.PlainText : Result := 'text';
    TPdfTextDetail.Lines     : Result := 'lines';
    TPdfTextDetail.Words     : Result := 'words';
  else
    raise ENotSupportedException.CreateFmt('Unsupported text detail: %d', [Ord(Detail)]);
  end;
end;

class function TPdfJsonWriter.FieldKindName(const Kind: TPdfFieldKind): string;
begin
  case Kind of
    TPdfFieldKind.Text        : Result := 'text';
    TPdfFieldKind.CheckBox    : Result := 'checkBox';
    TPdfFieldKind.RadioButton : Result := 'radioButton';
    TPdfFieldKind.PushButton  : Result := 'pushButton';
    TPdfFieldKind.ComboBox    : Result := 'comboBox';
    TPdfFieldKind.ListBox     : Result := 'listBox';
    TPdfFieldKind.Signature   : Result := 'signature';
    TPdfFieldKind.NonTerminal : Result := 'nonTerminal';
  else
    raise ENotSupportedException.CreateFmt('Unsupported field kind: %d', [Ord(Kind)]);
  end;
end;

class function TPdfJsonWriter.LinkKindName(const Kind: TPdfLinkKind): string;
begin
  case Kind of
    TPdfLinkKind.&GoTo : Result := 'goTo';
    TPdfLinkKind.Uri   : Result := 'uri';
    TPdfLinkKind.Other : Result := 'other';
  else
    raise ENotSupportedException.CreateFmt('Unsupported link kind: %d', [Ord(Kind)]);
  end;
end;

class function TPdfJsonWriter.ShapeKindName(const Kind: TPdfShapeKind): string;
begin
  case Kind of
    TPdfShapeKind.Line      : Result := 'line';
    TPdfShapeKind.Rectangle : Result := 'rectangle';
  else
    raise ENotSupportedException.CreateFmt('Unsupported shape kind: %d', [Ord(Kind)]);
  end;
end;

class function TPdfJsonWriter.LastPartOf(const FullName: string): string;
begin
  const Dot = FullName.LastIndexOf('.');
  Result := FullName.Substring(Dot + 1);
end;

class function TPdfJsonWriter.IsOneOf(const Key: string; const Keys: array of string): Boolean;
begin
  Result := False;
  for var Candidate in Keys do
  begin
    if Key = Candidate then
    begin
      Exit(True);
    end;
  end;
end;

class function TPdfJsonWriter.FailedData(const Count: Integer; const Reason: string): TArray<TPdfImageData>;
begin
  SetLength(Result, Count);
  for var Index := 0 to Count - 1 do
  begin
    Result[Index].Format := TPdfImageDataFormat.None;
    Result[Index].Error := Reason;
  end;
end;

procedure TPdfJsonWriter.WriteText(const Name, Value: string);
begin
  FJson.WritePropertyName(TPdfJsonText.Sanitized(Name));
  FJson.WriteValue(TPdfJsonText.Normalized(Value));
end;

procedure TPdfJsonWriter.WriteFlag(const Name: string; const Value: Boolean);
begin
  FJson.WritePropertyName(Name);
  FJson.WriteValue(Value);
end;

procedure TPdfJsonWriter.WriteInteger(const Name: string; const Value: Int64);
begin
  FJson.WritePropertyName(Name);
  FJson.WriteValue(Value);
end;

procedure TPdfJsonWriter.WriteNumberValue(const Value: Double);
begin
  FJson.WriteRawValue(TPdfJsonText.Number(Value));
end;

procedure TPdfJsonWriter.WriteNumber(const Name: string; const Value: Double);
begin
  FJson.WritePropertyName(Name);
  WriteNumberValue(Value);
end;

procedure TPdfJsonWriter.WriteBox(const Name: string; const Box: TRectF);
begin
  FJson.WritePropertyName(Name);
  FJson.WriteStartObject;
  WriteNumber('left', Box.Left);
  WriteNumber('top', Box.Top);
  // In Double: the edges of a hostile box can be a Single apart from the largest value
  WriteNumber('width', Max(Double(Box.Right) - Double(Box.Left), 0));
  WriteNumber('height', Max(Double(Box.Bottom) - Double(Box.Top), 0));
  FJson.WriteEndObject;
end;

procedure TPdfJsonWriter.WritePoint(const Name: string; const Point: TPointF);
begin
  FJson.WritePropertyName(Name);
  FJson.WriteStartObject;
  WriteNumber('x', Point.X);
  WriteNumber('y', Point.Y);
  FJson.WriteEndObject;
end;

// The base64 text is written in pieces: it needs no escaping, so it is never held as a whole
procedure TPdfJsonWriter.WriteBytes(const Name: string; const Bytes: TBytes);
begin
  FJson.WritePropertyName(Name);
  FJson.WriteRawValue('"');
  var Start := 0;
  while Start < Length(Bytes) do
  begin
    const Count = Min(Base64ChunkBytes, Length(Bytes) - Start);
    FJson.WriteRaw(FBase64.EncodeBytesToString(@Bytes[Start], Count));
    Inc(Start, Count);
  end;
  FJson.WriteRaw('"');
end;

procedure TPdfJsonWriter.Write;
begin
  FJson.WriteStartObject;
  WriteText('schemaVersion', SchemaVersion);
  WriteText('producer', ProducerName);
  WriteOptions;
  WriteDocument;
  WritePages;
  FJson.WriteEndObject;
  FStreamWriter.Flush;
end;

procedure TPdfJsonWriter.WriteOptions;
begin
  const Content = FOptions.Content;
  FJson.WritePropertyName('options');
  FJson.WriteStartObject;
  WriteText('textDetail', TextDetailName(Content.TextDetail));
  WriteFlag('includeFonts', Content.IncludeFonts);
  WriteFlag('includeQuads', Content.IncludeQuads);
  WriteFlag('includeImages', Content.IncludeImages);
  WriteFlag('includeImageData', FOptions.IncludeImageData);
  WriteFlag('includeGraphics', Content.IncludeGraphics);
  WriteFlag('includeAttachmentData', FOptions.IncludeAttachmentData);
  WriteFlag('includeXmp', FOptions.IncludeXmp);
  // A page before the first is an open end, as 0 is
  WriteInteger('startPage', Max(Content.StartPage, 0));
  WriteInteger('endPage', Max(Content.EndPage, 0));
  FJson.WriteEndObject;
end;

procedure TPdfJsonWriter.WriteDocument;
begin
  const Content = FReader.Document;
  FJson.WritePropertyName('document');
  FJson.WriteStartObject;
  WriteNumber('version', Content.Version);
  WriteFlag('encrypted', Content.IsEncrypted);
  WritePermissions;
  if HasInfo then
  begin
    WriteInfo;
  end;
  WriteXmp;
  WriteInteger('pageCount', Content.PageCount);
  WriteOutline;
  WriteFields;
  WriteAttachments;
  FJson.WriteEndObject;
end;

procedure TPdfJsonWriter.WritePermissions;
begin
  const Permissions = FReader.Document.Permissions;
  FJson.WritePropertyName('permissions');
  FJson.WriteStartObject;
  WriteFlag('print', Permissions.CanPrint);
  WriteFlag('modify', Permissions.CanModify);
  WriteFlag('extractContent', Permissions.CanExtractContent);
  WriteFlag('modifyAnnotations', Permissions.CanModifyAnnotations);
  WriteFlag('fillInForm', Permissions.CanFillInForm);
  WriteFlag('extractForAccessibility', Permissions.CanExtractForAccessibility);
  WriteFlag('assembleDocument', Permissions.CanAssembleDocument);
  WriteFlag('printFaithful', Permissions.CanPrintFaithful);
  WriteFlag('ownerPermission', Permissions.IsOwnerPermission);
  WriteInteger('bits', Permissions.Bits);
  FJson.WriteEndObject;
end;

// True when WriteInfo has something to write: a date that cannot be read is not an entry
function TPdfJsonWriter.HasInfo: Boolean;
begin
  const Content = FReader.Document;
  Result := Content.HasCreationDate or Content.HasModificationDate;
  for var Entry in Content.Info do
  begin
    if not IsOneOf(Entry.Key, DateInfoKeys) then
    begin
      Exit(True);
    end;
  end;
end;

procedure TPdfJsonWriter.WriteInfo;
begin
  FJson.WritePropertyName('info');
  FJson.WriteStartObject;
  for var Entry in FReader.Document.Info do
  begin
    if IsOneOf(Entry.Key, TextInfoKeys) then
    begin
      WriteText(Entry.Key.ToLower, Entry.Value);
    end;
  end;
  WriteInfoDates;
  WriteCustomInfo;
  FJson.WriteEndObject;
end;

procedure TPdfJsonWriter.WriteInfoDates;
begin
  const Content = FReader.Document;
  if Content.HasCreationDate then
  begin
    WriteText('creationDate', TPdfJsonText.IsoDate(Content.CreationDate, Content.CreationOffsetMinutes));
  end;
  if Content.HasModificationDate then
  begin
    WriteText('modificationDate', TPdfJsonText.IsoDate(Content.ModificationDate, Content.ModificationOffsetMinutes));
  end;
end;

procedure TPdfJsonWriter.WriteCustomInfo;
begin
  var HasCustom := False;
  for var Entry in FReader.Document.Info do
  begin
    if IsOneOf(Entry.Key, TextInfoKeys) or IsOneOf(Entry.Key, DateInfoKeys) then
    begin
      Continue;
    end;

    if not HasCustom then
    begin
      FJson.WritePropertyName('custom');
      FJson.WriteStartObject;
      HasCustom := True;
    end;
    WriteText(Entry.Key, Entry.Value);
  end;

  if HasCustom then
  begin
    FJson.WriteEndObject;
  end;
end;

procedure TPdfJsonWriter.WriteXmp;
begin
  const IsWanted = (FOptions.IncludeXmp and (FReader.Document.XmpSize > 0));
  if not IsWanted then
  begin
    Exit;
  end;

  try
    WriteText('xmp', TPdfJsonText.XmpText(FDocument.XmpMetadata));
  except
    // A metadata stream that cannot be read is left out, like the data of an attachment
    on Failure: EPdfException do
    begin
      Exit;
    end;
  end;
end;

procedure TPdfJsonWriter.WriteOutline;
begin
  const Nodes = FReader.Document.Outline;
  if Length(Nodes) = 0 then
  begin
    Exit;
  end;

  FJson.WritePropertyName('outline');
  WriteOutlineNodes(Nodes);
end;

procedure TPdfJsonWriter.WriteOutlineNodes(const Nodes: TArray<TPdfOutlineNode>);
begin
  FJson.WriteStartArray;
  for var Node in Nodes do
  begin
    FJson.WriteStartObject;
    WriteText('title', Node.Title);
    if Node.HasPageIndex then
    begin
      WriteInteger('pageIndex', Node.PageIndex);
    end;
    if Length(Node.Children) > 0 then
    begin
      FJson.WritePropertyName('children');
      WriteOutlineNodes(Node.Children);
    end;
    FJson.WriteEndObject;
  end;
  FJson.WriteEndArray;
end;

procedure TPdfJsonWriter.WriteFields;
begin
  const Nodes = FReader.Document.Fields;
  if Length(Nodes) = 0 then
  begin
    Exit;
  end;

  FJson.WritePropertyName('fields');
  WriteFieldNodes(Nodes);
end;

procedure TPdfJsonWriter.WriteFieldNodes(const Nodes: TArray<TPdfFieldNode>);
begin
  FJson.WriteStartArray;
  for var Node in Nodes do
  begin
    FJson.WriteStartObject;
    WriteText('name', LastPartOf(Node.FullName));
    WriteText('fullName', Node.FullName);
    WriteText('kind', FieldKindName(Node.Kind));
    if not Node.Value.IsEmpty then
    begin
      WriteText('value', Node.Value);
    end;
    if Length(Node.Children) > 0 then
    begin
      FJson.WritePropertyName('children');
      WriteFieldNodes(Node.Children);
    end;
    FJson.WriteEndObject;
  end;
  FJson.WriteEndArray;
end;

procedure TPdfJsonWriter.WriteAttachments;
begin
  const Attachments = FReader.Document.Attachments;
  if Length(Attachments) = 0 then
  begin
    Exit;
  end;

  const Files = AttachmentFiles;
  FJson.WritePropertyName('attachments');
  FJson.WriteStartArray;
  for var Position := 0 to High(Attachments) do
  begin
    WriteAttachment(Attachments[Position], Position, Files);
  end;
  FJson.WriteEndArray;
end;

procedure TPdfJsonWriter.WriteAttachment(const Info: TPdfAttachmentInfo; const Position: Integer; const Files: TArray<IPdfAttachment>);
begin
  FJson.WriteStartObject;
  WriteText('fileName', Info.FileName);
  if not Info.Description.IsEmpty then
  begin
    WriteText('description', Info.Description);
  end;
  if Info.HasSize then
  begin
    WriteInteger('size', Max(Info.Size, 0));
  end;
  if not Info.MimeSubtype.IsEmpty then
  begin
    WriteText('mimeType', Info.MimeSubtype);
  end;

  var Data: TBytes;
  const HasData = (FOptions.IncludeAttachmentData and AttachmentDataOf(Position, Files, Data));
  if HasData then
  begin
    WriteBytes('data', Data);
  end;
  FJson.WriteEndObject;
end;

// The files of the document, read once for the whole list; empty when the data is not wanted or the list cannot be read
function TPdfJsonWriter.AttachmentFiles: TArray<IPdfAttachment>;
begin
  Result := nil;
  if not FOptions.IncludeAttachmentData then
  begin
    Exit;
  end;

  try
    Result := FDocument.Attachments;
  except
    on Failure: EPdfException do
    begin
      Result := nil;
    end;
  end;
end;

// False for a file whose stream is missing or cannot be decoded; the entry then has no data
function TPdfJsonWriter.AttachmentDataOf(const Position: Integer; const Files: TArray<IPdfAttachment>; out Data: TBytes): Boolean;
begin
  Data := nil;
  Result := (Position < Length(Files));
  if not Result then
  begin
    Exit;
  end;

  try
    Data := Files[Position].Data;
  except
    on Failure: EPdfException do
    begin
      Result := False;
    end;
  end;
end;

procedure TPdfJsonWriter.WritePages;
begin
  FJson.WritePropertyName('pages');
  FJson.WriteStartArray;
  const Content = FReader.Options;
  for var PageIndex := Content.FirstPageIndex to Content.LastPageIndex(FReader.Document.PageCount) do
  begin
    WritePageOrError(PageIndex);
    FStreamWriter.Flush;
  end;
  FJson.WriteEndArray;
end;

procedure TPdfJsonWriter.WritePageOrError(const PageIndex: Integer);
begin
  var Page: TPdfPageContent := nil;
  try
    try
      Page := FReader.ReadPage(PageIndex);
      WritePage(Page);
    finally
      Page.Free;
    end;
  except
    on Failure: EPdfException do
    begin
      WriteFailedPage(PageIndex, Failure.Message);
    end;
  end;
end;

procedure TPdfJsonWriter.WriteFailedPage(const PageIndex: Integer; const Reason: string);
begin
  FJson.WriteStartObject;
  WriteInteger('index', PageIndex);
  WriteNumber('width', 0);
  WriteNumber('height', 0);
  WriteInteger('rotation', 0);
  WriteText('error', Format(PageNotReadableText, [Reason]));
  FJson.WriteEndObject;
end;

procedure TPdfJsonWriter.WritePage(const Page: TPdfPageContent);
begin
  FJson.WriteStartObject;
  WriteInteger('index', Page.Index);
  if not Page.Label_.IsEmpty then
  begin
    WriteText('label', Page.Label_);
  end;
  WriteNumber('width', Max(Page.Width, 0));
  WriteNumber('height', Max(Page.Height, 0));
  WriteInteger('rotation', Page.Rotation);
  if FOptions.Content.TextDetail <> TPdfTextDetail.None then
  begin
    WriteText('text', Page.Text);
  end;
  WriteFonts(Page);
  WriteBlocks(Page);
  WriteImages(Page);
  WriteLinks(Page);
  WriteWidgets(Page);
  WriteShapes(Page);
  FJson.WriteEndObject;
end;

procedure TPdfJsonWriter.WriteFonts(const Page: TPdfPageContent);
begin
  const IsWanted = (FOptions.Content.IncludeFonts and (Length(Page.Fonts) > 0));
  if not IsWanted then
  begin
    Exit;
  end;

  FJson.WritePropertyName('fonts');
  FJson.WriteStartArray;
  for var Font in Page.Fonts do
  begin
    FJson.WriteStartObject;
    WriteText('name', Font.Name);
    WriteNumber('size', Max(Font.Size, 0));
    WriteFlag('bold', Font.Bold);
    WriteFlag('italic', Font.Italic);
    FJson.WriteEndObject;
  end;
  FJson.WriteEndArray;
end;

procedure TPdfJsonWriter.WriteBlocks(const Page: TPdfPageContent);
begin
  const HasLayout = (FOptions.Content.TextDetail in [TPdfTextDetail.Lines, TPdfTextDetail.Words]);
  const IsWanted = (HasLayout and (Length(Page.Blocks) > 0));
  if not IsWanted then
  begin
    Exit;
  end;

  FJson.WritePropertyName('blocks');
  FJson.WriteStartArray;
  for var Block in Page.Blocks do
  begin
    WriteBlock(Block, Page);
  end;
  FJson.WriteEndArray;
end;

procedure TPdfJsonWriter.WriteBlock(const Block: TPdfContentBlock; const Page: TPdfPageContent);
begin
  FJson.WriteStartObject;
  WriteText('text', Block.Text);
  WriteBox('box', Block.Box);
  FJson.WritePropertyName('lines');
  FJson.WriteStartArray;
  for var Line in Block.Lines do
  begin
    WriteLine(Line, Page);
  end;
  FJson.WriteEndArray;
  FJson.WriteEndObject;
end;

procedure TPdfJsonWriter.WriteLine(const Line: TPdfContentLine; const Page: TPdfPageContent);
begin
  FJson.WriteStartObject;
  WriteText('text', Line.Text);
  WriteBox('box', Line.Box);
  FJson.WritePropertyName('segments');
  FJson.WriteStartArray;
  for var Segment in Line.Segments do
  begin
    WriteSegment(Segment, Page);
  end;
  FJson.WriteEndArray;
  FJson.WriteEndObject;
end;

procedure TPdfJsonWriter.WriteSegment(const Segment: TPdfContentSegment; const Page: TPdfPageContent);
begin
  FJson.WriteStartObject;
  WriteText('text', Segment.Text);
  WriteBox('box', Segment.Box);
  if FOptions.Content.TextDetail = TPdfTextDetail.Words then
  begin
    FJson.WritePropertyName('words');
    FJson.WriteStartArray;
    for var Word in Segment.Words do
    begin
      WriteWord(Word, Page);
    end;
    FJson.WriteEndArray;
  end;
  FJson.WriteEndObject;
end;

procedure TPdfJsonWriter.WriteWord(const Word: TPdfContentWord; const Page: TPdfPageContent);
begin
  FJson.WriteStartObject;
  WriteText('text', Word.Text);
  WriteBox('box', Word.Box);
  const HasFont = (FOptions.Content.IncludeFonts and (Word.FontIndex >= 0) and (Word.FontIndex < Length(Page.Fonts)));
  if HasFont then
  begin
    WriteInteger('font', Word.FontIndex);
  end;
  WriteQuads(Word.Quads);
  FJson.WriteEndObject;
end;

procedure TPdfJsonWriter.WriteQuads(const Quads: TArray<TPdfQuad>);
begin
  const IsWanted = (FOptions.Content.IncludeQuads and (Length(Quads) > 0));
  if not IsWanted then
  begin
    Exit;
  end;

  FJson.WritePropertyName('quads');
  FJson.WriteStartArray;
  for var Quad in Quads do
  begin
    FJson.WriteStartArray;
    for var Corner in [Quad.P1, Quad.P2, Quad.P3, Quad.P4] do
    begin
      WriteNumberValue(Corner.X);
      WriteNumberValue(Corner.Y);
    end;
    FJson.WriteEndArray;
  end;
  FJson.WriteEndArray;
end;

procedure TPdfJsonWriter.WriteImages(const Page: TPdfPageContent);
begin
  if Length(Page.Images) = 0 then
  begin
    Exit;
  end;

  // The data of the page is read in one walk and held until the page is written
  const Data = ImageDataOf(Page);
  FJson.WritePropertyName('images');
  FJson.WriteStartArray;
  for var Info in Page.Images do
  begin
    WriteImage(Info, Data);
  end;
  FJson.WriteEndArray;
end;

// Nothing is decoded for a page whose placements have all their data written already
function TPdfJsonWriter.ImageDataOf(const Page: TPdfPageContent): TArray<TPdfImageData>;
begin
  Result := nil;
  if not NeedsImageData(Page) then
  begin
    Exit;
  end;

  const Count = Length(Page.Images);
  try
    Result := FReader.Images(Page.Index).GetAllData;
    if Length(Result) <> Count then
    begin
      Result := FailedData(Count, MismatchText);
    end;
  except
    on Failure: EPdfException do
    begin
      Result := FailedData(Count, Failure.Message);
    end;
  end;
end;

function TPdfJsonWriter.NeedsImageData(const Page: TPdfPageContent): Boolean;
begin
  Result := False;
  if not FOptions.IncludeImageData then
  begin
    Exit;
  end;

  for var Info in Page.Images do
  begin
    if not IsDataWritten(ObjectKeyOf(Info)) then
    begin
      Exit(True);
    end;
  end;
end;

// An image without a key (an inline image) has no other placement to share its data with
function TPdfJsonWriter.IsDataWritten(const Key: string): Boolean;
begin
  Result := ((not Key.IsEmpty) and FImageKeys.ContainsKey(Key));
end;

function TPdfJsonWriter.ObjectKeyOf(const Info: TPdfImageInfo): string;
begin
  Result := '';
  const HasKey = ((not Info.IsInline) and (Info.ObjectNumber > 0));
  if HasKey then
  begin
    Result := Format('%d %d', [Info.ObjectNumber, Info.Generation]);
  end;
end;

procedure TPdfJsonWriter.WriteImage(const Info: TPdfImageInfo; const Data: TArray<TPdfImageData>);
begin
  FJson.WriteStartObject;
  WriteInteger('index', Info.Index);
  WriteBox('box', Info.Box);
  WriteMatrix(Info.Matrix);
  WriteInteger('pixelWidth', Max(Info.PixelWidth, 0));
  WriteInteger('pixelHeight', Max(Info.PixelHeight, 0));
  WriteInteger('bitsPerComponent', Max(Info.BitsPerComponent, 0));
  WriteInteger('componentCount', Max(Info.ComponentCount, 0));
  if not Info.ColorSpace.IsEmpty then
  begin
    WriteText('colorSpace', Info.ColorSpace);
  end;
  FJson.WritePropertyName('filters');
  FJson.WriteStartArray;
  for var Filter in Info.Filters do
  begin
    FJson.WriteValue(TPdfJsonText.Normalized(Filter));
  end;
  FJson.WriteEndArray;
  WriteFlag('stencil', Info.IsStencil);
  WriteFlag('hasMask', Info.HasMask);
  WriteFlag('inline', Info.IsInline);

  const Key = ObjectKeyOf(Info);
  if not Key.IsEmpty then
  begin
    WriteText('objectKey', Key);
  end;

  // Only the first placement of an object carries its data, once the data is written
  const CarriesData = (FOptions.IncludeImageData and (Info.Index < Length(Data)) and (not IsDataWritten(Key)));
  if CarriesData then
  begin
    WriteImageData(Key, Data[Info.Index]);
  end;
  FJson.WriteEndObject;
end;

procedure TPdfJsonWriter.WriteImageData(const Key: string; const Data: TPdfImageData);
begin
  if Data.Format = TPdfImageDataFormat.None then
  begin
    var Reason := Data.Error;
    if Reason.IsEmpty then
    begin
      Reason := NoDataText;
    end;
    WriteText('dataError', Reason);
    Exit;
  end;

  FJson.WritePropertyName('data');
  FJson.WriteStartObject;
  WriteText('mimeType', Data.MimeType);
  WriteBytes('base64', Data.Bytes);
  WriteInteger('width', Max(Data.Width, 0));
  WriteInteger('height', Max(Data.Height, 0));
  WriteFlag('downscaled', Data.Downscaled);
  if not Data.RawFilter.IsEmpty then
  begin
    WriteText('rawFilter', Data.RawFilter);
  end;
  FJson.WriteEndObject;
  if not Key.IsEmpty then
  begin
    FImageKeys.AddOrSetValue(Key, True);
  end;
end;

procedure TPdfJsonWriter.WriteMatrix(const Matrix: TPdfMatrix);
begin
  FJson.WritePropertyName('matrix');
  FJson.WriteStartArray;
  for var Column := 0 to 5 do
  begin
    WriteNumberValue(Matrix.GetValue(Column div 2, Column mod 2));
  end;
  FJson.WriteEndArray;
end;

procedure TPdfJsonWriter.WriteLinks(const Page: TPdfPageContent);
begin
  if Length(Page.Links) = 0 then
  begin
    Exit;
  end;

  FJson.WritePropertyName('links');
  FJson.WriteStartArray;
  for var Link in Page.Links do
  begin
    FJson.WriteStartObject;
    WriteText('kind', LinkKindName(Link.Kind));
    WriteBox('box', Link.Box);
    if not Link.Uri.IsEmpty then
    begin
      WriteText('uri', Link.Uri);
    end;
    if (Link.Kind = TPdfLinkKind.&GoTo) and (Link.TargetPageIndex >= 0) then
    begin
      WriteInteger('targetPageIndex', Link.TargetPageIndex);
    end;
    if Length(Link.WordIndexes) > 0 then
    begin
      FJson.WritePropertyName('words');
      FJson.WriteStartArray;
      for var WordIndex in Link.WordIndexes do
      begin
        FJson.WriteValue(WordIndex);
      end;
      FJson.WriteEndArray;
    end;
    FJson.WriteEndObject;
  end;
  FJson.WriteEndArray;
end;

procedure TPdfJsonWriter.WriteWidgets(const Page: TPdfPageContent);
begin
  if Length(Page.Widgets) = 0 then
  begin
    Exit;
  end;

  FJson.WritePropertyName('widgets');
  FJson.WriteStartArray;
  for var Widget in Page.Widgets do
  begin
    FJson.WriteStartObject;
    WriteText('fieldName', Widget.FieldName);
    WriteText('kind', FieldKindName(Widget.Kind));
    if not Widget.Value.IsEmpty then
    begin
      WriteText('value', Widget.Value);
    end;
    WriteBox('box', Widget.Box);
    FJson.WriteEndObject;
  end;
  FJson.WriteEndArray;
end;

procedure TPdfJsonWriter.WriteShapes(const Page: TPdfPageContent);
begin
  if Length(Page.Shapes) = 0 then
  begin
    Exit;
  end;

  FJson.WritePropertyName('shapes');
  FJson.WriteStartArray;
  for var Shape in Page.Shapes do
  begin
    FJson.WriteStartObject;
    WriteText('kind', ShapeKindName(Shape.Kind));
    WriteBox('box', Shape.Box);
    if Shape.Kind = TPdfShapeKind.Line then
    begin
      WritePoint('from', Shape.From);
      WritePoint('to', Shape.To_);
    end;
    WriteFlag('stroked', Shape.Stroked);
    WriteFlag('filled', Shape.Filled);
    WriteNumber('lineWidth', Max(Shape.LineWidth, 0));
    FJson.WriteEndObject;
  end;
  FJson.WriteEndArray;
end;

end.
