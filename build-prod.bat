@echo off
REM Build production static files into public/ (no drafts, minified assets).
cd /d "%~dp0"
echo Building production site into public\ ...
hugo --gc --minify
if %errorlevel%==0 (
    echo Build succeeded. Static output is in: %cd%\public
) else (
    echo Build failed with error code %errorlevel%.
)
pause
