# ==============================================================================
# 🏰 ЕДИНЫЙ МАСТЕР-СКРИПТ: CITADEL COHESION (v11.2 — ПОЛНАЯ АВТОНОМНАЯ СБОРКА)
# Назначение: Полная настройка шин AC, тракта вывода/диска, 7 шлюзов IRQ, 5 мостов сеанса,
#             событийного хука звука и 3-проходного контроллера с 4 дорожками E4.
# Использование: .\Citadel_Cohesion_Master_v11.2_RU.ps1 [-Rollback]
# Сохранять на диск в кодировке UTF-8 с BOM! Запускать от имени Администратора.
# ==============================================================================
param([switch]$Rollback)

$ErrorActionPreference = "SilentlyContinue"
$WDir  = "C:\ProgramData\MediaPipeline"
$WFile = "$WDir\PinMediaProcesses.ps1"
$AFile = "$WDir\PinAudioFast.ps1"
$LowIoTargets = @("esrv_svc.exe", "esrv.exe", "telemetry_agent.exe", "OneDrive.exe", "OneDrive.Sync.Service.exe", "msedgewebview2.exe")

if ($Rollback) {
    Write-Host "⏪ Полный откат Citadel Cohesion v11.2 к заводским настройкам Windows..." -ForegroundColor Yellow

    # 1. Восстановление энергосбережения шин (AC)
    powercfg /setacvalueindex SCHEME_CURRENT SUB_PCIEXPRESS ASPM 2
    powercfg /setacvalueindex SCHEME_CURRENT 2a737441-1930-4402-8d77-b2bebba308a3 48e6b7a6-50f5-4782-a5d4-53bb8f07e226 1
    powercfg /setacvalueindex SCHEME_CURRENT 0012ee47-9041-4b5d-9b77-535fba8b1442 d639518a-e56d-4345-8af2-b9f32fb26109 1
    powercfg /setactive SCHEME_CURRENT

    # 2. Возврат MPO и очистка IFEO IoPriority
    Remove-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\Dwm" -Name "OverlayTestMode"
    foreach ($Exe in $LowIoTargets) {
        $P = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\$Exe"
        if (Test-Path $P) { Remove-Item -Path $P -Recurse -Force }
    }

    # 3. Удаление привязки IRQ (возврат к штатному распределению Windows)
    foreach ($Bus in @("HKLM:\SYSTEM\CurrentControlSet\Enum\PCI", "HKLM:\SYSTEM\CurrentControlSet\Enum\HDAUDIO")) {
        Get-ChildItem $Bus | ForEach-Object {
            Get-ChildItem $_.PSPath | Where-Object { Test-Path (Join-Path $_.PSPath "Device Parameters") } | ForEach-Object {
                $Pol = Join-Path $_.PSPath "Device Parameters\Interrupt Management\Affinity Policy"
                if (Test-Path $Pol) {
                    Remove-ItemProperty -Path $Pol -Name "DevicePolicy"
                    Remove-ItemProperty -Path $Pol -Name "AssignmentSetOverride"
                }
            }
        }
    }

    # 4. Удаление задач планировщика и возврат стандартной Affinity процессов
    Unregister-ScheduledTask -TaskName "MediaPipeline_DwmAudio_Pin" -Confirm:$false
    Unregister-ScheduledTask -TaskName "MediaPipeline_AudioEvent_Pin" -Confirm:$false
    Get-Process | ForEach-Object { try { $_.ProcessorAffinity = 16777215 } catch {} }
    Restart-Service -Name "esrv_svc" -Force
    Write-Host "✅ Полный откат выполнен. Перезагрузите ПК для сброса аппаратных IRQ." -ForegroundColor Green
    return
}
Write-Host "⚡ [1/5] Настройка непрерывности шин от сети AC (PCIe ASPM, USB, NVMe APST, Wi-Fi)..." -ForegroundColor Cyan
powercfg /setacvalueindex SCHEME_CURRENT SUB_PCIEXPRESS ASPM 0
powercfg /setacvalueindex SCHEME_CURRENT 2a737441-1930-4402-8d77-b2bebba308a3 48e6b7a6-50f5-4782-a5d4-53bb8f07e226 0
powercfg /setacvalueindex SCHEME_CURRENT 0012ee47-9041-4b5d-9b77-535fba8b1442 d639518a-e56d-4345-8af2-b9f32fb26109 0
powercfg /setactive SCHEME_CURRENT

