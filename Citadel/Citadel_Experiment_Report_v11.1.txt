# RESEARCH LOG & ENGINEERING REPORT: "CITADEL" ARCHITECTURE, SESSION BRIDGES, EVENT-DRIVEN AUDIO & ZERO-LOOP ONE-SHOT (v11.1 FINAL)
**Document Version:** v11.1 FINAL | **Date:** 2026-11-30
**Platform:** ASUS ROG Strix — Intel Core i9-14900HX (`8P + 16E`, `Hyper-Threading Off = 24 threads`, `NUMA = 1`, `L2` 2 MB per P-core and **4 MB per 4-core module `E1–E4`**, `L3 = 36 MB / 24 slices at 1.5 MB each`), `MSHybrid` (`Intel UHD Graphics` + `NVIDIA RTX 4060`), `Sharp SHP1590` panel (`2560×1600 @ 240 Hz`, `8-bit + FRC`, `Display P3`), `Realtek ALC294` audio (`32-bit / 48 kHz`) + `Cirrus Logic Smart Amp` + `Intel Smart Sound DSP`, `Intel Wi-Fi 6E AX211` networking, `Samsung 990 PRO 1TB` + `Micron 1TB NVMe SSD` (`BypassIO` active), `16 GB` RAM.
**Release Instrumental Status:** `ProtocolScanner_v11.1_FINAL.ps1` → **`22 ACTIVE / 0 SLEEPING`** (`0` resident loops in RAM).

---

## 1. RESEARCH OBJECTIVE & EVOLUTION (`v10.4` → `v11.0` → `v11.1`)

Throughout stages `v11.0` and `v11.1`, the "Citadel" architecture underwent a series of instrumental benchmarks and A/B validations that solved **six engineering problems**:
1. **Eliminating Background Polling (`Zero-Loop One-Shot`):** Replaced the perpetual 30-second polling loop with two startup passes (`5s + 35s`), followed by the configurator unloading completely from RAM.
2. **Guaranteed Audio Re-Pinning After Silence (`MediaPipeline_AudioEvent_Pin`):** Implemented an event-driven trigger hooked to the native `Microsoft-Windows-Audio/Operational` log, restoring vector `61568` to a restarted `audiodg.exe` after silent pauses without running a background loop.
3. **Eliminating Bus Crosstalk (`Core 7 + E2 / 61568` + `Guard Core` on `Core 3`):** Localized audio processing at the far edge of the P-core array while clearing `Core 3` and `Core 0` of background affinity and interrupts.
4. **Non-Inheritable Shell Localization (`E3 = 983040`):** Cleared all 8 P-cores of `explorer` and game launchers without passing restrictive masks down to child game processes (`Soft CpuSet = 0`).
5. **Workload-Based Zoning of the 4 Modules `E1–E4`:** Confined background bloat (including `msedgewebview2`, `Widgets`, and system-level `NVDisplay.Container LocalSystem`) strictly to the outermost `E4` module (`15728640`) + `EcoQoS`, freeing the `E3` desktop shell's L2 cache.
6. **Discovery of Bidirectional Session Bridges (`v11.1`):** Isolated event-driven session agents (`fontdrvhost = 986886`, `igfxEM / AsusOSD / NVDisplay Session = 986880`, `RtkAudUService64 -background = 1044480`) without `EcoQoS` to enable seamless communication between the `E3` shell and the `E1`/`E2` media nodes.

---

## 2. TIMELINE OF LIVE EXPERIMENTS & INSTRUMENTAL MEASUREMENTS (`v11.0` — `v11.1`)

### Stage 1. Silicon Hardware Reconnaissance (`SYSTEM_CPU_SET_INFORMATION` & `Win32_CacheMemory`)
* **Cache & NUMA Topology (`Win32_CacheMemory` / `Get-ComputerInfo`):** Confirmed a single `NUMA = 1` node (`CsNumberOfProcessors = 1`), `24` physical cores / `24` logical threads (`HT Off`), 2 MB L2 per P-core, **4 MB L2 per 4-core E-core module (`E1–E4`)**, and a unified `L3 = 36864 KB` (**36 MB**, 24 slices at 1.5 MB each).
* **`SYSTEM_CPU_SET_INFORMATION` Specification:** In the Win32 API, `EfficiencyClass` evaluates to `1` for P-cores (`Core 0–7`) and `0` for E-cores (`Core 8–23`), while bit 0 of `AllFlags` reflects the **dynamic `Parked` power-saving state** at the moment of the dump (at idle, `Core 0, 1, 3, 6, 7` were observed in `Parked = 1`).
* **Attempt at Global User-Mode Core Reservation:** Calling `NtSetSystemInformation (Class 175)` returned kernel status code **`0xC0000003` (`STATUS_INVALID_INFO_CLASS`)**—core steering in Windows 11 operates at the process level via `SetProcessDefaultCpuSetMasks`.

