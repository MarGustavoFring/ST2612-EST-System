@echo off
REM ============================================================================
REM  RunMe-Elevated.cmd  --  double-click this INSIDE the exam VM.
REM
REM  It self-elevates (you click "Yes" on the UAC prompt once), then runs the
REM  full enumeration collector with administrator rights and writes the report
REM  to C:\SMW-ENUM.txt, which the host then copies out automatically.
REM
REM  This exists because vmrun cannot obtain an elevated token on its own.
REM  One click from you = 100% of the data, with zero configuration change to
REM  the VM (nothing is installed, no security setting is touched).
REM ============================================================================

net session >nul 2>&1
if %errorlevel%==0 goto :elevated

echo.
echo   Requesting administrator rights...
echo   Click YES on the prompt that appears.
echo.
powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
exit /b

:elevated
echo.
echo  ============================================================
echo   Running with administrator rights. Collecting...
echo   This takes roughly 30-60 seconds. Leave this window open.
echo  ============================================================
echo.

set SCRIPT=%~dp0Collect-SMW.ps1
if not exist "%SCRIPT%" set SCRIPT=C:\Windows\Temp\Collect-SMW.ps1
if not exist "%SCRIPT%" (
  echo  ERROR: Collect-SMW.ps1 not found next to this file or in C:\Windows\Temp
  pause
  exit /b 1
)

powershell -NoProfile -ExecutionPolicy Bypass -File "%SCRIPT%" -OutFile "C:\SMW-ENUM.txt" %*

echo.
if exist "C:\SMW-ENUM.txt" (
  echo  DONE.  Report written to C:\SMW-ENUM.txt
  echo  You can close this window - the host will collect it.
) else (
  echo  WARNING: C:\SMW-ENUM.txt was not created. Tell Claude.
)
echo.
pause
