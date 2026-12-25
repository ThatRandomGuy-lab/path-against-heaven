@echo off
setlocal
where py >nul 2>nul
if not errorlevel 1 (
    py -3 "%~dp0ai_team.py" review %*
) else (
    python "%~dp0ai_team.py" review %*
)
exit /b %ERRORLEVEL%
