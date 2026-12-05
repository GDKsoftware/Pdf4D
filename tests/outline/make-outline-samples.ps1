# Writes the outline samples of this folder with Microsoft Word (COM): a document with headings on seven pages,
# exported once with heading bookmarks (bookmarks.pdf) and once with Word bookmarks (named-dests.pdf).
# Word gives every outline item an explicit destination, so named-dests.pdf gets an incremental update that replaces
# the outline with items that point through named destinations and GoTo actions (see Add-NamedDestinationOutline).
# Rerun only when the samples need to change; the PDF files are committed.

$ErrorActionPreference = 'Stop'

$WdStyleNormal = -1
$WdStyleHeading1 = -2
$WdStyleHeading2 = -3
$WdPageBreak = 7
$WdExportFormatPdf = 17
$WdExportCreateHeadingBookmarks = 1
$WdExportCreateWordBookmarks = 2
$WdDoNotSaveChanges = 0

$Chapters = @(
    @{ Title = 'Introduction'; Bookmark = 'Introduction'; Sections = @() },
    @{ Title = 'Getting started'; Bookmark = 'GettingStarted'; Sections = @('Installation', 'First steps') },
    @{ Title = 'Advanced topics'; Bookmark = 'AdvancedTopics'; Sections = @('Configuration') },
    @{ Title = 'Appendix'; Bookmark = 'Appendix'; Sections = @() }
)

function Add-Paragraph($Selection, [string]$Text, [int]$Style) {
    $Selection.Style = $Style
    $Selection.TypeText($Text)
    $Selection.TypeParagraph()
}

function Export-Pdf($Document, [string]$Path, [int]$Bookmarks) {
    # OutputFileName, ExportFormat, OpenAfterExport, OptimizeFor, Range, From, To, Item, IncludeDocProps, KeepIRM,
    # CreateBookmarks
    $Document.ExportAsFixedFormat($Path, $WdExportFormatPdf, $false, 0, 0, 1, 1, 0, $true, $true, $Bookmarks)
}

$Latin1 = [System.Text.Encoding]::GetEncoding(28591)

function Get-Match([string]$Text, [string]$Pattern) {
    $Match = [regex]::Match($Text, $Pattern)
    if (-not $Match.Success) {
        throw "Pattern not found in the exported PDF: $Pattern"
    }
    return $Match
}

