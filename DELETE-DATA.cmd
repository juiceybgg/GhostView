@echo off
rem Deletes what GhostView saved: your kept ghosts and its settings. The game's own ghosts are not touched.
set "GV=%LOCALAPPDATA%\VHOLUME\Saved\GhostView"
set "SV=%LOCALAPPDATA%\VHOLUME\Saved\SaveGames\GhostViewSettings.sav"
echo This deletes:
echo   %GV%   (your kept ghosts)
echo   %SV%   (GhostView settings)
echo The game's own ghosts, times and leaderboards are not touched.
echo.
choice /M "Delete them"
if errorlevel 2 goto :eof
if exist "%GV%" rmdir /S /Q "%GV%"
if exist "%SV%" del /Q "%SV%"
echo Done.
pause
