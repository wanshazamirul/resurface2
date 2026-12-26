@echo off
title Surface 2 - switch internal boot to Linux (v2 simple)
echo ====================================================
echo  Surface 2 - make internal boot chain Linux (simple)
echo ====================================================
mountvol S: /s 2>nul
if not exist "S:\boot.efi" (
    echo ERROR: S:\boot.efi missing
    pause
    exit /b 1
)
if not exist "S:\cmdline.txt" (
    echo ERROR: S:\cmdline.txt missing
    pause
    exit /b 1
)
if not exist "%~d0\test.efi" (
    echo ERROR: D:\test.efi missing - run from LINUXBOOT USB
    pause
    exit /b 1
)
if not exist "%~d0\efi\microsoft\boot\bcd" (
    echo ERROR: D:\efi\microsoft\boot\bcd missing
    pause
    exit /b 1
)
if not exist "S:\EFI\Microsoft\Boot\BCD" (
    echo ERROR: S:\EFI\Microsoft\Boot\BCD not found
    pause
    exit /b 1
)
echo Internal cmdline.txt:
type "S:\cmdline.txt"
echo.
if not exist "S:\EFI\Microsoft\Boot\BCD.winbackup" (
    echo Backing up internal BCD to BCD.winbackup ...
    copy /Y "S:\EFI\Microsoft\Boot\BCD" "S:\EFI\Microsoft\Boot\BCD.winbackup"
) else (
    echo BCD.winbackup already exists - keeping.
)
echo Copying USB chainloader test.efi to S:\test.efi ...
copy /Y "%~d0\test.efi" "S:\test.efi"
echo Copying USB BCD to internal S:\EFI\Microsoft\Boot\BCD ...
copy /Y "%~d0\efi\microsoft\boot\bcd" "S:\EFI\Microsoft\Boot\BCD"
echo.
echo Verifying:
dir "S:\test.efi"
dir "S:\EFI\Microsoft\Boot\BCD"
dir "S:\EFI\Microsoft\Boot\bootmgfw.efi"
echo.
echo ====================================================
echo  DONE. Reboot now (remove USB first):
echo  Windows Boot Manager will chainload Linux from eMMC.
echo  To restore Windows: copy BCD.winbackup over BCD.
echo ====================================================
pause
