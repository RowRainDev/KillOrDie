@echo off
rem Oyunun R++ kodunu derler. Once oyunu kapat.
setlocal
set AD=%1
if "%AD%"=="" set AD=odalar
set MOTOR=D:\projeler\Hell2025\Hell2025\Hell2025\rpp
if exist "%MOTOR%\motor.h" copy /y "%MOTOR%\motor.h" "%~dp0" >nul
cd /d "%~dp0"
rainpack build --dll "%AD%.rpp"
if not "%2"=="sessiz" pause
