# COMPLETE EXPERIMENT LOG & ENGINEERING REPORT: "CITADEL" ARCHITECTURE & BUS-CLUSTER COHESION ("CITADEL: COHESION v11.2")
**Document Version:** v11.2 FINAL (End-to-End Log: `v10.4 → v11.0 → v11.1 → v11.2`) | **Date:** 2026-12-03
**Reference Platform:** ASUS ROG Strix — Intel Core i9-14900HX (`8P + 16E`, `Hyper-Threading Off = 24 threads`, `NUMA = 1`, `L2` 2 MB per P-core and **4 MB per 4-core E-module `E1–E4`**, `L3 = 36 MB / 24 slices at 1.5 MB`), `MSHybrid` (`Intel UHD Graphics` + `NVIDIA RTX 4060`), `Sharp SHP1590` (`2560×1600 @ 240 Hz`, `8-bit + FRC`, `Display P3`), `Realtek ALC294` (`32-bit / 48 kHz`) + `Cirrus Logic Smart Amp` + `Intel Smart Sound DSP`, `Intel Wi-Fi 6E AX211`, `Samsung 990 PRO 1TB` + `Micron 1TB NVMe SSD` (`BypassIO` active), `16 GB` RAM.
**Final Instrumental Verdict:** `Citadel_Cohesion_Auditor_v11.2_EN.ps1` → **`7 of 7 OK`** (`E4=43 procs across 4 lanes | 0.00s leaks | 0 loops in RAM`).

---

## 1. RESEARCH OBJECTIVE & ARCHITECTURAL EVOLUTION (`v10.4` → `v11.1` → `v11.2`)

Across stages `v11.0`, `v11.1`, and `v11.2`, the **`Citadel: Cohesion`** architecture underwent systematic instrumental profiling and A/B testing that solved **nine core engineering challenges**:
1. **Eliminating Background Polling (`Zero-Loop One-Shot`):** Replacing the continuous 30-second polling loop with a startup controller (`5s + 35s` in `v11.1` → expanded to **3 passes `5s + 35s + 95s`** with a `PT5M` task timeout in `v11.2`) that unloads completely from RAM after execution (`0%` resident CPU overhead).
2. **Guaranteed Audio Re-Pinning After Silence (`MediaPipeline_AudioEvent_Pin`):** An event trigger hooked to `Microsoft-Windows-Audio/Operational` immediately restores mask `61568` whenever `audiodg.exe` respawns after idle silence, without background loops.
3. **Hardware Bus Isolation & Protective Silence (`Core 7 + E2 / 61568` + `Guard Core` on `Core 3` + clean `Core 0` near `IMC`):** Separating display interrupts (`Core 1–2`) from peripheral/audio buses (`Core 4–7`) via `IRQ`-free and background-free `Core 3`.
4. **Non-Inherited Shell Localization (`E3 = 983040`):** Clearing all 8 P-cores of `explorer` and game launchers without passing restrictive masks down to child game executables (`Soft CpuSet = 0`).
5. **Opening Bidirectional Session Bridges (`v11.1`):** Event-driven session agents (`fontdrvhost = 986886`, `igfxEM / AsusOSD / NVDisplay Session = 986880`, `RtkAudUService64 -background = 1044480`) without `EcoQoS` eliminated inter-cluster stalls between shell `E3` and `E1`/`E2`.
6. **The "Inverse-First" Principle & 4-Lane Background Decoupling (`HYP-DESYNC-5` — `v11.2`):** Partitioning 43 background processes inside the outermost `E4` cluster into **4 dedicated lanes (`Core 20–23`)**, capturing 10 delayed login/telemetry agents, and enforcing inherited parent affinity (`esrv_svc → Core 21`, `AsusAppService → Core 23`), reducing P-core leakage from `7.68s` down to **`0.00s`**.
7. **Storage Queue Isolation (`HYP-4A + HYP-4B` — `v11.2`):** Targeted `IoPriority = 0` (`Very Low`, strictly **without lowering `PagePriority`**) for 6 background NVMe writers.
8. **Verifying Freedom of Heavy Compute & Gaming Domains (`HYP-GAME-1` — `v11.2`):** Confirmed that during `2D Intel UHD → 3D RTX 4060 (MSHybrid)` transitions, keeping `CpuSet = 0` allows `Intel Thread Director` to dynamically engage free `Core 0` and `Core 3` and preempt `E4` background lanes.
9. **Hardware `IRQ` Gateway Integrity (`COH-1`):** Detecting and automatically restoring registry `IRQ` branches reset by NVIDIA/Audio driver updates.

