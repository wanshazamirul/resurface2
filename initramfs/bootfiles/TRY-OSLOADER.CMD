@echo off
title Surface 2 - add Linux (Arch) via OSLOADER copy
echo ====================================================
echo  Surface 2 - add Linux (Arch) boot entry (OSLOADER copy)
echo ====================================================
mountvol S: /s 2>nul
if not exist "S:\test.efi" (
    if exist "%~d0\test.efi" (
        copy /Y "%~d0\test.efi" "S:\test.efi"
    ) else (
        echo ERROR: test.efi missing on ESP and USB
        pause
        exit /b 1
    )
)
if not exist "S:\boot.efi" (
    echo ERROR: S:\boot.efi missing
    pause
    exit /b 1
)
set GUID=
echo Creating Linux entry by copying {current} ...
for /f "tokens=2 delims={}" %%G in ('bcdedit /copy {current} /d "Linux (Arch)" 2^>nul') do set GUID=%%G
if not defined GUID (
    echo ERROR: bcdedit /copy {current} failed. Output:
    bcdedit /copy {current} /d "Linux (Arch)"
    pause
    exit /b 1
)
echo GUID: {%GUID%}
bcdedit /set {%GUID%} device partition=S:
bcdedit /set {%GUID%} osdevice partition=S:
bcdedit /set {%GUID%} path \test.efi
bcdedit /set {%GUID%} systemroot \
bcdedit /set {bootmgr} displayorder {%GUID%} /addlast
bcdedit /set {bootmgr} displaybootmenu Yes
bcdedit /set {bootmgr} timeout 10
echo.
echo --- bcdedit entries ---
bcdedit /enum > "%~d0\bcd-enum.txt" 2>&1
type "%~d0\bcd-enum.txt"
echo.
echo ====================================================
echo  DONE. Reboot. Menu should show Windows + Linux (Arch).
echo  Pick Linux (Arch) with Vol +/- then Windows button.
echo ====================================================
pause