Get-ChildItem "HKLM:\SYSTEM\CurrentControlSet\Control\Class\{4d36e972-e325-11ce-bfc1-08002be10318}" | ForEach-Object {
    if ((Get-ItemProperty $_.PSPath).DriverDesc -like "*Wi-Fi 6E AX211*") {
        New-ItemProperty -Path $_.PSPath -Name "MIMOPowerSaveMode" -Value 3 -PropertyType DWord -Force | Out-Null
    }
}

Write-Host "🖥️ [2/5] Прямая трасса вывода (MPO Off) и изоляция IoPriority=0 для 6 дисковых писцов..." -ForegroundColor Cyan
if (-not (Test-Path "HKLM:\SOFTWARE\Microsoft\Windows\Dwm")) { New-Item -Path "HKLM:\SOFTWARE\Microsoft\Windows\Dwm" -Force | Out-Null }
New-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\Dwm" -Name "OverlayTestMode" -Value 5 -PropertyType DWord -Force | Out-Null

foreach ($Exe in $LowIoTargets) {
    $P = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\$Exe\PerfOptions"
    if (-not (Test-Path $P)) { New-Item -Path $P -Force | Out-Null }
    New-ItemProperty -Path $P -Name "CpuPriorityClass" -Value 1 -PropertyType DWord -Force | Out-Null
    New-ItemProperty -Path $P -Name "IoPriority" -Value 0 -PropertyType DWord -Force | Out-Null
}
Restart-Service -Name "esrv_svc" -Force

Write-Host "🛡️ [3/5] Изоляция всех 7 аппаратных шлюзов IRQ (Core 0 и Core 3 остаются чистыми)..." -ForegroundColor Cyan
$IrqMap = @(
    @{ Pat = "*VEN_10DE&DEV_28E0*"; Bytes = [byte[]]@(0x02); Label = "NVIDIA RTX 4060 (Core 1)" },
    @{ Pat = "*VEN_8086&DEV_A788*"; Bytes = [byte[]]@(0x06); Label = "Intel UHD Graphics (Core 1+2)" },
    @{ Pat = "*VEN_8086&DEV_7A70*"; Bytes = [byte[]]@(0x10); Label = "Intel Wi-Fi 6E AX211 (Core 4)" },
    @{ Pat = "*VEN_10EC&DEV_8168*"; Bytes = [byte[]]@(0x10); Label = "Realtek Ethernet (Core 4)" },
    @{ Pat = "*VEN_144D&DEV_A80C*"; Bytes = [byte[]]@(0x20); Label = "Samsung NVMe MSI-X (Core 5)" },
    @{ Pat = "*VEN_8086&DEV_7A60*"; Bytes = [byte[]]@(0x40); Label = "Intel USB 3.20 xHCI (Core 6)" },
    @{ Pat = "*VEN_8086&DEV_7A50*"; Bytes = [byte[]]@(0x80); Label = "Intel Smart Sound DSP (Core 7)" },
    @{ Pat = "*VEN_10DE&DEV_22BE*"; Bytes = [byte[]]@(0x80); Label = "NVIDIA HDMI Audio (Core 7)" }
)
$NeedReboot = $false
foreach ($Bus in @("HKLM:\SYSTEM\CurrentControlSet\Enum\PCI", "HKLM:\SYSTEM\CurrentControlSet\Enum\HDAUDIO")) {
    Get-ChildItem $Bus | ForEach-Object {
        $Dev = $_
        foreach ($Item in $IrqMap) {
            if ($Dev.Name -like $Item.Pat -or ($Bus -like "*HDAUDIO" -and $Dev.Name -like "*VEN_10DE*" -and $Item.Pat -eq "*VEN_10DE&DEV_22BE*")) {
                Get-ChildItem $Dev.PSPath | Where-Object { Test-Path (Join-Path $_.PSPath "Device Parameters") } | ForEach-Object {
                    $Pol = Join-Path $_.PSPath "Device Parameters\Interrupt Management\Affinity Policy"
                    $Cur = (Get-ItemProperty $Pol -Name "AssignmentSetOverride").AssignmentSetOverride
                    if (-not $Cur -or ($Cur[0] -ne $Item.Bytes[0])) {
                        if (-not (Test-Path $Pol)) { New-Item -Path $Pol -Force | Out-Null }
                        New-ItemProperty -Path $Pol -Name "DevicePolicy" -Value 4 -PropertyType DWord -Force | Out-Null
                        New-ItemProperty -Path $Pol -Name "AssignmentSetOverride" -Value $Item.Bytes -PropertyType Binary -Force | Out-Null
                        Write-Host ("   -> Закреплено: {0} -> 0x{1:X2}" -f $Item.Label, $Item.Bytes[0]) -ForegroundColor Yellow
                        $NeedReboot = $true
                    }
                }
            }
        }
    }
}
Write-Host "🧠 [4/5] Запись 3-проходного контроллера (5s+35s+95s, PT5M, 4 дорожки E4) и событийного хука звука..." -ForegroundColor Cyan
if (-not (Test-Path $WDir)) { New-Item -Path $WDir -ItemType Directory -Force | Out-Null }