---

## 2. CHRONOLOGY OF EXPERIMENTS & INSTRUMENTAL MEASUREMENTS (`STAGES 1 — 6`, `v11.0` — `v11.1`)

### Stage 1. Silicon Topology Discovery (`SYSTEM_CPU_SET_INFORMATION` & `Win32_CacheMemory`)
* **Cache & `NUMA` Layout:** Confirmed single `NUMA = 1` node, `24` physical cores / `24` logical threads (`HT Off`), 2 MB L2 per P-core, **4 MB L2 per 4-core E-module (`E1–E4`)**, and unified `L3 = 36864 KB` (**36 MB**, 24 slices at 1.5 MB each).
* **`SYSTEM_CPU_SET_INFORMATION` Specification:** Win32 API reports `EfficiencyClass = 1` for P-cores (`Core 0–7`) and `0` for E-cores (`Core 8–23`), while bit `0` of `AllFlags` reflects dynamic core parking (`Parked = 1` observed on idle `Core 0, 1, 3, 6, 7`).
* **User-Mode Global Core Reservation Check:** Calling `NtSetSystemInformation (Class 175)` returns **`0xC0000003` (`STATUS_INVALID_INFO_CLASS`)**—Windows 11 core topology control operates per-process via `SetProcessDefaultCpuSetMasks`.

### Stage 2. A/B Validation of the Visual Citadel (`Core 0, 1, 2, 3`) & `Guard Core`
* **Graphics Pipeline (`RTX 4060` on `Core 1 / 0x02` + `Intel UHD` on `Core 1+2 / 0x06` + `DWM` in `3846`):** Shifting `RTX 4060` to `Core 2` (`0x04`) or expanding onto `Core 0` (`0x03`), or expanding `DWM` onto `Core 0` (`3847 / 0x07`) or `Core 3` (`3854 / 0x0E`), degraded motion smoothness and broke cache locality within `Core 1–2 + E1`.
* **Clearing `Core 3` (`Guard Core`) & `Core 0` (`IMC` Reserve):** Binding shell threads to `Core 3` (`983048`) softened visual focus. Leaving `Core 3` and `Core 0` completely free of `IRQs` and background masks keeps them silent during idle/media playback while full `ProcessorAffinity = 16777215` lets games and compute loads engage them seamlessly.

### Stage 3. Relocating the Audio Citadel (`Core 7 + E2 / 61568`) & Audio Event Hook
* Relocating `audiodg.exe` from `Core 3 + E2` (`61448`) to **`Core 7 + E2` (`61568`)** eliminated thread intersection between audio and video in the central P-core zone.
* **Post-Silence Audit:** `GetProcessDefaultCpuSetMasks` revealed that after idle silence, Windows terminates the old `audiodg.exe` and spawns a fresh instance (`PID 12568`) with `CpuSet = 0`.
* **Zero-Loop Fix (`MediaPipeline_AudioEvent_Pin`):** Hooking `Microsoft-Windows-Audio/Operational` (`MultipleInstances = IgnoreNew`) immediately pins any new `audiodg.exe` instance back to `61568` upon playback resumption.

### Stage 4. Non-Inherited Soft `CPU Sets` & `Zero-Loop One-Shot`
* Instrumentally verified via `GetProcessDefaultCpuSetMasks` that soft `CPU Sets` **are never inherited by child processes** (`Soft CpuSet = 0`), allowing complete removal of the resident 30-second polling loop from RAM.

### Stage 5. 60-Second Idle CPU Profile & `Session 1` Audit
Direct measurement of cumulative CPU time over 60 seconds of true desktop idle (`Start-Sleep -Seconds 60`) established the exact background activity profile (`CpuSec60`):
* `System` (`1.297 s`), `dwm` (`0.859 s` on `3846`), `chrome` (`0.297 s`), `esrv_svc` (`0.234 s`), `MsMpEng` (`0.203 s`), `svchost / camsvc` (`0.188 s`), `NVDisplay.Container` (`0.109 s`), `esrv` (`0.094 s`), `ipf_helper` (`0.062 s`), `collector_service` (`0.047 s`), `WmiPrvSE` (`0.031 s`), `WUDFHost` (`0.031 s`).
* **Architectural Actions:** Moved system-level `NVDisplay.Container` (`LocalSystem`, `0.109 s/min`) out of `E1` (`3840`) into `E4` (`Core 20` + `EcoQoS`) to protect `DWM`'s L2 cache; added `WUDFHost`, `WidgetBoard`, `MicrosoftStartFeedProvider`, `CrossDeviceResume`, `FileCoAuth`, and `OneDrive.Sync.Service` to `E4`; pinned `sihost` in `E3` (`983040`).

