# Downloads the ambientCG textures chosen for WP-132 (Taiwanese materials) and packs them into zip files
# small enough to upload into the chat. All assets are CC0 (public domain): https://ambientcg.com/
# Windows: right-click this file > "Run with PowerShell", or in a terminal:
#   powershell -ExecutionPolicy Bypass -File download_textures.ps1
# Writes eft_textures\ and eft_textures_part1.zip, part2, ... next to this file.
# NOTE: written without a PowerShell to test it on. If it fails, use download_textures.py (tested).

$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"   # much faster downloads
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$Assets = @(
	"Plaster001", "Plaster007", "PaintedPlaster016",
	"Concrete034", "Concrete035", "Concrete049", "Terrazzo001",
	"Road013A", "Road012A", "Asphalt025C",
	"PavingStones136", "PavingStones152",
	"CorrugatedSteel007A", "CorrugatedSteel005", "CorrugatedSteel002",
	"Metal009", "Tiles019", "Tiles139",
	"Leaking019C", "Leaking012C", "Leaking017B"
)
$Resolution = "1K-JPG"
$Keep = @("_Color.", "_NormalGL.", "_Roughness.", "_AmbientOcclusion.", "_Opacity.")
$PartLimit = 25MB

$Here = Split-Path -Parent $MyInvocation.MyCommand.Path
$Out = Join-Path $Here "eft_textures"
$Tmp = Join-Path $Here "eft_textures_download"
New-Item -ItemType Directory -Force -Path $Out, $Tmp | Out-Null
$Failed = @()
$i = 0
foreach ($a in $Assets) {
	$i++
	$dest = Join-Path $Out $a
	if ((Test-Path $dest) -and (Get-ChildItem $dest).Count -gt 0) { Write-Host "[$i/$($Assets.Count)] $a already downloaded"; continue }
	Write-Host -NoNewline "[$i/$($Assets.Count)] $a ... "
	try {
		$zip = Join-Path $Tmp "$a.zip"
		Invoke-WebRequest -Uri "https://ambientcg.com/get?file=$($a)_$Resolution.zip" -OutFile $zip -UserAgent "Mozilla/5.0 (Escape from Taiwan texture download)"
		$unz = Join-Path $Tmp $a
		Expand-Archive -Path $zip -DestinationPath $unz -Force
		New-Item -ItemType Directory -Force -Path $dest | Out-Null
		$kept = 0
		Get-ChildItem $unz -Recurse -File | Where-Object { $n = $_.Name; ($Keep | Where-Object { $n -like "*$_*" }).Count -gt 0 } | ForEach-Object { Copy-Item $_.FullName $dest; $kept++ }
		Write-Host "ok ($kept maps)"
	} catch {
		Write-Host "FAILED ($($_.Exception.Message))"
		$Failed += $a
	}
	Start-Sleep -Milliseconds 500
}
Remove-Item -Recurse -Force $Tmp

# Pack into zips of at most $PartLimit bytes.
$files = Get-ChildItem $Out -Recurse -File | Sort-Object FullName
$part = 0; $size = 0; $batch = @(); $parts = @()
function Write-Part($batch, $part) {
	$name = Join-Path $Here "eft_textures_part$part.zip"
	if (Test-Path $name) { Remove-Item $name }
	$stage = Join-Path $Here "eft_textures_stage$part"
	foreach ($f in $batch) {
		$rel = $f.FullName.Substring($Here.Length + 1)
		$target = Join-Path $stage $rel
		New-Item -ItemType Directory -Force -Path (Split-Path $target) | Out-Null
		Copy-Item $f.FullName $target
	}
	Compress-Archive -Path (Join-Path $stage "*") -DestinationPath $name -CompressionLevel NoCompression
	Remove-Item -Recurse -Force $stage
	return $name
}
foreach ($f in $files) {
	if ($batch.Count -gt 0 -and ($size + $f.Length) -gt $PartLimit) {
		$part++; $parts += Write-Part $batch $part; $batch = @(); $size = 0
	}
	$batch += $f; $size += $f.Length
}
if ($batch.Count -gt 0) { $part++; $parts += Write-Part $batch $part }

Write-Host ""
foreach ($p in $parts) { Write-Host ("Upload this: {0} ({1:N0} KB)" -f (Split-Path $p -Leaf), ((Get-Item $p).Length / 1KB)) }
if ($Failed.Count -gt 0) { Write-Host "Could not download: $($Failed -join ', ') (try again later, or download them by hand from ambientcg.com)" }
Write-Host ""
Read-Host "Done. Press Enter to close"
