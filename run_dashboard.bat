@echo off
setlocal
cd /d "%~dp0"

echo Running Digital Content ROI Analyzer...
set "RSCRIPT_CMD=Rscript"
where Rscript >nul 2>&1
if errorlevel 1 (
  set "RSCRIPT_CMD="
  for /f "delims=" %%D in ('dir /b /ad "C:\Program Files\R\R-*" 2^>nul') do (
    set "RSCRIPT_CMD=C:\Program Files\R\%%D\bin\Rscript.exe"
  )
)

if "%RSCRIPT_CMD%"=="" (
  echo.
  echo ERROR: Could not find Rscript in PATH or default install folder.
  echo Open RStudio and run: r/Digital_Content_ROI_Analyzer.R
  echo Then open: web/index.html
  pause
  exit /b 1
)

"%RSCRIPT_CMD%" "r\Digital_Content_ROI_Analyzer.R"
if errorlevel 1 (
  echo.
  echo ERROR: The R script failed. Please check package installation and script output.
  pause
  exit /b 1
)

echo.
echo Analysis complete. Opening dashboard...
start "" "%~dp0web\index.html"
exit /b 0