$WorkerCode = @'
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

$Me = Get-Process -Id $PID; $Me.PriorityClass = "Idle"; $Me.ProcessorAffinity = 8388608; [ModernAffinity]::SetEcoQos($Me.Handle, $true)
$DisplayHelpers  = @("igfxCUIService", "IntelCpHDCPSvc", "IntelCpHeciSvc", "OneApp.IGCC.WinService", "ASUSSmartDisplayControl")
$AudioHelpers    = @("DAX3API", "IntelAudioService", "RtkAudUService64")
$DisplayBridges  = @("igfxEM", "AsusOSD")
$ShellProcs      = @("explorer", "ctfmon", "StartMenuExperienceHost", "ShellHost", "TextInputHost", "AsusHotkey", "AsusPTPService", "sihost", "RuntimeBroker", "ShellExperienceHost", "ApplicationFrameHost", "SearchHost", "SecurityHealthSystray")
$LauncherProcs   = @("steam", "steamwebhelper", "EpicGamesLauncher", "GalaxyClient")
$ColdProcs       = @("0", "FSViewer", "SumatraPDF", "notepad")
$LightProcs      = @("OneDrive", "DataExchangeHost", "backgroundTaskHost", "LockApp", "ipfsvc", "IntelSoftwareAssetManagerService", "ThunderboltService", "WMIRegistrationService", "WmiPrvSE", "unsecapp", "WmiApSrv", "WUDFHost", "ipf_helper", "jhi_service", "RstMwService", "esrv", "esrv_svc", "SurSvc", "collector_service", "telemetry_agent", "Intel_PIE_Service", "PresentMonService", "ArmouryCrateControlInterface", "ArmouryCrateKeyControl", "AsusAppService", "AsusSystemAnalysis", "AsusSystemDiagnosis", "AsusCertService", "AsusLinkNear", "AsusLinkRemote", "AsusOptimization", "AsusOptimizationStartupTask", "AsusSoftwareManager", "AsusSoftwareManagerAgent", "AsusSwitch", "SearchIndexer", "SearchProtocolHost", "SearchFilterHost", "msedgewebview2", "WidgetService", "Widgets", "WidgetBoard", "MicrosoftStartFeedProvider", "CrossDeviceResume", "FileCoAuth", "OneDrive.Sync.Service")
$Lane20 = @("WUDFHost","NVDisplay.Container","PresentMonService","IntelAudioService")
$Lane21 = @("SurSvc","collector_service","esrv","esrv_svc","WmiPrvSE","unsecapp","WmiApSrv","ipf_helper","ipfsvc","IntelSoftwareAssetManagerService","telemetry_agent")
$Lane22 = @("SearchIndexer","OneDrive","OneDrive.Sync.Service","RstMwService")
foreach ($Delay in @(5, 35, 95)) {
    Start-Sleep -Seconds $Delay
    Get-Process -Name "dwm" -ErrorAction SilentlyContinue | ForEach-Object { try { $_.ProcessorAffinity = 16777215; [ModernAffinity]::SetCpuSet($_.Handle, 3846) } catch {} }
    Get-Process -Name "fontdrvhost" -ErrorAction SilentlyContinue | ForEach-Object { try { $_.ProcessorAffinity = 16777215; [ModernAffinity]::SetCpuSet($_.Handle, 986886) } catch {} }
    Get-Process -Name "audiodg" -ErrorAction SilentlyContinue | ForEach-Object { try { $_.ProcessorAffinity = 16777215; [ModernAffinity]::SetCpuSet($_.Handle, 61568) } catch {} }
    foreach ($D in $DisplayHelpers) { Get-Process -Name $D -ErrorAction SilentlyContinue | ForEach-Object { try { $_.ProcessorAffinity = 16777215; [ModernAffinity]::SetCpuSet($_.Handle, 3840); [ModernAffinity]::SetEcoQos($_.Handle, $false) } catch {} } }
    foreach ($A in $AudioHelpers) { Get-Process -Name $A -ErrorAction SilentlyContinue | ForEach-Object { try { $_.ProcessorAffinity = 16777215; [ModernAffinity]::SetCpuSet($_.Handle, 61440); [ModernAffinity]::SetEcoQos($_.Handle, $false) } catch {} } }
    foreach ($DB in $DisplayBridges) { Get-Process -Name $DB -ErrorAction SilentlyContinue | ForEach-Object { try { $_.ProcessorAffinity = 16777215; [ModernAffinity]::SetCpuSet($_.Handle, 986880); [ModernAffinity]::SetEcoQos($_.Handle, $false) } catch {} } }
    Get-CimInstance Win32_Process -Filter "Name='NVDisplay.Container.exe'" -ErrorAction SilentlyContinue | ForEach-Object {
        $p = Get-Process -Id $_.ProcessId -ErrorAction SilentlyContinue
        if ($p) {
            if ($_.CommandLine -like "*Session*") { try { $p.ProcessorAffinity = 16777215; [ModernAffinity]::SetCpuSet($p.Handle, 986880); [ModernAffinity]::SetEcoQos($p.Handle, $false) } catch {} }
            else { try { $p.ProcessorAffinity = 16777215; [ModernAffinity]::SetCpuSet($p.Handle, 1048576); [ModernAffinity]::SetEcoQos($p.Handle, $true) } catch {} }
        }
    }
    Get-CimInstance Win32_Process -Filter "Name='RtkAudUService64.exe'" -ErrorAction SilentlyContinue | ForEach-Object {
        if ($_.CommandLine -like "*-background*") {
            $p = Get-Process -Id $_.ProcessId -ErrorAction SilentlyContinue
            if ($p) { try { $p.ProcessorAffinity = 16777215; [ModernAffinity]::SetCpuSet($p.Handle, 1044480); [ModernAffinity]::SetEcoQos($p.Handle, $false) } catch {} }
        }
    }
    foreach ($P in $ShellProcs) { Get-Process -Name $P -ErrorAction SilentlyContinue | ForEach-Object { try { $_.ProcessorAffinity = 16777215; [ModernAffinity]::SetCpuSet($_.Handle, 983040) } catch {} } }
    foreach ($G in $LauncherProcs) { Get-Process -Name $G -ErrorAction SilentlyContinue | ForEach-Object { try { $_.ProcessorAffinity = 16777215; [ModernAffinity]::SetCpuSet($_.Handle, 983040); [ModernAffinity]::SetEcoQos($_.Handle, $true) } catch {} } }
    foreach ($L in $LightProcs) {
        $TargetMask = if ($L -in $Lane20) { 1048576 } elseif ($L -in $Lane21) { 2097152 } elseif ($L -in $Lane22) { 4194304 } else { 8388608 }
        Get-Process -Name $L -ErrorAction SilentlyContinue | ForEach-Object { try { $_.ProcessorAffinity = 16777215; [ModernAffinity]::SetCpuSet($_.Handle, $TargetMask); [ModernAffinity]::SetEcoQos($_.Handle, $true) } catch {} }
    }
    foreach ($C in $ColdProcs) { Get-Process -Name $C -ErrorAction SilentlyContinue | ForEach-Object { try { $_.ProcessorAffinity = 8388608; $_.PriorityClass = "BelowNormal"; [ModernAffinity]::SetEcoQos($_.Handle, $true) } catch {} } }
    Get-Process -Name "esrv_svc","esrv" -ErrorAction SilentlyContinue | ForEach-Object { try { $_.ProcessorAffinity = 2097152 } catch {} }
    Get-Process -Name "AsusAppService","AsusSoftwareManagerAgent" -ErrorAction SilentlyContinue | ForEach-Object { try { $_.ProcessorAffinity = 8388608 } catch {} }
}
'@