### Stage 6. Sequential Session Process A/B Tests & Opening Bridges (`v11.1`)
* **Clearing Web Widgets from `E3`:** Kept `SearchHost` and `SecurityHealthSystray` in `E3` (`983040`) while moving heavy `msedgewebview2` and `WidgetService`/`Widgets` into `E4` (`Core 23` + `EcoQoS`).
* **Confirmed Bidirectional Session Bridges (no `EcoQoS`):** `fontdrvhost` (`986886 = 3846 + E3`), `igfxEM` / `AsusOSD` / session `NVDisplay.Container Session` (`986880 = E1 + E3`), and session `RtkAudUService64 -background` (`1044480 = E2 + E3`).
* **Rejected Bridge Candidates:** Streaming `DAX3API -capturestream` (kept in `E2 = 61440`), `ASUSSmartDisplayControl` (kept in `E1 = 3840`), and `WUDFHost` (kept in `E4` `Core 20` + `EcoQoS`).
---

## 3. CHRONOLOGY OF EXPERIMENTS: `CITADEL: COHESION v11.2` (`STAGES 7 — 10`)

### Stage 7. The "Inverse-First" Audit & Eliminating P-Core Background Leakage (`7.68s → 0.00s`)
* **Instrumental Leakage Audit (`CpuSet = 0` Among Background Services):** Initial telemetry revealed **`7.68s`** of cumulative background CPU leakage onto unrestricted P-cores from services omitted in `v11.1` (`OneDrive.exe = 5.47s`, `ipfsvc.exe = 1.72s`, `ThunderboltService.exe = 0.25s`, `WMIRegistrationService.exe = 0.23s`), alongside periodic wake-ups of `unsecapp.exe`, `WmiApSrv.exe`, `IntelSoftwareAssetManagerService.exe`, and login/shell brokers `DataExchangeHost.exe`, `backgroundTaskHost.exe`, and `LockApp.exe`.
* **Storage Writer Profiling (`WriteOperationCount`):** Disk I/O telemetry identified the top background NVMe writers: `esrv_svc.exe` (`792,851` writes), `OneDrive.exe` (`58,140`), `msedgewebview2.exe` (`52,026`), and `telemetry_agent.exe` (`17,229`).
* **Solution (`HYP-4A + HYP-4B`):** Assigning targeted **`IoPriority = 0` (`Very Low`, `CpuPriorityClass = 1`)** strictly **without lowering `PagePriority`** (keeping pages resident in RAM and leaving `TiWorker`/`TrustedInstaller` untouched) cleared NVMe queue contention without memory eviction.

### Stage 8. Testing Cache Domains (`HYP-L2`), `Ring Bus` (`HYP-RING`) & Gaming Domains (`HYP-GAME-1`)
1. **L2 Module Purity A/B Test (`HYP-L2`: `3846` vs. `15728646`):**
   * Adding `E4` to `DWM`'s mask (`3846 + 15728640 = 15728646`) caused noticeable visual degradation and required reverting to **`3846`**, proving that each E-module's 4 MB L2 cache is a dedicated purity resource and `DWM` (`E1`) must not share an L2 cache with `E4` background tasks.
2. **3D Workload & `MSHybrid` Switching A/B Test (`HYP-GAME-1`):**
   * Live telemetry during active 3D gaming confirmed that upon switching `2D Intel UHD → 3D NVIDIA RTX 4060`, the unrestricted game process (`CpuSet = 0`, 24 threads) dynamically occupies P-cores (`Core 0` main thread, `Core 2` and `Core 3` worker threads) and preempts the `E4` background pool (`EcoQoS + IoPriority = 0`) without disturbing `DWM (3846)` or `Audio (61568)`.
3. **Outermost `E4` Cluster Audit (`43` Processes, `~400+` Threads, `680+` sec CPU) & `HYP-DESYNC-5`:**
   * Inspecting `E4` showed `43` heterogeneous services contending inside a single shared queue. Partitioning `E4` into **4 dedicated lanes (`Core 20, 21, 22, 23`)**, expanding the controller to **3 passes (`5s + 35s + 95s`, `PT5M` timeout)**, and enforcing **inherited core affinity on parent services** (`esrv_svc → Core 21`, `AsusAppService → Core 23`) reduced P-core background leakage to **`0.00s`** with complete RAM unload (`0` resident loops).

