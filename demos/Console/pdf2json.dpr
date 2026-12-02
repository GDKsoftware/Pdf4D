// Copyright 2026 GDK Software
// Licensed under the Apache License, Version 2.0; see the LICENSE file.
program pdf2json;

// Writes the content model of a PDF as JSON (docs/json-schema.md). The demo uses the public API only: TPdfDocument.Load and
// TPdfJsonExporter.Export. Exit codes: 0 done, 1 wrong use of the command line, 2 the PDF or the output could not be handled.

{$APPTYPE CONSOLE}

uses
  System.SysUtils,
  System.Classes,
  System.IOUtils,
{$IFDEF MSWINDOWS}
  Winapi.Windows,
{$ELSE}
  Posix.Signal,
  Posix.Stdio,
  Posix.Unistd,
{$ENDIF}
  Pdf4D.Common.Defines,
  Pdf4D.Api.Document,
  Pdf4D.Api.Document.Interfaces,
  Pdf4D.Extract.Content.Interfaces,
  Pdf4D.Extract.Json;

const
  ExitDone = 0;
  ExitUsage = 1;
  ExitPdfError = 2;
  OptionPrefix = '--';
  TemporaryExtension = '.tmp';
  UsageText =
    'pdf2json ' + Pdf4DVersion + ': writes the content of a PDF as JSON (UTF-8, no byte order mark).' + sLineBreak +
    sLineBreak +
    'Usage: pdf2json <input.pdf> [<output.json>] [options]' + sLineBreak +
    sLineBreak +
    'Without <output.json> the JSON goes to standard output as UTF-8 bytes: redirect or pipe it, a console may show accents wrongly.' + sLineBreak +
    'A file is written under a temporary name and renamed when the export is complete, so a failed export leaves no new' + sLineBreak +
    'file and keeps an existing one as it was.' + sLineBreak +
    sLineBreak +
    'Options:' + sLineBreak +
    '  --password <pw>          the password of an encrypted PDF' + sLineBreak +
    '  --detail none|text|lines|words' + sLineBreak +
    '                           how much of the text: none, the text of a page, blocks and lines, or words (default)' + sLineBreak +
    '  --images                 list the image placements of every page' + sLineBreak +
    '  --image-data             add the data of the images, as base64 (includes --images)' + sLineBreak +
    '  --graphics               list the lines and rectangles of every page' + sLineBreak +
    '  --attachments            add the data of the attached files, as base64' + sLineBreak +
    '  --xmp                    add the XMP metadata' + sLineBreak +
    '  --quads                  add the quads of the words (needs --detail words)' + sLineBreak +
    '  --indent                 indent the JSON' + sLineBreak +
    '  --pages <from>-<to>      only these pages; the numbers are 1-based, as page numbers in a viewer, and inclusive' + sLineBreak +
    '  --help                   this text' + sLineBreak +
    sLineBreak +
    'Exit code: 0 done, 1 wrong use of the command line, 2 the PDF could not be read or the output could not be written.';

type
  EUsageError = class(Exception);

  TPdf2JsonArguments = record
    InputFile: string;
    OutputFile: string;
    Password: string;
    IsHelpRequested: Boolean;
    Options: TPdfJsonOptions;
  end;

  TPdf2JsonArgumentParser = class
  private
    class function IsDigits(const Text: string): Boolean; static;
    class function ValueOf(const Index: Integer): string; static;
    class function DetailOf(const Text: string): TPdfTextDetail; static;
    class procedure ReadPages(const Text: string; var Options: TPdfJsonOptions); static;
  public
    class function Parse: TPdf2JsonArguments; static;
  end;

  TPdf2JsonApplication = class
  private
    class function OpenDocument(const Arguments: TPdf2JsonArguments): IPdfDocument; static;
    class function OpenStandardOutput: TStream; static;
    class procedure ExportToStandardOutput(const Document: IPdfDocument; const Options: TPdfJsonOptions); static;
    class procedure DeleteQuietly(const FileName: string); static;
    class procedure ExportToFile(const Document: IPdfDocument; const FileName: string; const Options: TPdfJsonOptions); static;
    class procedure ExportDocument(const Arguments: TPdf2JsonArguments); static;
  public
    class function Run: Integer; static;
  end;

{ TPdf2JsonArgumentParser }

