# ==============================================================================
# 🚀 ASYMMETRIC HYBRID MEDIA PIPELINE ROUTING SCRIPT (v10.4 FINAL — ENGLISH)
# Version: v10.4 FINAL | Date: 2026-11-28
# Hardware Boundary: Intel Core i9-14900HX with Hyper-Threading Disabled (24 threads).
# Run as Administrator! (Save on disk as UTF-8 with BOM).
# ==============================================================================

$CpuInfo = Get-CimInstance Win32_Processor -ErrorAction SilentlyContinue
if ($CpuInfo.NumberOfLogicalProcessors -ne 24) {
    throw "ABORTED: Detected $($CpuInfo.NumberOfLogicalProcessors) logical threads instead of 24 (verify Hyper-Threading is disabled in BIOS)!"
}

Write-Host "🚀 [1/5] Pinning hardware interrupts (ISR+DPC) to dedicated P-cores..." -ForegroundColor Yellow
$DeviceMap = @(
    @{ Pattern = "*VEN_10DE*";          Bytes = [byte[]]@(0x02) }, # NVIDIA RTX 4060 -> Core 1
    @{ Pattern = "*VEN_8086&DEV_A788*"; Bytes = [byte[]]@(0x06) }, # Intel UHD Graphics -> Core 1+2
    @{ Pattern = "*VEN_8086&DEV_7A70*"; Bytes = [byte[]]@(0x10) }, # Intel Wi-Fi 6E AX211 -> Core 4
    @{ Pattern = "*VEN_10EC&DEV_8168*"; Bytes = [byte[]]@(0x10) }, # Realtek Ethernet -> Core 4
    @{ Pattern = "*VEN_8086&DEV_7A60*"; Bytes = [byte[]]@(0x40) }, # Intel USB 3.20 / xHCI (incl. USB-BT) -> Core 6
    @{ Pattern = "*VEN_8086&DEV_7A50*"; Bytes = [byte[]]@(0x80) }, # Intel Smart Sound DSP -> Core 7
    @{ Pattern = "*VEN_10DE&DEV_22BE*"; Bytes = [byte[]]@(0x80) }  # NVIDIA HDMI Audio -> Core 7
)
foreach ($Bus in @("HKLM:\SYSTEM\CurrentControlSet\Enum\PCI", "HKLM:\SYSTEM\CurrentControlSet\Enum\HDAUDIO")) {
    if (-not (Test-Path $Bus)) { continue }
    Get-ChildItem -Path $Bus -ErrorAction SilentlyContinue | ForEach-Object {
        $Dev = $_
        foreach ($Item in $DeviceMap) {
            if ($Dev.Name -like $Item.Pattern -or $Dev.PSPath -like $Item.Pattern -or ($Bus -like "*HDAUDIO" -and $Dev.Name -like "*VEN_10DE*" -and $Item.Pattern -eq "*VEN_10DE&DEV_22BE*")) {
                Get-ChildItem -Path $Dev.PSPath -ErrorAction SilentlyContinue | Where-Object { Test-Path (Join-Path $_.PSPath "Device Parameters") } | ForEach-Object {
                    $Pol = Join-Path $_.PSPath "Device Parameters\Interrupt Management\Affinity Policy"
                    if (-not (Test-Path $Pol)) { New-Item -Path $Pol -Force | Out-Null }
                    New-ItemProperty -Path $Pol -Name "DevicePolicy" -Value 4 -PropertyType DWord -Force | Out-Null
                    New-ItemProperty -Path $Pol -Name "AssignmentSetOverride" -Value $Item.Bytes -PropertyType Binary -Force | Out-Null
                }
            }
        }
    }
}
Write-Host "🎨 [2/5] Unified DWM, Grayscale AA, AC-only bus continuity (PCIe/USB/NVMe) & MMCSS..." -ForegroundColor Yellow
New-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows\Dwm" -Name "OverlayTestMode" -Value 5 -PropertyType DWord -Force | Out-Null

