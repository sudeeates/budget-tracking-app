@echo off
title Flutter - Akilli Harcama
cd /d "%~dp0flutter_application_1"
where flutter >nul 2>nul
if errorlevel 1 (
  echo Flutter bulunamadi. KURULUM.txt dosyasindaki 1. bolume bak.
  pause
  exit /b 1
)
echo Not: Once 1-Backend-Baslat.bat ile backend'i calistirmis olmalisin.
echo.
call flutter pub get
if errorlevel 1 (
  pause
  exit /b 1
)
call flutter run -d chrome
pause