class function TPdf2JsonArgumentParser.IsDigits(const Text: string): Boolean;
begin
  Result := Text <> '';
  for var Character in Text do
  begin
    if not CharInSet(Character, ['0'..'9']) then
    begin
      Exit(False);
    end;
  end;
end;

class function TPdf2JsonArgumentParser.ValueOf(const Index: Integer): string;
begin
  if Index > ParamCount then
  begin
    raise EUsageError.CreateFmt('%s needs a value', [ParamStr(Index - 1)]);
  end;
  Result := ParamStr(Index);
end;

class function TPdf2JsonArgumentParser.DetailOf(const Text: string): TPdfTextDetail;
begin
  if SameText(Text, 'none') then
  begin
    Exit(TPdfTextDetail.None);
  end;
  if SameText(Text, 'text') then
  begin
    Exit(TPdfTextDetail.PlainText);
  end;
  if SameText(Text, 'lines') then
  begin
    Exit(TPdfTextDetail.Lines);
  end;
  if SameText(Text, 'words') then
  begin
    Exit(TPdfTextDetail.Words);
  end;
  raise EUsageError.CreateFmt('Unknown detail "%s", use none, text, lines or words', [Text]);
end;

class procedure TPdf2JsonArgumentParser.ReadPages(const Text: string; var Options: TPdfJsonOptions);
begin
  const Dash = Pos('-', Text);
  const FirstText = Copy(Text, 1, Dash - 1);
  const LastText = Copy(Text, Dash + 1, MaxInt);
  if (Dash = 0) or not IsDigits(FirstText) or not IsDigits(LastText) then
  begin
    raise EUsageError.CreateFmt('Pages "%s" must be <from>-<to>, for example 2-5', [Text]);
  end;

  var FirstPage, LastPage: Integer;
  if not TryStrToInt(FirstText, FirstPage) or not TryStrToInt(LastText, LastPage) or (FirstPage < 1) or (LastPage < FirstPage) then
  begin
    raise EUsageError.CreateFmt('Pages "%s" must be 1-based, with <to> not before <from>', [Text]);
  end;
  Options.Content.StartPage := FirstPage;
  Options.Content.EndPage := LastPage;
end;

class function TPdf2JsonArgumentParser.Parse: TPdf2JsonArguments;
begin
  Result := Default(TPdf2JsonArguments);
  Result.Options := TPdfJsonOptions.Default;
  // The demo lists no images unless asked, to keep the output short
  Result.Options.Content.IncludeImages := False;

  var Index := 1;
  while Index <= ParamCount do
  begin
    const Argument = ParamStr(Index);
    if SameText(Argument, '--help') then
    begin
      Result.IsHelpRequested := True;
    end
    else if SameText(Argument, '--password') then
    begin
      Inc(Index);
      Result.Password := ValueOf(Index);
    end
    else if SameText(Argument, '--detail') then
    begin
      Inc(Index);
      Result.Options.Content.TextDetail := DetailOf(ValueOf(Index));
    end
    else if SameText(Argument, '--pages') then
    begin
      Inc(Index);
      ReadPages(ValueOf(Index), Result.Options);
    end
    else if SameText(Argument, '--images') then
    begin
      Result.Options.Content.IncludeImages := True;
    end
    else if SameText(Argument, '--image-data') then
    begin
      Result.Options.Content.IncludeImages := True;
      Result.Options.IncludeImageData := True;
    end
    else if SameText(Argument, '--graphics') then
    begin
      Result.Options.Content.IncludeGraphics := True;
    end
    else if SameText(Argument, '--attachments') then
    begin
      Result.Options.IncludeAttachmentData := True;
    end
    else if SameText(Argument, '--xmp') then
    begin
      Result.Options.IncludeXmp := True;
    end
    else if SameText(Argument, '--quads') then
    begin
      Result.Options.Content.IncludeQuads := True;
    end
    else if SameText(Argument, '--indent') then
    begin
      Result.Options.Indented := True;
    end
    else if Argument.StartsWith(OptionPrefix) then
    begin
      raise EUsageError.CreateFmt('Unknown option "%s"', [Argument]);
    end
    else if Result.InputFile = '' then
    begin
      Result.InputFile := Argument;
    end
    else if Result.OutputFile = '' then
    begin
      Result.OutputFile := Argument;
    end
    else
    begin
      raise EUsageError.CreateFmt('Unexpected argument "%s"', [Argument]);
    end;
    Inc(Index);
  end;

  if (Result.InputFile = '') and not Result.IsHelpRequested then
  begin
    raise EUsageError.Create('No input file');
  end;
