// Copyright 2026 GDK Software
// Licensed under the Apache License, Version 2.0; see the LICENSE file.
unit Pdf4D.Tests.Signatures.Tests;

interface

uses
  System.SysUtils,
  DUnitX.TestFramework,
  Pdf4D.Api.Document.Interfaces;

type
  // The signatures must be those that PDFBox 3.0.8 reads: tests/reference/signatures holds what the oracle wrote
  // (tools/oracle/generate-signatures.ps1) for the signed files it made with PDFBox and for the corpus files with a
  // signature field or a signature dictionary. The format is in docs/golden-format.md.
  [TestFixture]
  [Category('Corpus')]
  TSignaturesAcceptanceTests = class
  strict private
    class function ReferenceFolder: string; static;
    class function PathOfReference(const FileLine: string; out Password: string): string; static;
    class function ByteRangeText(const Values: TArray<Int64>): string; static;
    class function ContentsText(const Contents: TBytes): string; static;
    class function SignDateText(const Document: IPdfDocument; const Index: Integer): string; static;
    class function Describe(const Document: IPdfDocument): TArray<string>; static;

  public
    [Test]
    procedure TestSignaturesEqualPdfBox;

    [Test]
    procedure TestSignedFilesCoverThemselvesOnlyWithoutLaterUpdates;

    [Test]
    procedure TestCorpusFilesWithoutReferenceHaveNoSignatureFields;
  end;

implementation

uses
  System.Classes,
  System.Hash,
  System.IOUtils,
  System.Generics.Collections,
  Pdf4D.Api.Document,
  Pdf4D.Api.DocumentModel.Interfaces,
  Pdf4D.Api.Signature.Interfaces,
  Pdf4D.Common.Defines,
  Pdf4D.Model.DateConverter,
  Pdf4D.Model.Field,
  Pdf4D.Model.Signature,
  Pdf4D.Tests.Corpus,
  Pdf4D.Tests.StructureDump;

const
  FilePrefix = 'file: ';
  GeneratedPrefix = 'pdf/';
  CorpusPrefix = 'corpus/';
  Separator = ' | ';

{ TSignaturesAcceptanceTests }

class function TSignaturesAcceptanceTests.ReferenceFolder: string;
begin
  Result := TPath.Combine(TPath.Combine(TPath.GetDirectoryName(TCorpus.Folder), 'reference'), 'signatures');
end;

class function TSignaturesAcceptanceTests.PathOfReference(const FileLine: string; out Password: string): string;
begin
  Password := '';
  const Relative = FileLine.Substring(Length(FilePrefix));
  if Relative.StartsWith(CorpusPrefix) then
  begin
    const CorpusFile = Relative.Substring(Length(CorpusPrefix));
    Password := TCorpus.PasswordFor(CorpusFile);
    Result := TCorpus.PdfPath(CorpusFile);
  end
  else
  begin
    Result := TPath.Combine(ReferenceFolder, Relative.Replace('/', PathDelim));
  end;
end;

class function TSignaturesAcceptanceTests.ByteRangeText(const Values: TArray<Int64>): string;
begin
  const Parts = TStringList.Create;
  try
    for var Value in Values do
    begin
      Parts.Add(IntToStr(Value));
    end;
    Result := string.Join(' ', Parts.ToStringArray);
  finally
    Parts.Free;
  end;
end;

class function TSignaturesAcceptanceTests.ContentsText(const Contents: TBytes): string;
begin
  var Hash := THashSHA2.Create(THashSHA2.TSHA2Version.SHA256);
  Hash.Update(Contents);
  Result := Format('%d %s', [Length(Contents), Hash.HashAsString.ToLower]);
end;

class function TSignaturesAcceptanceTests.SignDateText(const Document: IPdfDocument; const Index: Integer): string;
begin
  const Signature = Document.Signatures[Index];
  if Signature.HasSignDate then
  begin
    Result := TDateConverter.ToIso8601(Signature.SignDate, Signature.SignDateOffsetMinutes);
  end
  else
  begin
    Result := '';
  end;
end;

// The lines of the oracle: the fields of GetSignatureFields, with the values of IPdfDocument.Signatures for the signed ones
class function TSignaturesAcceptanceTests.Describe(const Document: IPdfDocument): TArray<string>;
begin
  var Model: IPdfDocumentModel;
  Assert.IsTrue(Supports(Document, IPdfDocumentModel, Model));

  const Lines = TList<string>.Create;
  try
    const Signatures = Document.Signatures;
    var SignatureIndex := 0;
    for var Field in Model.ModelDocument.GetSignatureFields do
    begin
      const Name = TStructureDump.EscapedText(Field.FullyQualifiedName);
      var Ignored: TPDSignature;
      if not Field.TryGetSignature(Ignored) then
      begin
        Lines.Add('unsigned: ' + Name);
        Continue;
      end;

      const Signature = Signatures[SignatureIndex];
      var CoverText := 'partial';
      if Signature.CoversWholeDocument then
      begin
        CoverText := 'covers';
      end;
      Lines.Add('signature: ' + Name +
                Separator + TStructureDump.EscapedText(Signature.Filter) +
                Separator + TStructureDump.EscapedText(Signature.SubFilter) +
                Separator + TStructureDump.EscapedText(Signature.Name) +
                Separator + TStructureDump.EscapedText(Signature.Reason) +
                Separator + TStructureDump.EscapedText(Signature.Location) +
                Separator + TStructureDump.EscapedText(Signature.ContactInfo) +
                Separator + SignDateText(Document, SignatureIndex) +
                Separator + ByteRangeText(Signature.ByteRange) +
                Separator + ContentsText(Signature.Contents) +
                Separator + CoverText);
      Inc(SignatureIndex);
    end;
    Lines.Add(Format('signed: %d', [Length(Signatures)]));
    Result := Lines.ToArray;
  finally
    Lines.Free;
  end;
