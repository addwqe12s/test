@echo off
chcp 65001 >nul
title Minecraft ASCII HD COLOR
mode con: cols=160 lines=50
color

echo ╔══════════════════════════════════════════════╗
echo ║     MINECRAFT ASCII - HD COLOR VERSION      ║
echo ╚══════════════════════════════════════════════╝
echo.
echo Features:
echo - HD Resolution: 150x40 characters
echo - Enhanced colors (brighter, more saturated)
echo - Dense ASCII characters (no gaps)
echo - Optimized for Windows Terminal
echo.
echo Starting HD COLOR renderer...
echo.

REM Enable ANSI colors
reg add HKCU\Console /v VirtualTerminalLevel /t REG_DWORD /d 1 /f >nul 2>&1

REM Run HD Color PowerShell script
powershell.exe -ExecutionPolicy Bypass -NoProfile -Command "$host.UI.RawUI.BackgroundColor = 'Black'; Clear-Host; & '.\minecraft_hd_color.ps1'"

echo.
echo HD Render stopped.
pause