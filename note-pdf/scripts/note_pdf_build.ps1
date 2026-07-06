param(
    [Parameter(Mandatory = $true)]
    [string]$TexPath,
    [string]$OutputDir = "",
    [string]$JobName = "",
    [string]$Bibliography = "",
    [switch]$NoBiber
)

$ErrorActionPreference = "Stop"

function Get-CommandPath {
    param([string]$Name)
    $command = Get-Command $Name -ErrorAction SilentlyContinue
    if ($null -eq $command) {
        return $null
    }
    return $command.Source
}

function Run-Logged {
    param(
        [string]$Command,
        [string[]]$Arguments,
        [string]$WorkingDirectory
    )

    Write-Host ""
    Write-Host "==> $Command $($Arguments -join ' ')"
    $process = Start-Process -FilePath $Command -ArgumentList $Arguments -WorkingDirectory $WorkingDirectory -NoNewWindow -Wait -PassThru
    return $process.ExitCode
}

function Find-NoteMarkers {
    param([string]$Path)
    $items = @()
    $lineNumber = 0
    foreach ($line in Get-Content -LiteralPath $Path) {
        $lineNumber++
        if ($line -match "\\(?:newcommand|renewcommand|providecommand)\s*\{\\note(?:uncertain|gap|question)\}") {
            continue
        }
        if ($line -match "\\note(?:uncertain|gap|question)\s*\{|(?i)\b(todo|fixme)\b") {
            $items += [pscustomobject]@{
                Line = $lineNumber
                Text = $line.Trim()
            }
        }
    }
    return $items
}

function Get-CitationKeys {
    param([string]$Path)
    $keys = New-Object System.Collections.Generic.HashSet[string]
    $pattern = "\\(?:[A-Za-z]*cite[A-Za-z]*|parencite|textcite)(?:\s*\[[^\]]*\]){0,2}\s*\{([^}]*)\}"
    $text = Get-Content -Raw -LiteralPath $Path
    foreach ($match in [regex]::Matches($text, $pattern)) {
        foreach ($key in $match.Groups[1].Value.Split(",")) {
            $trimmed = $key.Trim()
            if ($trimmed -ne "") {
                [void]$keys.Add($trimmed)
            }
        }
    }
    return $keys
}

function Get-BibKeys {
    param([string]$BibPath)
    $keys = New-Object System.Collections.Generic.HashSet[string]
    if ($BibPath -eq "" -or -not (Test-Path -LiteralPath $BibPath)) {
        return $keys
    }
    $pattern = "@[A-Za-z]+\s*\{\s*([^,\s]+)"
    $text = Get-Content -Raw -LiteralPath $BibPath
    foreach ($match in [regex]::Matches($text, $pattern)) {
        [void]$keys.Add($match.Groups[1].Value.Trim())
    }
    return $keys
}

function Parse-LogWarnings {
    param([string]$LogPath)
    $items = @()
    if (-not (Test-Path -LiteralPath $LogPath)) {
        return $items
    }
    $lineNumber = 0
    foreach ($line in Get-Content -LiteralPath $LogPath) {
        $lineNumber++
        if (
            $line -match "^(LaTeX Warning|Package .* Warning|Overfull \\hbox|Underfull \\hbox|! )" -or
            $line -match "Undefined control sequence|Citation .* undefined|Reference .* undefined|There were undefined references|Runaway argument|Emergency stop|Fatal error" -or
            $line -match "LaTeX Error: File .* not found"
        ) {
            $items += [pscustomobject]@{
                Line = $lineNumber
                Text = $line.Trim()
            }
        }
    }
    return $items
}

$sourceTex = (Resolve-Path -LiteralPath $TexPath).Path
$sourceDir = Split-Path -Parent $sourceTex
$sourceBase = [System.IO.Path]::GetFileNameWithoutExtension($sourceTex)

if ($OutputDir -eq "") {
    $workDir = $sourceDir
} else {
    New-Item -ItemType Directory -Force -Path $OutputDir | Out-Null
    $workDir = (Resolve-Path -LiteralPath $OutputDir).Path
}

if ($JobName -eq "") {
    $JobName = $sourceBase
}

$workTex = Join-Path $workDir "$JobName.tex"
if ((Resolve-Path -LiteralPath $sourceTex).Path -ne $workTex) {
    Copy-Item -LiteralPath $sourceTex -Destination $workTex -Force
}

