@echo off
setlocal
title GTassembly
cd /d "%~dp0"
if not defined MSYS2 set "MSYS2=C:\msys64\ucrt64\bin"
set "PATH=%~dp0librally;%MSYS2%;%PATH%"
for %%F in (GTassembly.exe Graphic-Cache\items.dat Https\server.crt Https\server.key) do if not exist "%%F" (
    echo %%F tidak ada.
    pause
    exit /b 1
)
where /q libstdc++-6.dll
if errorlevel 1 (
    echo DLL MSYS2 tidak ditemukan di %MSYS2%.
    pause
    exit /b 1
)
"%~dp0GTassembly.exe"
set "KODE=%ERRORLEVEL%"
if "%KODE%"=="0" exit /b 0
echo Server berhenti dengan kode %KODE%.
pause
exit /b %KODE%
