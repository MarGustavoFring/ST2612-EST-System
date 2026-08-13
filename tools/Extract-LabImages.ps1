<#
.SYNOPSIS
    Extract the embedded screenshots from a practical/tutorial .docx together with the paragraph text
    that precedes each one, so a question about a specific lab SETTING can be answered from the
    screenshot rather than guessed.

.WHY
    2026-08-12: a mock EST asked "which user authentication protocols are configured for VPN clients in
    Practical 5 Part 2?". The answer existed ONLY inside a screenshot (NPS Constraints tab). Plain text
    extraction of document.xml misses it entirely, and the natural guess (EAP-MSCHAPv2 + PEAP) was WRONG.

.EXAMPLE
    .\Extract-LabImages.ps1 -Docx '..\_source\smw_pract5_part2.docx' -Match 'constraint|Security tab'
    # -> writes matching images to the -OutDir and prints an index; then Read the .png files.

.EXAMPLE
    .\Extract-LabImages.ps1 -Docx '..\_source\smw_pract4_part1 (2).docx' -IndexOnly
    # -> just print the caption index so you can pick which images matter.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$Docx,
    # Regex matched against the nearest preceding non-empty paragraph. Omit to take everything.
    [string]$Match,
    [string]$OutDir = (Join-Path $env:TEMP 'smw-labimages'),
    [switch]$IndexOnly,
    # How many preceding paragraphs of text to use as the caption.
    [int]$Lookback = 3
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression.FileSystem

$Docx = (Resolve-Path $Docx).Path
if (-not (Test-Path $OutDir)) { New-Item -ItemType Directory -Path $OutDir -Force | Out-Null }

$zip = [System.IO.Compression.ZipFile]::OpenRead($Docx)
try {
    function Read-Entry([string]$name) {
        $e = $zip.Entries | Where-Object { $_.FullName -eq $name }
        if (-not $e) { return $null }
        $sr = New-Object System.IO.StreamReader($e.Open())
        try { $sr.ReadToEnd() } finally { $sr.Close() }
    }

    $doc  = Read-Entry 'word/document.xml'
    $rels = Read-Entry 'word/_rels/document.xml.rels'
    if (-not $doc) { throw "No word/document.xml in $Docx" }

    $map = @{}
    [regex]::Matches($rels, 'Id="(rId\d+)"[^>]*Target="media/([^"]+)"') |
        ForEach-Object { $map[$_.Groups[1].Value] = $_.Groups[2].Value }

    # Split on paragraph boundaries so image position maps to surrounding prose.
    $paras = $doc -split '</w:p>'
    $texts = foreach ($p in $paras) { ([regex]::Replace($p, '<[^>]+>', '')).Trim() }

    $results = for ($i = 0; $i -lt $paras.Count; $i++) {
        $ids = [regex]::Matches($paras[$i], '(?:r:embed|r:id)="(rId\d+)"') |
               ForEach-Object { $map[$_.Groups[1].Value] } | Where-Object { $_ }
        if (-not $ids) { continue }

        # Walk backwards for the nearest real sentence; drawing-coordinate noise is digits only.
        $caption = ''
        for ($b = $i; $b -ge [Math]::Max(0, $i - $Lookback); $b--) {
            $t = $texts[$b]
            if ($t -and $t -notmatch '^\d+$' -and $t.Length -gt 12) { $caption = $t; break }
        }
        foreach ($img in $ids) {
            [pscustomobject]@{ Para = $i; Image = $img; Caption = $caption }
        }
    }

    if ($Match) { $results = $results | Where-Object { $_.Caption -match $Match } }

    if (-not $IndexOnly) {
        foreach ($r in $results) {
            $e = $zip.Entries | Where-Object { $_.FullName -eq "word/media/$($r.Image)" }
            if ($e) {
                [System.IO.Compression.ZipFileExtensions]::ExtractToFile(
                    $e, (Join-Path $OutDir $r.Image), $true)
            }
        }
        Write-Host "Extracted $($results.Count) image(s) to $OutDir" -ForegroundColor Green
    }

    $results | Select-Object Para, Image,
        @{n = 'Caption'; e = { if ($_.Caption.Length -gt 90) { $_.Caption.Substring(0, 90) + '...' } else { $_.Caption } } }
}
finally { $zip.Dispose() }
