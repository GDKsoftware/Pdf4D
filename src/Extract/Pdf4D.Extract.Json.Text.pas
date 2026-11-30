// Copyright 2026 GDK Software
// Licensed under the Apache License, Version 2.0; see the LICENSE file.
unit Pdf4D.Extract.Json.Text;

{$EXCESSPRECISION OFF}

// The text and the numbers of the JSON export. Internal to the package: the API of the export is in Pdf4D.Extract.Json.

interface

type
  TPdfJsonText = class
  private
    const ReplacementChar = #$FFFD;
    // Above this a value is written as it is: the rounding would overflow
    const MaxRoundedMagnitude = 1.0E15;
    const Hundred = 100;
    const MaxOffsetMinutes = 1439;
    const MinutesPerHour = 60;

  private
    class function IsHighSurrogate(const Value: Char): Boolean; static;
    class function IsLowSurrogate(const Value: Char): Boolean; static;

  public
    // Text in which every lone surrogate is U+FFFD, so that it encodes as UTF-8
    class function Sanitized(const Text: string): string; static;
    // The shortest text of the value rounded to 2 decimals, with a point; a value that is not finite gives 0
    class function Number(const Value: Double): string; static;
    // yyyy-mm-ddThh:nn:ss with the offset: Z for 0, otherwise +hh:nn or -hh:nn
    class function IsoDate(const WallClock: TDateTime; const OffsetMinutes: Integer): string; static;
  end;

implementation

uses
  System.SysUtils,
  System.Math;

{ TPdfJsonText }

class function TPdfJsonText.IsHighSurrogate(const Value: Char): Boolean;
begin
  Result := ((Value >= #$D800) and (Value <= #$DBFF));
end;

class function TPdfJsonText.IsLowSurrogate(const Value: Char): Boolean;
begin
  Result := ((Value >= #$DC00) and (Value <= #$DFFF));
end;

class function TPdfJsonText.Sanitized(const Text: string): string;
begin
  // Result shares the characters of Text until the first replacement
  Result := Text;
  var Position := 1;
  while Position <= Length(Text) do
  begin
    const Current = Text[Position];
    const IsPair = (IsHighSurrogate(Current) and (Position < Length(Text)) and IsLowSurrogate(Text[Position + 1]));
    if IsPair then
    begin
      Inc(Position, 2);
      Continue;
    end;

    if IsHighSurrogate(Current) or IsLowSurrogate(Current) then
    begin
      Result[Position] := ReplacementChar;
    end;
    Inc(Position);
  end;
end;

class function TPdfJsonText.Number(const Value: Double): string;
begin
  const IsUsable = (not (IsNan(Value) or IsInfinite(Value)));
  if not IsUsable then
  begin
    Exit('0');
  end;

  var Rounded := Value;
  const CanRound = (Abs(Value) < MaxRoundedMagnitude);
  if CanRound then
  begin
    Rounded := Floor(Value * Hundred + 0.5) / Hundred;
  end;

  // A value that rounds to zero is written as 0, never as -0
  if Rounded = 0 then
  begin
    Exit('0');
  end;
  Result := FloatToStr(Rounded, TFormatSettings.Invariant);
end;

class function TPdfJsonText.IsoDate(const WallClock: TDateTime; const OffsetMinutes: Integer): string;
begin
  const Offset = EnsureRange(OffsetMinutes, -MaxOffsetMinutes, MaxOffsetMinutes);
  var Suffix: string := 'Z';
  if Offset <> 0 then
  begin
    const Sign = Char(IfThen(Offset < 0, Ord('-'), Ord('+')));
    Suffix := Format('%s%.2d:%.2d', [Sign, Abs(Offset) div MinutesPerHour, Abs(Offset) mod MinutesPerHour]);
  end;
  Result := FormatDateTime('yyyy"-"mm"-"dd"T"hh":"nn":"ss', WallClock, TFormatSettings.Invariant) + Suffix;
end;

end.
