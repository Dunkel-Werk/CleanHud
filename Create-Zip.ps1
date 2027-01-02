<#
.SYNOPSIS
  Erstellt das Addon-ZIP "CleanHud_<Version>.zip" im übergeordneten Verzeichnis.
.DESCRIPTION
  Gepackt werden nur die unter $includePatterns aufgeführten Dateien.
  Datei als UTF-8 mit BOM speichern, sonst liest Windows PowerShell 5.1 die Umlaute falsch.
#>

[string]$ErrorActionPreference = 'Stop'

[string]$addonName = 'CleanHud'
[string]$sourceDirectory = $PSScriptRoot

# Positivliste: Neue Ordner oder Dateitypen müssen hier ergänzt werden.
[string[]]$includePatterns = @(
  'CleanHud.toc',
  'Core.lua',
  'THIRD_PARTY_LICENSES.txt',
  'Modules\*.lua',
  'media\*.svg',
  'media\*.png'
)

[string]$stagingDirectory = Join-Path ([System.IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString())

try
{
  # Die Versionsnummer aus der TOC bestimmt den Namen des Archivs.
  [string]$tocPath = Join-Path $sourceDirectory 'CleanHud.toc'
  [Microsoft.PowerShell.Commands.MatchInfo]$versionMatch =
    Select-String -LiteralPath $tocPath -Pattern '^##\s*Version:\s*(\S+)\s*$' | Select-Object -First 1
  if (-not $versionMatch)
  {
    throw 'Versionsnummer in CleanHud.toc nicht gefunden.'
  }
  [string]$version = $versionMatch.Matches[0].Groups[1].Value
  [string]$archivePath = Join-Path (Split-Path -Parent $sourceDirectory) "${addonName}_$version.zip"

  # Dateien in einen temporären Ordner kopieren, damit im ZIP alles unter "CleanHud" liegt.
  [string]$archiveRoot = Join-Path $stagingDirectory $addonName
  foreach ($pattern in $includePatterns)
  {
    [string]$relativeDirectory = Split-Path -Parent $pattern
    [string]$namePattern = Split-Path -Leaf $pattern

    # -like statt -Filter: -Filter träfe über kurze 8.3-Namen auch Endungen wie ".lua~".
    [System.IO.FileInfo[]]$files = @(
      Get-ChildItem -LiteralPath (Join-Path $sourceDirectory $relativeDirectory) -File |
        Where-Object { $_.Name -like $namePattern }
    )
    if ($files.Count -eq 0)
    {
      throw "Keine Datei gefunden für: $pattern"
    }

    [string]$targetDirectory = Join-Path $archiveRoot $relativeDirectory
    New-Item -ItemType Directory -Path $targetDirectory -Force | Out-Null
    foreach ($file in $files)
    {
      Copy-Item -LiteralPath $file.FullName -Destination $targetDirectory
    }
  }

  # -Force ersetzt ein vorhandenes ZIP derselben Version.
  Compress-Archive -Path $archiveRoot -DestinationPath $archivePath -CompressionLevel Optimal -Force
  Write-Host "ZIP erstellt: $archivePath"
}
catch [System.Exception]
{
  Write-Host "Fehler: $($_.Exception.Message)" -ForegroundColor Red
  exit 1
}
finally
{
  # Temporären Ordner auch nach einem Fehler entfernen.
  if (Test-Path -LiteralPath $stagingDirectory)
  {
    Remove-Item -LiteralPath $stagingDirectory -Recurse -Force
  }
}