### Stage 2. A/B Validation of the Visual Citadel (`Core 0, 1, 2, 3`) & `Guard Core`
* **Video Pipeline (`RTX 4060` on `Core 1 / 0x02` + `Intel UHD` on `Core 1+2 / 0x06` + `DWM` on `3846`):** Moving `RTX 4060` to `Core 2` (`0x04`) or expanding it onto `Core 0` (`0x03`) degraded frame smoothness; expanding the video domain onto `Core 0` (`3847 / 0x07`) or `Core 3` (`3854 / 0x0E`) proved counterproductive as it dilutes cache locality across the `Core 1–2 + E1` pair.
* **Clearing `Core 3` (`Guard Core`) & `Core 0` (Reserve near `IMC`):** Linking the desktop shell to `Core 3` (`983048`) degraded visual clarity. Keeping `Core 3` and `Core 0` clear of background affinity and interrupts leaves them completely unobstructed at idle and during media playback, while a full `ProcessorAffinity = 16777215` mask allows them to seamlessly absorb peak and gaming workloads.

### Stage 3. Relocating the Audio Citadel (`Core 7 + E2` / `61568`) & Event-Driven Audio Trigger
* Moving `audiodg.exe` from `Core 3 + E2` (`61448`) to **`Core 7 + E2` (`61568`)** eliminated intersection between audio and video threads in the central P-core zone, subjectively enhancing audio richness and on-screen color separation (`PER-4`).
* **Post-Silence Audit:** Direct `GetProcessDefaultCpuSetMasks` inspection revealed that after extended silence, Windows terminates `audiodg.exe` and spawns a fresh instance (`PID 12568`) upon new playback with a stock `CpuSet = 0`.
* **Loop-Free Solution (`MediaPipeline_AudioEvent_Pin`):** Built the lightweight `PinAudioOnEvent.ps1` script and registered a Task Scheduler trigger hooked to the native **`Microsoft-Windows-Audio/Operational`** log (`enabled: true`, `MultipleInstances = IgnoreNew`), instantaneously restoring `CpuSet = 61568` whenever audio playback starts.

### Stage 4. Non-Inheritable Soft `CPU Sets` & `Zero-Loop One-Shot` (`5s + 35s`)
* Instrumentally verified (`GetProcessDefaultCpuSetMasks`) that soft `CPU Sets` **are not inherited by child processes** (`Soft CpuSet = 0` on newly spawned processes).
* Moving `explorer.exe`, ASUS utilities, and game launchers onto `16777215` + a soft `CPU Set` in `E3` (`983040`) made it possible to completely eliminate the perpetual 30-second polling loop (`0.0%` configurator activity at idle).
### Stage 5. 60-Second Idle CPU Consumption Snapshot & `Session 1` Audit
A direct 60-second CPU time measurement at idle (`Start-Sleep -Seconds 60` with zero user input) paired with a user session (`SessionId = 1`) process audit established the exact system activity profile:
* **60-Second Idle CPU Consumption (`CpuSec60`):** `System` (`1.297 s`), `dwm` (`0.859 s` on `3846`), `chrome` (`0.297 s`), `esrv_svc` (`0.234 s` in `15728640`), `MsMpEng` (`0.203 s`), `svchost / camsvc` (`0.188 s`), `NVDisplay.Container` (`0.109 s`), `esrv` (`0.094 s` in `15728640`), `ipf_helper` (`0.062 s` in `15728640`), `collector_service` (`0.047 s` in `15728640`), `WmiPrvSE` (`0.031 s` in `15728640`), `WUDFHost` (`0.031 s`).
* **Targeted Adjustments Based on Snapshot Data:**
  * Returned the system-level `NVDisplay.Container` (`LocalSystem`, `0.109 s/min`) polling daemon from `E1` (`3840`) back to `E4` (`15728640` + `EcoQoS`) to prevent cache noise inside `DWM`'s L2 domain.
  * Added `WUDFHost` and 5 background session agents (`WidgetBoard`, `MicrosoftStartFeedProvider`, `CrossDeviceResume`, `FileCoAuth`, `OneDrive.Sync.Service`) to the `E4` (`15728640` + `EcoQoS`) isolation pool.
  * Pinned the restartable `sihost` shell infrastructure host into the native `E3` (`983040`) pool.

