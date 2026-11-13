@echo off
REM Avatara live launcher for the RTX 50-series port (Python 3.11 .venv, TensorRT 10).
REM Usage: avatara_camera.bat <path-to-portrait> [--paste_back]
REM   --paste_back  show the whole painting instead of the 512x512 face crop
REM Keys (render window focused): Q quit, S stitching, Z relative motion, X animation region,
REM   C crop driving video, K/L source scale, N/M driver scale.
setlocal
cd /d "%~dp0"
if "%~1"=="" (echo Usage: avatara_camera.bat ^<portrait image^> [--paste_back] & exit /b 1)
for /d %%D in ("%LOCALAPPDATA%\Microsoft\WinGet\Packages\Gyan.FFmpeg_*") do for /d %%B in ("%%D\*") do if exist "%%B\bin\ffmpeg.exe" set "PATH=%%B\bin;%PATH%"
".venv\Scripts\python.exe" run.py --cfg configs/trt_infer.yaml --realtime --dri_video 0 --src_image "%~1" %2
endlocal