$AudioHookCode = @'
Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
public class FastAud {
    [StructLayout(LayoutKind.Sequential)] public struct GROUP_AFFINITY { public ulong Mask; public ushort Group; [MarshalAs(UnmanagedType.ByValArray, SizeConst = 3)] public ushort[] Reserved; }
    [DllImport("kernel32.dll", SetLastError = true)] public static extern bool SetProcessDefaultCpuSetMasks(IntPtr Process, GROUP_AFFINITY[] CpuSetMasks, ushort CpuSetMaskCount);
    public static void Pin(IntPtr h, ulong m) { var g = new GROUP_AFFINITY[] { new GROUP_AFFINITY { Mask = m, Group = 0, Reserved = new ushort[] { 0, 0, 0 } } }; SetProcessDefaultCpuSetMasks(h, g, 1); }
}
"@
Get-Process -Name "audiodg" -ErrorAction SilentlyContinue | ForEach-Object { try { $_.ProcessorAffinity = 16777215; [FastAud]::Pin($_.Handle, 61568) } catch {} }
'@

[System.IO.File]::WriteAllText($WFile, $WorkerCode, [System.Text.UTF8Encoding]::new($true))
[System.IO.File]::WriteAllText($AFile, $AudioHookCode, [System.Text.UTF8Encoding]::new($true))

