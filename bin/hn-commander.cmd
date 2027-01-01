@echo off
rem hn-commander: show the installed version, update to the latest one (PowerShell / cmd). Git Bash uses the file without .cmd
setlocal
if "%~1"=="--version" goto version
if "%~1"=="-v" goto version
if "%~1"=="--update" goto update
if "%~1"=="" goto usage
if "%~1"=="--help" goto usage
if "%~1"=="-h" goto usage
>&2 echo hn-commander: unknown option: "%~1"
>&2 echo usage: hn-commander --version ^| --update
exit /b 1
:version
set "HN_VER="
set /p HN_VER=<"%~dp0..\VERSION"
if not defined HN_VER exit /b 1
echo hn-commander %HN_VER%
exit /b 0
:update
for %%I in ("%~dp0..") do set "HN_HOME=%%~fI"
rem The installer deletes and replaces HN_HOME, so go on only if it is an installed copy
if not exist "%HN_HOME%\harness\bin\hn.sh" goto notinstalled
if exist "%HN_HOME%\.git" goto notinstalled
if not defined HN_BRANCH set "HN_BRANCH=main"
rem PowerShell 7 passes on its own module path, which Windows PowerShell must not use
set "PSModulePath="
rem Keep this on one line: the installer replaces this file while it runs, and cmd must not read it again
powershell -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Stop'; iex (irm https://raw.githubusercontent.com/pwdks/hn-commander/$env:HN_BRANCH/install.ps1)" && exit /b 0 || exit /b 1
:notinstalled
>&2 echo hn-commander: not an installed copy: "%HN_HOME%"
exit /b 1
:usage
echo usage: hn-commander --version ^| --update
exit /b 0
