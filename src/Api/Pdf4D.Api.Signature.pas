// Copyright 2026 GDK Software
// Licensed under the Apache License, Version 2.0; see the LICENSE file.
unit Pdf4D.Api.Signature;

interface

uses
  System.SysUtils,
  Pdf4D.Api.DocumentHandle,
  Pdf4D.Api.Signature.Interfaces,
  Pdf4D.Model.Signature;

type
  TPdfSignature = class(TInterfacedObject, IPdfSignature)
  private
    FHandle: IPdfDocumentHandle;
    FSignature: TPDSignature;

    procedure LogFailure(const What: string; const Failure: Exception);
    function TryReadSignDate(out Value: TDateTime; out OffsetMinutes: Integer): Boolean;
    function FileLength: Int64;

  public
    // The signature belongs to its field, which the handle keeps alive
    constructor Create(const Handle: IPdfDocumentHandle; const Signature: TPDSignature);

    // The signatures of a list of the model as API objects
    class function Wrap(const Handle: IPdfDocumentHandle; const Signatures: TArray<TPDSignature>): TArray<IPdfSignature>; static;

    function Name: string;
    function Reason: string;
    function Location: string;
    function ContactInfo: string;
    function HasSignDate: Boolean;
    function SignDate: TDateTime;
    function SignDateOffsetMinutes: Integer;
    function Filter: string;
    function SubFilter: string;
    function ByteRange: TArray<Int64>;
    function Contents: TBytes;
    function CoversWholeDocument: Boolean;
  end;

implementation

uses
  Pdf4D.Common.Defines;

{ TPdfSignature }

constructor TPdfSignature.Create(const Handle: IPdfDocumentHandle; const Signature: TPDSignature);
begin
  inherited Create;
  FHandle := Handle;
  FSignature := Signature;
end;

class function TPdfSignature.Wrap(const Handle: IPdfDocumentHandle; const Signatures: TArray<TPDSignature>): TArray<IPdfSignature>;
begin
  SetLength(Result, Length(Signatures));
  for var Position := 0 to High(Signatures) do
  begin
    Result[Position] := TPdfSignature.Create(Handle, Signatures[Position]);
  end;
end;

procedure TPdfSignature.LogFailure(const What: string; const Failure: Exception);
begin
  FHandle.Log.Error('Signature: %s cannot be read: %s', [What, Failure.Message]);
end;

function TPdfSignature.Name: string;
begin
  try
    Result := FSignature.Name;
  except
    on Failure: EPdfException do
    begin
      LogFailure('the name', Failure);
      Result := '';
    end;
  end;
end;

function TPdfSignature.Reason: string;
begin
  try
    Result := FSignature.Reason;
  except
    on Failure: EPdfException do
    begin
      LogFailure('the reason', Failure);
      Result := '';
    end;
  end;
end;

function TPdfSignature.Location: string;
begin
  try
    Result := FSignature.Location;
  except
    on Failure: EPdfException do
    begin
      LogFailure('the location', Failure);
      Result := '';
    end;
  end;
end;

function TPdfSignature.ContactInfo: string;
begin
  try
    Result := FSignature.ContactInfo;
  except
    on Failure: EPdfException do
    begin
      LogFailure('the contact info', Failure);
      Result := '';
    end;
  end;
end;

function TPdfSignature.TryReadSignDate(out Value: TDateTime; out OffsetMinutes: Integer): Boolean;
begin
  try
    Result := FSignature.TryGetSignDate(Value, OffsetMinutes);
  except
    on Failure: EPdfException do
    begin
      LogFailure('the sign date', Failure);
      Value := 0;
      OffsetMinutes := 0;
      Result := False;
    end;
  end;
end;

function TPdfSignature.HasSignDate: Boolean;
begin
  var Value: TDateTime;
  var OffsetMinutes: Integer;
  Result := TryReadSignDate(Value, OffsetMinutes);
end;

function TPdfSignature.SignDate: TDateTime;
begin
  var OffsetMinutes: Integer;
  TryReadSignDate(Result, OffsetMinutes);
end;

function TPdfSignature.SignDateOffsetMinutes: Integer;
begin
  var Value: TDateTime;
  TryReadSignDate(Value, Result);
end;

function TPdfSignature.Filter: string;
begin
  try
    Result := FSignature.Filter;
  except
    on Failure: EPdfException do
    begin
      LogFailure('the filter', Failure);
      Result := '';
    end;
  end;
end;

function TPdfSignature.SubFilter: string;
begin
  try
    Result := FSignature.SubFilter;
  except
    on Failure: EPdfException do
    begin
      LogFailure('the sub filter', Failure);
      Result := '';
    end;
  end;
end;

function TPdfSignature.ByteRange: TArray<Int64>;
begin
  try
    Result := FSignature.ByteRange;
  except
    on Failure: EPdfException do
    begin
      LogFailure('the byte range', Failure);
      Result := nil;
    end;
  end;
end;

function TPdfSignature.Contents: TBytes;
begin
  try
    Result := FSignature.Contents;
  except
    on Failure: EPdfException do
    begin
      LogFailure('the contents', Failure);
      Result := nil;
    end;
  end;
end;

function TPdfSignature.FileLength: Int64;
begin
  Result := FHandle.Document.CosDocument.Source.Length;
end;

function TPdfSignature.CoversWholeDocument: Boolean;
begin
  try
    Result := FSignature.CoversFile(FileLength);
  except
    on Failure: EPdfException do
    begin
      LogFailure('the byte range', Failure);
      Result := False;
    end;
  end;
end;

end.
