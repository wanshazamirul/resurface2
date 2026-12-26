@echo off
title Surface 2 - switch internal boot chain to Linux
echo ====================================================
echo  Surface 2 - make Linux boot from internal ESP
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
    echo ERROR: test.efi not found on USB stick (run from LINUXBOOT drive)
    pause
    exit /b 1
)
if not exist "%~d0\efi\microsoft\boot\bcd" (
    echo ERROR: efi\microsoft\boot\bcd not found on USB stick
    pause
    exit /b 1
)
echo New internal cmdline.txt:
type "S:\cmdline.txt"
echo.
if not exist "S:\EFI-WIN-BACKUP" (
    echo Backing up Windows ESP EFI folder to S:\EFI-WIN-BACKUP ...
    xcopy "S:\EFI" "S:\EFI-WIN-BACKUP" /E /I /Q /Y >nul
    if errorlevel 1 (
        echo ERROR: backup failed - aborting
        pause
        exit /b 1
    )
) else (
    echo Backup S:\EFI-WIN-BACKUP already exists - keeping it.
)
echo Copying proven Linux boot chain from USB to internal ESP ...
copy /Y "%~d0\test.efi" "S:\test.efi" >nul
xcopy "%~d0\efi\microsoft\boot" "S:\EFI\Microsoft\Boot" /E /I /Q /Y >nul
if errorlevel 1 (
    echo ERROR: xcopy of USB efi\microsoft\boot failed
    pause
    exit /b 1
)
echo Verifying files...
if not exist "S:\test.efi" echo MISSING S:\test.efi
if not exist "S:\EFI\Microsoft\Boot\bcd" echo MISSING internal BCD
if not exist "S:\boot.efi" echo MISSING S:\boot.efi
if not exist "S:\tegra114-microsoft-surface-2.dtb" echo MISSING dtb
if not exist "S:\cmdline.txt" echo MISSING cmdline.txt
echo.
echo ====================================================
echo  DONE. Windows EFI backed up to S:\EFI-WIN-BACKUP.
echo  Reboot now: Windows Boot Manager will chainload Linux.
echo ====================================================
pause
