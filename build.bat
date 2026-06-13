@echo off
echo ============================================
echo   RI Personal Gear Box - PBO Build Script
echo ============================================

set "SOURCE_DIR=%~dp0source\RI_PersonalGearBox"
set "OUTPUT_DIR=%~dp0addons"
set "PBO_NAME=RI_PersonalGearBox"
set "PBO_PATH=%OUTPUT_DIR%\%PBO_NAME%.pbo"
set "PBO_PREFIX=RI_PersonalGearBox"

if not exist "%OUTPUT_DIR%" mkdir "%OUTPUT_DIR%"
if exist "%PBO_PATH%" del /f /q "%PBO_PATH%"

where /q makepbo 2>nul
if %ERRORLEVEL% equ 0 (
    echo [INFO] Using MakePbo...
    makepbo -P "%SOURCE_DIR%" "%PBO_PATH%"
    if not errorlevel 1 goto :done
    echo [WARN] MakePbo failed, trying next tool...
)

set "FILEBANK=C:\Program Files (x86)\Steam\steamapps\common\Arma 3 Tools\FileBank\FileBank.exe"
if exist "%FILEBANK%" (
    echo [INFO] Using FileBank...
    "%FILEBANK%" -property prefix=%PBO_PREFIX% -dst "%OUTPUT_DIR%" "%SOURCE_DIR%"
    if not errorlevel 1 goto :done
    echo [WARN] FileBank failed, trying next tool...
)

where /q PBOProject 2>nul
if %ERRORLEVEL% equ 0 (
    echo [INFO] Using PBOProject...
    PBOProject -P "%SOURCE_DIR%" "+Output=%OUTPUT_DIR%"
    if not errorlevel 1 goto :done
    echo [WARN] PBOProject failed, trying next tool...
)

where /q cpbo 2>nul
if %ERRORLEVEL% equ 0 (
    echo [INFO] Using cpbo...
    cpbo -y -p "%SOURCE_DIR%" "%PBO_PATH%"
    if not errorlevel 1 goto :done
    echo [WARN] cpbo failed, trying next tool...
)

set "ADDON_BUILDER=C:\Program Files (x86)\Steam\steamapps\common\Arma 3 Tools\AddonBuilder\AddonBuilder.exe"
if exist "%ADDON_BUILDER%" (
    echo [INFO] Using Addon Builder...
    "%ADDON_BUILDER%" "%SOURCE_DIR%" "%OUTPUT_DIR%" -packonly
    if not errorlevel 1 goto :done
    echo [WARN] Addon Builder failed.
)

echo [ERROR] No PBO build tool found.
echo Install one of: MakePbo, PBOProject, FileBank, cpbo, or Arma 3 Tools Addon Builder.
pause
exit /b 1

:done
if %ERRORLEVEL% equ 0 (
    echo.
    echo [OK] PBO built: %OUTPUT_DIR%\%PBO_NAME%.pbo
) else (
    echo.
    echo [ERROR] PBO build failed.
)
echo.
pause