# Whole-pixel grayscale anti-aliasing (eliminates subpixel RGB fringing on wide-gamut Display P3)
$CtPath = "HKCU:\Software\Microsoft\Avalon.Graphics\DISPLAY1"
if (-not (Test-Path $CtPath)) { New-Item -Path $CtPath -Force | Out-Null }
New-ItemProperty -Path $CtPath -Name "ClearTypeLevel" -Value 0 -PropertyType DWord -Force | Out-Null
New-ItemProperty -Path $CtPath -Name "EnhancedContrastLevel" -Value 0 -PropertyType DWord -Force | Out-Null
New-ItemProperty -Path "HKCU:\Control Panel\Desktop" -Name "FontSmoothing" -Value "2" -PropertyType String -Force | Out-Null
New-ItemProperty -Path "HKCU:\Control Panel\Desktop" -Name "FontSmoothingType" -Value 1 -PropertyType DWord -Force | Out-Null

# Bus continuity strictly on AC power (DC battery power saving preserved)
$NvmeApst = "HKLM:\SYSTEM\CurrentControlSet\Control\Power\PowerSettings\0012ee47-9041-4b5d-9b77-535fba8b1442\d639518a-e56d-4345-8af2-b9f32fb26109"
if (Test-Path $NvmeApst) { New-ItemProperty -Path $NvmeApst -Name "Attributes" -Value 2 -PropertyType DWord -Force | Out-Null }
powercfg /setacvalueindex SCHEME_CURRENT SUB_PCIEXPRESS ASPM 0 | Out-Null
powercfg /setacvalueindex SCHEME_CURRENT 2a737441-1930-4402-8d77-b2bebba308a3 48e6b7a6-50f5-4782-a5d4-53bb8f07e226 0 | Out-Null
powercfg /setacvalueindex SCHEME_CURRENT SUB_DISK DISKIDLE 0 | Out-Null
powercfg /setacvalueindex SCHEME_CURRENT 0012ee47-9041-4b5d-9b77-535fba8b1442 d639518a-e56d-4345-8af2-b9f32fb26109 0 | Out-Null
powercfg /setactive SCHEME_CURRENT | Out-Null

# Wi-Fi 6E: Protocol SMPS disabled (3), driver ThroughputBooster enhancer disabled (0)
Get-NetAdapter | Where-Object { $_.InterfaceDescription -like "*AX211*" -or $_.InterfaceDescription -like "*Wi-Fi 6E*" } | ForEach-Object {
    Set-NetAdapterAdvancedProperty -Name $_.Name -RegistryKeyword "MIMOPowerSaveMode" -RegistryValue 3 -ErrorAction SilentlyContinue
    Set-NetAdapterAdvancedProperty -Name $_.Name -RegistryKeyword "ThroughputBoosterEnabled" -RegistryValue 0 -ErrorAction SilentlyContinue
}
# Disable Intel Display Power Saving Technology (DPST)
Get-ChildItem "HKLM:\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}" -ErrorAction SilentlyContinue | Where-Object { $_.PSChildName -match '^\d{4}$' } | ForEach-Object {
    if ((Get-ItemProperty $_.PSPath -Name "DriverDesc" -ErrorAction SilentlyContinue).DriverDesc -like "*Intel*") {
        New-ItemProperty -Path $_.PSPath -Name "FeatureTestControl" -Value 0x9250 -PropertyType DWord -Force | Out-Null
    }
}
$GpuPrefs = "HKCU:\Software\Microsoft\DirectX\UserGpuPreferences"
if (-not (Test-Path $GpuPrefs)) { New-Item -Path $GpuPrefs -Force | Out-Null }
foreach ($B in @("C:\Program Files\Google\Chrome\Application\chrome.exe", "C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe", "C:\Program Files\Mozilla Firefox\firefox.exe")) {
    if (Test-Path $B) { New-ItemProperty -Path $GpuPrefs -Name $B -Value "GpuPreference=1;" -PropertyType String -Force | Out-Null }
}
$MmBase = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks"
foreach ($Task in @("Games", "Playback", "Audio", "Pro Audio", "Distribution")) {
    $TP = "$MmBase\$Task"
    if (Test-Path $TP) {
        New-ItemProperty $TP -Name "Priority" -Value 6 -PropertyType DWord -Force | Out-Null
        if ($Task -in @("Games", "Playback")) { New-ItemProperty $TP -Name "GPU Priority" -Value 8 -PropertyType DWord -Force | Out-Null }
        if ($Task -in @("Playback", "Audio", "Pro Audio", "Distribution")) { New-ItemProperty $TP -Name "Scheduling Category" -Value "High" -PropertyType String -Force | Out-Null }
    }
}
New-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" -Name "SystemResponsiveness" -Value 10 -PropertyType DWord -Force | Out-Null
fsutil behavior set memoryusage 1 | Out-Null
fsutil behavior set disablelastaccess 3 | Out-Null
fsutil behavior set disable8dot3 1 | Out-Null