### Stage 6. Sequential Process A/B Testing & Discovery of Bidirectional Session Bridges (`v11.1`)
A series of sequential live A/B tests across user session processes uncovered a clear functional pattern (`COR-11` / `HYP-9`):
1. **Evicting Web Widgets from Explorer's Cache (`E3` → `E4`):** Individual testing of `msedgewebview2`, `SearchHost`, `WidgetService`/`Widgets`, and `SecurityHealthSystray` confirmed that **`SearchHost` and `SecurityHealthSystray`** must remain in `E3` (`983040`) alongside `explorer.exe`, whereas the heavy Chromium engine **`msedgewebview2` and `WidgetService`/`Widgets`** belong in `E4` (`15728640` + `EcoQoS`).
2. **Confirmed Bidirectional Session Bridges (without `EcoQoS`):** Event-driven session agents linking the `E3` desktop shell to graphics (`E1`) or audio (`E2`) produced a clear positive impact when assigned a dual-cluster `CPU Set`:
   * **`fontdrvhost.exe`** → `986886` (`3846 + E3`) — direct font rendering bridge between `DWM` and shell windows.
   * **`igfxEM.exe`**, **`AsusOSD.exe`**, and session-level **`NVDisplay.Container.exe` (`plugins\Session`)** → `986880` (`E1 + E3`) — eliminates cross-cluster delays during window management, display mode switches, and OSD overlays.
   * Session-level **`RtkAudUService64.exe -background`** → `1044480` (`E2 + E3`) — direct bridge between the audio pipeline and the user system tray.
3. **Rejected Bridge Candidates (Retained in Single Specialized Clusters):** Streaming DSP handler `DAX3API.exe -capturestream` (kept in `E2 = 61440`), panel profile controller `ASUSSmartDisplayControl.exe` (kept in `E1 = 3840`), and driver host `WUDFHost.exe` (kept in `E4 = 15728640` + `EcoQoS`).
## 3. FINAL SILICON & RESOURCE ALLOCATION MAP (`v11.1 FINAL`)

| Target Die Node | Role in `v11.1` Architecture | Mask / Mechanism | Function & Behavior Under Load |
| :--- | :--- | :--- | :--- |
| **`Core 0`** *(P-core)* | **Clean Reserve near Memory Controller (`IMC`)** | Free reserve | Cleared of `explorer` and background affinity; first-tier reserve for active workloads and 32-bit games (`MediaPipeline.SA.asi`). |
| **`Core 1 + Core 2 + E1`** | **Visual Citadel** | `IRQ 0x02 / 0x06` + **`CPU Set 3846`** | `RTX 4060` (`Core 1`), `Intel UHD` (`Core 1+2`), `dwm.exe` (`16777215` + `3846`, no `MPO`, `Grayscale AA`). |
| **`Core 1–2 + E1 + E3`** | **Font Session Bridge** | `16777215` + **`CPU Set 986886`** | `fontdrvhost.exe` — bridges `DWM` glyph rendering with `explorer` (`E3`) desktop windows. |
| **`Core 3`** *(P-core)* | **Primary `Guard Core` (Silence Barrier)** | Free buffer | Cleared of `audiodg` and background services; separates the Visual Citadel (`Core 1–2`) from peripherals (`Core 4–7`). |
| **`Core 4, 5, 6`** | **Clean Peripheral Buses** | `IRQ 0x10 / MSI-X / 0x40` | `Core 4` (Wi-Fi 6E / Eth), `Core 5` (NVMe read DPCs), `Core 6` (USB / Mouse) — cleared of shell overhead. |
| **`Core 7 + E2`** | **Local Audio Citadel** | `IRQ 0x80` + **`CPU Set 61568`** | Hardware audio `IRQs` (`Core 7`) + `audiodg.exe` (`61568`) + event hook `MediaPipeline_AudioEvent_Pin`. |
| **`E1` (`3840`) / `E2` (`61440`)** | **Local Display & Audio Helpers** | `16777215` + **`3840` / `61440`** (no `EcoQoS`) | `E1`: `igfxCUIService`, `IntelCpHDCPSvc`, `IntelCpHeciSvc`, `OneApp.IGCC.WinService`, `ASUSSmartDisplayControl`. `E2`: `DAX3API`, `IntelAudioService`, system-level `RtkAudUService64`. |
| **`E1 + E3` (`986880`) / `E2 + E3` (`1044480`)** | **Graphics & Audio Session Bridges** | `16777215` + **`986880` / `1044480`** (no `EcoQoS`) | `986880`: `igfxEM`, `AsusOSD`, session `NVDisplay.Container (Session)`. `1044480`: session `RtkAudUService64 (-background)`. |
| **`E3` (`Core 16–19`, 4 MB L2)** | **Interactive Shell & UI Brokers** | `16777215` + **`CPU Set 983040`** | `explorer.exe`, `sihost`, `RuntimeBroker`, `ShellExperienceHost`, `ApplicationFrameHost`, `SearchHost`, `SecurityHealthSystray`, `ctfmon`, `AsusHotkey`, `AsusPTPService` + launchers (`EcoQoS`). |
| **`E4` (`Core 20–23`, 4 MB L2)** | **Isolated Background Pool & Viewers** | `16777215` + **`CPU Set 15728640` + `EcoQoS`** | System `NVDisplay.Container (LocalSystem)`, `WUDFHost`, `msedgewebview2`, `Widgets`, `WidgetBoard`, `OneDrive.Sync.Service`, 26 background services + viewers (`0.exe`, `FSViewer`, `SumatraPDF`, `notepad`). |
| **All 24 Threads (`Core 0–23`)** | **Unrestricted Multi-Threaded Pool** | `16777215` (`CPU Set = 0`) | Web browsers (`Chrome`, `Edge`, `Firefox` with `Quick Sync`), OS kernel, 64-bit games. |

