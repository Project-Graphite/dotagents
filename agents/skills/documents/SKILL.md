---
name: documents
description: "Saved commands for producing documents - print HTML to PDF with headless Edge, render an SVG to PNG, convert HTML to DOCX through Word. Use when building a PDF, a DOCX or a diagram image."
---

# documents

Print an HTML document to PDF with headless Edge (A4 and margins come from the page's `@page` CSS):

```powershell
$edge = "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe"; & $edge --headless --disable-gpu --no-pdf-header-footer "--user-data-dir=$env:TEMP\edge-pdf" "--print-to-pdf=C:\path\doc.pdf" ([Uri]"C:\path\doc.html").AbsoluteUri
```

Render an SVG diagram to a 2x PNG (window size = the SVG's viewBox width and height):

```powershell
& $edge --headless --disable-gpu --hide-scrollbars --force-device-scale-factor=2 "--user-data-dir=$env:TEMP\edge-png" "--window-size=980,500" "--screenshot=C:\path\.images\diagram.png" ([Uri]"C:\path\.images\diagram.svg").AbsoluteUri
```

Convert an HTML document to DOCX through Word COM. It swaps `.svg` images for `.png` files with the
same base name (Word mangles SVG text halos), sizes them from each `<img width>`, centres figures
and captions, embeds the pictures and sets A4 page size; `-PreviewPdf` also exports Word's
rendering for checking. Needs Microsoft Word.

```powershell
& "$HOME\.agents\skills\documents\documents-html_to_docx.ps1" -Html C:\path\doc.html -Docx C:\path\doc.docx -PreviewPdf C:\path\preview.pdf
```
