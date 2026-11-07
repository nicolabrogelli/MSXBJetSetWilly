@echo off
taskkill /IM openmsx.exe /F >nul 2>&1
start "" "C:\Users\nicol\Documents\BACKUP\DOC - RETROCOMPUTER\COMPUTER\MSX\EMULATORI\OPENMSX 22.0\openmsx.exe" -machine Sony_HB-75P -cart "%~dp0..\WILLY.ROM" -romtype ASCII8
