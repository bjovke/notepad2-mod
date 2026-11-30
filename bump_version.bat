@ECHO OFF
SETLOCAL

IF /I "%~1" == "major" GOTO RUN
IF /I "%~1" == "minor" GOTO RUN
IF /I "%~1" == "patch" GOTO RUN

ECHO Usage: %~nx0 [major^|minor^|patch]
ECHO.
ECHO Major bump resets minor and patch/build to 0.
ECHO Minor bump resets patch/build to 0.
ENDLOCAL
EXIT /B 1

:RUN
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0bump_version.ps1" -Kind "%~1"
ENDLOCAL
EXIT /B %ERRORLEVEL%
