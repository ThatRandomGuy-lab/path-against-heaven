@echo off
setlocal
where py >nul 2>nul
if not errorlevel 1 (
    py -3 "%~dp0ai_team.py" check
) else (
    python "%~dp0ai_team.py" check
)
exit /b %ERRORLEVEL%
