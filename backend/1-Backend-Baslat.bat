@echo off
title WebSharp Backend (http://localhost:5000)
cd /d "%~dp0WebSharp"
where dotnet >nul 2>nul
if errorlevel 1 (
  echo .NET 8 SDK bulunamadi. KURULUM.txt dosyasindaki 1. bolume bak.
  pause
  exit /b 1
)
echo Backend baslatiliyor... Bu pencereyi KAPATMA.
echo Swagger: http://localhost:5000/swagger
echo.
dotnet run --project src\WebSharp.Api --launch-profile http
pause
