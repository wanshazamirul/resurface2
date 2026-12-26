@echo off
title Surface 2 Linux boot entry (v3 bootapp)
set LOG=%~d0\bcd-enum.txt
echo ====================================================
echo  Surface 2 - add Linux (Arch) as Windows Boot Manager app
echo ====================================================
mountvol S: /s 2>nul
if not exist "S:\EFI\Linux\bootloader.efi" (
    echo ERROR: S:\EFI\Linux\bootloader.efi missing
    pause
    exit /b 1
)
set GUID=
echo Creating BOOTAPP entry...
for /f "tokens=2 delims={}" %%G in ('bcdedit /create /d "Linux (Arch)" /application bootapp 2^>nul') do set GUID=%%G
if not defined GUID (
    echo ERROR: bcdedit /create bootapp failed. Output:
    bcdedit /create /d "Linux (Arch)" /application bootapp
    pause
    exit /b 1
)
echo GUID: {%GUID%}
bcdedit /set {%GUID%} device partition=S:
bcdedit /set {%GUID%} path \EFI\Linux\bootloader.efi
bcdedit /set {bootmgr} displayorder {%GUID%} /addlast
bcdedit /set {bootmgr} displaybootmenu Yes
bcdedit /set {bootmgr} timeout 10
echo.
echo --- current Windows Boot Manager entries ---
bcdedit /enum > "%LOG%" 2>&1
type "%LOG%"
echo (saved to bcd-enum.txt on USB stick)
echo.
echo ====================================================
echo  DONE - reboot. Windows Boot Manager should show:
echo    Windows 8.1   /   Linux (Arch)
echo  Vol +/- navigate, Windows button select.
echo ====================================================
pause
