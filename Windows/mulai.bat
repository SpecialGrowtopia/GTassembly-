@echo off
setlocal
title GTassembly
cd /d "%~dp0"
if not defined MSYS2 set "MSYS2=C:\msys64\ucrt64\bin"
set "PATH=%~dp0librally\mysql;%MSYS2%;%PATH%"
if not exist GTassembly.exe (
    echo GTassembly.exe is missing. Run make first.
    pause
    exit /b 1
)
where /q libssl-4-x64.dll
if errorlevel 1 (
    echo libssl-4-x64.dll is missing. Install the MSYS2 openssl package.
    pause
    exit /b 1
)
"%~dp0GTassembly.exe"
if not "%ERRORLEVEL%"=="0" pause