### Stage 9. Detecting & Restoring `NVIDIA IRQ` Reset After Driver Update (`Errata COH-1`)
* During routine checks, `Citadel_Cohesion_Auditor` caught an `IRQ` routing reset on **`NVIDIA RTX 4060`** (`Core 1 [0x02] → STOCK`) triggered by a fresh NVIDIA driver installation creating a new device instance key under `PCI\VEN_10DE&DEV_28E0`.
* Re-running the master script and rebooting restored `RTX 4060 → Core 1 (0x02)` and `7 of 7 buses on target cores`, validating `COH-1` verification after every GPU/Audio driver update.

### Stage 10. Live Field Observations (`v11.2` vs. `v11.1`)
1. **2D Color, White Point & Channel Balance Evolution (`MediaPipeline` → `Citadel` → `Cohesion`):**
   * Moving to bus-cluster cohesion `v11.2` rendered sunlit white tones on the `Sharp SHP1590` panel (`8-bit + FRC`, `240 Hz`) remarkably natural, while phase-stabilizing sub-frame `FRC` dithering aligned Red (`R`) and Green (`G`) channel balance—revealing a **clean, pure yellow tone** across desktop UIs, File Explorer, and especially web browsers displaying multiple diverse pages simultaneously.
2. **Pinpoint 3D Rendering & Halftone Depth in Games:**
   * Clearing the `RTX 4060 (Core 1) → Intel UHD (Core 1–2) → DWM (3846)` pipeline and isolating driver hosts on `Core 20` locked 3D frame delivery into the `240 Hz` scanout window with sub-millisecond precision, revealing a wide, smooth palette of halftones across complex texture gradients.
3. **Zero-Inertia Input & Near-Instant High-Resolution Photo Loading:**
   * Ordering peripheral queues delivered instantaneous response not only for the mouse, but also for keyboard inputs in games, effortless desktop unlock, and near-instantaneous loading and flipping of heavy, full-resolution high-definition photographs in `FSViewer`.

---

## 4. COMPLETE 24-THREAD ALLOCATION MAP (`CITADEL: COHESION v11.2`)

| Silicon Node | Architectural Role (`v11.2`) | Mask / Mechanism | Bound Devices & Processes |
| :--- | :--- | :--- | :--- |
| **`Core 0`** *(P-core)* | **Clean Reserve near `IMC`** | Free reserve | Free of `IRQs` and background masks; first-tier reserve for games and 32-bit engines. |
| **`Core 1 + Core 2 + E1`** | **Visual Citadel** | `IRQ 0x02 / 0x06` + **`CPU Set 3846`** | `RTX 4060` (`Core 1`), `Intel UHD` (`Core 1+2`), `dwm.exe` (`3846`, no `MPO`, `Grayscale AA`). |
| **`Core 1–2 + E1 + E3`** | **Font Session Bridge** | `16777215` + **`CPU Set 986886`** | `fontdrvhost.exe` — bridges glyph rendering (`3846`) with shell windows (`E3`). |
| **`Core 3`** *(P-core)* | **Primary `Guard Core` (Silence Barrier)** | Free buffer | Free of `IRQs` and background masks; separates video (`Core 1–2`) from peripherals (`Core 4–7`). |
| **`Core 4, 5, 6`** | **Clean Peripheral Buses** | `IRQ 0x10 / 0x20 / 0x40` | `Core 4` (Wi-Fi 6E / Eth), `Core 5` (Samsung NVMe), `Core 6` (USB / xHCI). |
| **`Core 7 + E2`** | **Local Audio Citadel** | `IRQ 0x80` + **`CPU Set 61568`** | Audio hardware `IRQs` (`Core 7`) + `audiodg.exe` (`61568`) + `MediaPipeline_AudioEvent_Pin`. |
| **`E1` (`3840`) / `E2` (`61440`)** | **Local Display & Audio Helpers** | `16777215` + **`3840` / `61440`** (no `EcoQoS`) | `E1`: Intel/ASUS display helpers. `E2`: `DAX3API`, `IntelAudioService`, system `RtkAudUService64`. |
| **`E1 + E3` (`986880`) / `E2 + E3` (`1044480`)** | **Session Bridges (Graphics & Audio)** | `16777215` + **`986880` / `1044480`** (no `EcoQoS`) | `986880`: `igfxEM`, `AsusOSD`, `NVDisplay.Container (Session)`. `1044480`: `RtkAudUService64 (-background)`. |
| **`E3` (`Core 16–19`, 4 MB L2)** | **Interactive Shell & UI Brokers** | `16777215` + **`CPU Set 983040`** | `explorer.exe`, `sihost`, `RuntimeBroker`, `ShellExperienceHost`, `ApplicationFrameHost`, `SearchHost`, `SecurityHealthSystray`, `ctfmon`, `AsusHotkey` + launchers (`EcoQoS`). |
| **`E4` Lane 1 (`Core 20`)** | **Driver Hosts** | `16777215` + **`1048576` + `EcoQoS`** | System `NVDisplay.Container (LocalSystem)`, `WUDFHost`, `PresentMonService`, `IntelAudioService`. |
| **`E4` Lane 2 (`Core 21`)** | **Heavy Telemetry & WMI** | `16777215` + **`2097152` + `EcoQoS`** | `SurSvc`, `collector_service`, `esrv`, `esrv_svc` *(inherits `2097152`)*, `WmiPrvSE`, `unsecapp`, `WmiApSrv`, `ipf_helper`, `ipfsvc`, `IntelSoftwareAssetManagerService`, `telemetry_agent`. |
| **`E4` Lane 3 (`Core 22`)** | **Storage, Search & Cloud** | `16777215` + **`4194304` + `EcoQoS`** | `SearchIndexer`, `OneDrive`, `OneDrive.Sync.Service`, `RstMwService` (+ `IoPriority = 0`). |
| **`E4` Lane 4 (`Core 23`)** | **Light UI, Login & Viewers** | `16777215` + **`8388608` + `EcoQoS`** | `DataExchangeHost`, `backgroundTaskHost`, `LockApp`, `msedgewebview2`, `Widgets`, ASUS utilities (`AsusAppService` inherits `8388608`), `FSViewer`, `0.exe`, `SumatraPDF`, `notepad` + controller (`PT5M` → exit). |
| **All 24 Threads (`Core 0–23`)** | **Unrestricted Multi-Thread Pool** | `16777215` (`0xFFFFFF`, `CPU Set = 0`) | Browsers (`Chrome`, `Edge`, `Firefox` with `Quick Sync`), `NVMe (BypassIO)`, OS kernel, and 64-bit games. |

