@echo off
setlocal

set "SCRIPT_DIR=%~dp0"
for %%I in ("%SCRIPT_DIR%..") do set "REPO_DIR=%%~fI"

where pandoc >nul 2>&1
if errorlevel 1 (
    >&2 echo ERROR: pandoc is required but was not found on PATH.
    >&2 echo Run scripts\install-windows-dependencies.bat first.
    pause
    exit /b 1
)

where tectonic >nul 2>&1
if errorlevel 1 (
    >&2 echo ERROR: tectonic is required but was not found on PATH.
    >&2 echo Run scripts\install-windows-dependencies.bat first.
    pause
    exit /b 1
)

cd /d "%REPO_DIR%"
if errorlevel 1 (
    >&2 echo ERROR: Could not switch to the project directory: "%REPO_DIR%"
    pause
    exit /b 1
)
if not defined SOURCE_DATE_EPOCH set "SOURCE_DATE_EPOCH=0"
if not defined FORCE_SOURCE_DATE set "FORCE_SOURCE_DATE=1"

echo Building resume.pdf from resume.md...
set "BUILD_LOG=%TEMP%\resume-build-%RANDOM%-%RANDOM%.log"
pandoc --defaults pandoc.yaml >"%BUILD_LOG%" 2>&1
set "BUILD_EXIT_CODE=%ERRORLEVEL%"
findstr /v /c:"Fontconfig error: Cannot load default config file" "%BUILD_LOG%"
del "%BUILD_LOG%" >nul 2>&1
if not "%BUILD_EXIT_CODE%"=="0" (
    >&2 echo ERROR: PDF build failed with exit code %BUILD_EXIT_CODE%.
    pause
    exit /b %BUILD_EXIT_CODE%
)

echo Created "%REPO_DIR%\resume.pdf"
exit /b 0
