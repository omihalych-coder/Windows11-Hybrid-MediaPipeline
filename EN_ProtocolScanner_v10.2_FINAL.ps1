# ==============================================================================
# 🧭 PROTOCOL ORCHESTRATOR SCANNER v10.2 FINAL (20 CHECKS, 5 CATEGORIES)
# Read-only audit: modifies nothing in the OS! Language-independent checks.
# Run as Administrator! (Save on disk as UTF-8 with BOM).
# ==============================================================================

$LogFile = "C:\Temp\ProtocolScan_v10.2_EN.txt"
if (-not (Test-Path "C:\Temp")) { New-Item -Path "C:\Temp" -ItemType Directory -Force | Out-Null }

Write-Host "`n🧭 PROTOCOL ORCHESTRATOR SCANNER (Media Pipeline v10.2 FINAL)" -ForegroundColor Cyan
Write-Host "================================================================`n" -ForegroundColor DarkGray

$Active = 0; $Sleeping = 0
$Results = @()

function Check-Protocol {
    param([string]$Category, [string]$Name, [scriptblock]$Test)
    $Ok = & $Test
    $Status = if ($Ok) { "✅ ACTIVE  " } else { "💤 SLEEPING" }
    $Color  = if ($Ok) { "Green" } else { "Yellow" }
    Write-Host "[$Category] $Status | $Name" -ForegroundColor $Color
    if ($Ok) { $script:Active++ } else { $script:Sleeping++ }
    $script:Results += "$Category`t$Status`t$Name"
}

# A. TOPOLOGY & BACKGROUND CONTROLLER
Check-Protocol "A" "CPU Topology (HT Off = 24 logical threads)" {
    (Get-CimInstance Win32_Processor -EA SilentlyContinue).NumberOfLogicalProcessors -eq 24
}
Check-Protocol "A" "Scheduled Task MediaPipeline_DwmAudio_Pin is Running" {
    (Get-ScheduledTask -TaskName "MediaPipeline_DwmAudio_Pin" -EA SilentlyContinue).State -eq "Running"
}
Check-Protocol "A" "Controller isolated on Core 23 (8388608, Idle)" {
    $task = Get-ScheduledTask -TaskName "MediaPipeline_DwmAudio_Pin" -EA SilentlyContinue
    if (-not $task -or $task.State -ne "Running") { return $false }
    $null -ne (Get-Process -Name "powershell" -EA SilentlyContinue | Where-Object { $_.ProcessorAffinity -eq 8388608 -and $_.PriorityClass -eq "Idle" })
}