Write-Host "⚙️ [3/5] Writing passive IFEO priorities..." -ForegroundColor Yellow
$IfeoMap = @(
    @{ Exe = "dwm.exe"; Cpu = 3; Io = $null; Page = $null }, @{ Exe = "audiodg.exe"; Cpu = 3; Io = $null; Page = $null },
    @{ Exe = "explorer.exe"; Cpu = 6; Io = $null; Page = $null },
    @{ Exe = "SearchIndexer.exe"; Cpu = 1; Io = 0; Page = $null }, @{ Exe = "SearchHost.exe"; Cpu = 1; Io = 0; Page = $null },
    @{ Exe = "SearchProtocolHost.exe"; Cpu = 1; Io = 0; Page = $null }, @{ Exe = "SearchFilterHost.exe"; Cpu = 1; Io = 0; Page = $null },
    @{ Exe = "FSViewer.exe"; Cpu = 5; Io = 1; Page = 2 }
)
foreach ($I in $IfeoMap) {
    $P = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\$($I.Exe)\PerfOptions"
    if (-not (Test-Path $P)) { New-Item -Path $P -Force | Out-Null }
    New-ItemProperty $P -Name "CpuPriorityClass" -Value $I.Cpu -PropertyType DWord -Force | Out-Null
    if ($null -ne $I.Io) { New-ItemProperty $P -Name "IoPriority" -Value $I.Io -PropertyType DWord -Force | Out-Null }
    if ($null -ne $I.Page) { New-ItemProperty $P -Name "PagePriority" -Value $I.Page -PropertyType DWord -Force | Out-Null }
}
Write-Host "🧠 [4/5] Deploying Asymmetric Hybrid Controller (v10.4 FINAL)..." -ForegroundColor Yellow
$Dir = "C:\ProgramData\MediaPipeline"; if (-not (Test-Path $Dir)) { New-Item -Path $Dir -ItemType Directory -Force | Out-Null }
$WFile = "$Dir\PinMediaProcesses.ps1"
$WCode = @'
Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
public class ModernAffinity {
    [StructLayout(LayoutKind.Sequential)]
    public struct PROCESS_POWER_THROTTLING_STATE { public uint Version; public uint ControlMask; public uint StateMask; }
    [StructLayout(LayoutKind.Sequential)]
    public struct GROUP_AFFINITY {
        public ulong Mask; public ushort Group;
        [MarshalAs(UnmanagedType.ByValArray, SizeConst = 3)] public ushort[] Reserved;
    }
    [DllImport("kernel32.dll", SetLastError = true)]
    public static extern bool SetProcessInformation(IntPtr hProcess, int ProcessInformationClass, ref PROCESS_POWER_THROTTLING_STATE ProcessInformation, int ProcessInformationSize);
    [DllImport("kernel32.dll", SetLastError = true)]
    public static extern bool SetProcessDefaultCpuSetMasks(IntPtr Process, GROUP_AFFINITY[] CpuSetMasks, ushort CpuSetMaskCount);
    public static void SetEcoQos(IntPtr handle, bool enable) {
        var state = new PROCESS_POWER_THROTTLING_STATE { Version = 1, ControlMask = 1, StateMask = enable ? 1u : 0u };
        SetProcessInformation(handle, 4, ref state, Marshal.SizeOf(state));
    }
    public static void SetCpuSet(IntPtr handle, ulong mask) {
        if (mask == 0) { SetProcessDefaultCpuSetMasks(handle, null, 0); return; }
        var ga = new GROUP_AFFINITY[] { new GROUP_AFFINITY { Mask = mask, Group = 0, Reserved = new ushort[] { 0, 0, 0 } } };
        SetProcessDefaultCpuSetMasks(handle, ga, 1);
    }
}
"@