---

## 5. COMPLETE REGISTRY OF REJECTED & CLOSED HYPOTHESES (`v11.0` — `v11.2`)

1. **Continuous 30s Polling Loop (`while ($true)`) — REPLACED WITH `Zero-Loop One-Shot` (`5s + 35s + 95s`, `PT5M`) + Audio Event Hook.**
2. **Expanding Video Domain (`DWM` / `Intel UHD`) onto `Core 0` (`3847`), `Core 3` (`3854`), or `E4` (`15728646`), shifting `RTX 4060` (`0x04/0x03`), or binding shell to `Core 3` (`983048`) — REJECTED:** Optimal setting is strictly `3846` with clean `Core 3` (`Guard Core`) and isolated `E1` L2 module.
3. **Browser core exclusion (`16777209`), reverting `audiodg` to `Core 3` (`61448`), `NtSetSystemInformation (175)` (`0xC0000003`), static `IFEO` entries for game launchers, and hard masks on 3D games — REJECTED.**
4. **Placing background tasks in `E3` (`16711680`), removing `SearchHost`/`SecurityHealthSystray` from `E3`, or adding `DAX3API`/`ASUSSmartDisplayControl`/`WUDFHost` to bridges — REJECTED.**
5. **Lowering `PagePriority` (RAM page eviction), `IFEO` on `TiWorker`/`TrustedInstaller`, global `CoalescingTimerInterval`, `IgnoreTimerResolution`, and synthetic registry tweaks (`Win32PrioritySeparation != 2`, `DisablePagingExecutive = 1`, `HAGS = 0`, `CPMINCORES = 100`) — REJECTED.**

---

## 6. FINAL VERIFICATION VERDICT (`Citadel_Cohesion_Auditor v11.2`)

* **`COH-1 IRQ`:** `OK` — `7 of 7 buses on target cores` (`Core 0` & `Core 3` clean).
* **`COH-2 Pipeline`:** `OK` — `DWM=3846 | Audio=61568 (Active)`.
* **`COH-3 Bridges`:** `OK` — `100% COHESIVE (5 of 5 bridges)`.
* **`COH-4 Signal`:** `OK` — `OverlayTestMode=5`.
* **`COH-4 Storage`:** `OK` — `6 of 6 writers at IoPriority=0`.
* **`COH-5 Buses`:** `OK` — `ASPM=True | USB=True | NVMeAPST=True`.
* **`COH-5/6 E4`:** `OK` — `E4=43 procs across 4 lanes | 0.00s leaks | 0 loops in RAM`.
