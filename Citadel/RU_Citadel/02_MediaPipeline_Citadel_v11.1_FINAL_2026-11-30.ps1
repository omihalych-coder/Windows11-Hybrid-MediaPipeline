# ==============================================================================
# 🚀 ФИНАЛЬНЫЙ ЭТАЛОННЫЙ МАСТЕР-СКРИПТ (v11.1 FINAL — CITADEL, SESSION BRIDGES & ZERO-LOOP)
# Версия: v11.1 FINAL | Дата: 2026-11-30
# Обязательное аппаратное условие: Intel Core i9-14900HX с отключённым Hyper-Threading (24 потока).
# Запускать от имени Администратора! (Сохранять на диск в кодировке UTF-8 с BOM).
# ==============================================================================

$CpuInfo = Get-CimInstance Win32_Processor -ErrorAction SilentlyContinue
if ($CpuInfo.NumberOfLogicalProcessors -ne 24) {
    throw "ОСТАНОВЛЕНО: Обнаружено $($CpuInfo.NumberOfLogicalProcessors) логических потоков вместо 24 (проверьте отключение Hyper-Threading в BIOS)!"
}

Write-Host "🚀 [1/5] Закрепление аппаратных прерываний по P-ядрам (Core 3 — Guard Core, Core 0 — резерв у IMC)..." -ForegroundColor Yellow
$DeviceMap = @(
    @{ Pattern = "*VEN_10DE&DEV_28E0*"; Bytes = [byte[]]@(0x02) }, # NVIDIA RTX 4060 -> Core 1 (Входной редут Цитадели)
    @{ Pattern = "*VEN_8086&DEV_A788*"; Bytes = [byte[]]@(0x06) }, # Intel UHD -> Core 1+2 (Вывод Цитадели)
    @{ Pattern = "*VEN_8086&DEV_7A70*"; Bytes = [byte[]]@(0x10) }, # Intel Wi-Fi 6E -> Core 4
    @{ Pattern = "*VEN_10EC&DEV_8168*"; Bytes = [byte[]]@(0x10) }, # Realtek Ethernet -> Core 4
    @{ Pattern = "*VEN_8086&DEV_7A60*"; Bytes = [byte[]]@(0x40) }, # Intel USB 3.20 (включая xHCI Bluetooth) -> Core 6
    @{ Pattern = "*VEN_8086&DEV_7A50*"; Bytes = [byte[]]@(0x80) }, # Intel Smart Sound -> Core 7 (Аудио-Цитадель)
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

Write-Host "🎨 [2/5] Единый DWM, Grayscale AA, непрерывность шин PCIe/Wi-Fi/USB/NVMe (AC) и MMCSS..." -ForegroundColor Yellow
New-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows\Dwm" -Name "OverlayTestMode" -Value 5 -PropertyType DWord -Force | Out-Null

$CtPath = "HKCU:\Software\Microsoft\Avalon.Graphics\DISPLAY1"
if (-not (Test-Path $CtPath)) { New-Item -Path $CtPath -Force | Out-Null }
New-ItemProperty -Path $CtPath -Name "ClearTypeLevel" -Value 0 -PropertyType DWord -Force | Out-Null
New-ItemProperty -Path $CtPath -Name "EnhancedContrastLevel" -Value 0 -PropertyType DWord -Force | Out-Null
New-ItemProperty -Path "HKCU:\Control Panel\Desktop" -Name "FontSmoothing" -Value "2" -PropertyType String -Force | Out-Null
New-ItemProperty -Path "HKCU:\Control Panel\Desktop" -Name "FontSmoothingType" -Value 1 -PropertyType DWord -Force | Out-Null

$NvmeApst = "HKLM:\SYSTEM\CurrentControlSet\Control\Power\PowerSettings\0012ee47-9041-4b5d-9b77-535fba8b1442\d639518a-e56d-4345-8af2-b9f32fb26109"
if (Test-Path $NvmeApst) { New-ItemProperty -Path $NvmeApst -Name "Attributes" -Value 2 -PropertyType DWord -Force | Out-Null }
powercfg /setacvalueindex SCHEME_CURRENT SUB_PCIEXPRESS ASPM 0 | Out-Null
powercfg /setacvalueindex SCHEME_CURRENT 2a737441-1930-4402-8d77-b2bebba308a3 48e6b7a6-50f5-4782-a5d4-53bb8f07e226 0 | Out-Null
powercfg /setacvalueindex SCHEME_CURRENT SUB_DISK DISKIDLE 0 | Out-Null
powercfg /setacvalueindex SCHEME_CURRENT 0012ee47-9041-4b5d-9b77-535fba8b1442 d639518a-e56d-4345-8af2-b9f32fb26109 0 | Out-Null
powercfg /setactive SCHEME_CURRENT | Out-Null

Get-NetAdapter | Where-Object { $_.InterfaceDescription -like "*AX211*" -or $_.InterfaceDescription -like "*Wi-Fi 6E*" } | ForEach-Object {
    Set-NetAdapterAdvancedProperty -Name $_.Name -RegistryKeyword "MIMOPowerSaveMode" -RegistryValue 3 -ErrorAction SilentlyContinue
    Set-NetAdapterAdvancedProperty -Name $_.Name -RegistryKeyword "ThroughputBoosterEnabled" -RegistryValue 0 -ErrorAction SilentlyContinue
}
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
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\FileSystem" -Name "NtfsDisableLastAccessUpdate" -Value 0x80000003 -Type DWord -Force
fsutil behavior set disablelastaccess 3 | Out-Null
fsutil behavior set disable8dot3 1 | Out-Null

Write-Host "⚙️ [3/5] Запись пассивных приоритетов IFEO и HIGHDPIAWARE..." -ForegroundColor Yellow
$IfeoMap = @(
    @{ Exe = "dwm.exe"; Cpu = 3; Io = $null; Page = $null }, @{ Exe = "audiodg.exe"; Cpu = 3; Io = $null; Page = $null },
    @{ Exe = "explorer.exe"; Cpu = 6; Io = $null; Page = $null },
    @{ Exe = "SearchIndexer.exe"; Cpu = 1; Io = 0; Page = $null }, @{ Exe = "SearchHost.exe"; Cpu = 1; Io = 0; Page = $null },
    @{ Exe = "SearchProtocolHost.exe"; Cpu = 1; Io = 0; Page = $null }, @{ Exe = "SearchFilterHost.exe"; Cpu = 1; Io = 0; Page = $null },
    @{ Exe = "0.exe"; Cpu = 5; Io = 1; Page = 2 }, @{ Exe = "FSViewer.exe"; Cpu = 5; Io = 1; Page = 2 }
)
foreach ($I in $IfeoMap) {
    $P = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\$($I.Exe)\PerfOptions"
    if (-not (Test-Path $P)) { New-Item -Path $P -Force | Out-Null }
    New-ItemProperty $P -Name "CpuPriorityClass" -Value $I.Cpu -PropertyType DWord -Force | Out-Null
    if ($null -ne $I.Io) { New-ItemProperty $P -Name "IoPriority" -Value $I.Io -PropertyType DWord -Force | Out-Null }
    if ($null -ne $I.Page) { New-ItemProperty $P -Name "PagePriority" -Value $I.Page -PropertyType DWord -Force | Out-Null }
}
$Compat = "HKCU:\Software\Microsoft\Windows NT\CurrentVersion\AppCompatFlags\Layers"
if (-not (Test-Path $Compat)) { New-Item -Path $Compat -Force | Out-Null }
New-ItemProperty $Compat -Name "D:\0\0.exe" -Value "~ HIGHDPIAWARE" -PropertyType String -Force | Out-Null

Write-Host "🧠 [4/5] Развёртывание Zero-Loop One-Shot + Сессионные мосты (v11.1) + Событийный триггер звука..." -ForegroundColor Yellow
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

$Me = Get-Process -Id $PID
$Me.PriorityClass = "Idle"
$Me.ProcessorAffinity = 8388608
[ModernAffinity]::SetEcoQos($Me.Handle, $true)

$DisplayHelpers  = @("igfxCUIService", "IntelCpHDCPSvc", "IntelCpHeciSvc", "OneApp.IGCC.WinService", "ASUSSmartDisplayControl")
$AudioHelpers    = @("DAX3API", "IntelAudioService", "RtkAudUService64")
$DisplayBridges  = @("igfxEM", "AsusOSD")
$ShellProcs      = @("explorer", "ctfmon", "StartMenuExperienceHost", "ShellHost", "TextInputHost", "AsusHotkey", "AsusPTPService", "sihost", "RuntimeBroker", "ShellExperienceHost", "ApplicationFrameHost", "SearchHost", "SecurityHealthSystray")
$LauncherProcs   = @("steam", "steamwebhelper", "EpicGamesLauncher", "GalaxyClient")
$ColdProcs       = @("0", "FSViewer", "SumatraPDF", "notepad")
$LightProcs      = @("WmiPrvSE", "WUDFHost", "ipf_helper", "jhi_service", "RstMwService", "esrv", "esrv_svc", "SurSvc", "collector_service", "telemetry_agent", "Intel_PIE_Service", "PresentMonService", "ArmouryCrateControlInterface", "ArmouryCrateKeyControl", "AsusAppService", "AsusSystemAnalysis", "AsusSystemDiagnosis", "AsusCertService", "AsusLinkNear", "AsusLinkRemote", "AsusOptimization", "AsusOptimizationStartupTask", "AsusSoftwareManager", "AsusSoftwareManagerAgent", "AsusSwitch", "SearchIndexer", "SearchProtocolHost", "SearchFilterHost", "msedgewebview2", "WidgetService", "Widgets", "WidgetBoard", "MicrosoftStartFeedProvider", "CrossDeviceResume", "FileCoAuth", "OneDrive.Sync.Service")

foreach ($Delay in @(5, 35)) {
    Start-Sleep -Seconds $Delay

    # 1. Визуальная Цитадель (DWM -> 3846) и Шрифтовой сессионный мост (fontdrvhost -> 986886 = 3846 + E3)
    Get-Process -Name "dwm" -ErrorAction SilentlyContinue | ForEach-Object {
        try { $_.ProcessorAffinity = 16777215; [ModernAffinity]::SetCpuSet($_.Handle, 3846) } catch {}
    }
    Get-Process -Name "fontdrvhost" -ErrorAction SilentlyContinue | ForEach-Object {
        try { $_.ProcessorAffinity = 16777215; [ModernAffinity]::SetCpuSet($_.Handle, 986886) } catch {}
    }

    # 2. Локальная Аудио-Цитадель (audiodg -> 61568)
    Get-Process -Name "audiodg" -ErrorAction SilentlyContinue | ForEach-Object {
        try { $_.ProcessorAffinity = 16777215; [ModernAffinity]::SetCpuSet($_.Handle, 61568) } catch {}
    }
    # 3. Локальные дисплейные (E1 = 3840) и аудио-помощники (E2 = 61440) без EcoQoS
    foreach ($D in $DisplayHelpers) {
        Get-Process -Name $D -ErrorAction SilentlyContinue | ForEach-Object {
            try { $_.ProcessorAffinity = 16777215; [ModernAffinity]::SetCpuSet($_.Handle, 3840); [ModernAffinity]::SetEcoQos($_.Handle, $false) } catch {}
        }
    }
    foreach ($A in $AudioHelpers) {
        Get-Process -Name $A -ErrorAction SilentlyContinue | ForEach-Object {
            try { $_.ProcessorAffinity = 16777215; [ModernAffinity]::SetCpuSet($_.Handle, 61440); [ModernAffinity]::SetEcoQos($_.Handle, $false) } catch {}
        }
    }

    # 4. Двусторонние сессионные мосты (E1+E3 = 986880 и E2+E3 = 1044480 без EcoQoS)
    foreach ($DB in $DisplayBridges) {
        Get-Process -Name $DB -ErrorAction SilentlyContinue | ForEach-Object {
            try { $_.ProcessorAffinity = 16777215; [ModernAffinity]::SetCpuSet($_.Handle, 986880); [ModernAffinity]::SetEcoQos($_.Handle, $false) } catch {}
        }
    }
    Get-CimInstance Win32_Process -Filter "Name='NVDisplay.Container.exe'" -ErrorAction SilentlyContinue | ForEach-Object {
        $p = Get-Process -Id $_.ProcessId -ErrorAction SilentlyContinue
        if ($p) {
            if ($_.CommandLine -like "*Session*") {
                try { $p.ProcessorAffinity = 16777215; [ModernAffinity]::SetCpuSet($p.Handle, 986880); [ModernAffinity]::SetEcoQos($p.Handle, $false) } catch {}
            } else {
                try { $p.ProcessorAffinity = 16777215; [ModernAffinity]::SetCpuSet($p.Handle, 15728640); [ModernAffinity]::SetEcoQos($p.Handle, $true) } catch {}
            }
        }
    }
    Get-CimInstance Win32_Process -Filter "Name='RtkAudUService64.exe'" -ErrorAction SilentlyContinue | ForEach-Object {
        if ($_.CommandLine -like "*-background*") {
            $p = Get-Process -Id $_.ProcessId -ErrorAction SilentlyContinue
            if ($p) { try { $p.ProcessorAffinity = 16777215; [ModernAffinity]::SetCpuSet($p.Handle, 1044480); [ModernAffinity]::SetEcoQos($p.Handle, $false) } catch {} }
        }
    }

    # 5. Интерактивная оболочка и нативные UI-брокеры -> E3 (983040)
    foreach ($P in $ShellProcs) {
        Get-Process -Name $P -ErrorAction SilentlyContinue | ForEach-Object {
            try { $_.ProcessorAffinity = 16777215; [ModernAffinity]::SetCpuSet($_.Handle, 983040) } catch {}
        }
    }
    foreach ($G in $LauncherProcs) {
        Get-Process -Name $G -ErrorAction SilentlyContinue | ForEach-Object {
            try { $_.ProcessorAffinity = 16777215; [ModernAffinity]::SetCpuSet($_.Handle, 983040); [ModernAffinity]::SetEcoQos($_.Handle, $true) } catch {}
        }
    }

    # 6. Изолированный фоновый пул и холодные просмотрщики -> E4 (15728640) + EcoQoS
    foreach ($L in $LightProcs) {
        Get-Process -Name $L -ErrorAction SilentlyContinue | ForEach-Object {
            try { $_.ProcessorAffinity = 16777215; [ModernAffinity]::SetCpuSet($_.Handle, 15728640); [ModernAffinity]::SetEcoQos($_.Handle, $true) } catch {}
        }
    }
    foreach ($C in $ColdProcs) {
        Get-Process -Name $C -ErrorAction SilentlyContinue | ForEach-Object {
            try { $_.ProcessorAffinity = 15728640; $_.PriorityClass = "BelowNormal"; [ModernAffinity]::SetEcoQos($_.Handle, $true) } catch {}
        }
    }
}
'@
[System.IO.File]::WriteAllText($WFile, $WCode, [System.Text.UTF8Encoding]::new($true))

$AudioHook = "$Dir\PinAudioOnEvent.ps1"
$HookCode = @'
Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
public class AudioHookApi {
    [StructLayout(LayoutKind.Sequential)]
    public struct GROUP_AFFINITY { public ulong Mask; public ushort Group; [MarshalAs(UnmanagedType.ByValArray, SizeConst = 3)] public ushort[] Reserved; }
    [DllImport("kernel32.dll", SetLastError = true)]
    public static extern bool SetProcessDefaultCpuSetMasks(IntPtr Process, GROUP_AFFINITY[] CpuSetMasks, ushort CpuSetMaskCount);
    public static void SetCpuSet(IntPtr handle, ulong mask) {
        var ga = new GROUP_AFFINITY[] { new GROUP_AFFINITY { Mask = mask, Group = 0, Reserved = new ushort[] { 0, 0, 0 } } };
        SetProcessDefaultCpuSetMasks(handle, ga, 1);
    }
}
"@
Get-Process -Name "audiodg" -ErrorAction SilentlyContinue | ForEach-Object {
    try { $_.ProcessorAffinity = 16777215; [AudioHookApi]::SetCpuSet($_.Handle, 61568) } catch {}
}
'@
[System.IO.File]::WriteAllText($AudioHook, $HookCode, [System.Text.UTF8Encoding]::new($true))

$TName = "MediaPipeline_DwmAudio_Pin"
Stop-ScheduledTask -TaskName $TName -ErrorAction SilentlyContinue
Unregister-ScheduledTask -TaskName $TName -Confirm:$false -ErrorAction SilentlyContinue
Register-ScheduledTask -TaskName $TName -Action (New-ScheduledTaskAction -Execute "powershell.exe" -Argument "-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$WFile`"") -Trigger (New-ScheduledTaskTrigger -AtLogOn) -Principal (New-ScheduledTaskPrincipal -UserId "NT AUTHORITY\SYSTEM" -LogonType ServiceAccount -RunLevel Highest) -Settings (New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -ExecutionTimeLimit (New-TimeSpan -Minutes 2)) -Force | Out-Null
Start-ScheduledTask -TaskName $TName

$CIMTrigger = Get-CimClass -ClassName MSFT_TaskEventTrigger -Namespace Root/Microsoft/Windows/TaskScheduler
$Trigger = New-CimInstance -CimClass $CIMTrigger -ClientOnly
$Trigger.Subscription = "<QueryList><Query Id='0' Path='Microsoft-Windows-Audio/Operational'><Select Path='Microsoft-Windows-Audio/Operational'>*</Select></Query></QueryList>"
$Trigger.Enabled = $true
$TEventName = "MediaPipeline_AudioEvent_Pin"
Unregister-ScheduledTask -TaskName $TEventName -Confirm:$false -ErrorAction SilentlyContinue
Register-ScheduledTask -TaskName $TEventName -Action (New-ScheduledTaskAction -Execute "powershell.exe" -Argument "-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$AudioHook`"") -Trigger $Trigger -Principal (New-ScheduledTaskPrincipal -UserId "NT AUTHORITY\SYSTEM" -LogonType ServiceAccount -RunLevel Highest) -Settings (New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -MultipleInstances IgnoreNew -ExecutionTimeLimit (New-TimeSpan -Seconds 30)) -Force | Out-Null
Start-ScheduledTask -TaskName $TEventName

Write-Host "🧹 [5/5] Отключение сторонней фоновой телеметрии..." -ForegroundColor Yellow
foreach ($Svc in @("DSAService", "DSAUpdateService", "esrv_svc", "SurSvc")) { if (Get-Service $Svc -ErrorAction SilentlyContinue) { Stop-Service $Svc -Force -ErrorAction SilentlyContinue; Set-Service $Svc -StartupType Disabled -ErrorAction SilentlyContinue } }
$EdgePol = "HKLM:\SOFTWARE\Policies\Microsoft\Edge"; if (-not (Test-Path $EdgePol)) { New-Item -Path $EdgePol -Force | Out-Null }
New-ItemProperty $EdgePol -Name "StartupBoostEnabled" -Value 0 -PropertyType DWord -Force | Out-Null
New-ItemProperty $EdgePol -Name "BackgroundModeEnabled" -Value 0 -PropertyType DWord -Force | Out-Null
$Pri = "HKLM:\SYSTEM\CurrentControlSet\Services\PRI-Driver"; if (Test-Path $Pri) { New-ItemProperty $Pri -Name "Start" -Value 4 -PropertyType DWord -Force | Out-Null }
foreach ($T in @(@{P="\Microsoft\Windows\Flighting\FeatureConfig\";N="UsageDataReceiver"}, @{P="\Microsoft\Windows\Flighting\FeatureConfig\";N="ReconcileFeatures"}, @{P="\Microsoft\Windows\Flighting\OneSettings\";N="RefreshCache"}, @{P="\Microsoft\Windows\Windows Error Reporting\";N="QueueReporting"})) { if (Get-ScheduledTask -TaskPath $T.P -TaskName $T.N -ErrorAction SilentlyContinue) { Disable-ScheduledTask -TaskPath $T.P -TaskName $T.N -ErrorAction SilentlyContinue | Out-Null } }
Get-ScheduledTask -TaskPath "\" -ErrorAction SilentlyContinue | Where-Object { $_.TaskName -like "OneDrive Reporting Task*" } | ForEach-Object { Disable-ScheduledTask -TaskPath "\" -TaskName $_.TaskName -ErrorAction SilentlyContinue | Out-Null }

Write-Host "🏁 ФИНАЛЬНЫЙ МАСТЕР-СКРИПТ v11.1 FINAL СОХРАНЁН И ЗАПУЩЕН!" -ForegroundColor Cyan
