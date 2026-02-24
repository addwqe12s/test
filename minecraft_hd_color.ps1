# Minecraft ASCII Console Renderer - HD COLOR VERSION
# High resolution, enhanced colors, no gaps

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$ErrorActionPreference = "SilentlyContinue"

Add-Type @"
using System;
using System.Drawing;
using System.Runtime.InteropServices;
using System.Drawing.Imaging;
using System.Text;

public class ScreenCapture {
    [DllImport("user32.dll")]
    public static extern IntPtr FindWindow(string lpClassName, string lpWindowName);
    
    [DllImport("user32.dll")]
    public static extern bool GetWindowRect(IntPtr hWnd, out RECT lpRect);
    
    [DllImport("user32.dll")]
    public static extern bool PrintWindow(IntPtr hWnd, IntPtr hdcBlt, int nFlags);
    
    public struct RECT {
        public int Left;
        public int Top;
        public int Right;
        public int Bottom;
    }
    
    public static Bitmap CaptureWindow(IntPtr handle) {
        try {
            RECT rect;
            GetWindowRect(handle, out rect);
            int width = rect.Right - rect.Left;
            int height = rect.Bottom - rect.Top;
            
            if (width <= 0 || height <= 0) return null;
            
            Bitmap bmp = new Bitmap(width, height, PixelFormat.Format32bppArgb);
            using (Graphics graphics = Graphics.FromImage(bmp)) {
                IntPtr hdc = graphics.GetHdc();
                PrintWindow(handle, hdc, 0);
                graphics.ReleaseHdc(hdc);
            }
            return bmp;
        }
        catch {
            return null;
        }
    }
}
"@ -ReferencedAssemblies System.Drawing -ErrorAction SilentlyContinue

# HD Settings - INCREASED RESOLUTION
$consoleWidth = 150  # Higher resolution width
$consoleHeight = 40  # Higher resolution height
# Using safe ASCII characters that work in PowerShell
$asciiChars = "@%#*+=:-. "
$asciiChars = $asciiChars.ToCharArray()
[array]::Reverse($asciiChars)
$fps = 20
$frameDelay = 1000 / $fps

# Color enhancement settings
$brightnessBoost = 1.3    # Increase brightness (1.0 = normal)
$saturationBoost = 1.5    # Increase saturation (1.0 = normal)
$contrastBoost = 1.2      # Increase contrast (1.0 = normal)

# Set console size for HD
try {
    $host.UI.RawUI.BufferSize = New-Object System.Management.Automation.Host.Size(160, 50)
    $host.UI.RawUI.WindowSize = New-Object System.Management.Automation.Host.Size(155, 45)
}
catch {
    # Continue with current size
}

$host.UI.RawUI.BackgroundColor = "Black"
Clear-Host
[Console]::CursorVisible = $false

# Create ESC character
$ESC = [char]27

Write-Host "============================================" -ForegroundColor Green
Write-Host "  MINECRAFT ASCII HD COLOR RENDERER" -ForegroundColor Green
Write-Host "============================================" -ForegroundColor Green
Write-Host "Resolution: $consoleWidth x $consoleHeight @ $fps FPS" -ForegroundColor Yellow
Write-Host "Enhanced colors: Brightness ${brightnessBoost}x, Saturation ${saturationBoost}x" -ForegroundColor Yellow
Write-Host ""

# Find Minecraft window - LOOKING FOR JAVAW.EXE
$minecraftWindow = $null

Write-Host "Looking for Minecraft (javaw.exe)..." -ForegroundColor Cyan

# First try to find javaw.exe process with a window
$processes = Get-Process -ErrorAction SilentlyContinue | Where-Object {$_.ProcessName -eq "javaw" -and $_.MainWindowHandle -ne [IntPtr]::Zero}
if ($processes) {
    # If multiple javaw processes, try to find the one with Minecraft
    foreach ($proc in $processes) {
        if ($proc.MainWindowTitle -like "*Minecraft*") {
            $minecraftWindow = $proc.MainWindowHandle
            Write-Host "Found Minecraft: $($proc.MainWindowTitle)" -ForegroundColor Green
            break
        }
    }
    # If no Minecraft title found, use the first javaw with a window
    if (-not $minecraftWindow -or $minecraftWindow -eq [IntPtr]::Zero) {
        $minecraftWindow = $processes[0].MainWindowHandle
        Write-Host "Found Java window: $($processes[0].MainWindowTitle)" -ForegroundColor Green
    }
}

# Also try looking for regular Minecraft window
if (-not $minecraftWindow -or $minecraftWindow -eq [IntPtr]::Zero) {
    $processes = Get-Process -ErrorAction SilentlyContinue | Where-Object {$_.MainWindowTitle -like "*Minecraft*"}
    if ($processes) {
        $minecraftWindow = $processes[0].MainWindowHandle
        Write-Host "Found: $($processes[0].MainWindowTitle)" -ForegroundColor Green
    }
}

# Try by window class if not found
if (-not $minecraftWindow -or $minecraftWindow -eq [IntPtr]::Zero) {
    Write-Host "Trying window classes..." -ForegroundColor Yellow
    $minecraftWindow = [ScreenCapture]::FindWindow("LWJGL", $null)
    if ($minecraftWindow -eq [IntPtr]::Zero) {
        $minecraftWindow = [ScreenCapture]::FindWindow("GLFW30", $null)
    }
    if ($minecraftWindow -ne [IntPtr]::Zero) {
        Write-Host "Found by window class" -ForegroundColor Green
    }
}

