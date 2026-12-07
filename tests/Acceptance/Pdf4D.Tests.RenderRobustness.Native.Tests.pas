// Copyright 2026 GDK Software
// Licensed under the Apache License, Version 2.0; see the LICENSE file.
// The render fuzz tests on the native backend: the mutated corpus, the generated graphics streams and the hostile documents of the shared
// base class, each drawn at 36 DPI with TPdfNativeBackend and the default limits. Only success or an EPdfException passes, within the time
// of the worker.
unit Pdf4D.Tests.RenderRobustness.Native.Tests;

{$EXCESSPRECISION OFF}

interface

uses
  DUnitX.TestFramework,
  Pdf4D.Render.Device.Interfaces,
  Pdf4D.Tests.Fuzz,
  Pdf4D.Tests.RenderRobustness.Base;

type
  [TestFixture]
  [Category('Fuzz')]
  TNativeRenderRobustnessTests = class(TRenderRobustnessTestsBase)
  protected
    function CreateBackend: IPdfRenderBackend; override;
    // A path of 5 000 000 segments and a dash of a million pieces, each within the time of the worker (10 s)
    procedure RunExtraHostile(const Campaign: TFuzzCampaign); override;
  end;

implementation

uses
  System.SysUtils,
  Pdf4D.Render.Native.Backend;

{ TNativeRenderRobustnessTests }

function TNativeRenderRobustnessTests.CreateBackend: IPdfRenderBackend;
begin
  Result := TPdfNativeBackend.Create;
end;

procedure TNativeRenderRobustnessTests.RunExtraHostile(const Campaign: TFuzzCampaign);
const
  Pair = '100 100 l 0 0 l ';
  PairCount = 2500000;
  Mark = '0 0 1 rg 0 0 20 20 re f';
  // The time of the path of 5 000 000 segments in seconds. The run reads the 80 MB content stream three times (the render, then the text
  // extraction and the text layout of the probe), so the general limit of 10 s is too short. Measured (one run each): Win64 Release 13 to
  // 15 s, Win64 Debug 15 to 17 s, Win32 Debug 23 s. 40 s keeps a margin of more than two thirds over the slowest and stays below the 60 s
  // hang guard of the device contract tests; a path that is handled in more than linear time still exceeds it by far.
  LongPathSeconds = 40;
begin
  const Builder = TStringBuilder.Create(Length(Pair) * PairCount + 64);
  try
    Builder.Append('0 0 m ');
    for var Index := 1 to PairCount do
    begin
      Builder.Append(Pair);
    end;
    Builder.Append('f ').Append(Mark);
    RunHostileContent(Campaign, 'path of 5 000 000 segments', Builder.ToString, LongPathSeconds);
  finally
    Builder.Free;
  end;

  RunHostileContent(Campaign, 'dash of a million pieces', '[0.001 0.001] 0 d 1 w 0 100 m 2000 100 l S ' + Mark);
end;

end.
