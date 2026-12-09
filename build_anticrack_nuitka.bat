@echo off
setlocal EnableDelayedExpansion
cd /d "%~dp0"
title Question PPT Maker - ANTI-CRACK Nuitka Build (C-Compiled EXE)
echo ====================================================================
echo   Question PPT Maker - ANTI-CRACK NATIVE C BUILD  (Nuitka)
echo   Python source -> Native x86-64 Machine Code (ZERO .pyc bytecode!)
echo   Auto-selects MinGW64 (Py 3.10-3.12) or MSVC / Zig (Py 3.13+).
echo ====================================================================
echo.

rem ---- Prefer Python 3.12 if installed, else default Python 3
set "PY="
where py >nul 2>nul
if not errorlevel 1 (
  py -3.12 --version >nul 2>nul && set "PY=py -3.12"
  if not defined PY set "PY=py -3"
)
if not defined PY (
  where python >nul 2>nul && set "PY=python"
)
if not defined PY (
  echo [ERROR] Python install nahi hai!
  echo         https://www.python.org/downloads/ se Python 3.12 ya 3.13 install karo
  echo         ^(installer me "Add python.exe to PATH" tick zaroor karo^).
  goto :fail
)
echo System Python:
%PY% --version
if errorlevel 1 goto :fail

if not exist venv\Scripts\python.exe (
  echo.
  echo [1/4] Virtual environment ban raha hai...
  %PY% -m venv venv
  if errorlevel 1 goto :fail
)
call venv\Scripts\activate.bat
if errorlevel 1 goto :fail

echo.
echo [2/4] Libraries + Nuitka check/install ho rahe hain...
python -m pip install --upgrade pip >nul
python -m pip install -r requirements.txt nuitka ordered-set zstandard
if errorlevel 1 goto :fail

rem ---- Pick compatible C compiler for the active venv Python version
for /f %%V in ('python -c "import sys; print(sys.version_info.minor)"') do set "PYMIN=%%V"
for /f %%M in ('python -c "import sys; print(sys.version_info.major)"') do set "PYMAJ=%%M"
echo Venv Python: !PYMAJ!.!PYMIN!

set "CC_FLAG=--mingw64"
if !PYMAJ! GEQ 3 if !PYMIN! GEQ 13 (
  rem Nuitka does NOT allow --mingw64 on Python 3.13+!
  set "HAS_MSVC=0"
  if exist "%ProgramFiles(x86)%\Microsoft Visual Studio\Installer\vswhere.exe" (
    for /f "usebackq delims=" %%I in (`"%ProgramFiles(x86)%\Microsoft Visual Studio\Installer\vswhere.exe" -latest -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath`) do (
      if not "%%I"=="" set "HAS_MSVC=1"
    )
  )
  if "!HAS_MSVC!"=="1" (
    echo [Compiler] Visual Studio MSVC mila -> --msvc=latest use ho raha hai.
    set "CC_FLAG=--msvc=latest"
  ) else (
    echo [Compiler] Python 3.!PYMIN! detected ^(--mingw64 supported nahi^).
    echo            Lightweight Zig C compiler ^(--zig^) use ho raha hai ^(no Visual Studio needed!^)...
    set "CC_FLAG=--zig"
  )
)

echo.
echo [3/4] Native C machine-code EXE compile ho rahi hai (wait karo, ~5-10 min)...
set "ROOT=%~dp0"
if "!ROOT:~-1!"=="\" set "ROOT=!ROOT:~0,-1!"
if exist "!ROOT!\dist_nuitka\NCERT_PPT_Maker.exe" del /f /q "!ROOT!\dist_nuitka\NCERT_PPT_Maker.exe"

python -m nuitka ^
  --onefile ^
  --standalone ^
  !CC_FLAG! ^
  --assume-yes-for-downloads ^
  --windows-console-mode=disable ^
  --enable-plugin=tk-inter ^
  --follow-import-to=core ^
  --include-data-dir="!ROOT!\fonts=fonts" ^
  --include-data-dir="!ROOT!\templates=templates" ^
  --include-package-data=pptx ^
  --include-package-data=certifi ^
  --include-package=google.genai ^
  --include-package=lxml ^
  --include-package=httpx ^
  --include-package=httpcore ^
  --include-package=anyio ^
  --output-dir="!ROOT!\dist_nuitka" ^
  --output-filename=NCERT_PPT_Maker.exe ^
  "!ROOT!\app.py"
if errorlevel 1 (
  echo.
  echo ====================================================================
  echo [TIP] Agar Python 3.!PYMIN! par Nuitka fail ho:
  echo   1^) Sabse aasaan fast build:  build.bat  double-click karo ^(~1 min^)
  echo   2^) Nuitka C-build ke liye:   Python 3.12 install karo, "venv" folder
  echo      delete karo, aur build_anticrack_nuitka.bat dubara chalao.
  echo ====================================================================
  goto :fail
)
if not exist "!ROOT!\dist_nuitka\NCERT_PPT_Maker.exe" goto :fail

echo.
echo [4/4] Bani hui anti-crack EXE ka health-check...
if exist "%TEMP%\ncert_selftest.txt" del "%TEMP%\ncert_selftest.txt"
start /wait "" "!ROOT!\dist_nuitka\NCERT_PPT_Maker.exe" --selftest
if not exist "%TEMP%\ncert_selftest.txt" (
  echo [ERROR] Health-check output nahi mila. Windows Defender exclusion check karo.
  goto :fail
)
type "%TEMP%\ncert_selftest.txt"
findstr /C:"SELFTEST PASSED" "%TEMP%\ncert_selftest.txt" >nul
if errorlevel 1 goto :fail

copy /y "!ROOT!\dist_nuitka\NCERT_PPT_Maker.exe" "!ROOT!\NCERT_PPT_Maker.exe" >nul
echo.
echo ====================================================================
echo   TAYYAR!  Anti-Crack C-Compiled EXE:  !ROOT!\NCERT_PPT_Maker.exe
echo   Sirf NCERT_PPT_Maker.exe share karo! (source/password_helper mat do)
echo   Password control: aapki GitHub GurjarBoy.txt file se live!
echo ====================================================================
pause
exit /b 0

:fail
echo.
echo [BUILD FAIL] Upar ka error padho. Screenshot bhejoge to fix kar dunga.
pause
exit /b 1