# Appends an update to the file (classic xref section, /Prev to the last one) that gives the catalog a /Dests
# dictionary and a /Names /Dests name tree and replaces the outline. The items, in this order:
#   Introduction          /Dest as a name, found in the /Dests dictionary of the catalog
#   Getting started       /Dest as a string, found in the name tree
#   Advanced topics       GoTo action with /D as a string, found in the name tree
#   Appendix              GoTo action with /D as an explicit destination
#   Missing destination   /Dest as a name that no destination has
#   Without destination   no /Dest and no action
function Add-NamedDestinationOutline([string]$Path) {
    $Bytes = [System.IO.File]::ReadAllBytes($Path)
    $Text = $Latin1.GetString($Bytes)

    $Trailers = [regex]::Matches($Text, '(?s)trailer\s*<<(.*?)>>\s*startxref\s*(\d+)')
    $LastTrailer = $Trailers[$Trailers.Count - 1]
    $TrailerBody = $LastTrailer.Groups[1].Value
    $PreviousXref = $LastTrailer.Groups[2].Value
    $Size = [int](Get-Match $TrailerBody '/Size (\d+)').Groups[1].Value
    $Root = (Get-Match $TrailerBody '/Root (\d+ 0 R)').Groups[1].Value
    $Info = (Get-Match $TrailerBody '/Info (\d+ 0 R)').Groups[1].Value
    $Id = (Get-Match $TrailerBody '(/ID\s*\[[^\]]*\])').Groups[1].Value

    $RootNumber = [int]($Root -replace ' 0 R', '')
    $Catalog = (Get-Match $Text "(?s)
$RootNumber 0 obj\s*(<<.*?>>)\s*endobj").Groups[1].Value
    $OutlinesNumber = [int](Get-Match $Catalog '/Outlines (\d+) 0 R').Groups[1].Value

    $Destinations = @{}
    foreach ($Item in [regex]::Matches($Text, "/Title\((\w+)\) /Parent $OutlinesNumber 0 R/Dest(\[[^\]]*\])")) {
        $Destinations[$Item.Groups[1].Value] = $Item.Groups[2].Value
    }
    $AppendixPage = (Get-Match $Destinations['Appendix'] '(\d+ 0 R)').Groups[1].Value

    $Items = @(
        "/Title(Introduction) /Dest/Introduction",
        "/Title(Getting started) /Dest(GettingStarted)",
        "/Title(Advanced topics) /A<</S/GoTo/D(AdvancedTopics)>>",
        "/Title(Appendix) /A<</S/GoTo/D[ $AppendixPage/Fit]>>",
        "/Title(Missing destination) /Dest/DoesNotExist",
        "/Title(Without destination)"
    )
    $FirstItem = $Size
    $DestsNumber = $Size + $Items.Count
    $TreeRootNumber = $DestsNumber + 1
    $TreeLeafNumber = $DestsNumber + 2

    $Objects = New-Object 'System.Collections.Generic.SortedDictionary[int, string]'
    $Objects[$RootNumber] = $Catalog -replace '>>$', "/Dests $DestsNumber 0 R/Names<</Dests $TreeRootNumber 0 R>> >>"
    $Objects[$OutlinesNumber] = "<</Type/Outlines/First $FirstItem 0 R/Last $($FirstItem + $Items.Count - 1) 0 R/Count $($Items.Count)>>"
    for ($Index = 0; $Index -lt $Items.Count; $Index++) {
        $Links = "/Parent $OutlinesNumber 0 R"
        if ($Index -gt 0) {
            $Links += "/Prev $($FirstItem + $Index - 1) 0 R"
        }
        if ($Index -lt $Items.Count - 1) {
            $Links += "/Next $($FirstItem + $Index + 1) 0 R"
        }
        $Objects[$FirstItem + $Index] = "<<$($Items[$Index]) $Links>>"
    }
    $Objects[$DestsNumber] = "<</Introduction$($Destinations['Introduction'])>>"
    $Objects[$TreeRootNumber] = "<</Kids[ $TreeLeafNumber 0 R]>>"
    $Objects[$TreeLeafNumber] = "<</Limits[(AdvancedTopics)(GettingStarted)]/Names[(AdvancedTopics)$($Destinations['AdvancedTopics'])(GettingStarted)$($Destinations['GettingStarted'])]>>"

    $Update = New-Object System.Text.StringBuilder
    $Offsets = @{}
    $Position = $Bytes.Length
    if ($Text[$Text.Length - 1] -ne "`n") {
        [void]$Update.Append("`r`n")
    }
    foreach ($Entry in $Objects.GetEnumerator()) {
        $Offsets[$Entry.Key] = $Position + $Update.Length
        [void]$Update.Append("$($Entry.Key) 0 obj`r`n$($Entry.Value)`r`nendobj`r`n")
    }

    $XrefOffset = $Position + $Update.Length
    [void]$Update.Append("xref`r`n")
    foreach ($Number in $Objects.Keys) {
        [void]$Update.Append("$Number 1`r`n")
        [void]$Update.Append(('{0:D10} 00000 n' -f $Offsets[$Number]) + "`r`n")
    }
    [void]$Update.Append("trailer`r`n<</Size $($TreeLeafNumber + 1)/Root $Root/Info $Info$Id/Prev $PreviousXref>>`r`n")
    [void]$Update.Append("startxref`r`n$XrefOffset`r`n%%EOF`r`n")

    $Stream = [System.IO.File]::Open($Path, [System.IO.FileMode]::Append)
    try {
        $UpdateBytes = $Latin1.GetBytes($Update.ToString())
        $Stream.Write($UpdateBytes, 0, $UpdateBytes.Length)
    }
    finally {
        $Stream.Dispose()
    }
}

$Word = New-Object -ComObject Word.Application
try {
    $Word.Visible = $false
    $Document = $Word.Documents.Add()
    try {
        # The export writes the author into the PDF; a neutral one keeps the samples independent of who runs this
        # (late bound: PowerShell cannot call the parameterized property directly)
        $Author = [System.__ComObject].InvokeMember('Item', 'GetProperty', $null, $Document.BuiltInDocumentProperties, @('Author'))
        [System.__ComObject].InvokeMember('Value', 'SetProperty', $null, $Author, @('Pdf4D')) | Out-Null
        $Selection = $Word.Selection

        for ($Index = 0; $Index -lt $Chapters.Count; $Index++) {
            $Chapter = $Chapters[$Index]
            if ($Index -gt 0) {
                $Selection.InsertBreak($WdPageBreak)
            }

            $Start = $Selection.Start
            Add-Paragraph $Selection $Chapter.Title $WdStyleHeading1
            $Document.Bookmarks.Add($Chapter.Bookmark, $Document.Range($Start, $Selection.Start - 1)) | Out-Null
            Add-Paragraph $Selection "The text of the chapter $($Chapter.Title)." $WdStyleNormal

            foreach ($Section in $Chapter.Sections) {
                $Selection.InsertBreak($WdPageBreak)
                Add-Paragraph $Selection $Section $WdStyleHeading2
                Add-Paragraph $Selection "The text of the section $Section." $WdStyleNormal
            }
        }

        Export-Pdf $Document (Join-Path $PSScriptRoot 'bookmarks.pdf') $WdExportCreateHeadingBookmarks
        Export-Pdf $Document (Join-Path $PSScriptRoot 'named-dests.pdf') $WdExportCreateWordBookmarks
    }
    finally {
        $Document.Close($WdDoNotSaveChanges)
    }
}
finally {
    $Word.Quit()
    [System.Runtime.InteropServices.Marshal]::ReleaseComObject($Word) | Out-Null
}

Add-NamedDestinationOutline (Join-Path $PSScriptRoot 'named-dests.pdf')
