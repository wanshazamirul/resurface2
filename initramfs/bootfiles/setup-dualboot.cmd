@echo off
title Surface 2 Linux dual-boot setup
echo ====================================================
echo  Surface 2 Dual-Boot Setup (Windows RT side)
echo ====================================================
echo.
mountvol S: /s 2>nul
if exist "S:\install-log.txt" (
    echo --- S:\install-log.txt ---
    type "S:\install-log.txt"
    echo --- end log ---
)
if not exist "S:\EFI\Linux\bootloader.efi" (
    echo ERROR: Linux boot files NOT found on internal ESP.
    echo The Linux installer did not finish/install. Tell Shu!
    pause
    exit /b 1
)
if not exist "S:\boot.efi" (
    echo ERROR: S:\boot.efi missing - installer did not finish. Tell Shu!
    pause
    exit /b 1
)
echo Linux boot files found on internal ESP. Creating BCD entry...
for /f "tokens=2 delims={}" %%G in ('bcdedit /create /d "Linux (Arch)" /application firmware') do set GUID=%%G
if not defined GUID (
    echo ERROR: bcdedit failed to create the entry. Make sure you ran this as administrator.
    pause
    exit /b 1
)
echo GUID: %GUID%
bcdedit /set {%GUID%} path \EFI\Linux\bootloader.efi
bcdedit /set {%GUID%} device partition=S:
bcdedit /set {fwbootmgr} displayorder {%GUID%} /addlast
bcdedit /set {bootmgr} timeout 10
echo.
echo ====================================================
echo  DONE! Boot menu shows for 10 seconds:
echo    Vol +/-        = highlight Linux (Arch)
echo    Windows button = select
echo ====================================================
pause