$buildDir = Join-Path $workDir "build"
New-Item -ItemType Directory -Force -Path $buildDir | Out-Null

$bibPath = ""
if ($Bibliography -ne "") {
    if (Test-Path -LiteralPath $Bibliography) {
        $bibPath = (Resolve-Path -LiteralPath $Bibliography).Path
    } else {
        $candidate = Join-Path $workDir $Bibliography
        if (Test-Path -LiteralPath $candidate) {
            $bibPath = (Resolve-Path -LiteralPath $candidate).Path
        } else {
            Write-Host "WARNING: bibliography file not found: $Bibliography"
        }
    }
}

$pdflatex = Get-CommandPath "pdflatex"
$biber = Get-CommandPath "biber"
$compileFailed = $false
$pdfPath = Join-Path $workDir "$JobName.pdf"
$logPath = Join-Path $buildDir "$JobName.log"

Write-Host "Source TeX: $sourceTex"
Write-Host "Working TeX: $workTex"
Write-Host "Output PDF: $pdfPath"
Write-Host "Build dir: $buildDir"

$markers = @(Find-NoteMarkers -Path $workTex)
$citationKeys = Get-CitationKeys -Path $workTex
$missingCitations = @()
if ($bibPath -ne "") {
    $bibKeys = Get-BibKeys -BibPath $bibPath
    foreach ($key in $citationKeys) {
        if (-not $bibKeys.Contains($key)) {
            $missingCitations += $key
        }
    }
}

if ($null -eq $pdflatex) {
    Write-Host "BLOCKER: pdflatex was not found on PATH."
    $compileFailed = $true
} else {
    $pdfArgs = @("-aux-directory=build", "-jobname=$JobName", "-interaction=nonstopmode", "-halt-on-error", "$JobName.tex")
    if ((Run-Logged -Command $pdflatex -Arguments $pdfArgs -WorkingDirectory $workDir) -ne 0) {
        $compileFailed = $true
    }

    if (-not $compileFailed -and -not $NoBiber -and $bibPath -ne "") {
        if ($null -eq $biber) {
            Write-Host "WARNING: bibliography was supplied but biber was not found on PATH."
        } else {
            $biberArgs = @("--input-directory", "build", "--output-directory", "build", $JobName)
            if ((Run-Logged -Command $biber -Arguments $biberArgs -WorkingDirectory $workDir) -ne 0) {
                $compileFailed = $true
            }
        }
    }

    if (-not $compileFailed) {
        if ((Run-Logged -Command $pdflatex -Arguments $pdfArgs -WorkingDirectory $workDir) -ne 0) {
            $compileFailed = $true
        }
    }

    if (-not $compileFailed) {
        if ((Run-Logged -Command $pdflatex -Arguments $pdfArgs -WorkingDirectory $workDir) -ne 0) {
            $compileFailed = $true
        }
    }
}

$warnings = @(Parse-LogWarnings -LogPath $logPath)

Write-Host ""
Write-Host "===== Note PDF Summary ====="
Write-Host "TeX path: $workTex"
Write-Host "PDF present: $(Test-Path -LiteralPath $pdfPath) ($pdfPath)"
Write-Host "Compile failed: $compileFailed"
Write-Host "Citation commands found: $($citationKeys.Count)"
if ($bibPath -ne "") {
    Write-Host "Bibliography: $bibPath"
    Write-Host "Missing citation keys: $($missingCitations.Count)"
    foreach ($key in $missingCitations) {
        Write-Host "  - $key"
    }
} else {
    Write-Host "Bibliography: none supplied"
}
Write-Host "Note uncertainty/gap/question markers: $($markers.Count)"
foreach ($item in $markers | Select-Object -First 30) {
    Write-Host "  - tex:$($item.Line): $($item.Text)"
}
if ($markers.Count -gt 30) {
    Write-Host "  ... $($markers.Count - 30) more"
}
Write-Host "Log warnings/errors: $($warnings.Count)"
foreach ($item in $warnings | Select-Object -First 40) {
    Write-Host "  - log:$($item.Line): $($item.Text)"
}
if ($warnings.Count -gt 40) {
    Write-Host "  ... $($warnings.Count - 40) more"
}

if ($compileFailed -or $missingCitations.Count -gt 0) {
    exit 1
}

exit 0