if ($minecraftWindow -eq [IntPtr]::Zero -or -not $minecraftWindow) {
    Write-Host ""
    Write-Host "Minecraft window not found!" -ForegroundColor Red
    Write-Host "Make sure Minecraft is running (javaw.exe process)" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Active Java processes:" -ForegroundColor Cyan
    Get-Process -ErrorAction SilentlyContinue | Where-Object {$_.ProcessName -eq "javaw"} | ForEach-Object {
        Write-Host "  - $($_.ProcessName) PID:$($_.Id) Window:$($_.MainWindowTitle)" -ForegroundColor Gray
    }
    Read-Host "Press Enter to exit"
    exit
}

Write-Host "Starting HD render..." -ForegroundColor Green
Write-Host "Press Ctrl+C to stop" -ForegroundColor Yellow
Start-Sleep -Seconds 1

# Enhanced color adjustment function
function Enhance-Color {
    param($r, $g, $b)
    
    # Apply brightness
    $r = [Math]::Min(255, [int]($r * $brightnessBoost))
    $g = [Math]::Min(255, [int]($g * $brightnessBoost))
    $b = [Math]::Min(255, [int]($b * $brightnessBoost))
    
    # Apply saturation
    $gray = ($r + $g + $b) / 3
    $r = [Math]::Min(255, [Math]::Max(0, [int]($gray + ($r - $gray) * $saturationBoost)))
    $g = [Math]::Min(255, [Math]::Max(0, [int]($gray + ($g - $gray) * $saturationBoost)))
    $b = [Math]::Min(255, [Math]::Max(0, [int]($gray + ($b - $gray) * $saturationBoost)))
    
    # Apply contrast
    $r = [Math]::Min(255, [Math]::Max(0, [int](($r - 128) * $contrastBoost + 128)))
    $g = [Math]::Min(255, [Math]::Max(0, [int](($g - 128) * $contrastBoost + 128)))
    $b = [Math]::Min(255, [Math]::Max(0, [int](($b - 128) * $contrastBoost + 128)))
    
    return @($r, $g, $b)
}

# HD Color ASCII conversion
function ConvertTo-HDColorASCII {
    param($bitmap)
    
    if ($null -eq $bitmap) { return "" }
    
    try {
        # High quality resize
        $resized = New-Object System.Drawing.Bitmap($consoleWidth, $consoleHeight)
        $graphics = [System.Drawing.Graphics]::FromImage($resized)
        $graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
        $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
        $graphics.DrawImage($bitmap, 0, 0, $consoleWidth, $consoleHeight)
        $graphics.Dispose()
        
        $sb = New-Object System.Text.StringBuilder(($consoleWidth + 100) * $consoleHeight)
        
        # Home cursor
        $homeSeq = $ESC + "[H"
        [void]$sb.Append($homeSeq)
        
        # Cache for color optimization
        $lastR = -1
        $lastG = -1
        $lastB = -1
        
        for ($y = 0; $y -lt $consoleHeight; $y++) {
            for ($x = 0; $x -lt $consoleWidth; $x++) {
                $pixel = $resized.GetPixel($x, $y)
                
                # Enhance colors
                $enhanced = Enhance-Color -r $pixel.R -g $pixel.G -b $pixel.B
                $r = $enhanced[0]
                $g = $enhanced[1]
                $b = $enhanced[2]
                
                # Calculate brightness for character selection
                $brightness = [int](($r * 0.299 + $g * 0.587 + $b * 0.114))
                
                # Select character based on brightness
                $charIndex = [int]($brightness * ($asciiChars.Length - 1) / 255)
                $charIndex = [Math]::Max(0, [Math]::Min($asciiChars.Length - 1, $charIndex))
                $char = $asciiChars[$charIndex]
                
                # Output with color only if changed
                if ($r -ne $lastR -or $g -ne $lastG -or $b -ne $lastB) {
                    $colorSeq = $ESC + "[38;2;" + $r + ";" + $g + ";" + $b + "m"
                    [void]$sb.Append($colorSeq)
                    $lastR = $r
                    $lastG = $g
                    $lastB = $b
                }
                [void]$sb.Append($char)
            }
            $resetSeq = $ESC + "[0m`n"
            [void]$sb.Append($resetSeq)
            $lastR = -1
        }
        
        $resized.Dispose()
        return $sb.ToString()
    }
    catch {
        return ""
    }
}

# Main HD render loop
Clear-Host
$frameCount = 0
$fpsTimer = [System.Diagnostics.Stopwatch]::StartNew()

while ($true) {
    try {
        $startTime = [System.Diagnostics.Stopwatch]::StartNew()
        
        # Capture window
        $screenshot = [ScreenCapture]::CaptureWindow($minecraftWindow)
        
        if ($screenshot) {
            # Convert to HD Color ASCII
            $ascii = ConvertTo-HDColorASCII -bitmap $screenshot
            
            if ($ascii -ne "") {
                # Direct output for speed
                [Console]::Write($ascii)
                
                # FPS counter
                $frameCount++
                if ($fpsTimer.ElapsedMilliseconds -gt 1000) {
                    $currentFPS = [int]($frameCount * 1000 / $fpsTimer.ElapsedMilliseconds)
                    $title = "Minecraft HD ASCII - FPS: " + $currentFPS + " | " + $consoleWidth + "x" + $consoleHeight
                    [Console]::Title = $title
                    $frameCount = 0
                    $fpsTimer.Restart()
                }
            }
            
            $screenshot.Dispose()
        }
        
        # Frame timing
        $elapsed = $startTime.ElapsedMilliseconds
        if ($elapsed -lt $frameDelay) {
            [System.Threading.Thread]::Sleep([int]($frameDelay - $elapsed))
        }
    }
    catch {
        # Continue on error
    }
}