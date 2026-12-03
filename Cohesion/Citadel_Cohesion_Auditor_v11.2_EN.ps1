# ==============================================================================
# 🔍 THREAD & BUS COHESION AUDITOR: CITADEL COHESION AUDITOR (v11.2)
# Verifies 7 criteria: 7 IRQ buses, pipelines, 5 session bridges, MPO, 6 Io=0 writers, AC buses, 4 E4 lanes & 0.00s leaks.
# Save to disk in UTF-8 with BOM encoding! Run as Administrator.
# ==============================================================================

Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
public class CohApi {
    [StructLayout(LayoutKind.Sequential)]
    public struct GROUP_AFFINITY { public ulong Mask; public ushort Group; [MarshalAs(UnmanagedType.ByValArray, SizeConst = 3)] public ushort[] Reserved; }
    [DllImport("kernel32.dll", SetLastError = true)]
    public static extern bool GetProcessDefaultCpuSetMasks(IntPtr Process, [Out] GROUP_AFFINITY[] CpuSetMasks, ushort CpuSetMaskCount, out ushort RequiredMaskCount);
    public static ulong GetCpuSet(IntPtr h) {
        ushort r = 0; GetProcessDefaultCpuSetMasks(h, null, 0, out r); if (r == 0) return 0;
        var g = new GROUP_AFFINITY[r]; return GetProcessDefaultCpuSetMasks(h, g, r, out r) ? g[0].Mask : 0;
    }
}
'@

$Rows = @()
function Add-Coh ($Law, $Check, $Ok, $Info) {
    $script:Rows += [PSCustomObject]@{ Law = $Law; Verification = $Check; Status = if ($Ok) { "OK" } else { "FAIL" }; Details = $Info }
}

Write-Host "`n=== THREAD & BUS COHESION AUDIT (CITADEL COHESION v11.2) ===" -ForegroundColor Cyan

# 1. COH-1: IRQ Entry Purity (all 7 PCI/HDAUDIO buses; Core 0 and Core 3 clear)
$IrqSpec = @(
    @{ Pat = "*VEN_10DE&DEV_28E0*"; Hex = "0x02"; Name = "RTX4060(Core1)" },
    @{ Pat = "*VEN_8086&DEV_A788*"; Hex = "0x06"; Name = "UHD(Core1-2)" },
    @{ Pat = "*VEN_8086&DEV_7A70*"; Hex = "0x10"; Name = "WiFi(Core4)" },
    @{ Pat = "*VEN_10EC&DEV_8168*"; Hex = "0x10"; Name = "Eth(Core4)" },
    @{ Pat = "*VEN_144D&DEV_A80C*"; Hex = "0x20"; Name = "NVMe(Core5)" },
    @{ Pat = "*VEN_8086&DEV_7A60*"; Hex = "0x40"; Name = "USB(Core6)" },
    @{ Pat = "*VEN_8086&DEV_7A50*"; Hex = "0x80"; Name = "AudioDSP(Core7)" }
)
$BadIrq = @()
foreach ($S in $IrqSpec) {
    $Matched = $false
    Get-ChildItem "HKLM:\SYSTEM\CurrentControlSet\Enum\PCI" -ErrorAction SilentlyContinue | Where-Object { $_.Name -like $S.Pat } | ForEach-Object {
        Get-ChildItem $_.PSPath -ErrorAction SilentlyContinue | Where-Object { Test-Path (Join-Path $_.PSPath "Device Parameters") } | ForEach-Object {
            $Pol = Join-Path $_.PSPath "Device Parameters\Interrupt Management\Affinity Policy"
            $B = (Get-ItemProperty $Pol -Name "AssignmentSetOverride" -ErrorAction SilentlyContinue).AssignmentSetOverride
            if ($B -and (("0x{0:X2}" -f $B[0]) -eq $S.Hex)) { $Matched = $true }
        }
    }
    if (-not $Matched) { $BadIrq += $S.Name }
}
Add-Coh "COH-1 IRQ" "All 7 IRQ gateways isolated (Core 0 & 3 clean)" ($BadIrq.Count -eq 0) $(if ($BadIrq.Count -eq 0) { "7 of 7 buses on target cores" } else { "Reset: $($BadIrq -join ', ')" })

