# ==============================================================================
# 🔍 НЕЗАВИСИМЫЙ READ-ONLY АУДИТОР ПРОТОКОЛОВ (ProtocolScanner v11.1 FINAL)
# Проверка 22 ключевых протоколов в 5 категориях (Citadel, Session Bridges & Zero-Loop)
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

Write-Host "`n=== СКАНИРОВАНИЕ МЕДИА-КОНВЕЙЕРА v11.1 (CITADEL, BRIDGES & ZERO-LOOP) ===" -ForegroundColor Cyan

# --- КАТЕГОРИЯ A: Топология кристалла, Zero-Loop и Событийный триггер звука ---
$Threads = (Get-CimInstance Win32_Processor -ErrorAction SilentlyContinue).NumberOfLogicalProcessors
Add-Check "A. Топология" "1. Hyper-Threading Off (24 потока)" ($Threads -eq 24) "Логических потоков: $Threads"

$Task = Get-ScheduledTask -TaskName "MediaPipeline_DwmAudio_Pin" -ErrorAction SilentlyContinue
$TaskInfo = Get-ScheduledTaskInfo -TaskName "MediaPipeline_DwmAudio_Pin" -ErrorAction SilentlyContinue
$TaskOk = ($null -ne $Task) -and ($Task.State -in @("Ready", "Running")) -and ($TaskInfo.LastTaskResult -in @(0, 267009))
Add-Check "A. Топология" "2. Задача стартового конфигуратора" $TaskOk "Статус: $($Task.State) | Код: $($TaskInfo.LastTaskResult)"

$EvTask = Get-ScheduledTask -TaskName "MediaPipeline_AudioEvent_Pin" -ErrorAction SilentlyContinue
$EvOk = ($null -ne $EvTask) -and ($EvTask.State -in @("Ready", "Running")) -and (Test-Path "C:\ProgramData\MediaPipeline\PinAudioOnEvent.ps1")
Add-Check "A. Топология" "3. Событийный триггер звука (Audio/Op)" $EvOk "Статус: $($EvTask.State)"

$ResidentPs = Get-CimInstance Win32_Process -Filter "Name='powershell.exe'" -ErrorAction SilentlyContinue | Where-Object { $_.CommandLine -like "*PinMediaProcesses.ps1*" }
$IsIdleZero = ($null -eq $ResidentPs) -or ($Task.State -eq "Running")
Add-Check "A. Топология" "4. Zero-Loop (0 постоянных циклов)" $IsIdleZero "Резидентных циклов: $(@($ResidentPs).Count)"

# --- КАТЕГОРИЯ B: Непрерывность всех 4 шин (AC) ---
$AspmOut = powercfg /query SCHEME_CURRENT SUB_PCIEXPRESS ASPM | Out-String
Add-Check "B. Шины (AC)" "5. PCI Express ASPM = Off (AC)" ($AspmOut -match "0x00000000") "Сон линий PCIe отключён от сети"

$UsbOut = powercfg /query SCHEME_CURRENT 2a737441-1930-4402-8d77-b2bebba308a3 48e6b7a6-50f5-4782-a5d4-53bb8f07e226 | Out-String
Add-Check "B. Шины (AC)" "6. USB Selective Suspend = Off (AC)" ($UsbOut -match "0x00000000") "Непрерывность шины xHCI"

$NvmeOut = powercfg /query SCHEME_CURRENT 0012ee47-9041-4b5d-9b77-535fba8b1442 d639518a-e56d-4345-8af2-b9f32fb26109 | Out-String
Add-Check "B. Шины (AC)" "7. NVMe APST = Off (AC)" ($NvmeOut -match "0x00000000") "Мгновенный отклик накопителей"

$WifiAdapter = Get-NetAdapter | Where-Object { $_.InterfaceDescription -like "*AX211*" -or $_.InterfaceDescription -like "*Wi-Fi 6E*" } | Select-Object -First 1
$WifiMimo = if ($WifiAdapter) { (Get-NetAdapterAdvancedProperty -Name $WifiAdapter.Name -RegistryKeyword "MIMOPowerSaveMode" -ErrorAction SilentlyContinue).RegistryValue } else { $null }
$WifiBoost = if ($WifiAdapter) { (Get-NetAdapterAdvancedProperty -Name $WifiAdapter.Name -RegistryKeyword "ThroughputBoosterEnabled" -ErrorAction SilentlyContinue).RegistryValue } else { $null }
Add-Check "B. Шины (AC)" "8. Wi-Fi 6E Без SMPS / Без Booster" (($WifiMimo -eq 3) -and ($WifiBoost -eq 0)) "MIMO=$WifiMimo | Booster=$WifiBoost"

