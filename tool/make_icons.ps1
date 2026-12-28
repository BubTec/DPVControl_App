# Generates launcher icons and the in-app logo from the DPVControl logo
# (images/logo_big.jpg of the DPVControl firmware repository).
param(
  [string]$Source = "$PSScriptRoot\..\..\DPVControl\images\logo_big.jpg",
  [string]$Res = "$PSScriptRoot\..\android\app\src\main\res",
  [string]$Assets = "$PSScriptRoot\..\assets"
)
Add-Type -AssemblyName System.Drawing

$src = [Drawing.Bitmap]::FromFile((Resolve-Path $Source))

# Dark lines on light background -> alpha mask (black, alpha = darkness).
function New-Mask([Drawing.Bitmap]$bmp, [Drawing.Rectangle]$rect) {
  $m = New-Object Drawing.Bitmap $rect.Width, $rect.Height, ([Drawing.Imaging.PixelFormat]::Format32bppArgb)
  for ($y = 0; $y -lt $rect.Height; $y++) {
    for ($x = 0; $x -lt $rect.Width; $x++) {
      $p = $bmp.GetPixel($rect.X + $x, $rect.Y + $y)
      $lum = 0.299 * $p.R + 0.587 * $p.G + 0.114 * $p.B
      $a = [Math]::Max(0, [Math]::Min(255, [int](($lum * -1 + 215) * 255 / 150)))
      $m.SetPixel($x, $y, [Drawing.Color]::FromArgb($a, 255, 255, 255))
    }
  }
  return $m
}

# Bounding box of the chip symbol (left part of the logo).
$minX = 99999; $minY = 99999; $maxX = 0; $maxY = 0
$limit = [int]($src.Width * 0.29)
for ($y = 0; $y -lt $src.Height; $y += 2) {
  for ($x = 0; $x -lt $limit; $x += 2) {
    $p = $src.GetPixel($x, $y)
    if (($p.R + $p.G + $p.B) / 3 -lt 110) {
      if ($x -lt $minX) { $minX = $x }; if ($x -gt $maxX) { $maxX = $x }
      if ($y -lt $minY) { $minY = $y }; if ($y -gt $maxY) { $maxY = $y }
    }
  }
}
$chipRect = New-Object Drawing.Rectangle $minX, $minY, ($maxX - $minX + 1), ($maxY - $minY + 1)
$chip = New-Mask $src $chipRect

# Full wordmark (trim to dark pixels).
$minX = 99999; $minY = 99999; $maxX = 0; $maxY = 0
for ($y = 0; $y -lt $src.Height; $y += 2) {
  for ($x = 0; $x -lt $src.Width; $x += 2) {
    $p = $src.GetPixel($x, $y)
    if (($p.R + $p.G + $p.B) / 3 -lt 110) {
      if ($x -lt $minX) { $minX = $x }; if ($x -gt $maxX) { $maxX = $x }
      if ($y -lt $minY) { $minY = $y }; if ($y -gt $maxY) { $maxY = $y }
    }
  }
}
$fullRect = New-Object Drawing.Rectangle $minX, $minY, ($maxX - $minX + 1), ($maxY - $minY + 1)
$full = New-Mask $src $fullRect
New-Item -ItemType Directory -Force $Assets | Out-Null
$full.Save("$Assets\logo.png", [Drawing.Imaging.ImageFormat]::Png)

# Recolor a white mask bitmap to the given color, keeping alpha.
function Set-Tint([Drawing.Bitmap]$mask, [Drawing.Color]$c) {
  $o = New-Object Drawing.Bitmap $mask.Width, $mask.Height, ([Drawing.Imaging.PixelFormat]::Format32bppArgb)
  for ($y = 0; $y -lt $mask.Height; $y++) {
    for ($x = 0; $x -lt $mask.Width; $x++) {
      $a = $mask.GetPixel($x, $y).A
      $o.SetPixel($x, $y, [Drawing.Color]::FromArgb($a, $c.R, $c.G, $c.B))
    }
  }
  return $o
}

