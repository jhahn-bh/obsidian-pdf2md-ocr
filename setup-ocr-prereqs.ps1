#requires -Version 5.1
<#
    setup-ocr-prereqs.ps1
    Installiert die lokalen Voraussetzungen, die das Plugin "PDF2MD (markitdown + OCR)"
    auf einem Gerät braucht. Das Plugin selbst ist nur die Klammer; die eigentliche
    Konvertierung + OCR laufen lokal über Python.

    Komponenten:
      - markitdown (PDF/Office -> Markdown)
      - ocrmypdf   (legt bei gescannten PDFs eine Textebene an)
      - tesseract + ghostscript (OCR-Engine, via Scoop)
      - deutsche Tesseract-Sprachdatei (deu)

    Voraussetzung: Python 3.x und Scoop sind installiert.
#>

$ErrorActionPreference = 'Stop'

function Test-Cmd($name) { [bool](Get-Command $name -ErrorAction SilentlyContinue) }

Write-Host '== PDF2MD OCR – Setup der Voraussetzungen ==' -ForegroundColor Cyan

# 1) Python prüfen
if (-not (Test-Cmd python)) {
    Write-Error 'Python nicht gefunden. Bitte zuerst Python 3.x installieren (python.org oder "scoop install python").'
    return
}
Write-Host ("Python: " + (python --version)) -ForegroundColor Green

# 2) Python-Pakete
Write-Host 'Installiere markitdown + ocrmypdf ...' -ForegroundColor Cyan
python -m pip install --upgrade "markitdown[pdf,docx,xlsx,pptx]" ocrmypdf

# 3) Tesseract + Ghostscript (Scoop)
if (Test-Cmd scoop) {
    Write-Host 'Installiere tesseract + ghostscript (Scoop) ...' -ForegroundColor Cyan
    scoop install tesseract ghostscript
} else {
    Write-Warning 'Scoop nicht gefunden. Bitte tesseract UND ghostscript manuell installieren und in den PATH legen.'
}

# 4) Deutsche Sprachdatei
$td = "$env:USERPROFILE\scoop\persist\tesseract\tessdata"
if (-not (Test-Path $td)) { $td = "$env:USERPROFILE\scoop\apps\tesseract\current\tessdata" }
if (Test-Path $td) {
    $deu = Join-Path $td 'deu.traineddata'
    if (-not (Test-Path $deu)) {
        Write-Host 'Lade deutsche Tesseract-Sprachdatei (deu) ...' -ForegroundColor Cyan
        Invoke-WebRequest -Uri 'https://github.com/tesseract-ocr/tessdata_fast/raw/main/deu.traineddata' -OutFile $deu
    }
    Write-Host "deu.traineddata: vorhanden ($td)" -ForegroundColor Green
} else {
    Write-Warning 'tessdata-Ordner nicht gefunden – deu.traineddata bitte manuell nach <tesseract>/tessdata legen.'
}

Write-Host '== Fertig. Plugin in Obsidian aktivieren und testen. ==' -ForegroundColor Green