end;

procedure TSignaturesAcceptanceTests.TestSignaturesEqualPdfBox;
begin
  const References = TDirectory.GetFiles(ReferenceFolder, '*.txt');
  Assert.IsTrue(Length(References) >= 10, 'The signature references were not found in ' + ReferenceFolder);

  const Failures = TStringList.Create;
  try
    for var Reference in References do
    begin
      const Expected = TFile.ReadAllLines(Reference, TEncoding.UTF8);
      var Password: string;
      const PdfPath = PathOfReference(Expected[0], Password);
      var Options := TPdfLoadOptions.Default;
      Options.Password := Password;
      const Actual = Describe(TPdfDocument.Load(PdfPath, Options));

      const ExpectedLines = Copy(Expected, 1, Length(Expected) - 1);
      const ExpectedText = string.Join(sLineBreak, ExpectedLines);
      const ActualText = string.Join(sLineBreak, Actual);
      if ExpectedText <> ActualText then
      begin
        Failures.Add(Format('%s:%sexpected:%s%s%sactual:%s%s', [TPath.GetFileName(Reference), sLineBreak, sLineBreak, ExpectedText,
                                                                 sLineBreak, sLineBreak, ActualText]));
      end;
    end;
    Assert.AreEqual(0, Failures.Count, Failures.Text);
  finally
    Failures.Free;
  end;
end;

// Not a comparison with PDFBox: the files that the oracle made say what each signature must cover
procedure TSignaturesAcceptanceTests.TestSignedFilesCoverThemselvesOnlyWithoutLaterUpdates;
begin
  const Folder = TPath.Combine(ReferenceFolder, 'pdf');

  const Signed = TPdfDocument.Load(TPath.Combine(Folder, 'signed.pdf'));
  Assert.AreEqual<Integer>(1, Length(Signed.Signatures));
  Assert.IsTrue(Signed.Signatures[0].CoversWholeDocument);

  const Updated = TPdfDocument.Load(TPath.Combine(Folder, 'signed-then-updated.pdf'));
  Assert.AreEqual<Integer>(1, Length(Updated.Signatures));
  Assert.IsFalse(Updated.Signatures[0].CoversWholeDocument);

  const Twice = TPdfDocument.Load(TPath.Combine(Folder, 'signed-twice.pdf'));
  Assert.AreEqual<Integer>(2, Length(Twice.Signatures));
  Assert.IsFalse(Twice.Signatures[0].CoversWholeDocument);
  Assert.IsTrue(Twice.Signatures[1].CoversWholeDocument);

  const Encrypted = TPdfDocument.Load(TPath.Combine(Folder, 'signed-encrypted.pdf'));
  Assert.IsTrue(Encrypted.IsEncrypted);
  Assert.AreEqual<Integer>(1, Length(Encrypted.Signatures));
  Assert.IsTrue(Encrypted.Signatures[0].CoversWholeDocument);

  const Unsigned = TPdfDocument.Load(TPath.Combine(Folder, 'unsigned-field.pdf'));
  Assert.AreEqual<Integer>(0, Length(Unsigned.Signatures));
  Assert.AreEqual(TPdfFieldKind.Signature, Unsigned.Fields[0].Kind);
  Assert.IsNull(Unsigned.Fields[0].Signature);
end;

procedure TSignaturesAcceptanceTests.TestCorpusFilesWithoutReferenceHaveNoSignatureFields;
begin
  const Failures = TStringList.Create;
  try
    var Checked := 0;
    for var RelativePath in TCorpus.Files do
    begin
      if TFile.Exists(TPath.Combine(ReferenceFolder, TCorpus.GoldenName(RelativePath) + '.txt')) then
      begin
        Continue;
      end;

      var Options := TPdfLoadOptions.Default;
      Options.Password := TCorpus.PasswordFor(RelativePath);
      var Document: IPdfDocument;
      try
        Document := TPdfDocument.Load(TCorpus.PdfPath(RelativePath), Options);
      except
        on EPdfException do
        begin
          Continue;
        end;
      end;

      var Model: IPdfDocumentModel;
      Assert.IsTrue(Supports(Document, IPdfDocumentModel, Model));
      try
        const Count = Length(Model.ModelDocument.GetSignatureFields);
        if Count > 0 then
        begin
          Failures.Add(Format('%s: %d signature fields', [RelativePath, Count]));
        end;
      except
        on Failure: EPdfException do
        begin
          Failures.Add(Format('%s: %s', [RelativePath, Failure.Message]));
        end;
      end;
      Inc(Checked);
    end;
    Assert.IsTrue(Checked > 100, Format('Only %d corpus files were checked', [Checked]));
    Assert.AreEqual(0, Failures.Count, Failures.Text);
  finally
    Failures.Free;
  end;
end;

end.
