@echo off
chcp 65001 >nul
cd /d "%~dp0"
title Tela Studio
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Install-And-Start.ps1" /noupdate %*
if errorlevel 1 (
    echo.
    pause
)
