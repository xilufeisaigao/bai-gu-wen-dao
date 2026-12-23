@echo off
setlocal
cd /d "%~dp0"
if exist "runtime\Godot_v4.4.1-stable_win64.exe" (
  start "" "runtime\Godot_v4.4.1-stable_win64.exe" --path "%CD%\MountainDuel"
  exit /b
)
where godot.exe >nul 2>&1
if not errorlevel 1 (
  start "" godot.exe --path "%CD%\MountainDuel"
  exit /b
)
echo Open MountainDuel/project.godot with Godot 4.4.1 and press F5.
pause