function Draw-Centered([Drawing.Graphics]$g, [Drawing.Bitmap]$img, [int]$canvas, [double]$fraction) {
  $scale = ($canvas * $fraction) / [Math]::Max($img.Width, $img.Height)
  $w = [int]($img.Width * $scale); $h = [int]($img.Height * $scale)
  $g.DrawImage($img, [int](($canvas - $w) / 2), [int](($canvas - $h) / 2), $w, $h)
}

$bg = [Drawing.Color]::FromArgb(255, 0x0B, 0x2E, 0x3A)
$fg = [Drawing.Color]::FromArgb(255, 0xE6, 0xF7, 0xF5)
$chipFg = Set-Tint $chip $fg
$chipMono = Set-Tint $chip ([Drawing.Color]::White)

$sizes = @{ 'mdpi' = 48; 'hdpi' = 72; 'xhdpi' = 96; 'xxhdpi' = 144; 'xxxhdpi' = 192 }
foreach ($d in $sizes.Keys) {
  $s = $sizes[$d]; $fgSize = [int]($s * 108 / 48)
  $dir = "$Res\mipmap-$d"; New-Item -ItemType Directory -Force $dir | Out-Null

  foreach ($pair in @(@('ic_launcher_foreground', $chipFg), @('ic_launcher_monochrome', $chipMono))) {
    $bmp = New-Object Drawing.Bitmap $fgSize, $fgSize, ([Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [Drawing.Graphics]::FromImage($bmp)
    $g.InterpolationMode = 'HighQualityBicubic'; $g.SmoothingMode = 'HighQuality'
    Draw-Centered $g $pair[1] $fgSize 0.50
    $g.Dispose(); $bmp.Save("$dir\$($pair[0]).png", [Drawing.Imaging.ImageFormat]::Png); $bmp.Dispose()
  }

  # Legacy icon (pre Android 8): rounded square with chip.
  $bmp = New-Object Drawing.Bitmap $s, $s, ([Drawing.Imaging.PixelFormat]::Format32bppArgb)
  $g = [Drawing.Graphics]::FromImage($bmp)
  $g.InterpolationMode = 'HighQualityBicubic'; $g.SmoothingMode = 'HighQuality'
  $path = New-Object Drawing.Drawing2D.GraphicsPath
  $r = [int]($s * 0.22)
  $path.AddArc(0, 0, $r * 2, $r * 2, 180, 90); $path.AddArc($s - $r * 2 - 1, 0, $r * 2, $r * 2, 270, 90)
  $path.AddArc($s - $r * 2 - 1, $s - $r * 2 - 1, $r * 2, $r * 2, 0, 90); $path.AddArc(0, $s - $r * 2 - 1, $r * 2, $r * 2, 90, 90)
  $path.CloseFigure()
  $g.FillPath((New-Object Drawing.SolidBrush $bg), $path)
  Draw-Centered $g $chipFg $s 0.66
  $g.Dispose(); $bmp.Save("$dir\ic_launcher.png", [Drawing.Imaging.ImageFormat]::Png); $bmp.Dispose()
}

New-Item -ItemType Directory -Force "$Res\mipmap-anydpi-v26", "$Res\values" | Out-Null
@'
<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/ic_launcher_background"/>
    <foreground android:drawable="@mipmap/ic_launcher_foreground"/>
    <monochrome android:drawable="@mipmap/ic_launcher_monochrome"/>
</adaptive-icon>
'@ | Set-Content "$Res\mipmap-anydpi-v26\ic_launcher.xml" -Encoding UTF8
@'
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <color name="ic_launcher_background">#0B2E3A</color>
</resources>
'@ | Set-Content "$Res\values\colors.xml" -Encoding UTF8

"chip $($chipRect.Width)x$($chipRect.Height) full $($fullRect.Width)x$($fullRect.Height)"
