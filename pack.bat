@echo off

set SevenZCMD=7za64.exe
if "%PROCESSOR_ARCHITECTURE%"=="AMD64" goto Main
set SevenZCMD=7za32.exe


:Main

set tmpdir=__tmp__
set workdir=live_injection_7ed136ec_7a61_4b54_adc3_ae494d5106ea

if exist %tmpdir%\ rd /s /Q %tmpdir%

md %tmpdir%\%workdir%\distro

if "%~1"=="--live" (
    set "usb_path=%~2"
    set "host_dir=%~3"
    if "%~2"=="" set "usb_path=/sysroot"
    if "%~3"=="" set "host_dir=."
    echo live directory mode: sysroot at '%usb_path%' on Ventoy USB
    echo %usb_path%> %tmpdir%\%workdir%\sysroot_path
) else (
    set "host_dir=."
    echo packing sysroot ...
    internal\%SevenZCMD% a -ttar -so sysroot.tar sysroot | internal\%SevenZCMD% a -si %tmpdir%\%workdir%\sysroot.tar.gz >nul
)

cd %tmpdir%
copy /y ..\internal\hook.sh  %workdir%\  >nul
xcopy /s /e /y ..\internal\distro  %workdir%\distro\  >nul

echo packing archive ...
if "%~1"=="--live" (
    ..\internal\%SevenZCMD% a -ttar -so live_injection.tar %workdir% | ..\internal\%SevenZCMD% a -si ..\%host_dir%\.live_injection.tar.gz >nul
) else (
    ..\internal\%SevenZCMD% a -ttar -so live_injection.tar %workdir% | ..\internal\%SevenZCMD% a -si ..\%host_dir%\live_injection.tar.gz >nul
)
cd ..

if exist %tmpdir%\ rd /s /Q %tmpdir%

echo.
echo.
if "%~1"=="--live" (
    if exist %host_dir%\.live_injection.tar.gz (
        echo ========== SUCCESS ============
        echo Archive: %host_dir%\.live_injection.tar.gz
        echo ventoy.json: "archive": "%usb_path%/.live_injection.tar.gz"
    ) else (
        echo ========== FAILED ============
    )
) else (
    if exist %host_dir%\live_injection.tar.gz (
        echo ========== SUCCESS ============
    ) else (
        echo ========== FAILED ============
    )
)
echo.
echo.

pause
