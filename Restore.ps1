#Requires -RunAsAdministrator

Clear-Host
$Host.UI.RawUI.WindowTitle = "Waannexm Restore"

Write-Host ""
Write-Host "==================================" -ForegroundColor Red
Write-Host "        WAANNEXM RESTORE          " -ForegroundColor Yellow
Write-Host "==================================" -ForegroundColor Red
Write-Host ""

function Step {

    param([string]$Message)

    Write-Host "[ RESTORE ] $Message" -ForegroundColor Cyan
    Start-Sleep -Milliseconds 500
}

# POWER PLAN
Step "Restoring Power Plan..."

powercfg -setactive scheme_balanced

# CPU PARKING
Step "Restoring CPU Parking..."

powercfg -setacvalueindex scheme_current sub_processor CPMINCORES 10
powercfg -setacvalueindex scheme_current sub_processor CPMAXCORES 100
powercfg -setactive scheme_current

# MOUSE
Step "Restoring Mouse..."

Set-ItemProperty -Path "HKCU:\Control Panel\Mouse" -Name MouseSpeed -Value 1
Set-ItemProperty -Path "HKCU:\Control Panel\Mouse" -Name MouseThreshold1 -Value 6
Set-ItemProperty -Path "HKCU:\Control Panel\Mouse" -Name MouseThreshold2 -Value 10

# KEYBOARD
Step "Restoring Keyboard..."

Set-ItemProperty -Path "HKCU:\Control Panel\Keyboard" -Name KeyboardDelay -Value 1
Set-ItemProperty -Path "HKCU:\Control Panel\Keyboard" -Name KeyboardSpeed -Value 31

# GPU PRIORITY
Step "Restoring GPU Priority..."

reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" /v SystemResponsiveness /t REG_DWORD /d 20 /f

reg delete "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games" /v "GPU Priority" /f

# NETWORK
Step "Restoring Network..."

netsh int tcp set global autotuninglevel=normal
netsh int tcp set global rss=enabled

ipconfig /flushdns

# MEMORY
Step "Restoring Memory Compression..."

Enable-MMAgent -mc -ErrorAction SilentlyContinue

# HAGS
Step "Disabling HAGS..."

reg delete "HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" /v HwSchMode /f

# GAME MODE
Step "Disabling Game Mode..."

reg add "HKCU\Software\Microsoft\GameBar" /v AutoGameModeEnabled /t REG_DWORD /d 0 /f

# XBOX DVR
Step "Restoring Xbox DVR..."

reg add "HKCU\System\GameConfigStore" /v GameDVR_Enabled /t REG_DWORD /d 1 /f

# IFEO
Step "Removing IFEO..."

reg delete "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\FiveM.exe" /f

# SERVICES
Step "Restoring Services..."

Set-Service SysMain -StartupType Automatic -ErrorAction SilentlyContinue
Start-Service SysMain -ErrorAction SilentlyContinue

# DONE
Write-Host ""
Write-Host "==================================" -ForegroundColor Green
Write-Host "       RESTORE COMPLETED          " -ForegroundColor Green
Write-Host "==================================" -ForegroundColor Green
Write-Host ""

Write-Host "Restart your PC recommended." -ForegroundColor Yellow

pause