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
  Pdf4D.Cos.Dictionary,
  Pdf4D.IO.RandomAccessRead;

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

    class function IsHexWhiteSpace(const Value: Integer): Boolean; static;
    class function TryGetHexValue(const Value: Integer; out HexValue: Byte): Boolean; static;
    class function IsDigitOfContents(const HexValue: Byte; const DigitIndex: Int64; const Contents: TBytes): Boolean; static;
    function ByteRangeHoldsOnlyIntegers: Boolean;
    function TryGetGap(const FileLength: Int64; out GapStart, GapEnd: Int64): Boolean;
    class function IsNoLongerThanAStringOf(const GapLength: Int64; const Contents: TBytes): Boolean; static;
    function IsGapTheContents(const Source: TRandomAccessRead; const GapStart, GapEnd: Int64): Boolean;
    function HexDigitsAreTheContents(const Source: TRandomAccessRead; const DigitsEnd: Int64; const Contents: TBytes): Boolean;

  public
    // The dictionary is not owned. Log may be nil.
    constructor Create(const Dictionary: TCosDictionary; const Log: TPdfLog);

    // Port of getSignDate: /M read like the dates of /Info (TDateConverter). False when /M is missing or its text is no date.
    function TryGetSignDate(out Value: TDateTime; out OffsetMinutes: Integer): Boolean;

    // Not in PDFBox: what a verifier checks about /ByteRange before it trusts the digest. Source is the file of the
    // document; its position is the same afterwards. True when all of this holds:
    // - /ByteRange has exactly four values, two pairs of offset and length, each written as an integer;
    // - the first range starts at offset 0 and is not empty, the second starts behind it and ends at the end of the file;
    // - the gap between the ranges is one hexadecimal string and nothing else: it starts with '<', ends with '>' and
    //   holds only hexadecimal digits and white space in between, and is at most four bytes long for each byte of
    //   /Contents (room for about as much white space as digits);
    // - the bytes of that string are the bytes of the /Contents of this dictionary.
    // So every byte of the file is signed except the signature value itself. A file with an incremental update after
    // the signature gives False, and so does a /Contents that is written as a literal string (ISO 32000 asks for a
    // hexadecimal string) or that is not in the file as it is (a signature dictionary in an object stream).
    // Not checked: the signature itself, and that the gap is at the place where the parser read /Contents; the string
    // in the gap is compared with /Contents by its bytes.
    // A longer gap gives False without a read, so the check reads no more of the file than that.
    // TPDDocument.SignatureCoversFile keeps the answer for each signature dictionary.
    function CoversFile(const Source: TRandomAccessRead): Boolean;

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
  Pdf4D.Cos.Integer,
  Pdf4D.Cos.Names,
  Pdf4D.Cos.Number,
  Pdf4D.Cos.PdfArray,
  Pdf4D.Cos.PdfString,
  Pdf4D.Model.DateConverter;

const
  // What COSArray.getInt gives for an item that is no number
  MissingByteRangeValue = -1;
  ByteRangeValueCount = 4;
  // The '<' and the '>' of a hexadecimal string
  MinimumGapLength = 2;
  DigitsPerByte = 2;
  // A string in the gap may hold one byte of white space for each digit, which is more than a writer that puts a
  // space between the bytes or breaks the lines needs
  MaxGapBytesPerDigit = 2;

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

function TPDSignature.CoversFile(const Source: TRandomAccessRead): Boolean;
begin
  var GapStart: Int64;
  var GapEnd: Int64;
  Result := (TryGetGap(Source.Length, GapStart, GapEnd) and IsGapTheContents(Source, GapStart, GapEnd));
end;

// The gap between the two ranges of a /ByteRange that starts at offset 0 and ends at the end of the file
function TPDSignature.TryGetGap(const FileLength: Int64; out GapStart, GapEnd: Int64): Boolean;
begin
  GapStart := 0;
  GapEnd := 0;
  const Ranges = GetByteRange;
  const HasTwoPairs = (Length(Ranges) = ByteRangeValueCount);
  if not HasTwoPairs then
  begin
    if Length(Ranges) > 0 then
    begin
      LogWarning(Format('The /ByteRange of a signature has %d values, not two pairs of offset and length', [Length(Ranges)]));
    end;
    Exit(False);
  end;

  const StartsAtTheStart = ((Ranges[0] = 0) and (Ranges[1] > 0));
  const HasGapForAString = ((Ranges[2] >= MinimumGapLength) and (Ranges[2] <= FileLength) and (Ranges[1] <= Ranges[2] - MinimumGapLength));
  Result := (StartsAtTheStart and HasGapForAString and (Ranges[3] = FileLength - Ranges[2]) and ByteRangeHoldsOnlyIntegers);
  if Result then
  begin
    GapStart := Ranges[1];
    GapEnd := Ranges[2];
  end;
