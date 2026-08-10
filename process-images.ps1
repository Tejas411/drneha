Add-Type -AssemblyName System.Drawing

function New-CenterCrop {
    param($src, [double]$targetRatio)
    $w = $src.Width; $h = $src.Height
    $currentRatio = $w / $h
    if ($currentRatio -gt $targetRatio) {
        $newW = [int]($h * $targetRatio)
        $x = [int](($w - $newW) / 2)
        $rect = New-Object System.Drawing.Rectangle($x, 0, $newW, $h)
    } else {
        $newH = [int]($w / $targetRatio)
        $y = [int](($h - $newH) / 2)
        $rect = New-Object System.Drawing.Rectangle(0, $y, $w, $newH)
    }
    $cropped = New-Object System.Drawing.Bitmap($rect.Width, $rect.Height)
    $g = [System.Drawing.Graphics]::FromImage($cropped)
    $g.DrawImage($src, (New-Object System.Drawing.Rectangle(0,0,$rect.Width,$rect.Height)), $rect, [System.Drawing.GraphicsUnit]::Pixel)
    $g.Dispose()
    return $cropped
}

function Resize-Image {
    param($src, [int]$targetW)
    $ratio = $targetW / $src.Width
    $targetH = [int]($src.Height * $ratio)
    $resized = New-Object System.Drawing.Bitmap($targetW, $targetH)
    $g = [System.Drawing.Graphics]::FromImage($resized)
    $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
    $g.DrawImage($src, 0, 0, $targetW, $targetH)
    $g.Dispose()
    return $resized
}

function Save-Jpeg {
    param($img, [string]$path, [int]$quality = 82)
    $codec = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object { $_.MimeType -eq 'image/jpeg' }
    $params = New-Object System.Drawing.Imaging.EncoderParameters(1)
    $params.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter([System.Drawing.Imaging.Encoder]::Quality, [int64]$quality)
    $img.Save($path, $codec, $params)
}

# ---- Hero portrait: crop to 4:5, resize to 800x1000 ----
$heroSrc = [System.Drawing.Image]::FromFile((Resolve-Path "assets/drneha-image.jpeg").Path)
$heroCropped = New-CenterCrop -src $heroSrc -targetRatio (4.0/5.0)
$heroFinal = Resize-Image -src $heroCropped -targetW 800
Save-Jpeg -img $heroFinal -path "img/hero-portrait.jpg" -quality 84
Write-Output "hero-portrait.jpg: $($heroFinal.Width) x $($heroFinal.Height)"
$heroSrc.Dispose(); $heroCropped.Dispose(); $heroFinal.Dispose()

# ---- Gallery images: resize to max width 1100 ----
foreach ($pair in @(@{src="assets/drneha-operating-gallery1.jpg"; out="img/gallery-1.jpg"}, @{src="assets/drneha-operating-gallery2.jpg"; out="img/gallery-2.jpg"})) {
    $s = [System.Drawing.Image]::FromFile((Resolve-Path $pair.src).Path)
    $r = Resize-Image -src $s -targetW 1000
    Save-Jpeg -img $r -path $pair.out -quality 72
    Write-Output "$($pair.out): $($r.Width) x $($r.Height)"
    $s.Dispose(); $r.Dispose()
}

# ---- OG image: brand card composed from the hero portrait (not a gallery photo) ----
# 1200x630, gradient background matching the site's hero section, portrait bled to
# the right edge (4:5 ratio, full canvas height), name + tagline on the left.
$ogCanvas = New-Object System.Drawing.Bitmap(1200, 630)
$og = [System.Drawing.Graphics]::FromImage($ogCanvas)
$og.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$og.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit
$og.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic

$brand100 = [System.Drawing.ColorTranslator]::FromHtml("#e7f1fa")
$white = [System.Drawing.Color]::White
$gradRect = New-Object System.Drawing.Rectangle(0, 0, 1200, 630)
$gradBrush = New-Object System.Drawing.Drawing2D.LinearGradientBrush($gradRect, $brand100, $white, 45.0)
$og.FillRectangle($gradBrush, $gradRect)

$ogPortraitSrc = [System.Drawing.Image]::FromFile((Resolve-Path "img/hero-portrait.jpg").Path)
$ogPortrait = Resize-Image -src $ogPortraitSrc -targetW 504
$og.DrawImage($ogPortrait, 1200 - $ogPortrait.Width, 0, $ogPortrait.Width, $ogPortrait.Height)
$ogPortraitSrc.Dispose(); $ogPortrait.Dispose()

