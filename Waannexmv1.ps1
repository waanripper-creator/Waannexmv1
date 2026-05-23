#Requires -RunAsAdministrator

Clear-Host
$Host.UI.RawUI.WindowTitle = "WaanBoost Ultimate"

# =========================================
# COLORS
# =========================================

function Banner {
    Clear-Host
    Write-Host ""
    Write-Host "██╗    ██╗ █████╗  █████╗ ███╗   ██╗" -ForegroundColor Magenta
    Write-Host "██║    ██║██╔══██╗██╔══██╗████╗  ██║" -ForegroundColor Magenta
    Write-Host "██║ █╗ ██║███████║███████║██╔██╗ ██║" -ForegroundColor Cyan
    Write-Host "██║███╗██║██╔══██║██╔══██║██║╚██╗██║" -ForegroundColor Cyan
    Write-Host "╚███╔███╔╝██║  ██║██║  ██║██║ ╚████║" -ForegroundColor Blue
    Write-Host " ╚══╝╚══╝ ╚═╝  ╚═╝╚═╝  ╚═╝╚═╝  ╚═══╝" -ForegroundColor Blue
    Write-Host ""
    Write-Host "          WAANBOOST ULTIMATE" -ForegroundColor White
    Write-Host ""
}

Banner

# =========================================
# STATUS FUNCTION
# =========================================

$global:progress = 0

function Step {
    param(
        [string]$Message
    )

    $global:progress += 8

    Write-Progress `
        -Activity "Applying Gaming Tweaks..." `
        -Status $Message `
        -PercentComplete $global:progress

    Write-Host "[ TWEAK ] $Message" -ForegroundColor Green
    Start-Sleep -Milliseconds 700
}

# =========================================
# POWER PLAN
# =========================================

Step "Activating Ultimate Performance..."

powercfg -duplicatescheme e9a42b02-d5df-448d-aa00-03f14749eb61 >$null 2>&1
powercfg /setactive scheme_min

# =========================================
# CPU PARKING
# =========================================

Step "Disabling CPU Parking..."

powercfg -setacvalueindex scheme_current sub_processor CPMINCORES 100
powercfg -setacvalueindex scheme_current sub_processor CPMAXCORES 100
powercfg -setactive scheme_current

# =========================================
# TIMER RESOLUTION
# =========================================

Step "Launching TimerResolution..."

Start-Process ".\TimerResolution.exe"

# =========================================
# MOUSE
# =========================================

Step "Optimizing Mouse Input..."

Set-ItemProperty -Path "HKCU:\Control Panel\Mouse" -Name MouseSpeed -Value 0
Set-ItemProperty -Path "HKCU:\Control Panel\Mouse" -Name MouseThreshold1 -Value 0
Set-ItemProperty -Path "HKCU:\Control Panel\Mouse" -Name MouseThreshold2 -Value 0

# =========================================
# KEYBOARD
# =========================================

Step "Optimizing Keyboard Response..."

Set-ItemProperty -Path "HKCU:\Control Panel\Keyboard" -Name KeyboardDelay -Value 0
Set-ItemProperty -Path "HKCU:\Control Panel\Keyboard" -Name KeyboardSpeed -Value 31

# =========================================
# GPU PRIORITY
# =========================================

Step "Applying GPU Priority Tweaks..."

reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" /v SystemResponsiveness /t REG_DWORD /d 0 /f

reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games" /v "GPU Priority" /t REG_DWORD /d 8 /f

reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games" /v "Priority" /t REG_DWORD /d 6 /f

# =========================================
# NETWORK
# =========================================

Step "Optimizing Network Stack..."

netsh int tcp set global rss=enabled
netsh int tcp set global autotuninglevel=disabled
netsh int tcp set global chimney=enabled
netsh int tcp set global timestamps=disabled

ipconfig /flushdns
netsh winsock reset

# =========================================
# NAGLE OFF
# =========================================

Step "Disabling Nagle Algorithm..."

reg add "HKLM\SOFTWARE\Microsoft\MSMQ\Parameters" /v TCPNoDelay /t REG_DWORD /d 1 /f

# =========================================
# MEMORY
# =========================================

Step "Optimizing Memory..."

Disable-MMAgent -mc
Disable-MMAgent -ApplicationPreLaunch
Disable-MMAgent -PageCombining

# =========================================
# DEFENDER
# =========================================

Step "Adding Defender Exclusions..."

Add-MpPreference -ExclusionPath "C:\Games"

# =========================================
# HAGS
# =========================================

Step "Enabling Hardware GPU Scheduling..."

reg add "HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" /v HwSchMode /t REG_DWORD /d 2 /f

# =========================================
# XBOX DVR
# =========================================

Step "Disabling Xbox DVR..."

reg add "HKCU\System\GameConfigStore" /v GameDVR_Enabled /t REG_DWORD /d 0 /f

# =========================================
# GAME MODE
# =========================================

Step "Enabling Game Mode..."

reg add "HKCU\Software\Microsoft\GameBar" /v AutoGameModeEnabled /t REG_DWORD /d 1 /f

# =========================================
# IFEO SAFE
# =========================================

Step "Applying SAFE IFEO..."

reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\FiveM.exe\PerfOptions" /v CpuPriorityClass /t REG_DWORD /d 3 /f

reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\FiveM.exe\PerfOptions" /v IoPriority /t REG_DWORD /d 3 /f

reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\FiveM.exe\PerfOptions" /v PagePriority /t REG_DWORD /d 5 /f

# =========================================
# SERVICES
# =========================================

Step "Stopping Background Services..."

Stop-Service SysMain -Force -ErrorAction SilentlyContinue
Set-Service SysMain -StartupType Disabled

Stop-Service WSearch -Force -ErrorAction SilentlyContinue
Set-Service WSearch -StartupType Disabled

# =========================================
# TEMP CLEANER
# =========================================

Step "Cleaning Temporary Files..."

Remove-Item "$env:TEMP\*" -Force -Recurse -ErrorAction SilentlyContinue

# =========================================
# DONE
# =========================================

Write-Progress -Activity "Completed" -Completed

Write-Host ""
Write-Host "==========================================" -ForegroundColor Magenta
Write-Host "       WAANBOOST OPTIMIZATION DONE        " -ForegroundColor Green
Write-Host "==========================================" -ForegroundColor Magenta
Write-Host ""

Write-Host "Recommended:" -ForegroundColor Yellow
Write-Host "• Restart your PC" -ForegroundColor White
Write-Host "• Use ISLC" -ForegroundColor White
Write-Host "• TimerResolution = 0.500" -ForegroundColor White

Write-Host ""
pause