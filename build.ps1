param(
    [ValidateSet('Win32', 'Win64', 'Linux64', 'All')]
    [string]$Platform = 'All',

    [ValidateSet('Debug', 'Release')]
    [string]$Config = 'Debug',

    # The Linux64 SDK folder; by default the one the IDE has registered as the default Linux64 SDK
    [string]$LinuxSdkPath,

    # Build and run one test project only; the packages are always built
    [ValidateSet('Pdf4D.Tests', 'Pdf4D.Skia.Tests', 'Pdf4D.Vcl.Tests', 'Pdf4D.FMX.Tests', 'All')]
    [string]$Suite = 'All',

    # Run only these fixtures of each test project (DUnitX -r:, comma separated, full names as Unit.Class), for example
    # Pdf4D.Render.Native.Path.Tests.TTsPathTests,Pdf4D.Render.Native.Stroker.Tests.TTsStrokerTests
    # A filter that matches no test in Pdf4D.Tests fails the run; in the other test projects it only warns
    [string]$Fixtures,

    # Run the quick suite instead of every test: the categories Core and Extended, and only those Corpus fixtures that the changes since
    # -Base touch (tests\corpus-fixtures.json). Fuzz does not run. Not together with -Fixtures. See docs/building.md.
    [switch]$Quick,

    # The revision that -Quick compares with: the changes are those since the merge base of this revision and HEAD, plus the changes in
    # the working tree and the new files that git does not ignore
    [string]$Base = 'origin/main',

    # The time that one test program may run, in minutes. A program that runs longer is killed (with its child processes) and the build
    # fails with a message that names the suite.
    [ValidateRange(0.01, 1440)]
    [double]$SuiteTimeoutMinutes = 60
)

$ErrorActionPreference = 'Stop'

$RsVars = 'C:\Program Files (x86)\Embarcadero\Studio\37.0\bin\rsvars.bat'
$WslDistro = 'Ubuntu'
$BdsFolder = Split-Path -Parent (Split-Path -Parent $RsVars)

# The tests of the core and the renderer run without Skia; the Skia tests get the Skia library next to their program. The VCL and FMX tests
# run last, on Windows only, and need the Skia library as well.
$TestProjects = @(
    @{ Name = 'Pdf4D.Tests'; Folder = 'tests'; NeedsSkia = $false; WindowsOnly = $false },
    @{ Name = 'Pdf4D.Skia.Tests'; Folder = 'tests\Skia'; NeedsSkia = $true; WindowsOnly = $false },
    @{ Name = 'Pdf4D.Vcl.Tests'; Folder = 'tests\Vcl'; NeedsSkia = $true; WindowsOnly = $true },
    @{ Name = 'Pdf4D.FMX.Tests'; Folder = 'tests\FMX'; NeedsSkia = $true; WindowsOnly = $true }
)
$PackageFiles = @('packages\Pdf4D.dproj', 'packages\Pdf4D.Render.dproj', 'packages\Pdf4D.Render.Native.dproj', 'packages\Pdf4D.Extract.dproj', 'packages\Pdf4D.Render.Skia.dproj', 'packages\Pdf4D.Viewer.dproj') | ForEach-Object { Join-Path $PSScriptRoot $_ }
# The VCL and FMX packages are built for Windows only (Win32 and Win64); dclPdf4D.Vcl and dclPdf4D.FMX are the design-time packages for
# the IDE (a 64-bit IDE loads the Win64 build, a 32-bit IDE the Win32 build)
$WindowsPackageFiles = @('packages\Pdf4D.Vcl.dproj', 'packages\Pdf4D.Vcl.Skia.dproj', 'packages\dclPdf4D.Vcl.dproj', 'packages\Pdf4D.FMX.dproj', 'packages\Pdf4D.FMX.Skia.dproj', 'packages\dclPdf4D.FMX.dproj') | ForEach-Object { Join-Path $PSScriptRoot $_ }
# The VCL and FMX demos are built for Windows only; the console demo pdf2json for every platform (compiled, not run)
$WindowsDemoFiles = @('demos\Vcl\Pdf4DInvoiceDemo.dproj', 'demos\FMX\Pdf4DInvoiceDemoFmx.dproj') | ForEach-Object { Join-Path $PSScriptRoot $_ }
$ConsoleDemoFiles = @(@('demos\Console\pdf2json.dproj') | ForEach-Object { Join-Path $PSScriptRoot $_ })