Write-Host "⏱️ [5/5] Регистрация задач планировщика (Zero-Loop PT5M + Event Audio Hook)..." -ForegroundColor Cyan
$ActMain  = New-ScheduledTaskAction -Execute "powershell.exe" -Argument "-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$WFile`""
$TrigBoot = New-ScheduledTaskTrigger -AtStartup
$TrigLog  = New-ScheduledTaskTrigger -AtLogOn
$SetMain  = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -ExecutionTimeLimit (New-TimeSpan -Minutes 5) -MultipleInstances IgnoreNew
Register-ScheduledTask -TaskName "MediaPipeline_DwmAudio_Pin" -Action $ActMain -Trigger @($TrigBoot, $TrigLog) -Settings $SetMain -User "SYSTEM" -RunLevel Highest -Force | Out-Null

$ActAud   = New-ScheduledTaskAction -Execute "powershell.exe" -Argument "-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$AFile`""
$SetAud   = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -ExecutionTimeLimit (New-TimeSpan -Minutes 1) -MultipleInstances IgnoreNew
Register-ScheduledTask -TaskName "MediaPipeline_AudioEvent_Pin" -Action $ActAud -Settings $SetAud -User "SYSTEM" -RunLevel Highest -Force | Out-Null

Start-ScheduledTask -TaskName "MediaPipeline_DwmAudio_Pin"
Start-ScheduledTask -TaskName "MediaPipeline_AudioEvent_Pin"
Write-Host "🏁 Единый мастер-скрипт Citadel Cohesion v11.2 установлен и запущен! $(if ($NeedReboot) { 'ВНИМАНИЕ: Закреплены новые ветки IRQ — требуется перезагрузка ПК.' } else { 'Все шлюзы IRQ актуальны.' })" -ForegroundColor Green