end;

// GetByteRange rounds a real number down as COSArray.getInt does; an offset or a length is an integer
function TPDSignature.ByteRangeHoldsOnlyIntegers: Boolean;
begin
  var Values: TCosArray;
  if not FDictionary.TryGetCosArray(TCosNames.ByteRange, Values) then
  begin
    Exit(False);
  end;

  for var Index := 0 to Values.Count - 1 do
  begin
    if not (Values.Get(Index) is TCosInteger) then
    begin
      Exit(False);
    end;
  end;
  Result := True;
end;

class function TPDSignature.IsNoLongerThanAStringOf(const GapLength: Int64; const Contents: TBytes): Boolean;
begin
  const DigitCount = Int64(Length(Contents)) * DigitsPerByte;
  Result := (GapLength <= MinimumGapLength + DigitCount * MaxGapBytesPerDigit);
end;

function TPDSignature.IsGapTheContents(const Source: TRandomAccessRead; const GapStart, GapEnd: Int64): Boolean;
begin
  const Contents = GetContents;
  const CanBeTheContents = ((Length(Contents) > 0) and IsNoLongerThanAStringOf(GapEnd - GapStart, Contents));
  if not CanBeTheContents then
  begin
    Exit(False);
  end;

  // The parser of the document reads from the same source
  const OriginalPosition = Source.GetPosition;
  try
    Source.Seek(GapStart);
    Result := ((Source.Read = Ord('<')) and HexDigitsAreTheContents(Source, GapEnd - 1, Contents) and (Source.Read = Ord('>')));
  finally
    Source.Seek(OriginalPosition);
  end;
end;

// Reads up to DigitsEnd. An odd number of digits stands for a last digit of 0, as the parser reads a hexadecimal string.
function TPDSignature.HexDigitsAreTheContents(const Source: TRandomAccessRead; const DigitsEnd: Int64; const Contents: TBytes): Boolean;
begin
  var DigitCount: Int64 := 0;
  while Source.GetPosition < DigitsEnd do
  begin
    const NextByte = Source.Read;
    if not IsHexWhiteSpace(NextByte) then
    begin
      var HexValue: Byte;
      const IsNextDigitOfContents = (TryGetHexValue(NextByte, HexValue) and IsDigitOfContents(HexValue, DigitCount, Contents));
      if not IsNextDigitOfContents then
      begin
        Exit(False);
      end;
      Inc(DigitCount);
    end;
  end;

  const HoldsEveryByte = ((DigitCount + 1) div 2 = Length(Contents));
  const MissingDigitIsZero = ((not Odd(DigitCount)) or IsDigitOfContents(0, DigitCount, Contents));
  Result := (HoldsEveryByte and MissingDigitIsZero);
end;

class function TPDSignature.IsDigitOfContents(const HexValue: Byte; const DigitIndex: Int64; const Contents: TBytes): Boolean;
begin
  const ByteIndex = DigitIndex div 2;
  const IsBehindTheContents = (ByteIndex >= Length(Contents));
  if IsBehindTheContents then
  begin
    Exit(False);
  end;

  const ContentsByte = Contents[ByteIndex];
  if Odd(DigitIndex) then
  begin
    Result := (HexValue = (ContentsByte and $0F));
  end
  else
  begin
    Result := (HexValue = (ContentsByte shr 4));
  end;
end;

// The white space that the parser skips inside a hexadecimal string, without the backspace that it skips as well
class function TPDSignature.IsHexWhiteSpace(const Value: Integer): Boolean;
begin
  case Value of
    9, 10, 12, 13, 32 : Result := True;
  else
    Result := False;
  end;
end;

class function TPDSignature.TryGetHexValue(const Value: Integer; out HexValue: Byte): Boolean;
begin
  Result := True;
  case Value of
    Ord('0')..Ord('9') : HexValue := Byte(Value - Ord('0'));
    Ord('a')..Ord('f') : HexValue := Byte(Value - Ord('a') + 10);
    Ord('A')..Ord('F') : HexValue := Byte(Value - Ord('A') + 10);
  else
    HexValue := 0;
    Result := False;
  end;
end;

end.