end;

{ TPdf2JsonApplication }

class function TPdf2JsonApplication.OpenDocument(const Arguments: TPdf2JsonArguments): IPdfDocument;
begin
  var LoadOptions := TPdfLoadOptions.Default;
  LoadOptions.Password := Arguments.Password;
  Result := TPdfDocument.Load(Arguments.InputFile, LoadOptions);
end;

class function TPdf2JsonApplication.OpenStandardOutput: TStream;
begin
{$IFDEF MSWINDOWS}
  Result := THandleStream.Create(GetStdHandle(STD_OUTPUT_HANDLE));
{$ELSE}
  // A closed pipe must give a write error (exit code 2), not end the process with SIGPIPE
  signal(SIGPIPE, TSignalHandler(SIG_IGN));
  Result := THandleStream.Create(STDOUT_FILENO);
{$ENDIF}
end;

class procedure TPdf2JsonApplication.ExportToStandardOutput(const Document: IPdfDocument; const Options: TPdfJsonOptions);
begin
  const Output = OpenStandardOutput;
  try
    TPdfJsonExporter.Export(Document, Output, Options);
  finally
    Output.Free;
  end;
end;

// The error that is being handled is the one to report, so a file that cannot be deleted is not reported over it
class procedure TPdf2JsonApplication.DeleteQuietly(const FileName: string);
begin
  try
    TFile.Delete(FileName);
  except
    on Exception do
    begin
      // nothing more can be done about a file that stays; the original error is raised by the caller
    end;
  end;
end;

// The JSON is written to a temporary file next to the target and the file is renamed when the export is complete: a failed export
// leaves no half-written document; an existing output file stays as it was
class procedure TPdf2JsonApplication.ExportToFile(const Document: IPdfDocument; const FileName: string; const Options: TPdfJsonOptions);
begin
  // A name of its own, so that no other file is overwritten and two runs to the same output do not collide
  const TemporaryFile = FileName + '.' + TPath.GetGUIDFileName(False) + TemporaryExtension;
  try
    const Output = TFileStream.Create(TemporaryFile, fmCreate);
    try
      TPdfJsonExporter.Export(Document, Output, Options);
    finally
      Output.Free;
    end;

    // The rename replaces an existing file in one step, so a failure keeps the old output
{$IFDEF MSWINDOWS}
    const IsReplaced = MoveFileEx(PChar(TemporaryFile), PChar(FileName), MOVEFILE_REPLACE_EXISTING);
{$ELSE}
    const IsReplaced = RenameFile(TemporaryFile, FileName);
{$ENDIF}
    if not IsReplaced then
    begin
      RaiseLastOSError;
    end;
  except
    DeleteQuietly(TemporaryFile);
    raise;
  end;
end;

class procedure TPdf2JsonApplication.ExportDocument(const Arguments: TPdf2JsonArguments);
begin
  // The document is opened first, so that a missing file or a wrong password creates no output file
  const Document = OpenDocument(Arguments);
  if Arguments.OutputFile = '' then
  begin
    ExportToStandardOutput(Document, Arguments.Options);
  end
  else
  begin
    ExportToFile(Document, Arguments.OutputFile, Arguments.Options);
  end;
end;

class function TPdf2JsonApplication.Run: Integer;
begin
  var Arguments: TPdf2JsonArguments;
  try
    Arguments := TPdf2JsonArgumentParser.Parse;
  except
    on Error: EUsageError do
    begin
      Writeln(ErrOutput, 'pdf2json: ', Error.Message);
      Writeln(ErrOutput, 'Try "pdf2json --help".');
      Exit(ExitUsage);
    end;
  end;

  if Arguments.IsHelpRequested then
  begin
    Writeln(UsageText);
    Exit(ExitDone);
  end;

  try
    ExportDocument(Arguments);
    Result := ExitDone;
  except
    // A damaged PDF, a wrong password, a missing file or a write error: all are reported the same way
    on Error: Exception do
    begin
      Writeln(ErrOutput, 'pdf2json: ', Error.Message);
      Result := ExitPdfError;
    end;
  end;
end;

begin
  ExitCode := TPdf2JsonApplication.Run;
end.
