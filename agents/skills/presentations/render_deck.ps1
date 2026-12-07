param(
    [Parameter(Mandatory)][string]$Deck,
    [Parameter(Mandatory)][string]$OutDir
)

$deckPath = (Resolve-Path $Deck).Path
New-Item -ItemType Directory -Force $OutDir | Out-Null
$outPath = (Resolve-Path $OutDir).Path
$pdf = Join-Path $outPath ([IO.Path]::GetFileNameWithoutExtension($deckPath) + '.pdf')

$wasRunning = [bool](Get-Process POWERPNT -ErrorAction SilentlyContinue)
$ppt = New-Object -ComObject PowerPoint.Application
try {
    $pres = $ppt.Presentations.Open($deckPath, $true, $false, $false)
    $pres.SaveAs($pdf, 32)
    $pres.Close()
} finally {
    if (-not $wasRunning) { $ppt.Quit() }
    [Runtime.InteropServices.Marshal]::ReleaseComObject($ppt) | Out-Null
}

Get-ChildItem $outPath -Filter 'slide-*.png' | Remove-Item
& pdftoppm -png -r 80 $pdf (Join-Path $outPath 'slide')
Remove-Item $pdf
Get-ChildItem $outPath -Filter 'slide-*.png' | ForEach-Object FullName
