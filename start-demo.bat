@echo off
REM Start local Hugo preview server with drafts enabled (-D).
REM Open the printed URL (default http://localhost:1313) in your browser.
cd /d "%~dp0"
echo Starting Hugo server with drafts enabled (press Ctrl+C to stop)...
hugo server -D --navigateToChanged --bind 127.0.0.1 --port 1313 --renderToMemory
pause
