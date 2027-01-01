@echo off
rem hn-commander: show the installed version (PowerShell / cmd). Git Bash uses the file without .cmd
setlocal
if "%~1"=="--version" goto version
if "%~1"=="-v" goto version
if "%~1"=="" goto usage
if "%~1"=="--help" goto usage
if "%~1"=="-h" goto usage
>&2 echo hn-commander: unknown option: "%~1"
>&2 echo usage: hn-commander --version
exit /b 1
:version
set "HN_VER="
set /p HN_VER=<"%~dp0..\VERSION"
if not defined HN_VER exit /b 1
echo hn-commander %HN_VER%
exit /b 0
:usage
echo usage: hn-commander --version
exit /b 0