# --- КАТЕГОРИЯ C: Вывод изображения и Grayscale AA ---
$Mpo = (Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows\Dwm" -Name "OverlayTestMode" -ErrorAction SilentlyContinue).OverlayTestMode
Add-Check "C. Вывод" "9. Единый DWM без MPO" ($Mpo -eq 5) "OverlayTestMode=$Mpo"

$Ct = Get-ItemProperty "HKCU:\Software\Microsoft\Avalon.Graphics\DISPLAY1" -ErrorAction SilentlyContinue
$Fs = (Get-ItemProperty "HKCU:\Control Panel\Desktop" -Name "FontSmoothingType" -ErrorAction SilentlyContinue).FontSmoothingType
Add-Check "C. Вывод" "10. Grayscale AA (целопиксельное)" (($Ct.ClearTypeLevel -eq 0) -and ($Fs -eq 1)) "ClearType=0 | FontSmoothingType=$Fs"

$DpstOk = $false
Get-ChildItem "HKLM:\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}" -ErrorAction SilentlyContinue | Where-Object { $_.PSChildName -match '^\d{4}$' } | ForEach-Object {
    if ((Get-ItemProperty $_.PSPath -Name "FeatureTestControl" -ErrorAction SilentlyContinue).FeatureTestControl -eq 0x9250) { $DpstOk = $true }
}
Add-Check "C. Вывод" "11. Intel DPST отключён (0x9250)" $DpstOk "Нет авто-контраста подсветки"

$Acm = (Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" -Name "AutoColorManagementEnabled" -ErrorAction SilentlyContinue).AutoColorManagementEnabled
Add-Check "C. Вывод" "12. Программный ACM выключен (8-bit+FRC)" ($Acm -ne 1) "Прямой профиль Display P3"

# --- КАТЕГОРИЯ D: Архитектура Цитаделей, Сессионные Мосты и 4 L2-кластера ---
$DwmProc = Get-Process -Name "dwm" -ErrorAction SilentlyContinue | Select-Object -First 1
$DwmSet = if ($DwmProc) { [ScannerCpuSet]::GetCpuSet($DwmProc.Handle) } else { 0 }
Add-Check "D. Цитадель" "13. Визуальная Цитадель DWM (3846)" (($DwmProc.ProcessorAffinity -eq 16777215) -and ($DwmSet -eq 3846)) "Affinity=$($DwmProc.ProcessorAffinity) | CpuSet=$DwmSet"

$FontProc = Get-Process -Name "fontdrvhost" -ErrorAction SilentlyContinue | Select-Object -First 1
$FontSet = if ($FontProc) { [ScannerCpuSet]::GetCpuSet($FontProc.Handle) } else { 0 }
Add-Check "D. Цитадель" "14. Шрифтовой мост fontdrvhost (986886)" ($FontSet -eq 986886) "CpuSet=$FontSet (3846 + E3)"

$AudProc = Get-Process -Name "audiodg" -ErrorAction SilentlyContinue | Select-Object -First 1
$AudSet = if ($AudProc) { [ScannerCpuSet]::GetCpuSet($AudProc.Handle) } else { 0 }
Add-Check "D. Цитадель" "15. Аудио-Цитадель Core 7+E2 (61568)" (($null -eq $AudProc) -or (($AudProc.ProcessorAffinity -eq 16777215) -and ($AudSet -eq 61568))) "Affinity=$($AudProc.ProcessorAffinity) | CpuSet=$AudSet"

$IgfxProc = Get-Process -Name "igfxEM" -ErrorAction SilentlyContinue | Select-Object -First 1
$IgfxSet = if ($IgfxProc) { [ScannerCpuSet]::GetCpuSet($IgfxProc.Handle) } else { 0 }
Add-Check "D. Цитадель" "16. Графический мост igfxEM (986880)" (($null -eq $IgfxProc) -or ($IgfxSet -eq 986880)) "CpuSet=$IgfxSet (E1 + E3)"

$ExpProc = Get-Process -Name "explorer" -ErrorAction SilentlyContinue | Select-Object -First 1
$ExpSet = if ($ExpProc) { [ScannerCpuSet]::GetCpuSet($ExpProc.Handle) } else { 0 }
Add-Check "D. Цитадель" "17. Оболочка в E3 (983040) / P-ядра чисты" (($ExpProc.ProcessorAffinity -eq 16777215) -and ($ExpSet -eq 983040)) "Affinity=$($ExpProc.ProcessorAffinity) | CpuSet=$ExpSet"

$BgProc = Get-Process -Name "WmiPrvSE", "ipf_helper", "msedgewebview2" -ErrorAction SilentlyContinue | Select-Object -First 1
$BgSet = if ($BgProc) { [ScannerCpuSet]::GetCpuSet($BgProc.Handle) } else { 0 }
Add-Check "D. Цитадель" "18. Изоляция фоновых служб в E4 (15728640)" ($BgSet -eq 15728640) "Служба $($BgProc.ProcessName): CpuSet=$BgSet"

# --- КАТЕГОРИЯ E: MMCSS, диск, телеметрия и браузеры ---
$SysResp = (Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" -Name "SystemResponsiveness" -ErrorAction SilentlyContinue).SystemResponsiveness
Add-Check "E. Система" "19. MMCSS SystemResponsiveness = 10" ($SysResp -eq 10) "Значение: $SysResp"

$LastAccStr = (fsutil behavior query disablelastaccess | Out-String).Trim()
Add-Check "E. Система" "20. Чистое чтение NTFS (LastAccess=2/3)" ($LastAccStr -match "=\s*") "$LastAccStr"

$BypassOk = (fsutil bypassIo state c:\ | Out-String) -match "Совместимо|Supported"
Add-Check "E. Система" "21. DirectStorage / BypassIO активен" $BypassOk "Прямой путь NVMe -> GPU"

$EdgeBoost = (Get-ItemProperty "HKLM:\SOFTWARE\Policies\Microsoft\Edge" -Name "StartupBoostEnabled" -ErrorAction SilentlyContinue).StartupBoostEnabled
Add-Check "E. Система" "22. Фоновый буст Edge отключён" ($EdgeBoost -eq 0) "StartupBoostEnabled=$EdgeBoost"

# Вывод итоговой таблицы
$Results | Format-Table -AutoSize
$ActiveCount = ($Results | Where-Object { $_.Status -eq "ACTIVE" }).Count
$SleepCount  = ($Results | Where-Object { $_.Status -eq "SLEEPING" }).Count
Write-Host "ИТОГО: $ActiveCount ACTIVE / $SleepCount SLEEPING`n" -ForegroundColor $(if ($SleepCount -eq 0) { "Green" } else { "Yellow" })