(Get-Process -Id $PID).PriorityClass = "Idle"
(Get-Process -Id $PID).ProcessorAffinity = 8388608
[ModernAffinity]::SetEcoQos((Get-Process -Id $PID).Handle, $true)
Start-Sleep -Seconds 2

$ShellProcs    = @("explorer", "ctfmon", "StartMenuExperienceHost", "ShellHost", "TextInputHost", "AsusHotkey", "AsusPTPService", "AsusOSD")
$LauncherProcs = @("steam", "steamwebhelper", "EpicGamesLauncher", "GalaxyClient")
$KeepIsolated  = $ShellProcs + $LauncherProcs
$ColdProcs     = @("FSViewer", "SumatraPDF", "notepad")
$LightProcs    = @("WmiPrvSE", "ipf_helper", "igfxCUIService", "igfxEM", "IntelCpHDCPSvc", "IntelCpHeciSvc", "jhi_service", "RstMwService", "OneApp.IGCC.WinService", "esrv", "esrv_svc", "SurSvc", "collector_service", "telemetry_agent", "Intel_PIE_Service", "PresentMonService", "ArmouryCrateControlInterface", "ArmouryCrateKeyControl", "AsusAppService", "AsusSystemAnalysis", "AsusSystemDiagnosis", "AsusCertService", "AsusLinkNear", "AsusLinkRemote", "AsusOptimization", "AsusOptimizationStartupTask", "ASUSSmartDisplayControl", "AsusSoftwareManager", "AsusSoftwareManagerAgent", "AsusSwitch", "DAX3API", "IntelAudioService", "RtkAudUService64", "NVDisplay.Container", "SearchIndexer", "SearchHost", "SearchProtocolHost", "SearchFilterHost", "msedgewebview2", "sihost", "RuntimeBroker", "ShellExperienceHost", "ApplicationFrameHost", "WidgetService", "Widgets", "SecurityHealthSystray")