$brand900 = [System.Drawing.ColorTranslator]::FromHtml("#0c2a4a")
$accent600 = [System.Drawing.ColorTranslator]::FromHtml("#e8623f")
$textMuted = [System.Drawing.ColorTranslator]::FromHtml("#5b6472")

# Left text column is 696px wide (1200 - 504px portrait) minus 60px left padding
# and a 30px safety gap before the portrait edge -- shrink the name font until it
# actually fits that space instead of a fixed size that can overlap the photo.
$maxTextWidth = 606
$nameText = "Dr. Neha Pawaskar"
$nameSize = 56
do {
    $nameFont = New-Object System.Drawing.Font("Arial", $nameSize, [System.Drawing.FontStyle]::Bold)
    $nameWidth = $og.MeasureString($nameText, $nameFont).Width
    if ($nameWidth -gt $maxTextWidth) { $nameSize -= 2 }
} while ($nameWidth -gt $maxTextWidth -and $nameSize -gt 20)
Write-Output "og-image name font size: $nameSize (width $([math]::Round($nameWidth)))"

$taglineFont = New-Object System.Drawing.Font("Arial", 26, [System.Drawing.FontStyle]::Bold)
$locFont = New-Object System.Drawing.Font("Arial", 22, [System.Drawing.FontStyle]::Regular)
$og.DrawString($nameText, $nameFont, (New-Object System.Drawing.SolidBrush($brand900)), 60, 220)
$og.DrawString("Ophthalmologist & Cataract Surgeon", $taglineFont, (New-Object System.Drawing.SolidBrush($accent600)), 60, 300)
$og.DrawString("Sindhudurg District, Maharashtra", $locFont, (New-Object System.Drawing.SolidBrush($textMuted)), 60, 345)

$og.Dispose()
Save-Jpeg -img $ogCanvas -path "img/og-image.jpg" -quality 88
Write-Output "og-image.jpg: $($ogCanvas.Width) x $($ogCanvas.Height)"
$ogCanvas.Dispose()

# ---- App icons: brand-color circle with "N" monogram ----
function New-MonogramIcon {
    param([int]$size, [string]$path)
    $bmp = New-Object System.Drawing.Bitmap($size, $size)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAlias
    $brandColor = [System.Drawing.ColorTranslator]::FromHtml("#145a8c")
    $brush = New-Object System.Drawing.SolidBrush($brandColor)
    $g.FillEllipse($brush, 0, 0, $size, $size)
    $fontSize = [int]($size * 0.52)
    $font = New-Object System.Drawing.Font("Arial", $fontSize, [System.Drawing.FontStyle]::Bold)
    $whiteBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::White)
    $sf = New-Object System.Drawing.StringFormat
    $sf.Alignment = [System.Drawing.StringAlignment]::Center
    $sf.LineAlignment = [System.Drawing.StringAlignment]::Center
    $rect = New-Object System.Drawing.RectangleF(0, 0, $size, $size)
    $g.DrawString("N", $font, $whiteBrush, $rect, $sf)
    $g.Dispose()
    $bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
    $bmp.Dispose()
}

New-MonogramIcon -size 192 -path "img/icon-192.png"
New-MonogramIcon -size 512 -path "img/icon-512.png"
New-MonogramIcon -size 180 -path "apple-touch-icon.png"

# favicon.ico (32x32 single-size ico)
$favBmp = New-Object System.Drawing.Bitmap(32,32)
$g = [System.Drawing.Graphics]::FromImage($favBmp)
$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$brandColor = [System.Drawing.ColorTranslator]::FromHtml("#145a8c")
$brush = New-Object System.Drawing.SolidBrush($brandColor)
$g.FillEllipse($brush, 0, 0, 32, 32)
$font = New-Object System.Drawing.Font("Arial", 17, [System.Drawing.FontStyle]::Bold)
$whiteBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::White)
$sf = New-Object System.Drawing.StringFormat
$sf.Alignment = [System.Drawing.StringAlignment]::Center
$sf.LineAlignment = [System.Drawing.StringAlignment]::Center
$g.DrawString("N", $font, $whiteBrush, (New-Object System.Drawing.RectangleF(0,0,32,32)), $sf)
$g.Dispose()
$hIcon = $favBmp.GetHicon()
$icon = [System.Drawing.Icon]::FromHandle($hIcon)
$fs = New-Object System.IO.FileStream("favicon.ico", [System.IO.FileMode]::Create)
$icon.Save($fs)
$fs.Close()
$favBmp.Dispose()

Write-Output "Done."
