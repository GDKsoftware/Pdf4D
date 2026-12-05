// Copyright 2026 GDK Software
// Licensed under the Apache License, Version 2.0; see the LICENSE file.
unit Pdf4D.Api.Outline.Tests;

interface

uses
  System.Generics.Collections,
  DUnitX.TestFramework,
  Pdf4D.Api.Outline.Interfaces;

type
  // The page indexes of the outline of files that Word exported (tests/outline, written by make-outline-samples.ps1)
  [TestFixture]
  TApiOutlineTests = class
  private
    class function SamplesFolder: string; static;
    class function PageIndexesOf(const FileName: string): string; static;
    class procedure AddItems(const Items: TArray<IPdfOutlineItem>; const Depth: Integer; const Lines: TList<string>); static;

  public
    [Test]
    procedure TestHeadingBookmarksGiveTheirPages;

    [Test]
    procedure TestNamedDestinationsAndGoToActionsGiveTheirPages;
  end;

implementation

uses
  System.SysUtils,
  System.IOUtils,
  Pdf4D.Api.Document,
  Pdf4D.Api.Document.Interfaces;

const
  SamplesEnvironmentVariable = 'PDF4D_OUTLINE_SAMPLES';
  SamplesFolderName = 'outline';
  ManifestName = 'manifest.csv';
  ItemSeparator = ' | ';

{ TApiOutlineTests }

// The folder with the samples: PDF4D_OUTLINE_SAMPLES when set, otherwise the first "outline" folder with a manifest on the
// way up from the test program
class function TApiOutlineTests.SamplesFolder: string;
begin
  const FromEnvironment = GetEnvironmentVariable(SamplesEnvironmentVariable);
  if FromEnvironment <> '' then
  begin
    Exit(FromEnvironment);
  end;

  var Current := TPath.GetDirectoryName(TPath.GetFullPath(ParamStr(0)));
  while Current <> '' do
  begin
    const Candidate = TPath.Combine(Current, SamplesFolderName);
    if TFile.Exists(TPath.Combine(Candidate, ManifestName)) then
    begin
      Exit(Candidate);
    end;

    const Parent = TPath.GetDirectoryName(Current);
    if Parent = Current then
    begin
      Break;
    end;
    Current := Parent;
  end;
  raise EFileNotFoundException.CreateFmt('The outline samples folder (tests/%s) was not found; set %s',
                                         [SamplesFolderName, SamplesEnvironmentVariable]);
end;

// Every item of the outline, depth first, as "<indent><title>=<page index>"; the index is -1 when TryGetPageIndex
// gives False
class function TApiOutlineTests.PageIndexesOf(const FileName: string): string;
begin
  const Document = TPdfDocument.Load(TPath.Combine(SamplesFolder, FileName));
  const Lines = TList<string>.Create;
  try
    AddItems(Document.Outline, 0, Lines);
    Result := string.Join(ItemSeparator, Lines.ToArray);
  finally
    Lines.Free;
  end;
end;

class procedure TApiOutlineTests.AddItems(const Items: TArray<IPdfOutlineItem>; const Depth: Integer; const Lines: TList<string>);
begin
  for var Item in Items do
  begin
    var PageIndex: Integer;
    const Resolved = Item.TryGetPageIndex(PageIndex);
    const ResolvedMatchesIndex = (Resolved = (PageIndex >= 0));
    Assert.IsTrue(ResolvedMatchesIndex, Format('%s: TryGetPageIndex gave %s with index %d',
                                               [Item.Title, BoolToStr(Resolved, True), PageIndex]));

    Lines.Add(Format('%s%s=%d', [StringOfChar('-', Depth), Item.Title, PageIndex]));
    AddItems(Item.Children, Depth + 1, Lines);
  end;
end;

procedure TApiOutlineTests.TestHeadingBookmarksGiveTheirPages;
begin
  const Expected = string.Join(ItemSeparator, ['Introduction=0', 'Getting started=1', '-Installation=2', '-First steps=3',
                                               'Advanced topics=4', '-Configuration=5', 'Appendix=6']);

  const Actual = PageIndexesOf('bookmarks.pdf');

  Assert.AreEqual(Expected, Actual);
end;

procedure TApiOutlineTests.TestNamedDestinationsAndGoToActionsGiveTheirPages;
begin
  const Expected = string.Join(ItemSeparator, ['Introduction=0', 'Getting started=1', 'Advanced topics=4', 'Appendix=6',
                                               'Missing destination=-1', 'Without destination=-1']);

  const Actual = PageIndexesOf('named-dests.pdf');

  Assert.AreEqual(Expected, Actual);
end;

end.
