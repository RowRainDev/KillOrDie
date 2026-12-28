@echo off
rem Canli yenileme: bu pencere acikken .rpp dosyasini kaydet, oyun kapanmadan yeni kod gelir.
setlocal
set AD=%1
if "%AD%"=="" set AD=odalar
set MOTOR=D:\projeler\Hell2025\Hell2025\Hell2025\rpp
if exist "%MOTOR%\motor.h" copy /y "%MOTOR%\motor.h" "%~dp0" >nul
if not exist "%~dp0live" mkdir "%~dp0live"
cd /d "%~dp0live"
del /q "%AD%.dll" 2>nul
if exist "%AD%.dll" (
    echo Oyun bu kodu kullaniyor. Once oyunu kapat, sonra bunu yeniden ac.
    pause
    exit /b 1
)
echo Hazir yazisini gorunce oyunu ac. Durdurmak icin Ctrl+C.
rainpack build --dll --live "%~dp0%AD%.rpp"
pause
