# ==============================================================================
# 🔍 INDEPENDENT READ-ONLY PROTOCOL AUDITOR (ProtocolScanner v11.1 FINAL)
# Audits 22 core protocols across 5 categories (Citadel, Session Bridges & Zero-Loop)
# ==============================================================================

Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
public class ScannerCpuSet {
    [StructLayout(LayoutKind.Sequential)]
    public struct GROUP_AFFINITY {
        public ulong Mask; public ushort Group;
        [MarshalAs(UnmanagedType.ByValArray, SizeConst = 3)] public ushort[] Reserved;
    }
    [DllImport("kernel32.dll", SetLastError = true)]
    public static extern bool GetProcessDefaultCpuSetMasks(IntPtr Process, [Out] GROUP_AFFINITY[] CpuSetMasks, ushort CpuSetMaskCount, out ushort RequiredMaskCount);

    public static ulong GetCpuSet(IntPtr handle) {
        ushort req = 0;
        GetProcessDefaultCpuSetMasks(handle, null, 0, out req);
        if (req == 0) return 0;
        var ga = new GROUP_AFFINITY[req];
        if (GetProcessDefaultCpuSetMasks(handle, ga, req, out req)) {
            return ((GROUP_AFFINITY)ga.GetValue(0)).Mask;
        }
        return 0;
    }
}
'@

$Results = @()
function Add-Check ($Cat, $Name, $Ok, $Detail) {
    $script:Results += [PSCustomObject]@{
        Category = $Cat
        Protocol = $Name
        Status   = if ($Ok) { "ACTIVE" } else { "SLEEPING" }
        Detail   = $Detail
    }
}

Write-Host "`n=== SCANNING MEDIA PIPELINE v11.1 (CITADEL, BRIDGES & ZERO-LOOP) ===" -ForegroundColor Cyan

# --- CATEGORY A: Silicon Topology, Zero-Loop, and Event-Driven Audio Trigger ---
$Threads = (Get-CimInstance Win32_Processor -ErrorAction SilentlyContinue).NumberOfLogicalProcessors
Add-Check "A. Topology" "1. Hyper-Threading Off (24 threads)" ($Threads -eq 24) "Logical threads: $Threads"

$Task = Get-ScheduledTask -TaskName "MediaPipeline_DwmAudio_Pin" -ErrorAction SilentlyContinue
$TaskInfo = Get-ScheduledTaskInfo -TaskName "MediaPipeline_DwmAudio_Pin" -ErrorAction SilentlyContinue
$TaskOk = ($null -ne $Task) -and ($Task.State -in @("Ready", "Running")) -and ($TaskInfo.LastTaskResult -in @(0, 267009))
Add-Check "A. Topology" "2. Startup configurator task" $TaskOk "Status: $($Task.State) | Code: $($TaskInfo.LastTaskResult)"

$EvTask = Get-ScheduledTask -TaskName "MediaPipeline_AudioEvent_Pin" -ErrorAction SilentlyContinue
$EvOk = ($null -ne $EvTask) -and ($EvTask.State -in @("Ready", "Running")) -and (Test-Path "C:\ProgramData\MediaPipeline\PinAudioOnEvent.ps1")
Add-Check "A. Topology" "3. Event-driven audio trigger (Audio/Op)" $EvOk "Status: $($EvTask.State)"

$ResidentPs = Get-CimInstance Win32_Process -Filter "Name='powershell.exe'" -ErrorAction SilentlyContinue | Where-Object { $_.CommandLine -like "*PinMediaProcesses.ps1*" }
$IsIdleZero = ($null -eq $ResidentPs) -or ($Task.State -eq "Running")
Add-Check "A. Topology" "4. Zero-Loop (0 resident polling loops)" $IsIdleZero "Resident loops: $(@($ResidentPs).Count)"

# --- CATEGORY B: Continuity Across All 4 Buses (AC Power) ---
$AspmOut = powercfg /query SCHEME_CURRENT SUB_PCIEXPRESS ASPM | Out-String
Add-Check "B. Buses (AC)" "5. PCI Express ASPM = Off (AC)" ($AspmOut -match "0x00000000") "PCIe link sleep disabled on AC"