$BootPass = 0
while ($true) {
    # 1. Sensitive bridges: full 24-core freedom (16777215) + soft CPU Sets hints + Auto QoS
    Get-Process -Name "dwm", "fontdrvhost" -ErrorAction SilentlyContinue | ForEach-Object { try { if ($_.ProcessorAffinity -ne 16777215) { $_.ProcessorAffinity = 16777215 }; [ModernAffinity]::SetCpuSet($_.Handle, 3846) } catch {} }
    Get-Process -Name "audiodg" -ErrorAction SilentlyContinue | ForEach-Object { try { if ($_.ProcessorAffinity -ne 16777215) { $_.ProcessorAffinity = 16777215 }; [ModernAffinity]::SetCpuSet($_.Handle, 61448) } catch {} }

    # 2. Noise sources: hard-pinned to isolated E-clusters away from Core 1 (GPU) & Core 7 (Audio)
    foreach ($P in $ShellProcs) { Get-Process -Name $P -ErrorAction SilentlyContinue | ForEach-Object { try { if ($_.ProcessorAffinity -ne 983105) { $_.ProcessorAffinity = 983105 } } catch {} } }
    foreach ($G in $LauncherProcs) { Get-Process -Name $G -ErrorAction SilentlyContinue | ForEach-Object { try { if ($_.ProcessorAffinity -ne 983040) { $_.ProcessorAffinity = 983040 }; [ModernAffinity]::SetEcoQos($_.Handle, $true) } catch {} } }

    # 3. AUTO-UNINHERIT: automatically restore all 24 cores (16777215) to any child process/game/browser launched from Explorer or Steam
    Get-Process -ErrorAction SilentlyContinue | ForEach-Object {
        try {
            if (((983040, 983105) -contains $_.ProcessorAffinity.ToInt64()) -and ($KeepIsolated -notcontains $_.ProcessName)) {
                $_.ProcessorAffinity = 16777215
            }
        } catch {}
    }

    # 4. Housekeeping pool: hardware EcoQoS on E-cores
    foreach ($L in $LightProcs) { Get-Process -Name $L -ErrorAction SilentlyContinue | ForEach-Object { try { if ($_.ProcessorAffinity -ne 16777215) { $_.ProcessorAffinity = 16777215 }; [ModernAffinity]::SetEcoQos($_.Handle, $true) } catch {} } }
    foreach ($C in $ColdProcs) { Get-Process -Name $C -ErrorAction SilentlyContinue | ForEach-Object { try { if ($_.ProcessorAffinity -ne 15728640) { $_.ProcessorAffinity = 15728640; $_.PriorityClass = "BelowNormal"; [ModernAffinity]::SetEcoQos($_.Handle, $true) } } catch {} } }
    if ($BootPass -eq 0) { $BootPass = 1; Start-Sleep -Seconds 5 } else { Start-Sleep -Seconds 30 }
}
'@
Set-Content -Path $WFile -Value $WCode -Encoding UTF8 -Force
$TName = "MediaPipeline_DwmAudio_Pin"
Stop-ScheduledTask -TaskName $TName -ErrorAction SilentlyContinue
Unregister-ScheduledTask -TaskName $TName -Confirm:$false -ErrorAction SilentlyContinue
Register-ScheduledTask -TaskName $TName -Action (New-ScheduledTaskAction -Execute "powershell.exe" -Argument "-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$WFile`"") -Trigger (New-ScheduledTaskTrigger -AtLogOn) -Principal (New-ScheduledTaskPrincipal -UserId "NT AUTHORITY\SYSTEM" -LogonType ServiceAccount -RunLevel Highest) -Settings (New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -ExecutionTimeLimit (New-TimeSpan -Days 365)) -Force | Out-Null
Start-ScheduledTask -TaskName $TName

Write-Host "🧹 [5/5] Disabling third-party background telemetry..." -ForegroundColor Yellow
foreach ($Svc in @("DSAService", "DSAUpdateService", "esrv_svc", "SurSvc")) { if (Get-Service $Svc -ErrorAction SilentlyContinue) { Stop-Service $Svc -Force -ErrorAction SilentlyContinue; Set-Service $Svc -StartupType Disabled -ErrorAction SilentlyContinue } }
$EdgePol = "HKLM:\SOFTWARE\Policies\Microsoft\Edge"; if (-not (Test-Path $EdgePol)) { New-Item -Path $EdgePol -Force | Out-Null }
New-ItemProperty $EdgePol -Name "StartupBoostEnabled" -Value 0 -PropertyType DWord -Force | Out-Null
New-ItemProperty $EdgePol -Name "BackgroundModeEnabled" -Value 0 -PropertyType DWord -Force | Out-Null
$Pri = "HKLM:\SYSTEM\CurrentControlSet\Services\PRI-Driver"; if (Test-Path $Pri) { New-ItemProperty $Pri -Name "Start" -Value 4 -PropertyType DWord -Force | Out-Null }
foreach ($T in @(@{P="\Microsoft\Windows\Flighting\FeatureConfig\";N="UsageDataReceiver"}, @{P="\Microsoft\Windows\Flighting\FeatureConfig\";N="ReconcileFeatures"}, @{P="\Microsoft\Windows\Flighting\OneSettings\";N="RefreshCache"}, @{P="\Microsoft\Windows\Windows Error Reporting\";N="QueueReporting"})) { if (Get-ScheduledTask -TaskPath $T.P -TaskName $T.N -ErrorAction SilentlyContinue) { Disable-ScheduledTask -TaskPath $T.P -TaskName $T.N -ErrorAction SilentlyContinue | Out-Null } }
Get-ScheduledTask -TaskPath "\" -ErrorAction SilentlyContinue | Where-Object { $_.TaskName -like "OneDrive Reporting Task*" } | ForEach-Object { Disable-ScheduledTask -TaskPath "\" -TaskName $_.TaskName -ErrorAction SilentlyContinue | Out-Null }

Write-Host "🏁 ASYMMETRIC HYBRID ROUTING v10.4 FINAL INSTALLED!" -ForegroundColor Cyan
