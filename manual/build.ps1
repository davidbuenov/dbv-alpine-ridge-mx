# =============================================================================
# Alpine Ridge MX - Typst Manual Build Script
# Copyright (c) 2026 David Bueno Vallejo and David Bueno Carmona
# Built with DBV Unreal AI · https://github.com/davidbuenov/dbv-unreal-ai
# =============================================================================

param(
    [ValidateSet("en", "es")]
    [string]$Lang = "en"
)

$ErrorActionPreference = "Stop"
$ManualDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$OutDir = Join-Path $ManualDir "dist"
New-Item -ItemType Directory -Force -Path $OutDir | Out-Null

$LangUpper = $Lang.ToUpper()
$MainFile = Join-Path $ManualDir "main.typ"

Write-Host "Compiling Developer Edition ($LangUpper)..." -ForegroundColor Cyan
$OutDev = Join-Path $OutDir "Alpine-Ridge-MX-Guide-$LangUpper-Dev.pdf"
typst compile $MainFile $OutDev --input version=dev --input lang=$Lang

Write-Host "Compiling Player Edition ($LangUpper)..." -ForegroundColor Cyan
$OutPlayer = Join-Path $OutDir "Alpine-Ridge-MX-Guide-$LangUpper-Player.pdf"
typst compile $MainFile $OutPlayer --input version=player --input lang=$Lang

Write-Host "Done! PDFs generated in: $OutDir" -ForegroundColor Green
Get-ChildItem $OutDir -Filter "*.pdf" | Select-Object Name, Length, LastWriteTime