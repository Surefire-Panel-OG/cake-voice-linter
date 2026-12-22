@echo off
rem CAKE Voice Linter: check a Word document, Markdown file or text file on Windows.
rem
rem Drag your draft onto this file, or double-click this file and pick the draft.
rem It needs Vale and nothing else. No admin rights, no network, and no temporary copy of the draft.
rem The work happens in check-draft.ps1, in this same folder.

setlocal EnableDelayedExpansion
rem When a file is dropped here, Windows does not quote a name such as R&D.docx, and the part after
rem the "and" sign would be lost. So the PowerShell script reads the whole command line itself.
set "CAKE_CMDLINE=!cmdcmdline!"
set "CAKE_DROPPED="
if /i not "!CAKE_CMDLINE:check-draft.cmd=!"=="!CAKE_CMDLINE!" set "CAKE_DROPPED=1"
setlocal DisableDelayedExpansion

powershell.exe -NoProfile -STA -ExecutionPolicy Bypass -File "%~dp0check-draft.ps1" %*
set "CAKE_RESULT=%ERRORLEVEL%"

rem 0, 2 and 3 come from the script, which has already said what happened. Anything else means Windows
rem stopped the script before it could speak, so say so here and keep the window open.
if "%CAKE_RESULT%"=="0" goto done
if "%CAKE_RESULT%"=="2" goto done
if "%CAKE_RESULT%"=="3" goto done
echo.
echo The checker could not run, so nothing was checked. Your company may block PowerShell scripts.
echo Show this window to your IT team, or use the steps for a text file in ROLLOUT.md.
if defined CAKE_DROPPED pause
:done
if defined CAKE_DROPPED exit %CAKE_RESULT%
exit /b %CAKE_RESULT%
