# Copyright 2026 GDK Software
# Licensed under the Apache License, Version 2.0; see the LICENSE file.
#
# Exports every file of the test corpus (tests\corpus\manifest.csv) and every file of tests\corpus\generated\extract with the pdf2json
# demo and validates each JSON file with tools\json\validate-json.py against docs\pdf4d-content.schema.json.
#
# The corpus is exported four times, with every option on (quads, graphics, image data, attachment data, XMP) and a text detail of
# words, lines, text and none: the keys that are required or omitted differ per detail level, so each one gets its own pass.
# The script stops at the first invalid file and at the first page that has an "error", and ends with a non-zero exit code.
# A file that cannot be loaded is an error as well, except the five that the whole-corpus test (TestWholeCorpusExportsWithoutError)
# knows: four with public key security and PDFBOX-6041-example.pdf.
#
# Needs Python 3 with the jsonschema module (python -m pip install --user -r tools/json/requirements.txt); -Python names the interpreter.
# Build the demo first: .\build.ps1 -Platform Win64 -Config Release (the demo is demos\Console\Win64\Release\pdf2json.exe).
# The JSON files go to a temporary folder that is removed at the end; -KeepOutput keeps it.
param(
    [string]$ExePath = (Join-Path $PSScriptRoot '..\..\demos\Console\Win64\Release\pdf2json.exe'),

    [string]$CorpusFolder = (Join-Path $PSScriptRoot '..\..\tests\corpus'),

    [string]$Schema = (Join-Path $PSScriptRoot '..\..\docs\pdf4d-content.schema.json'),

    [string]$Python = 'python',

    # The folder for the JSON files; a new temporary folder by default
    [string]$OutputFolder,

    # A run of pdf2json that takes longer is killed and counts as a failure
    [int]$RunTimeoutSeconds = 300,

    [switch]$KeepOutput
)

$ErrorActionPreference = 'Stop'

$Validator = Join-Path $PSScriptRoot 'validate-json.py'
$KnownUnloadableFiles = @(
    'pdfbox/org/apache/pdfbox/encryption/AES128ExposedMeta.pdf',
    'pdfbox/org/apache/pdfbox/encryption/AES256ExposedMeta.pdf',
    'pdfbox/org/apache/pdfbox/encryption/AESkeylength128.pdf',
    'pdfbox/org/apache/pdfbox/encryption/AESkeylength256.pdf',
    'pdfbox/org/apache/pdfbox/pdfparser/PDFBOX-6041-example.pdf')
$Passes = @('words', 'lines', 'text', 'none')
$AllOptions = @('--quads', '--graphics', '--image-data', '--attachments', '--xmp')

# Python code that fails on the first page with an "error"; the validator checks the structure, not what the pages say
$PageErrorCheck = @'
import json
import pathlib
import sys

for file in sorted(pathlib.Path(sys.argv[1]).rglob("*.json")):
    document = json.loads(file.read_bytes().decode("utf-8"))
    for page in document["pages"]:
        if "error" in page:
            print(f"page {page['index']} of {file} has an error: {page['error']}")
            sys.exit(1)
'@

# The files of the corpus with their passwords: the manifest lists them, a note says "password=<pw>" when the file needs one
function Get-CorpusFiles([string]$Folder) {
    $files = [ordered]@{}
    $manifest = Get-Content -LiteralPath (Join-Path $Folder 'manifest.csv') -Encoding UTF8 | Select-Object -Skip 1
    foreach ($line in $manifest) {
        $columns = $line -split ';'
        $password = if ($line -match 'password=([^\s,;]+)') { $Matches[1] } else { $null }
        $files[$columns[0]] = $password
    }
    Get-ChildItem -LiteralPath (Join-Path $Folder 'generated\extract') -Filter '*.pdf' | Sort-Object Name | ForEach-Object {
        $relative = "generated/extract/$($_.Name)"
        if (-not $files.Contains($relative)) {
            $files[$relative] = $null
        }
    }
    return $files
}

# The quoting of CommandLineToArgvW: backslashes before a double quote (or before the closing quote) are doubled
function ConvertTo-ArgumentText([string]$Argument) {
    $escaped = $Argument -replace '(\\*)"', '$1$1\"'
    $escaped = $escaped -replace '(\\+)$', '$1$1'
    return '"' + $escaped + '"'
}

function Invoke-Pdf2Json([string[]]$Arguments) {
    $startInfo = New-Object System.Diagnostics.ProcessStartInfo
    $startInfo.FileName = $ExePath
    $startInfo.Arguments = ($Arguments | ForEach-Object { ConvertTo-ArgumentText $_ }) -join ' '
    $startInfo.UseShellExecute = $false
    $startInfo.RedirectStandardError = $true
    $startInfo.CreateNoWindow = $true
    $process = [System.Diagnostics.Process]::Start($startInfo)
    $errorTask = $process.StandardError.ReadToEndAsync()
    if (-not $process.WaitForExit($RunTimeoutSeconds * 1000)) {
        $process.Kill()
        $process.WaitForExit()
        $process.Dispose()
        return [pscustomobject]@{ ExitCode = -1; ErrorText = "timed out after $RunTimeoutSeconds seconds" }
    }
    $errorText = $errorTask.Result
    $exitCode = $process.ExitCode
    $process.Dispose()
    return [pscustomobject]@{ ExitCode = $exitCode; ErrorText = $errorText.Trim() }
}