# Hints and warnings of our own code fail the build; hints inside the Embarcadero-supplied DUnitX source are not ours to fix
function Test-NoBuildProblems([string[]]$Output, [string]$TargetPlatform) {
    $problems = $Output | Where-Object { $_ -match '(warning|hint) [WH]\d{4}' -and $_ -notmatch [regex]::Escape('\Studio\37.0\source\') }
    if ($problems) {
        throw "Build for $TargetPlatform reported hints or warnings"
    }
}

function Invoke-MsBuild([string]$Project, [string]$TargetPlatform) {
    $command = "call ""$RsVars"" && msbuild ""$Project"" /t:Build /p:Config=$Config /p:Platform=$TargetPlatform /v:minimal"
    $output = & cmd /c $command 2>&1 | ForEach-Object { "$_" }
    $buildExitCode = $LASTEXITCODE
    $output | ForEach-Object { Write-Host $_ }

    if ($buildExitCode -ne 0) {
        throw "Build of $Project failed for $TargetPlatform (exit code $buildExitCode)"
    }

    return $output
}

# A unit that the package uses but does not contain is reported as W1033 (implicitly imported); that is a forgotten unit in the
# contains clause, and the message names it
function Invoke-PackageBuild([string]$TargetPlatform) {
    $files = if ($TargetPlatform -eq 'Linux64') { $PackageFiles } else { $PackageFiles + $WindowsPackageFiles }
    foreach ($packageFile in $files) {
        Write-Host "=== Package $([IO.Path]::GetFileNameWithoutExtension($packageFile)) $TargetPlatform $Config ==="
        $output = Invoke-MsBuild $packageFile $TargetPlatform

        if ($output | Where-Object { $_ -match 'W1033' }) {
            throw "A package for $TargetPlatform implicitly imports a unit that is missing from its contains clause (W1033)"
        }
        Test-NoBuildProblems $output $TargetPlatform
    }
}

# The demos are compiled only; they are not run
function Invoke-DemoBuild([string]$TargetPlatform) {
    $files = if ($TargetPlatform -eq 'Linux64') { $ConsoleDemoFiles } else { $ConsoleDemoFiles + $WindowsDemoFiles }
    foreach ($demoFile in $files) {
        Write-Host "=== Demo $([IO.Path]::GetFileNameWithoutExtension($demoFile)) $TargetPlatform $Config ==="
        $output = Invoke-MsBuild $demoFile $TargetPlatform
        Test-NoBuildProblems $output $TargetPlatform
    }
}

function Invoke-Build($TestProject, [string]$TargetPlatform) {
    Write-Host "=== Build $($TestProject.Name) $TargetPlatform $Config ==="
    # A test program of an earlier run that is still alive keeps its file locked, and the linker cannot replace it
    if ($TargetPlatform -ne 'Linux64') {
        Stop-StaleTestProgram (Join-Path $PSScriptRoot "$($TestProject.Folder)\$TargetPlatform\$Config\$($TestProject.Name).exe") $null
    }
    $projectFile = Join-Path $PSScriptRoot "$($TestProject.Folder)\$($TestProject.Name).dproj"
    $output = Invoke-MsBuild $projectFile $TargetPlatform
    Test-NoBuildProblems $output $TargetPlatform
}
# Shared state is published lazily and freed by class destructors; initialization and finalization sections are not allowed
function Test-NoInitializationSections {
    $folders = 'src', 'tests\Support', 'tests\Acceptance' | ForEach-Object { Join-Path $PSScriptRoot $_ } | Where-Object { Test-Path $_ }
    $offenders = Get-ChildItem -Path $folders -Include '*.pas', '*.inc' -Recurse |
        Select-String -Pattern '^\s*(initialization|finalization)\b' -CaseSensitive:$false
    if ($offenders) {
        $offenders | ForEach-Object { Write-Host "$($_.Path):$($_.LineNumber): $($_.Line.Trim())" }
        throw 'Units under src, tests/Support and tests/Acceptance must not have initialization or finalization sections'
    }
}

# Layer boundaries. Comment lines are skipped.
# - The core (everything under src except Graphics, Codec, Render, Viewer, Vcl and the ICC resources) uses no unit of those folders.
# - The core and the renderer use no unit from src\Viewer.
# - src\Viewer uses only System.* and Pdf4D.* units, none of the VCL, FMX, Skia or the VCL and FMX components.
# - Only src\Vcl uses Vcl.* and Winapi.*, and src\Vcl uses no FMX.*.
# - Only src\FMX uses FMX.*, and src\FMX uses no Vcl.* and no Winapi.*.
# - Only src\Render\Skia, src\Vcl\Skia and src\FMX\Skia use System.Skia or Pdf4D.Render.Skia.
# - src\Render\Native uses only System.*, core units and units of Pdf4D.Render (no Skia, Viewer, Vcl, FMX or other libraries): the units
#   of its non-test files must all match ^(System|Pdf4D)\.; the test units may also use DUnitX.
# - Only src\Render\Native and the viewer layer (src\Viewer, src\Vcl, src\FMX) use Pdf4D.Render.Native.*.
# - src\Extract uses only System.*, core units and units of Pdf4D.Render (the non-test units must all match ^(System|Pdf4D)\.; no Viewer, Vcl,
#   FMX, Skia or Native); no other layer uses Pdf4D.Extract.*.
function Get-UsesViolations([string]$Folder, [string]$Pattern, [string[]]$ExcludedFolders) {
    $sourceFolder = Join-Path $PSScriptRoot 'src'
    $excluded = $ExcludedFolders | ForEach-Object { (Join-Path $sourceFolder $_) + [IO.Path]::DirectorySeparatorChar }
    if (-not (Test-Path -LiteralPath $Folder)) {
        return
    }
    Get-ChildItem -Path $Folder -Include '*.pas', '*.inc' -Recurse |
        Where-Object { $file = $_.FullName; -not ($excluded | Where-Object { $file.StartsWith($_, [StringComparison]::OrdinalIgnoreCase) }) } |
        Select-String -Pattern $Pattern |
        Where-Object { $_.Line -notmatch '^\s*//' }
}

# The non-test units of src\Render\Native may only use units that match ^(System|Pdf4D)\. (an allow-list, so Posix.*, Macapi.*, Web.*,
# FireDAC.* and the like fail as well). The uses clauses are read after comments and compiler directives are removed.
function Get-NativeAllowListViolations([string]$Folder) {
    if (-not (Test-Path -LiteralPath $Folder)) {
        return
    }
    foreach ($file in Get-ChildItem -Path $Folder -Include '*.pas' -Recurse | Where-Object { $_.Name -notmatch '\.Tests\.pas$' }) {
        $text = [IO.File]::ReadAllText($file.FullName)
        $text = [regex]::Replace($text, '(?s)\(\*.*?\*\)|\{.*?\}|//[^\r\n]*', ' ')
        foreach ($clause in [regex]::Matches($text, '(?is)(?<![\w.])uses\s+(.*?);')) {
            foreach ($entry in $clause.Groups[1].Value -split ',') {
                $unit = ($entry -replace "(?is)\s+in\s+'.*$", '').Trim()
                if ($unit -and $unit -notmatch '^(System|Pdf4D)\.') {
                    [pscustomobject]@{ Path = $file.FullName; LineNumber = 0; Line = "uses $unit (only System.* and Pdf4D.* units are allowed)" }
                }
            }
        }
    }
}

function Test-LayerBoundaries {
    $sourceFolder = Join-Path $PSScriptRoot 'src'
    $layerFolders = 'Graphics', 'Codec', 'Render', 'Extract', 'Viewer', 'Vcl', 'FMX'
    $notNamespacePrefix = '(?<![\w.])'

    $coreViolations = Get-UsesViolations $sourceFolder '\bPdf4D\.(Render|Graphics|Codec|Viewer|Vcl|FMX)\.\w|\bPdf4D\.Resources\.Icc\b' $layerFolders |
        Where-Object { $_.Path -notmatch 'Pdf4D\.Resources\.Icc' }
    $viewerUsers = Get-UsesViolations $sourceFolder '\bPdf4D\.Viewer\.\w' @('Viewer', 'Vcl', 'FMX')
    $viewerViolations = Get-UsesViolations (Join-Path $sourceFolder 'Viewer') "${notNamespacePrefix}(Vcl|Winapi|FMX|Skia|Data|Xml|REST|Soap|Spring|IdHTTP|Indy)\.\w|\bPdf4D\.(Vcl|FMX)\b" @()
    $vclViolations = Get-UsesViolations $sourceFolder "${notNamespacePrefix}(Vcl|Winapi)\.\w" @('Vcl')
    $fmxInVclViolations = Get-UsesViolations (Join-Path $sourceFolder 'Vcl') "${notNamespacePrefix}FMX\.\w|\bPdf4D\.FMX\b" @()
    $fmxOutsideViolations = Get-UsesViolations $sourceFolder "${notNamespacePrefix}FMX\.\w" @('FMX', 'Vcl', 'Viewer')
    $vclInFmxViolations = Get-UsesViolations (Join-Path $sourceFolder 'FMX') '\bPdf4D\.Vcl\b' @()
    $skiaViolations = Get-UsesViolations $sourceFolder '\bSystem\.Skia\b|\bPdf4D\.Render\.Skia\b' @('Render\Skia', 'Vcl\Skia', 'FMX\Skia')

    $nativeViolations = Get-UsesViolations (Join-Path $sourceFolder 'Render\Native') "${notNamespacePrefix}(Vcl|Winapi|FMX|Skia|Data|Xml|REST|Soap|Spring|IdHTTP|Indy)\.\w|\bPdf4D\.(Vcl|FMX|Viewer)\b" @()
    $nativeAllowList = Get-NativeAllowListViolations (Join-Path $sourceFolder 'Render\Native')
    $nativeUsers = Get-UsesViolations $sourceFolder '\bPdf4D\.Render\.Native\.\w' @('Render\Native', 'Viewer', 'Vcl', 'FMX')

    $extractViolations = Get-UsesViolations (Join-Path $sourceFolder 'Extract') '\bPdf4D\.(Viewer|Vcl|FMX)\b|\bPdf4D\.Render\.(Native|Skia)\b' @()
    $extractAllowList = Get-NativeAllowListViolations (Join-Path $sourceFolder 'Extract')
    $extractUsers = Get-UsesViolations $sourceFolder '\bPdf4D\.Extract\.\w' @('Extract')

    $violations = @($extractViolations) + @($extractAllowList) + @($extractUsers) + @($coreViolations) + @($viewerUsers) + @($viewerViolations) + @($vclViolations) + @($fmxInVclViolations) +
        @($fmxOutsideViolations) + @($vclInFmxViolations) + @($skiaViolations) + @($nativeViolations) + @($nativeAllowList) + @($nativeUsers)
    if ($violations) {
        $violations | ForEach-Object { Write-Host "$($_.Path):$($_.LineNumber): $($_.Line.Trim())" }
        throw 'Layer boundary violated: the core and the renderer must not use src\Viewer, src\Vcl or src\FMX; src\Viewer uses only System.* and Pdf4D.* units without Skia; only src\Vcl uses Vcl.* and Winapi.* (and no FMX.*); only src\FMX uses FMX.* (and no Vcl.* and Winapi.*); only src\Render\Skia, src\Vcl\Skia and src\FMX\Skia use System.Skia or Pdf4D.Render.Skia; src\Render\Native uses only System.*, core units and units of Pdf4D.Render; only src\Render\Native and the viewer layer (src\Viewer, src\Vcl, src\FMX) use Pdf4D.Render.Native.*; src\Extract uses only System.*, core units and units of Pdf4D.Render (no Viewer, Vcl, FMX, Skia or Native), and only src\Extract uses Pdf4D.Extract.*'
    }
}

# System.ZLib links against the system zlib (-lz), which needs the libz.so development link in the SDK
function Get-LinuxSdkPath {
    if ($LinuxSdkPath) {
        return $LinuxSdkPath
    }

    $sdkRegistryKey = 'HKCU:\Software\Embarcadero\BDS\37.0\PlatformSDKs'
    $sdkName = (Get-ItemProperty -Path $sdkRegistryKey -ErrorAction SilentlyContinue).Default_Linux64
    if (-not $sdkName) {
        throw "No default Linux64 SDK is registered under $sdkRegistryKey. Register one in the IDE (Tools > Options > Deployment > SDK Manager) or pass -LinuxSdkPath."
    }

    $systemRoot = (Get-ItemProperty -Path (Join-Path $sdkRegistryKey $sdkName)).SystemRoot
    $sdkFolder = if ($env:BDSPLATFORMSDKSDIR) { $env:BDSPLATFORMSDKSDIR } else { Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'Embarcadero\Studio\SDKs' }
    return $systemRoot.Replace('$(BDSPLATFORMSDKSDIR)', $sdkFolder)
}

function Test-LinuxSdkHasLibz {
    $libzPath = Join-Path (Get-LinuxSdkPath) 'usr\lib\x86_64-linux-gnu\libz.so'
    if (-not (Test-Path -LiteralPath $libzPath)) {
        throw "The Linux64 SDK has no libz.so: $libzPath is missing. Copy or link libz.so.1 as libz.so in that folder, or install zlib1g-dev and update the SDK in the SDK Manager."
    }
}

function Get-WslPath([string]$WindowsPath) {
    $linuxPath = (& wsl -d $WslDistro -- wslpath -a ($WindowsPath -replace '\\', '/') | Out-String).Trim()
    if ($LASTEXITCODE -ne 0 -or -not $linuxPath) {
        throw "Cannot convert $WindowsPath to a WSL path"
    }
    return $linuxPath
}

# The library that System.Skia loads at run time, from the RAD Studio redistributables
function Get-SkiaLibraryPath([string]$TargetPlatform) {
    $relativePath = switch ($TargetPlatform) {
        'Win32'   { 'Redist\win32\sk4d.dll' }
        'Win64'   { 'Redist\win64\sk4d.dll' }
        'Linux64' { 'Redist\linux64\libsk4d.so' }
    }
    $libraryPath = Join-Path $BdsFolder $relativePath
    if (-not (Test-Path -LiteralPath $libraryPath)) {
        throw "The Skia library for $TargetPlatform is missing: $libraryPath"
    }
    return $libraryPath
}

# SafeLoadLibrary does not look in the folder of the program on Linux, so the test run gets LD_LIBRARY_PATH; the dependencies of
# libsk4d.so must be there as well
function Test-SkiaLibraryDependencies([string]$LinuxLibrary) {
    $dependencies = & wsl -d $WslDistro -- ldd $LinuxLibrary | ForEach-Object { "$_" }
    $missing = $dependencies | Where-Object { $_ -match 'not found' } | ForEach-Object { ($_ -split '=>')[0].Trim() }
    if ($missing) {
        throw "libsk4d.so cannot be loaded in WSL, these libraries are missing: $($missing -join ', '). Install them in the $WslDistro distribution with apt, for example: sudo apt install libfontconfig1 libfreetype6 libgl1"
    }
}

# A test program of an earlier run that is still alive (a hang that was cancelled, a crashed build) holds its output files and its memory;
# it is stopped before the next run. The program is recognised by its full path, so another checkout of the library is left alone.
function Stop-LinuxTestProgram([string]$LinuxPath) {
    # pkill -f takes a regular expression that is matched against the whole command line: escape the path and anchor it at the start
    $escapedPath = $LinuxPath -replace '([\\.^$*+?()\[\]{}|])', '\$1'
    & wsl -d $WslDistro --exec pkill -f "^$escapedPath( |`$)" | Out-Null
}

function Stop-StaleTestProgram([string]$WindowsPath, [string]$LinuxPath) {
    if ($LinuxPath) {
        Stop-LinuxTestProgram $LinuxPath
        return
    }

    $fullPath = [IO.Path]::GetFullPath($WindowsPath)
    $stale = Get-CimInstance Win32_Process -Filter "Name = '$([IO.Path]::GetFileName($fullPath))'" |
        Where-Object { $_.ExecutablePath -and [string]::Equals([IO.Path]::GetFullPath($_.ExecutablePath), $fullPath, [StringComparison]::OrdinalIgnoreCase) }
    foreach ($process in $stale) {
        Write-Warning "Stopping the stale test program $fullPath (process $($process.ProcessId))"
        Stop-Process -Id $process.ProcessId -Force -ErrorAction SilentlyContinue
        Wait-Process -Id $process.ProcessId -Timeout 30 -ErrorAction SilentlyContinue
    }
}

function ConvertTo-ArgumentString([string[]]$Arguments) {
    # CommandLineToArgvW rules: a backslash is literal unless it comes before a quote, so double the backslashes before a quote and
    # at the end of a quoted argument
    $quoted = $Arguments | ForEach-Object {
        if ($_ -eq '') { '""' }
        elseif ($_ -match '[\s"]') { '"' + (($_ -replace '(\\*)"', '$1$1\"') -replace '(\\+)$', '$1$1') + '"' }
        else { $_ }
    }
    return ($quoted -join ' ')
}

function Stop-ProcessTree($Process, [string]$LinuxPath) {
    & taskkill /PID $Process.Id /T /F | Out-Null
    if ($LinuxPath) {
        Stop-LinuxTestProgram $LinuxPath
    }
}

# Runs a program, shows its output while it runs and kills it (with its child processes) when it is still running after the time limit
function Invoke-TimedProgram([string]$FileName, [string[]]$Arguments, [string]$LinuxPath) {
    $startInfo = New-Object System.Diagnostics.ProcessStartInfo
    $startInfo.FileName = $FileName
    $startInfo.Arguments = ConvertTo-ArgumentString $Arguments
    $startInfo.UseShellExecute = $false
    $startInfo.RedirectStandardOutput = $true
    $startInfo.RedirectStandardError = $true
    $startInfo.CreateNoWindow = $true
    $startInfo.StandardOutputEncoding = [Console]::OutputEncoding
    $startInfo.StandardErrorEncoding = [Console]::OutputEncoding

    $process = [System.Diagnostics.Process]::Start($startInfo)
    $errorTask = $process.StandardError.ReadToEndAsync()
    $deadline = [DateTime]::UtcNow.AddMinutes($SuiteTimeoutMinutes)
    $lines = New-Object System.Collections.Generic.List[string]
    $isTimedOut = $false

    $lineTask = $process.StandardOutput.ReadLineAsync()
    while ($true) {
        if ($lineTask.Wait(500)) {
            $line = $lineTask.Result
            if ($null -eq $line) {
                break
            }
            Write-Host $line
            $lines.Add($line)
            $lineTask = $process.StandardOutput.ReadLineAsync()
        }
        if ([DateTime]::UtcNow -gt $deadline) {
            $isTimedOut = $true
            Stop-ProcessTree $process $LinuxPath
            break
        }
    }

    $process.WaitForExit(30000) | Out-Null
    if (-not $process.HasExited) {
        # the output was closed, but the program is still running: it is not left behind
        $isTimedOut = $true
        Stop-ProcessTree $process $LinuxPath
        $process.WaitForExit(30000) | Out-Null
    }
    $errorText = if ($errorTask.Wait(5000)) { $errorTask.Result } else { '' }
    if ($errorText) {
        $errorText -split "`r?`n" | Where-Object { $_ } | ForEach-Object { Write-Host $_; $lines.Add($_) }
    }
    $exitCode = if ($process.HasExited) { $process.ExitCode } else { -1 }
    $process.Dispose()

    return [pscustomobject]@{ ExitCode = $exitCode; Output = $lines.ToArray(); IsTimedOut = $isTimedOut }
}

# The test program writes the results of its first run to results-<platform>-pass1.xml and those of its second run to results-<platform>.xml
function Get-Pass1Summary($TestProject, [string]$TargetPlatform) {
    $pass1File = Join-Path $PSScriptRoot "$($TestProject.Folder)\results-$TargetPlatform-pass1.xml"
    if (-not (Test-Path -LiteralPath $pass1File)) {
        return "No pass 1 results file: $pass1File"
    }
    try {
        $results = ([xml](Get-Content -LiteralPath $pass1File -Raw -Encoding UTF8))['test-results']
        return "Pass 1 ($pass1File): $($results.total) tests, $($results.failures) failures, $($results.errors) errors"
    }
    catch {
        return "Pass 1 results cannot be read: $pass1File"
    }
}

function Remove-StalePass1Results($TestProject, [string]$TargetPlatform) {
    # a results file of an earlier run must not be taken for the one of this run; a stale program that is still running could write or
    # hold it, so it is removed after that program is stopped
    Remove-Item -LiteralPath (Join-Path $PSScriptRoot "$($TestProject.Folder)\results-$TargetPlatform-pass1.xml") -ErrorAction SilentlyContinue
}

function Invoke-Tests($TestProject, [string]$TargetPlatform, [string]$Filter) {
    $testArguments = @(if ($Filter) { $Filter } elseif ($Fixtures) { "-r:$Fixtures" })
    Write-Host "=== Test $($TestProject.Name) $TargetPlatform $Config $($testArguments -join ' ') ==="
    $outputFolder = Join-Path $PSScriptRoot "$($TestProject.Folder)\$TargetPlatform\$Config"
    $programPath = Join-Path $outputFolder "$($TestProject.Name).exe"

    if ($TestProject.NeedsSkia) {
        Copy-Item -LiteralPath (Get-SkiaLibraryPath $TargetPlatform) -Destination $outputFolder -Force
    }

    if ($TargetPlatform -eq 'Linux64') {
        $linuxBinary = Get-WslPath (Join-Path $outputFolder $TestProject.Name)
        Stop-StaleTestProgram $null $linuxBinary
        Remove-StalePass1Results $TestProject $TargetPlatform
        & wsl -d $WslDistro -- chmod +x $linuxBinary
        if ($TestProject.NeedsSkia) {
            $linuxFolder = Get-WslPath $outputFolder
            Test-SkiaLibraryDependencies "$linuxFolder/libsk4d.so"
            $run = Invoke-TimedProgram 'wsl.exe' (@('-d', $WslDistro, '--', 'env', "LD_LIBRARY_PATH=$linuxFolder", $linuxBinary) + $testArguments) $linuxBinary
        }
        else {
            $run = Invoke-TimedProgram 'wsl.exe' (@('-d', $WslDistro, '--', $linuxBinary) + $testArguments) $linuxBinary
        }
    }
    else {
        Stop-StaleTestProgram $programPath $null
        Remove-StalePass1Results $TestProject $TargetPlatform
        $run = Invoke-TimedProgram $programPath $testArguments $null
    }

    if ($run.IsTimedOut) {
        Write-Host (Get-Pass1Summary $TestProject $TargetPlatform)
        throw "Suite $($TestProject.Name) on $TargetPlatform $Config ran longer than $SuiteTimeoutMinutes minutes and was killed (time limit -SuiteTimeoutMinutes)"
    }

    if ($run.ExitCode -ne 0) {
        Write-Host (Get-Pass1Summary $TestProject $TargetPlatform)
        throw "Tests of $($TestProject.Name) failed for $TargetPlatform (exit code $($run.ExitCode))"
    }

    # A filter that matches nothing exits with 0, which looks like a green run
    if ($run.Output | Where-Object { $_ -match 'Tests Found\s*:\s*0\b' }) {
        if ($Filter -like '-r:*') {
            throw "The Corpus fixtures $($Filter.Substring(3)) matched no test in $($TestProject.Name): check tests\corpus-fixtures.json"
        }
        if ($Fixtures) {
            $message = "The filter -Fixtures $Fixtures matched no test in $($TestProject.Name); use full names as Unit.Class"
            if ($TestProject.Name -eq 'Pdf4D.Tests') {
                throw $message
            }
            Write-Warning $message
        }
    }
}

# Test categories (docs/building.md, "Test categories"). Every fixture under src and tests (not tests\ThirdParty) has exactly one of them, on
# the line after [TestFixture]; the Corpus fixtures are exactly those that tests\corpus-fixtures.json lists.
$TestCategories = 'Core', 'Extended', 'Corpus', 'Fuzz'
$CorpusMapFile = Join-Path $PSScriptRoot 'tests\corpus-fixtures.json'

function Get-TestFixtures {
    $thirdParty = (Join-Path $PSScriptRoot 'tests\ThirdParty') + [IO.Path]::DirectorySeparatorChar
    $files = Get-ChildItem -Path (Join-Path $PSScriptRoot 'src'), (Join-Path $PSScriptRoot 'tests') -Filter '*.pas' -Recurse |
        Where-Object { -not $_.FullName.StartsWith($thirdParty, [StringComparison]::OrdinalIgnoreCase) }
    foreach ($file in $files) {
        $lines = [IO.File]::ReadAllLines($file.FullName)
        for ($index = 0; $index -lt $lines.Count; $index++) {
            if ($lines[$index] -notmatch '^\s*\[TestFixture\]\s*$') {
                continue
            }
            $categories = @()
            $className = $null
            for ($next = $index + 1; $next -lt [Math]::Min($index + 8, $lines.Count); $next++) {
                if ($lines[$next] -match "^\s*\[Category\('([^']*)'\)\]\s*$") {
                    $categories += $Matches[1]
                }
                elseif ($lines[$next] -match '^\s*(\w+)\s*=\s*class\b') {
                    $className = $Matches[1]
                    break
                }
            }
            [pscustomobject]@{
                Path = $file.FullName; LineNumber = $index + 1; Unit = [IO.Path]::GetFileNameWithoutExtension($file.Name)
                Class = $className; Categories = $categories
            }
        }
    }
}

function Read-CorpusMap {
    return Get-Content -LiteralPath $CorpusMapFile -Raw -Encoding UTF8 | ConvertFrom-Json
}

function Test-TestCategories {
    $problems = @()
    $fixtures = @(Get-TestFixtures)
    foreach ($fixture in $fixtures) {
        $where = "$($fixture.Path):$($fixture.LineNumber)"
        if (-not $fixture.Class) {
            $problems += "${where}: no class declaration follows [TestFixture]"
        }
        elseif ($fixture.Categories.Count -ne 1 -or $TestCategories -notcontains $fixture.Categories[0]) {
            $problems += "${where}: $($fixture.Class) needs exactly one [Category('...')] of $($TestCategories -join ', ') on the line after [TestFixture]"
        }
    }
    $corpusInCode = @($fixtures | Where-Object { $_.Categories -contains 'Corpus' } | ForEach-Object { "$($_.Unit).$($_.Class)" })
    $corpusInMap = @((Read-CorpusMap).fixtures | ForEach-Object { $_.name })
    foreach ($name in $corpusInCode | Where-Object { $corpusInMap -notcontains $_ }) {
        $problems += "$name has [Category('Corpus')] but is missing from tests\corpus-fixtures.json"
    }
    foreach ($name in $corpusInMap | Where-Object { $corpusInCode -notcontains $_ }) {
        $problems += "tests\corpus-fixtures.json lists $name, which is not a fixture with [Category('Corpus')]"
    }
    if ($problems) {
        $problems | ForEach-Object { Write-Host $_ }
        throw 'Test categories are not consistent (see docs/building.md, "Test categories")'
    }
}

# A path of tests\corpus-fixtures.json is a folder, a file or a pattern with *, relative to the repository and with forward slashes
function Test-CorpusPath([string]$File, [string]$Path) {
    if ($Path.Contains('*')) {
        return ($File -like $Path)
    }
    return ($File -eq $Path) -or $File.StartsWith("$Path/", [StringComparison]::OrdinalIgnoreCase)
}

function Get-ChangedFiles {
    $mergeBase = & git -C $PSScriptRoot merge-base $Base HEAD
    if ($LASTEXITCODE -ne 0 -or -not $mergeBase) {
        throw "-Quick cannot find the merge base of $Base and HEAD; pass another revision with -Base"
    }
    $changed = @(& git -C $PSScriptRoot diff --name-only $mergeBase) + @(& git -C $PSScriptRoot ls-files --others --exclude-standard)
    return @($changed | Where-Object { $_ } | ForEach-Object { $_ -replace '\\', '/' } | Sort-Object -Unique)
}

# The Corpus fixtures that -Quick runs, per test project: a hashtable from project name to fixture names
function Get-SelectedCorpusFixtures {
    $map = Read-CorpusMap
    $changed = Get-ChangedFiles
    $runAll = $false
    $selected = @{}
    $reasons = @()
    foreach ($file in $changed) {
        if ($map.noCorpus | Where-Object { Test-CorpusPath $file $_ }) {
            continue
        }
        # A test unit only changes its own fixtures, which run anyway, unless the table names that file itself
        $isTestUnit = $file -like '*.Tests.pas'
        $hits = @($map.fixtures | Where-Object {
            $fixture = $_
            $fixture.paths | Where-Object { if ($isTestUnit) { $file -eq $_ } else { Test-CorpusPath $file $_ } }
        })
        foreach ($hit in $hits) {
            $selected[$hit.name] = $hit
        }
        if ($isTestUnit) {
            continue
        }
        if ($map.alwaysAll | Where-Object { Test-CorpusPath $file $_ }) {
            $reasons += "$file (under alwaysAll)"
            continue
        }
        $isSourceUnit = ($file -like 'src/*.pas') -or ($file -like 'src/*.inc')
        if (-not $hits -and ($isSourceUnit -or $file -like 'tests/golden/*')) {
            $reasons += "$file (no path in tests\corpus-fixtures.json)"
        }
    }
    if ($reasons) {
        $runAll = $true
        $shown = ($reasons | Select-Object -First 5) -join ', '
        $more = if ($reasons.Count -gt 5) { " and $($reasons.Count - 5) more" } else { '' }
        Write-Host "-Quick: every Corpus fixture runs because of $shown$more"
    }
    $chosen = if ($runAll) { @($map.fixtures) } else { @($selected.Values) }
    $byProject = @{}
    foreach ($fixture in $chosen) {
        $byProject[$fixture.project] = @($byProject[$fixture.project]) + $fixture.name | Where-Object { $_ }
    }
    Write-Host "-Quick: $($changed.Count) changed files since $Base; Corpus fixtures: $(if ($chosen) { ($chosen | ForEach-Object { $_.name }) -join ', ' } else { 'none' })"
    return $byProject
}

if ($Quick -and $Fixtures) {
    throw '-Quick and -Fixtures cannot be combined'
}

Test-NoInitializationSections
Test-LayerBoundaries
Test-TestCategories

$CorpusSelection = if ($Quick) { Get-SelectedCorpusFixtures } else { $null }

# Every test project compiles the AES tests against DEC; the script downloads it only when tests\ThirdParty\DEC is missing
& (Join-Path $PSScriptRoot 'tools\fetch-dec.ps1')

$platforms = if ($Platform -eq 'All') { @('Win32', 'Win64', 'Linux64') } else { @($Platform) }

if ($platforms -contains 'Linux64') {
    Test-LinuxSdkHasLibz
}

foreach ($targetPlatform in $platforms) {
    Invoke-PackageBuild $targetPlatform
    Invoke-DemoBuild $targetPlatform
    foreach ($testProject in ($TestProjects | Where-Object { $Suite -eq 'All' -or $_.Name -eq $Suite })) {
        if ($testProject.WindowsOnly -and $targetPlatform -eq 'Linux64') {
            continue
        }
        Invoke-Build $testProject $targetPlatform
        if ($Quick) {
            # DUnitX combines -r: and -e: with AND, so the selected Corpus fixtures run in a second invocation
            Invoke-Tests $testProject $targetPlatform '-e:Corpus,Fuzz'
            $corpusFixtures = @($CorpusSelection[$testProject.Name])
            if ($corpusFixtures) {
                Invoke-Tests $testProject $targetPlatform "-r:$($corpusFixtures -join ',')"
            }
        }
        else {
            Invoke-Tests $testProject $targetPlatform
        }
    }
}

Write-Host 'All platforms OK'