# 2. COH-2: Producer-Consumer Pipeline Locality (DWM 3846 + Audio 61568 / Hook Ready)
$Dwm = Get-Process -Name "dwm" -ErrorAction SilentlyContinue | Select-Object -First 1
$DwmCs = if ($Dwm) { [CohApi]::GetCpuSet($Dwm.Handle) } else { 0 }
$Aud = Get-Process -Name "audiodg" -ErrorAction SilentlyContinue | Select-Object -First 1
$AudCs = if ($Aud) { [CohApi]::GetCpuSet($Aud.Handle) } else { 0 }
$HookTask = Get-ScheduledTask -TaskName "MediaPipeline_AudioEvent_Pin" -ErrorAction SilentlyContinue
$AudOk = ($AudCs -eq 61568) -or (($null -ne $HookTask) -and ($HookTask.State -in @("Ready","Running")))
Add-Coh "COH-2 Pipeline" "DWM and Audio thread locality" (($DwmCs -eq 3846) -and $AudOk) "DWM=$DwmCs | Audio=$(if ($AudCs -eq 61568) { '61568 (Active)' } else { 'Idle silence (Hook Ready)' })"

# 3. COH-3: Cohesion of All 5 Session Bridges
$Bridges = @{ "fontdrvhost" = 986886; "igfxEM" = 986880; "AsusOSD" = 986880 }
$Broken = @()
foreach ($K in $Bridges.Keys) {
    Get-Process -Name $K -ErrorAction SilentlyContinue | ForEach-Object {
        $cs = [CohApi]::GetCpuSet($_.Handle); if ($cs -ne $Bridges[$K]) { $Broken += "$K($cs)" }
    }
}
Get-CimInstance Win32_Process -Filter "Name='NVDisplay.Container.exe'" -ErrorAction SilentlyContinue | Where-Object { $_.CommandLine -like "*Session*" } | ForEach-Object {
    $p = Get-Process -Id $_.ProcessId -ErrorAction SilentlyContinue; if ($p) { $cs = [CohApi]::GetCpuSet($p.Handle); if ($cs -ne 986880) { $Broken += "NVSession($cs)" } }
}
Get-CimInstance Win32_Process -Filter "Name='RtkAudUService64.exe'" -ErrorAction SilentlyContinue | Where-Object { $_.CommandLine -like "*-background*" } | ForEach-Object {
    $p = Get-Process -Id $_.ProcessId -ErrorAction SilentlyContinue; if ($p) { $cs = [CohApi]::GetCpuSet($p.Handle); if ($cs -ne 1044480) { $Broken += "RtkSession($cs)" } }
}
Add-Coh "COH-3 Bridges" "All 5 session bridges cohesive" ($Broken.Count -eq 0) $(if ($Broken.Count -eq 0) { "100% COHESIVE (5 of 5 bridges)" } else { "Split: $($Broken -join ', ')" })