---

## 4. REGISTRY OF REJECTED & CLOSED HYPOTHESES (`v11.0` — `v11.1`)

1. **Perpetual Idle Polling Loop (`while ($true)` every 30s) — REPLACED BY `Zero-Loop One-Shot` + Event-Driven Audio Trigger:** Full RAM unload of the configurator + `MediaPipeline_AudioEvent_Pin` event hook achieved `0%` idle polling overhead and reliable `audiodg` re-pinning after silent gaps.
2. **Expanding the Video Domain (`DWM` / `Intel UHD`) onto `Core 0` (`3847 / 0x07`) or `Core 3` (`3854 / 0x0E`), Moving `RTX 4060` (`0x04 / 0x03`), or Linking the Shell to `Core 3` (`983048`) — REJECTED:** Optimal balance is strictly `Core 1 + Core 2 + E1` (`3846`) with an unobstructed `Core 3` (`Guard Core`).
3. **Shifting Browser Processes (`16777209`), Returning `audiodg` to `Core 3` (`61448`), `NtSetSystemInformation (175)` (`0xC0000003`), and Static `IFEO` Entries for Game Launchers — REJECTED / CLOSED.**
4. **Placing Background Services in `E3` (`16711680`), Moving `SearchHost` / `SecurityHealthSystray` Out of `E3`, or Adding `DAX3API -capturestream`, `ASUSSmartDisplayControl`, or `WUDFHost` to Bidirectional Bridges — REJECTED BASED ON `v11.1` SEQUENTIAL A/B TESTS.**

---

## 5. FINAL VERIFICATION RESULT (`ProtocolScanner v11.1 FINAL`)

An independent `read-only` audit of 22 protocols across 5 categories confirmed:
* **Category A:** `24 threads` (`HT Off`), `MediaPipeline_DwmAudio_Pin` (`Ready`, `0` idle loops), and `MediaPipeline_AudioEvent_Pin` (`Ready`).
* **Category B:** `PCIe ASPM = Off`, `USB Selective Suspend = Off`, `NVMe APST = Off`, `Wi-Fi 6E` (`MIMO = 3`, `Booster = 0`).
* **Category C:** `OverlayTestMode = 5`, `Grayscale AA`, `Intel DPST = 0x9250`, software `ACM` disabled.
* **Category D:** `DWM` (`3846`), `fontdrvhost` (`986886`), `audiodg` (`61568`), `igfxEM` (`986880`), `explorer` (`983040`), background pool in `E4` (`15728640`).
* **Category E:** `SystemResponsiveness = 10`, `LastAccess = 2/3`, `BypassIO` active, `Edge StartupBoost = 0`.
* **Final Scanner Verdict:** **`22 ACTIVE / 0 SLEEPING`**.