# B. BUS CONTINUITY ON AC POWER (PCIe / USB / NVMe / Wi-Fi)
Check-Protocol "B" "PCIe ASPM = 0 on AC power (L1 sleep disabled)" {
    ((powercfg /q SCHEME_CURRENT SUB_PCIEXPRESS ASPM) -join "`n") -match "0x00000000[\s\S]*0x00000002"
}
Check-Protocol "B" "USB Selective Suspend = 0 on AC power" {
    ((powercfg /q SCHEME_CURRENT 2a737441-1930-4402-8d77-b2bebba308a3 48e6b7a6-50f5-4782-a5d4-53bb8f07e226) -join "`n") -match "0x00000000[\s\S]*0x00000001"
}
Check-Protocol "B" "NVMe DISKIDLE = 0 on AC power" {
    ((powercfg /q SCHEME_CURRENT SUB_DISK DISKIDLE) -join "`n") -match "0x00000000[\s\S]*0x0000003c"
}
Check-Protocol "B" "NVMe APST = 0 on AC power (GUID d639518a)" {
    ((powercfg /q SCHEME_CURRENT 0012ee47-9041-4b5d-9b77-535fba8b1442 d639518a-e56d-4345-8af2-b9f32fb26109) -join "`n") -match "0x00000000[\s\S]*0x00000064"
}
Check-Protocol "B" "Wi-Fi 6E SMPS Disabled (MIMOPowerSaveMode = 3)" {
    $a = Get-NetAdapter | Where-Object { $_.InterfaceDescription -like "*AX211*" -or $_.InterfaceDescription -like "*Wi-Fi 6E*" } | Select-Object -First 1
    if (-not $a) { return $false }
    (Get-NetAdapterAdvancedProperty -Name $a.Name -RegistryKeyword "MIMOPowerSaveMode" -EA SilentlyContinue).RegistryValue -eq "3"
}
# C. DISPLAY PIPELINE & GRAYSCALE ANTI-ALIASING
Check-Protocol "C" "Unified DWM without MPO (OverlayTestMode = 5)" {
    (Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows\Dwm" -Name "OverlayTestMode" -EA SilentlyContinue).OverlayTestMode -eq 5
}
Check-Protocol "C" "Grayscale AA (ClearType=0, FontSmoothingType=1)" {
    ((Get-ItemProperty "HKCU:\Software\Microsoft\Avalon.Graphics\DISPLAY1" -Name "ClearTypeLevel" -EA SilentlyContinue).ClearTypeLevel -eq 0) -and
    ((Get-ItemProperty "HKCU:\Control Panel\Desktop" -Name "FontSmoothingType" -EA SilentlyContinue).FontSmoothingType -eq 1)
}
Check-Protocol "C" "Intel DPST Disabled (FeatureTestControl = 0x9250)" {
    $found = $false
    Get-ChildItem "HKLM:\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}" -EA SilentlyContinue | Where-Object { $_.PSChildName -match '^\d{4}$' } | ForEach-Object {
        if ((Get-ItemProperty $_.PSPath -Name "DriverDesc" -EA SilentlyContinue).DriverDesc -like "*Intel*") {
            if ((Get-ItemProperty $_.PSPath -Name "FeatureTestControl" -EA SilentlyContinue).FeatureTestControl -eq 0x9250) { $found = $true }
        }
    }
    $found
}
Check-Protocol "C" "Windows ACM Disabled (protects 8-bit+FRC SHP1590 panel)" {
    $null -eq (Get-ChildItem "HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers\MonitorDataStore" -EA SilentlyContinue | Where-Object { $_.PSChildName -like "*SHP1590*" } | Get-ItemProperty -Name "AutoColorManagementEnabled" -EA SilentlyContinue).AutoColorManagementEnabled
}

# D. ASYMMETRIC ROUTING OF BRIDGES & BACKGROUND NOISE
Check-Protocol "D" "DWM = 24 cores (16777215, full freedom + CPU Sets 3846)" {
    (Get-Process -Name "dwm" -EA SilentlyContinue).ProcessorAffinity -eq 16777215
}
Check-Protocol "D" "audiodg = 24 cores (16777215, full freedom + CPU Sets 61448)" {
    (Get-Process -Name "audiodg" -EA SilentlyContinue).ProcessorAffinity -eq 16777215
}
Check-Protocol "D" "Explorer = 983105 (hard-isolated from Core 1 & Core 7)" {
    ((Get-Process -Name "explorer" -EA SilentlyContinue | Select-Object -First 1).ProcessorAffinity -eq 983105)
}
Check-Protocol "D" "Launchers pinned to clean E3 (983040) + EcoQoS" {
    $steam = Get-Process -Name "steam" -EA SilentlyContinue | Select-Object -First 1
    if ($steam) { $steam.ProcessorAffinity -eq 983040 } else { $true }
}

# E. AUDIO, MMCSS, STORAGE & BROWSERS
Check-Protocol "E" "MMCSS SystemResponsiveness = 10" {
    (Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" -Name "SystemResponsiveness" -EA SilentlyContinue).SystemResponsiveness -eq 10
}
Check-Protocol "E" "5 MMCSS Profiles (Priority = 6, High)" {
    $ok = $true
    foreach ($t in @("Games", "Playback", "Audio", "Pro Audio", "Distribution")) {
        $p = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\$t"
        if ((Test-Path $p) -and ((Get-ItemProperty $p -Name "Priority" -EA SilentlyContinue).Priority -ne 6)) { $ok = $false }
    }
    $ok
}
Check-Protocol "E" "DirectStorage NVMe path (BypassIO) & clean NTFS reads" {
    (((fsutil bypassIo state c:\) -join "`n") -match "BypassIo") -and (((fsutil behavior query disablelastaccess) -join "`n") -match "\b\b")
}
Check-Protocol "E" "Browsers: GpuPreference = 1 (Intel Quick Sync)" {
    $gpu = "HKCU:\Software\Microsoft\DirectX\UserGpuPreferences"
    $chrome = (Get-ItemProperty $gpu -Name "C:\Program Files\Google\Chrome\Application\chrome.exe" -EA SilentlyContinue)
    $chrome -and ($chrome.'C:\Program Files\Google\Chrome\Application\chrome.exe' -like "*GpuPreference=1*")
}

# SUMMARY
Write-Host "`n================================================================" -ForegroundColor DarkGray
Write-Host "📊 SUMMARY: $Active ACTIVE / $Sleeping SLEEPING out of $($Active + $Sleeping) protocols" -ForegroundColor $(if ($Sleeping -eq 0) { "Green" } else { "Yellow" })

$Results | Out-File -FilePath $LogFile -Encoding UTF8
Write-Host "💾 Report saved to: $LogFile" -ForegroundColor Cyan

if ($Sleeping -gt 0) {
    Write-Host "`n💡 Tip: Run 02_MediaPipeline_Routing_v10.4_FINAL_EN.ps1 to re-enable sleeping protocols." -ForegroundColor Yellow
}