function Export-Pass([string]$Detail, $Files) {
    $passFolder = Join-Path $OutputFolder $Detail
    New-Item -ItemType Directory -Path $passFolder -Force | Out-Null
    $count = 0
    foreach ($relative in $Files.Keys) {
        $inputFile = Join-Path $CorpusFolder ($relative -replace '/', '\')
        $outputFile = Join-Path $passFolder (($relative -replace '/', '__') + '.json')
        $arguments = @($inputFile, $outputFile, '--detail', $Detail) + $AllOptions
        if ($Files[$relative]) {
            $arguments += @('--password', $Files[$relative])
        }

        $run = Invoke-Pdf2Json $arguments
        if ($run.ExitCode -eq 0) {
            $count++
        }
        elseif ($run.ExitCode -eq 2 -and $KnownUnloadableFiles -contains $relative) {
            $leftOvers = @(Get-ChildItem -LiteralPath $passFolder -Filter ((Split-Path -Leaf $outputFile) + '*'))
            if ($leftOvers.Count -gt 0) {
                throw "$relative could not be exported, but pdf2json left $($leftOvers[0].FullName)"
            }
        }
        else {
            throw "pdf2json failed for $relative with detail $Detail (exit code $($run.ExitCode)): $($run.ErrorText)"
        }
    }
    return $count
}

function Test-Pass([string]$Detail) {
    $passFolder = Join-Path $OutputFolder $Detail
    $report = & $Python $Validator $Schema $passFolder
    if ($LASTEXITCODE -ne 0) {
        $report | Where-Object { $_ -match '^INVALID' } | ForEach-Object { Write-Host $_ }
        throw "A JSON file of the pass $Detail is not valid (validator exit code $LASTEXITCODE)"
    }
    # The code goes through a file: PowerShell 5.1 drops the double quotes of an argument that it passes to a program
    $checkFile = Join-Path $OutputFolder 'check-page-errors.py'
    [IO.File]::WriteAllText($checkFile, $PageErrorCheck, (New-Object System.Text.UTF8Encoding($false)))
    $errorReport = & $Python $checkFile $passFolder
    if ($LASTEXITCODE -ne 0) {
        throw "$errorReport"
    }
    return @($report | Where-Object { $_ -match '^valid' }).Count
}

function Test-PythonSetup {
    & $Python -c 'import jsonschema' 2>$null
    if ($LASTEXITCODE -ne 0) {
        throw "Python 3 with the jsonschema module is needed ('$Python' -c 'import jsonschema' failed): install it with python -m pip install --user -r tools/json/requirements.txt, or pass -Python"
    }
}

if (-not (Test-Path -LiteralPath $ExePath)) {
    throw "pdf2json is not built: $ExePath is missing (run .\build.ps1 -Platform Win64 -Config Release)"
}

try {
    Test-PythonSetup
}
catch {
    Write-Host "export-corpus failed: $($_.Exception.Message)"
    exit 1
}

$isTemporary = -not $OutputFolder
if ($isTemporary) {
    $OutputFolder = Join-Path ([IO.Path]::GetTempPath()) ("pdf4d-corpus-json-" + [guid]::NewGuid().ToString('N'))
}
New-Item -ItemType Directory -Path $OutputFolder -Force | Out-Null
if (@(Get-ChildItem -LiteralPath $OutputFolder -Force).Count -gt 0) {
    Write-Host "export-corpus failed: the output folder $OutputFolder is not empty (stale files would be validated)"
    exit 1
}

$stopwatch = [System.Diagnostics.Stopwatch]::StartNew()
$exitCode = 1
try {
    $files = Get-CorpusFiles $CorpusFolder
    $exported = 0
    $validated = 0
    foreach ($detail in $Passes) {
        $passExported = Export-Pass $detail $files
        $passValidated = Test-Pass $detail
        if ($passValidated -ne $passExported) {
            throw "Pass ${detail}: $passExported files exported, but $passValidated reported valid"
        }
        $exported += $passExported
        $validated += $passValidated
        Write-Host "Pass $detail ok ($($stopwatch.Elapsed.TotalSeconds.ToString('0')) s)"
    }
    Write-Host "$($files.Count) files, $exported exports, $validated valid JSON files, $($KnownUnloadableFiles.Count) known unloadable, $($stopwatch.Elapsed.TotalSeconds.ToString('0.0')) s"
    $exitCode = 0
}
catch {
    Write-Host "export-corpus failed: $($_.Exception.Message)"
}
finally {
    if ($isTemporary -and -not $KeepOutput) {
        Remove-Item -LiteralPath $OutputFolder -Recurse -Force -ErrorAction SilentlyContinue
    }
    elseif ($KeepOutput) {
        Write-Host "JSON files kept in $OutputFolder"
    }
}
exit $exitCode