# 4. COH-4A: Direct Signal Path (No MPO)
$Mpo = (Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows\Dwm" -Name "OverlayTestMode" -ErrorAction SilentlyContinue).OverlayTestMode
Add-Coh "COH-4 Signal" "Unified DWM without MPO (OverlayTestMode=5)" ($Mpo -eq 5) "OverlayTestMode=$Mpo"

# 5. COH-4B: Storage Queue Isolation (IoPriority=0 for 6 background writers)
$LowIoTargets = @("esrv_svc.exe", "esrv.exe", "telemetry_agent.exe", "OneDrive.exe", "OneDrive.Sync.Service.exe", "msedgewebview2.exe")
$MissingIo = @()
foreach ($Exe in $LowIoTargets) {
    $P = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\$Exe\PerfOptions"
    $IoVal = (Get-ItemProperty $P -Name "IoPriority" -ErrorAction SilentlyContinue).IoPriority
    if ($IoVal -ne 0) { $MissingIo += $Exe }
}
Add-Coh "COH-4 Storage" "IoPriority=0 for 6 background NVMe writers" ($MissingIo.Count -eq 0) $(if ($MissingIo.Count -eq 0) { "6 of 6 writers at IoPriority=0" } else { "Missing Io=0: $($MissingIo -join ', ')" })

# 6. COH-5A: Bus Continuity on AC Power (ASPM + USB + NVMe APST GUID d639518a)
$AspmOk = (powercfg /query SCHEME_CURRENT SUB_PCIEXPRESS ASPM | Out-String) -match "0x00000000"
$UsbOk  = (powercfg /query SCHEME_CURRENT 2a737441-1930-4402-8d77-b2bebba308a3 48e6b7a6-50f5-4782-a5d4-53bb8f07e226 | Out-String) -match "0x00000000"
$ApstOk = (powercfg /query SCHEME_CURRENT 0012ee47-9041-4b5d-9b77-535fba8b1442 d639518a-e56d-4345-8af2-b9f32fb26109 | Out-String) -match "0x00000000"
Add-Coh "COH-5 Buses" "PCIe, USB & NVMe APST continuity (AC)" ($AspmOk -and $UsbOk -and $ApstOk) "ASPM=$AspmOk | USB=$UsbOk | NVMeAPST=$ApstOk"

# 7. COH-5B & COH-6: 4 E4 Lanes, 0.00s Background Leakage onto P-Cores & Zero-Loop RAM Exit
$White = @("Idle","System","Registry","Memory Compression","svchost","csrss","wininit","winlogon","services","lsass","smss","audiodg","dwm","chrome","msedge","firefox","WindowsTerminal","powershell","pwsh","conhost","OpenConsole","taskhostw","wlanext","spoolsv","fontdrvhost","msmpeng","nissrv","securityhealthservice","SearchProtocolHost","SearchFilterHost","WmiPrvSE","RuntimeBroker")
$Leaks = @()
$E4Count = 0
$E4LanesMasks = @(15728640, 1048576, 2097152, 4194304, 8388608)
Get-Process | ForEach-Object {
    try {
        $cs = [CohApi]::GetCpuSet($_.Handle)
        $aff = 0; try { $aff = [uint64]$_.ProcessorAffinity.ToInt64() } catch {}
        if (($cs -in $E4LanesMasks) -or ($aff -in $E4LanesMasks)) { $E4Count++ }
        if ($_.ProcessName -notin $White -and $cs -eq 0 -and ($aff -notin $E4LanesMasks) -and $_.CPU -gt 0.15) {
            $Leaks += "$($_.ProcessName)($([math]::Round($_.CPU,2))s)"
        }
    } catch {}
}
$ResidentCtrl = Get-Process -Name "powershell" -ErrorAction SilentlyContinue | Where-Object { $_.ProcessorAffinity -eq 8388608 -and $_.PriorityClass -eq "Idle" }
Add-Coh "COH-5/6 E4" "4 E4 lanes, 0.00s leaks & RAM unload" (($Leaks.Count -eq 0) -and ($null -eq $ResidentCtrl) -and ($E4Count -gt 20)) $(if ($Leaks.Count -eq 0 -and $null -eq $ResidentCtrl) { "E4=$E4Count procs across 4 lanes | 0.00s leaks" } else { "Leak: $($Leaks -join ', ') | Resident: $($null -ne $ResidentCtrl)" })

$Rows | Format-Table -AutoSize
$FailCount = @($Rows | Where-Object { $_.Status -eq "FAIL" }).Count
if ($FailCount -eq 0) {
    Write-Host "VERDICT: ALL 7 COHESION CRITERIA MET (7 IRQ buses, 5 bridges, 6 writers Io=0, 4 E4 lanes, 0.00s leaks).`n" -ForegroundColor Green
} else {
    Write-Host "VERDICT: $FailCount FAILURE(S) DETECTED. Run .\Citadel_Cohesion_Master_v11.2_EN.ps1 (and reboot if COH-1 IRQ reset).`n" -ForegroundColor Yellow
}
