@echo off
title Surface 2 Linux boot entry (v2)
echo ====================================================
echo  Surface 2 - add Linux (Arch) boot entry
echo ====================================================
mountvol S: /s 2>nul
if not exist "S:\EFI\Linux\bootloader.efi" (
    echo ERROR: Linux boot files NOT found on internal ESP.
    pause
    exit /b 1
)
if not exist "S:\boot.efi" (
    echo ERROR: S:\boot.efi missing.
    pause
    exit /b 1
)
echo Creating BCD entry by copying "{bootmgr}"...
set GUID=
for /f "tokens=2 delims={}" %%G in ('bcdedit /copy {bootmgr} /d "Linux (Arch)" 2^>nul') do set GUID=%%G
if not defined GUID goto fallback
echo New entry GUID: {%GUID%}
bcdedit /set {%GUID%} path \EFI\Linux\bootloader.efi
if errorlevel 1 goto fallback
bcdedit /set {%GUID%} device partition=S:
if errorlevel 1 goto fallback
bcdedit /set {fwbootmgr} displayorder {%GUID%} /addlast
if errorlevel 1 goto fallback
bcdedit /set {bootmgr} timeout 10
echo.
echo ====================================================
echo  SUCCESS: Linux (Arch) added to firmware boot menu.
echo  Reboot: 10s menu, Vol +/- to highlight, Windows button to select.
echo ====================================================
bcdedit /enum firmware | more
pause
exit /b 0

:fallback
echo.
echo BCD entry creation failed. Trying fallback: make Linux default boot...
if not exist "S:\EFI\Microsoft\Boot\bootmgfw.orig.efi" copy /Y "S:\EFI\Microsoft\Boot\bootmgfw.efi" "S:\EFI\Microsoft\Boot\bootmgfw.orig.efi"
copy /Y "S:\EfiFileChainloader.efi" "S:\EFI\Microsoft\Boot\bootmgfw.efi"
echo Fallback applied: reboot will boot Linux directly. (Windows bootmgr backed up as bootmgfw.orig.efi)
pause
exit /b 0
