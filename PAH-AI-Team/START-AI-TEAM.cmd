@echo off
setlocal
where py >nul 2>nul
if not errorlevel 1 (
    py -3 "%~dp0ai_team.py" run %*
) else (
    python "%~dp0ai_team.py" run %*
)
set "RESULT=%ERRORLEVEL%"
if not "%RESULT%"=="0" echo AI team stopped with exit code %RESULT%.
exit /b %RESULT%
