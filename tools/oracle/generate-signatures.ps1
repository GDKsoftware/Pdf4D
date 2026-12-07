# Writes the signature references of tests/reference/signatures:
#   pdf/*.pdf           the signed test files that the oracle makes with PDFBox 3.0.8 (--make-signed)
#   <name>.txt          the signature fields and dictionaries as PDFBox reads them (oracle mode "signatures"), for each
#                       file of pdf/ (<name> is the file name without .pdf) and for each corpus file with a signature
#                       field or a signature dictionary outside the form (<name> is the golden name, '/' replaced by '__')
# The first line of a reference names its file: "file: pdf/<name>.pdf" or "file: corpus/<relative path>".
# The format is described in docs/golden-format.md.
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'oracle-lib.ps1')
. (Join-Path $PSScriptRoot '..\corpus\manifest-lib.ps1')
$java = Get-OracleJava
$cp = Get-OracleClasspath
$corpus = Join-Path $script:RepoRoot 'tests\corpus'
$golden = Join-Path $script:RepoRoot 'tests\golden'
$out = Join-Path $script:RepoRoot 'tests\reference\signatures'
$pdfs = Join-Path $out 'pdf'
New-Item -ItemType Directory -Force $pdfs | Out-Null
Get-ChildItem $out -Filter *.txt | Remove-Item
Get-ChildItem $pdfs -Filter *.pdf | Remove-Item

& $java -cp $cp Pdf4DOracle --make-signed $pdfs
if ($LASTEXITCODE -ne 0) { throw 'Pdf4DOracle --make-signed failed' }

function Write-Reference([string]$Name, [string]$FileLine, [string]$Path, [string]$Password) {
    $a = @('-cp', $cp, 'Pdf4DOracle', 'signatures', $Path)
    if ($Password) { $a += $Password }
    $lines = & $java @a 2>$null
    if ($LASTEXITCODE -ne 0) { throw "Pdf4DOracle signatures failed: $Path" }
    $text = (@("file: $FileLine") + @($lines)) -join "`n"
    [IO.File]::WriteAllText((Join-Path $out "$Name.txt"), "$text`n", (New-Object Text.UTF8Encoding($false)))
}

foreach ($f in Get-ChildItem $pdfs -Filter *.pdf | Sort-Object Name) {
    Write-Reference $f.BaseName "pdf/$($f.Name)" $f.FullName ''
}

# Corpus files: those whose structure dump lists a signature field, and those that hold a signature dictionary that
# is no field value (a usage rights signature under /Perms), which must give no signature
$manifest = Read-Manifest
foreach ($f in Get-ChildItem $corpus -Recurse -File -Filter *.pdf | Sort-Object FullName) {
    $rel = $f.FullName.Substring($corpus.Length + 1).Replace('\', '/')
    $name = $rel.Replace('/', '__')
    $dump = Join-Path $golden "$name.dump.txt"
    $hasField = (Test-Path $dump) -and (Select-String -Path $dump -Pattern '^field: .* \| signature \| ' -Quiet)
    $text = [Text.Encoding]::GetEncoding(28591).GetString([IO.File]::ReadAllBytes($f.FullName))
    $hasDictionary = $text -match '/ByteRange\s*\['
    if (-not ($hasField -or $hasDictionary)) { continue }
    $pw = ''
    if ($manifest.Contains($rel) -and $manifest[$rel].notes -match 'password=(\S+)') { $pw = $Matches[1] }
    Write-Reference $name "corpus/$rel" $f.FullName $pw
}
Write-Host ("{0} signature references in {1}" -f (Get-ChildItem $out -Filter *.txt).Count, $out)
