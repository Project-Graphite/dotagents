param([string]$Html, [string]$Docx, [string]$PreviewPdf)

$source = Get-Content $Html -Raw -Encoding utf8
$wordHtml = $source -replace '\.svg"', '.png"'
$wordHtml = $wordHtml -replace '<figure( class="narrow")?>\s*(<img [^>]+>)', '<p align="center" style="text-align:center;margin:8pt 0 2pt">$2</p>'
$wordHtml = $wordHtml -replace '<figcaption>(.*?)</figcaption>\s*</figure>', '<p align="center" style="text-align:center;font-size:8.5pt;color:#4a5565;margin:0 0 8pt">$1</p>'
Add-Type -AssemblyName System.Drawing
$folder = Split-Path $Html
$wordHtml = [regex]::Replace($wordHtml, '<img width="(\d+)" src="([^"]+\.png)"', {
    param($m)
    $png = [Drawing.Image]::FromFile((Join-Path $folder $m.Groups[2].Value))
    $height = [int][Math]::Round([int]$m.Groups[1].Value * $png.Height / $png.Width)
    $png.Dispose()
    "<img width=""$($m.Groups[1].Value)"" height=""$height"" src=""$($m.Groups[2].Value)"""
})
$temp = Join-Path $folder ("~word-" + [IO.Path]::GetFileName($Html))
Set-Content $temp $wordHtml -Encoding utf8 -NoNewline

$word = New-Object -ComObject Word.Application
$word.Visible = $false
$word.DisplayAlerts = 0
try {
    $doc = $word.Documents.Open($temp, $false, $true)
    foreach ($shape in @($doc.InlineShapes)) {
        if ($shape.LinkFormat) {
            $shape.LinkFormat.SavePictureWithDocument = $true
            $shape.LinkFormat.BreakLink()
        }
    }
    $setup = $doc.PageSetup
    $setup.PageWidth = 595.3
    $setup.PageHeight = 841.9
    $setup.TopMargin = 42.5
    $setup.BottomMargin = 45.4
    $setup.LeftMargin = 45.4
    $setup.RightMargin = 45.4
    $doc.SaveAs2($Docx, 16)
    if ($PreviewPdf) { $doc.ExportAsFixedFormat($PreviewPdf, 17) }
    $doc.Close($false)
}
finally {
    $word.Quit()
    [void][Runtime.InteropServices.Marshal]::ReleaseComObject($word)
    Remove-Item $temp -ErrorAction SilentlyContinue
}
Get-Item $Docx | Select-Object Name, Length