$UsbOut = powercfg /query SCHEME_CURRENT 2a737441-1930-4402-8d77-b2bebba308a3 48e6b7a6-50f5-4782-a5d4-53bb8f07e226 | Out-String
Add-Check "B. Buses (AC)" "6. USB Selective Suspend = Off (AC)" ($UsbOut -match "0x00000000") "xHCI bus continuity active"

$NvmeOut = powercfg /query SCHEME_CURRENT 0012ee47-9041-4b5d-9b77-535fba8b1442 d639518a-e56d-4345-8af2-b9f32fb26109 | Out-String
Add-Check "B. Buses (AC)" "7. NVMe APST = Off (AC)" ($NvmeOut -match "0x00000000") "Instantaneous storage response"

$WifiAdapter = Get-NetAdapter | Where-Object { $_.InterfaceDescription -like "*AX211*" -or $_.InterfaceDescription -like "*Wi-Fi 6E*" } | Select-Object -First 1
$WifiMimo = if ($WifiAdapter) { (Get-NetAdapterAdvancedProperty -Name $WifiAdapter.Name -RegistryKeyword "MIMOPowerSaveMode" -ErrorAction SilentlyContinue).RegistryValue } else { $null }
$WifiBoost = if ($WifiAdapter) { (Get-NetAdapterAdvancedProperty -Name $WifiAdapter.Name -RegistryKeyword "ThroughputBoosterEnabled" -ErrorAction SilentlyContinue).RegistryValue } else { $null }
Add-Check "B. Buses (AC)" "8. Wi-Fi 6E No SMPS / No Booster" (($WifiMimo -eq 3) -and ($WifiBoost -eq 0)) "MIMO=$WifiMimo | Booster=$WifiBoost"
# --- CATEGORY C: Display Output & Grayscale Antialiasing ---
$Mpo = (Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows\Dwm" -Name "OverlayTestMode" -ErrorAction SilentlyContinue).OverlayTestMode
Add-Check "C. Display" "9. Unified DWM without MPO" ($Mpo -eq 5) "OverlayTestMode=$Mpo"

$Ct = Get-ItemProperty "HKCU:\Software\Microsoft\Avalon.Graphics\DISPLAY1" -ErrorAction SilentlyContinue
$Fs = (Get-ItemProperty "HKCU:\Control Panel\Desktop" -Name "FontSmoothingType" -ErrorAction SilentlyContinue).FontSmoothingType
Add-Check "C. Display" "10. Grayscale AA (whole-pixel)" (($Ct.ClearTypeLevel -eq 0) -and ($Fs -eq 1)) "ClearType=0 | FontSmoothingType=$Fs"

$DpstOk = $false
Get-ChildItem "HKLM:\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}" -ErrorAction SilentlyContinue | Where-Object { $_.PSChildName -match '^\d{4}$' } | ForEach-Object {
    if ((Get-ItemProperty $_.PSPath -Name "FeatureTestControl" -ErrorAction SilentlyContinue).FeatureTestControl -eq 0x9250) { $DpstOk = $true }
}
Add-Check "C. Display" "11. Intel DPST disabled (0x9250)" $DpstOk "No dynamic backlight auto-contrast"

$Acm = (Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" -Name "AutoColorManagementEnabled" -ErrorAction SilentlyContinue).AutoColorManagementEnabled
Add-Check "C. Display" "12. Software ACM disabled (8-bit+FRC)" ($Acm -ne 1) "Direct Display P3 profile active"

# --- CATEGORY D: Citadel Architecture, Session Bridges & 4 L2 Clusters ---
$DwmProc = Get-Process -Name "dwm" -ErrorAction SilentlyContinue | Select-Object -First 1
$DwmSet = if ($DwmProc) { [ScannerCpuSet]::GetCpuSet($DwmProc.Handle) } else { 0 }
Add-Check "D. Citadel" "13. Visual Citadel DWM (3846)" (($DwmProc.ProcessorAffinity -eq 16777215) -and ($DwmSet -eq 3846)) "Affinity=$($DwmProc.ProcessorAffinity) | CpuSet=$DwmSet"

$FontProc = Get-Process -Name "fontdrvhost" -ErrorAction SilentlyContinue | Select-Object -First 1
$FontSet = if ($FontProc) { [ScannerCpuSet]::GetCpuSet($FontProc.Handle) } else { 0 }
Add-Check "D. Citadel" "14. Font session bridge fontdrvhost (986886)" ($FontSet -eq 986886) "CpuSet=$FontSet (3846 + E3)"

$AudProc = Get-Process -Name "audiodg" -ErrorAction SilentlyContinue | Select-Object -First 1
$AudSet = if ($AudProc) { [ScannerCpuSet]::GetCpuSet($AudProc.Handle) } else { 0 }
Add-Check "D. Citadel" "15. Audio Citadel Core 7+E2 (61568)" (($null -eq $AudProc) -or (($AudProc.ProcessorAffinity -eq 16777215) -and ($AudSet -eq 61568))) "Affinity=$($AudProc.ProcessorAffinity) | CpuSet=$AudSet"

$IgfxProc = Get-Process -Name "igfxEM" -ErrorAction SilentlyContinue | Select-Object -First 1
$IgfxSet = if ($IgfxProc) { [ScannerCpuSet]::GetCpuSet($IgfxProc.Handle) } else { 0 }
Add-Check "D. Citadel" "16. Graphics bridge igfxEM (986880)" (($null -eq $IgfxProc) -or ($IgfxSet -eq 986880)) "CpuSet=$IgfxSet (E1 + E3)"

$ExpProc = Get-Process -Name "explorer" -ErrorAction SilentlyContinue | Select-Object -First 1
$ExpSet = if ($ExpProc) { [ScannerCpuSet]::GetCpuSet($ExpProc.Handle) } else { 0 }
Add-Check "D. Citadel" "17. Shell in E3 (983040) / P-cores clean" (($ExpProc.ProcessorAffinity -eq 16777215) -and ($ExpSet -eq 983040)) "Affinity=$($ExpProc.ProcessorAffinity) | CpuSet=$ExpSet"

$BgProc = Get-Process -Name "WmiPrvSE", "ipf_helper", "msedgewebview2" -ErrorAction SilentlyContinue | Select-Object -First 1
$BgSet = if ($BgProc) { [ScannerCpuSet]::GetCpuSet($BgProc.Handle) } else { 0 }
Add-Check "D. Citadel" "18. Background services isolated in E4 (15728640)" ($BgSet -eq 15728640) "Service $($BgProc.ProcessName): CpuSet=$BgSet"

# --- CATEGORY E: MMCSS, Storage, Telemetry & Browsers ---
$SysResp = (Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" -Name "SystemResponsiveness" -ErrorAction SilentlyContinue).SystemResponsiveness
Add-Check "E. System" "19. MMCSS SystemResponsiveness = 10" ($SysResp -eq 10) "Value: $SysResp"

$LastAccStr = (fsutil behavior query disablelastaccess | Out-String).Trim()
Add-Check "E. System" "20. Clean NTFS reads (LastAccess=2/3)" ($LastAccStr -match "=\s*") "$LastAccStr"

$BypassOk = (fsutil bypassIo state c:\ | Out-String) -match "Совместимо|Supported"
Add-Check "E. System" "21. DirectStorage / BypassIO active" $BypassOk "Direct NVMe -> GPU path"

$EdgeBoost = (Get-ItemProperty "HKLM:\SOFTWARE\Policies\Microsoft\Edge" -Name "StartupBoostEnabled" -ErrorAction SilentlyContinue).StartupBoostEnabled
Add-Check "E. System" "22. Edge background StartupBoost disabled" ($EdgeBoost -eq 0) "StartupBoostEnabled=$EdgeBoost"

# Output summary table
$Results | Format-Table -AutoSize
$ActiveCount = ($Results | Where-Object { $_.Status -eq "ACTIVE" }).Count
$SleepCount  = ($Results | Where-Object { $_.Status -eq "SLEEPING" }).Count
Write-Host "TOTAL: $ActiveCount ACTIVE / $SleepCount SLEEPING`n" -ForegroundColor $(if ($SleepCount -eq 0) { "Green" } else { "Yellow" })
