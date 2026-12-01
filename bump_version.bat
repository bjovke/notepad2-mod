@ECHO OFF
SETLOCAL

IF "%~1" == "" (
  SET "VERSION_KIND=patch"
  GOTO RUN
)
IF /I "%~1" == "major" (
  SET "VERSION_KIND=major"
  GOTO RUN
)
IF /I "%~1" == "minor" (
  SET "VERSION_KIND=minor"
  GOTO RUN
)
IF /I "%~1" == "patch" (
  SET "VERSION_KIND=patch"
  GOTO RUN
)

ECHO Usage: %~nx0 [major^|minor^|patch]
ECHO.
ECHO Major bump resets minor and patch to 0.
ECHO Minor bump resets patch to 0.
ENDLOCAL
EXIT /B 1

:RUN
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0bump_version.ps1" -Kind "%VERSION_KIND%"
ENDLOCAL
EXIT /B %ERRORLEVEL%
