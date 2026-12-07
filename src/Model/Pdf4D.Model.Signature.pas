// Copyright 2026 GDK Software
// Licensed under the Apache License, Version 2.0; see the LICENSE file.
// Contains code derived from Apache PDFBox, Copyright The Apache Software Foundation; see the NOTICE file.
// Port of: pdfbox/src/main/java/org/apache/pdfbox/pdmodel/interactive/digitalsignature/PDSignature.java (3.0.8),
// the read side
unit Pdf4D.Model.Signature;

interface

uses
  System.SysUtils,
  Pdf4D.Common.Log,
  Pdf4D.Cos.Dictionary;

type
  // A signature dictionary (the /V of a signature field). A view on the dictionary: it owns nothing, the dictionary
  // belongs to the document. Nothing is verified: PDFBox core does not check the signature either. The text entries
  // give an empty string where PDFBox gives null.
  TPDSignature = class
  private
    FDictionary: TCosDictionary;
    FLog: TPdfLog;

    function GetFilter: string;
    function GetSubFilter: string;
    function GetName: string;
    function GetLocation: string;
    function GetReason: string;
    function GetContactInfo: string;
    function GetByteRange: TArray<Int64>;
    function GetContents: TBytes;
    procedure LogWarning(const Message: string);

  public
    // The dictionary is not owned. Log may be nil.
    constructor Create(const Dictionary: TCosDictionary; const Log: TPdfLog);

    // Port of getSignDate: /M read like the dates of /Info (TDateConverter). False when /M is missing or its text is no date.
    function TryGetSignDate(out Value: TDateTime; out OffsetMinutes: Integer): Boolean;

    // Not in PDFBox: what its signature examples check before they verify. True when /ByteRange has pairs of offset and
    // length, starts at offset 0, has no range that goes back or has a negative length, and its last range ends at the end
    // of the file (byteRange[2] + byteRange[3] = file length for the usual four values). A file with an incremental update
    // after the signature gives False.
    function CoversFile(const FileLength: Int64): Boolean;

    // Port of getFilter and getSubFilter (getNameAsString: a name or a string)
    property Filter: string read GetFilter;
    property SubFilter: string read GetSubFilter;
    property Name: string read GetName;
    property Location: string read GetLocation;
    property Reason: string read GetReason;
    property ContactInfo: string read GetContactInfo;
    // Port of getByteRange: the values of /ByteRange, empty when it is no array. As in COSArray.getInt an item that is
    // no direct number gives -1. The values are Int64 where PDFBox has int, so that a file above 2 GB is described.
    property ByteRange: TArray<Int64> read GetByteRange;
    // Port of getContents(): the bytes of the /Contents string as the file holds them (the security handler leaves the
    // /Contents of a signature dictionary undecrypted). Empty when /Contents is no string.
    property Contents: TBytes read GetContents;
    property CosObject: TCosDictionary read FDictionary;
  end;

implementation

uses
  Pdf4D.Cos.Base,
  Pdf4D.Cos.Names,
  Pdf4D.Cos.Number,
  Pdf4D.Cos.PdfArray,
  Pdf4D.Cos.PdfString,
  Pdf4D.Model.DateConverter;

const
  // What COSArray.getInt gives for an item that is no number
  MissingByteRangeValue = -1;

{ TPDSignature }

constructor TPDSignature.Create(const Dictionary: TCosDictionary; const Log: TPdfLog);
begin
  inherited Create;
  FDictionary := Dictionary;
  FLog := Log;
end;

procedure TPDSignature.LogWarning(const Message: string);
begin
  if Assigned(FLog) then
  begin
    FLog.Warning(Message);
  end;
end;

function TPDSignature.GetFilter: string;
begin
  Result := FDictionary.GetNameAsString(TCosNames.Filter, '');
end;

function TPDSignature.GetSubFilter: string;
begin
  Result := FDictionary.GetNameAsString(TCosNames.SubFilter, '');
end;

function TPDSignature.GetName: string;
begin
  Result := FDictionary.GetString(TCosNames.Name, '');
end;

function TPDSignature.GetLocation: string;
begin
  Result := FDictionary.GetString(TCosNames.Location, '');
end;

function TPDSignature.GetReason: string;
begin
  Result := FDictionary.GetString(TCosNames.Reason, '');
end;

function TPDSignature.GetContactInfo: string;
begin
  Result := FDictionary.GetString(TCosNames.ContactInfo, '');
end;

// Port of COSDictionary.getDate: only a string can hold a date
function TPDSignature.TryGetSignDate(out Value: TDateTime; out OffsetMinutes: Integer): Boolean;
begin
  Value := 0;
  OffsetMinutes := 0;
  var Item: TCosBase;
  Result := (FDictionary.TryGetDictionaryObject(TCosNames.M, Item) and (Item is TCosString) and
             TDateConverter.TryParse(TCosString(Item).GetString, Value, OffsetMinutes));
end;

function TPDSignature.GetByteRange: TArray<Int64>;
begin
  Result := nil;
  var Values: TCosArray;
  if not FDictionary.TryGetCosArray(TCosNames.ByteRange, Values) then
  begin
    if FDictionary.ContainsKey(TCosNames.ByteRange) then
    begin
      LogWarning('The /ByteRange of a signature is no array');
    end;
    Exit;
  end;

  SetLength(Result, Values.Count);
  for var Index := 0 to Values.Count - 1 do
  begin
    // COSArray.getInt looks at the item itself: an indirect reference is no number there
    const Item = Values.Get(Index);
    if Item is TCosNumber then
    begin
      Result[Index] := TCosNumber(Item).LongValue;
    end
    else
    begin
      LogWarning(Format('The /ByteRange of a signature holds no number at position %d', [Index]));
      Result[Index] := MissingByteRangeValue;
    end;
  end;
end;

function TPDSignature.GetContents: TBytes;
begin
  var Item: TCosBase;
  if FDictionary.TryGetDictionaryObject(TCosNames.Contents, Item) and (Item is TCosString) then
  begin
    Result := Copy(TCosString(Item).Bytes);
  end
  else
  begin
    Result := nil;
  end;
end;

function TPDSignature.CoversFile(const FileLength: Int64): Boolean;
begin
  const Ranges = GetByteRange;
  const IsPaired = ((Length(Ranges) >= 2) and not Odd(Length(Ranges)));
  if not IsPaired then
  begin
    if Length(Ranges) > 0 then
    begin
      LogWarning(Format('The /ByteRange of a signature has %d values, not pairs of offset and length', [Length(Ranges)]));
    end;
    Exit(False);
  end;

  if Ranges[0] <> 0 then
  begin
    Exit(False);
  end;

  var RangeEnd: Int64 := 0;
  var Index := 0;
  while Index < Length(Ranges) do
  begin
    const Offset = Ranges[Index];
    const Count = Ranges[Index + 1];
    const IsInOrder = ((Offset >= RangeEnd) and (Count >= 0) and (Count <= High(Int64) - Offset));
    if not IsInOrder then
    begin
      Exit(False);
    end;
    RangeEnd := Offset + Count;
    Inc(Index, 2);
  end;
  Result := (RangeEnd = FileLength);
end;

end.
