# ENGINEERING REPORT ON EXPERIMENTS AND EVOLUTION OF THE MEDIA PIPELINE ARCHITECTURE (v10.3 FINAL)
**Document Purpose:** Consolidated log of live verifications, instrumental measurements (`irq_runs.csv`, `ThreadCheck`, `QosCheck`, `ProtocolScanner`), browser and audio protocols, perceptual evaluations, and unresolved or rejected hypotheses.
**Compatible Scripts:** `02_MediaPipeline_Routing_v10.3_FINAL_2026-11-28.ps1` and `ProtocolScanner_v10.2_FINAL.ps1` (`20/20 ACTIVE`).
**Platform and Mandatory Conditions:** ASUS ROG Strix (Intel Core i9-14900HX: 8 P-cores `Core 0–7` + 16 E-cores `Core 8–23`, **Hyper-Threading disabled in BIOS = 24 logical threads**, hybrid display output `MSHybrid`: Intel UHD Graphics + NVIDIA RTX 4060, display panel `Sharp SHP1590` `2560×1600 @ 240 Hz` `8-bit + FRC` with a custom self-signed `Display P3` driver profile and software `ACM` disabled, audio `Realtek ALC294` `32-bit / 48 kHz` + `Cirrus Logic CS35L51 Smart Amp` + `Intel Smart Sound DSP`, networking `Intel Wi-Fi 6E AX211`, storage `Samsung 990 PRO 1TB` + `Micron 1TB NVMe SSD`, RAM `16 GB`, Windows 11).

---

## 1. PROJECT GOAL AND ENGINEERING PROTOCOL FILTER
* **Primary Goal (`Asymmetric Hybrid Isolation & Temporal Determinism`):** Adapt the philosophy of real-time operating systems (`Linux RT / PREEMPT_RT`) to a consumer hybrid CPU in stock Windows 11 without stripping OS features — not for peak FPS, but for **temporal grid determinism** and perceptual naturalness.
* **Automated Selection Criterion ("Zero-Interruption Protocol" vs. "Enhancer / Power-Saving Mode"):**
  1. *Continuity Break Indicator (`State-Transition Penalty`):* Mechanisms that put a bus or controller to sleep during idle gaps between packets to save milliwatts (`PCIe ASPM L1`, `Wi-Fi SMPS`, `USB Selective Suspend`, `NVMe DISKIDLE / APST`) are disabled strictly on AC power (`AC`) and preserved on battery (`DC`).
  2. *Signal Mediation Indicator (`Signal-Path Interception`):* Intermediate filters and wrappers (`Intel DPST`, `MPO`, subpixel `ClearType` / `EnhancedContrast`, double conversion `sRGB → FP16 scRGB → P3` in `ACM` on an `8-bit + FRC` panel) are replaced with pass-through protocols (unified `DWM` → direct `Display P3` + luminance-based `Grayscale AA`).
  3. *Asymmetric Offloading Indicator:* Latency-sensitive bridges (`dwm`, `audiodg`) and browsers retain freedom across all 24 cores, while background noise sources (`explorer`, launchers, 46 background services) are isolated within E-clusters and `EcoQoS`.
* **Methodology:** Every hypothesis is verified live via a `read-only` snapshot, a test script, and a **mandatory exact rollback** with visual and auditory evaluation. Explanations lacking direct instrumentation are explicitly marked as *(engineering assumption / working hypothesis)*.

---

## 2. VERIFIED AND CONFIRMED (INCLUDED IN THE `v10.3 FINAL` BASELINE)

### A. Instrumental Interrupt Map (`irq_runs.csv`), `ThreadCheck`, and `QosCheck`
* **Hardware Enforcement of `HT Off`:** Instrumentally confirmed (`NumberOfCores = 24`, `NumberOfLogicalProcessors = 24`). Script `02` enforces a strict `throw` check.
* **Controlled 30-Second Measurement (`irq_runs.csv`, 5 scenarios: idle BT on / off / off-2 / YouTube / `diskread`):**

| Core (P-Core) | Assigned / Observed Devices | `IRQ/s` (idle BT on / off / off-2 / YouTube / `diskread`) | `DPC/s` in the same order | Measurement Conclusion |
| :--- | :--- | :--- | :--- | :--- |
| **`Core 0 (0x01)`** | Base timers + input (`983105`) | `25–78 IRQ/s` | Minimal | Least loaded P-core regarding video (`Core 1–2`) and disk `DPC` (`Core 4–5`) — compromise reserve for 32-bit games (`RR-1`). |
| **`Core 1 (0x02)`** | **NVIDIA RTX 4060** (`MSI`) | Graphics/composition | `50–55.8 DPC/s` | Clearly localized on `Core 1`. |
| **`Core 1+2 (0x06)`** | **Intel UHD Graphics** | Graphics/composition | Adjacent to `DWM` | Directional locality between frame producer and consumer. |
| **`Core 4 (0x10)`** | **Intel Wi-Fi 6E** and **Realtek Eth** (`MSI`) | `494 / 457 / 519 / 376 / 312` | `48 / 44 / 58 / 49 / 127` | Also absorbs `DPC` spikes (`127 DPC/s`) during disk reads (`diskread`). |
| **`Core 5 (0x20)`** | Constant background + `NVMe DPC` queues | `524 / 358 / 296 / 430 / 420` | `72 / 51 / 36 / 45 / 135` | Carries a persistent background `IRQ` load (source unisolated), while disk reads elevate only `DPC/s` (`135 DPC/s`). |
| **`Core 6 (0x40)`** | **Intel USB 3.20 / xHCI (`DEV_7A60`)** | `31 / 26 / 101 / 66 / 77` | `27 / 26 / 18 / 23 / 16` | Architecturally services input, drives, and USB-Bluetooth (in the repeat series, the drop upon disabling BT did not reproduce). |
| **`Core 7 (0x80)`** | **Intel Smart Sound** and **NVIDIA HDMI** | `12 IRQ/s` (YouTube) | `2.8 DPC/s` | Audio controller bus; during YouTube playback, an `IRQ` increase was also noted on `Core 3` (`62` vs. `2–6` at idle). |

* **E-Core Cleanliness (`Core 8–23`):** At idle, `DPC/s` across all 16 E-cores is near `0`, while under YouTube video playback, activity softly localizes in target clusters `E1` (`Core 9–10`: `42` and `88 IRQ/s`) and `E2` (`Core 12`: `92 IRQ/s`).
* **Asymmetric Hybrid Isolation `v10.3` (`ThreadCheck` and `QosCheck`):**
  * A `SetThreadIdealProcessor` snapshot revealed that when using soft `CPU Sets` alone, `explorer.exe` still held 31 threads on audio `Core 7` and 22 threads on video `Core 1`, whereas locking `dwm` and `audiodg` themselves into a hard affinity mask deprived them of "breathing room" during load spikes.
  * **Final `v10.3 FINAL` Solution:** Bridges `dwm.exe` and `audiodg.exe` run on **unrestricted 24 cores (`16777215`) + soft `CPU Sets` (`3846` and `61448`) + `Auto (0/0)`**, while background noise sources are hard-isolated (`explorer/Shell = 983105`, game launchers `Steam/Epic/GOG = 983040` in clean `E3` excluding `Core 4/5`, cold viewer `0.exe = 15728640`), browsers are kept at `16777215` without mask inheritance, and 46 background processes are placed into `EcoQoS` (`QosCheck` confirmed that `explorer` and active `msedge` tabs operate in `Normal / Auto` without responsiveness throttling).

### B. Continuity Across All 4 Buses Without Enhancers and Direct `BypassIO` Path
* **1. `PCI Express ASPM = 0` on AC Power (`AC`):** Disabled deep link sleep for `GPU`, `NVMe`, and `Wi-Fi` lanes on AC power (`2` preserved on battery).
* **2. `Intel Wi-Fi 6E AX211` (`MIMOPowerSaveMode = 3` — No SMPS, `ThroughputBoosterEnabled = 0`):** Disabled dynamic second-antenna sleep during idle gaps, and disabled the `ThroughputBoosterEnabled` enhancer in full compliance with the "Protocol vs. Enhancer" filter.
* **3. `USB Selective Suspend = 0` on AC Power (`AC`):** Prohibited temporary port suspension on the `Intel USB 3.20 / xHCI` controller (`Core 6`) on AC power (`1` preserved on battery).
* **4. `NVMe DISKIDLE = 0` and `NVMe APST = 0` on AC Power (`AC`):** Exposed `Attributes = 2` for GUID `0012ee47-9041-4b5d-9b77-535fba8b1442\d639518a-e56d-4345-8af2-b9f32fb26109` and disabled idle sleep for `Samsung 990 PRO` and `Micron NVMe` drives strictly on AC power (`DC` battery behavior preserved).
* **5. End-to-End `DirectStorage / BypassIO` Protocol:** Verification via `fsutil bypassIo state c:\` confirmed full hardware support with no blocking filter drivers (`Storage Type: NVMe | Storage Driver: Compatible with BypassIo`), paired with `disablelastaccess = 3`, `disable8dot3 = 1`, and `memoryusage = 1`.

### C. Graphics Pipeline (`Display P3` + `Grayscale AA`), Studio Audio (`32-bit / 48 kHz`), and `ProtocolScanner`
* **Unified `DWM` Without `MPO` (`OverlayTestMode = 5`) + Custom `Display P3` Driver Profile + `Intel DPST = 0x9250`:** Eliminated gamma shifts between the video overlay plane and the desktop.
* **Pure Whole-Pixel Luminance Antialiasing (`Grayscale AA`):** `ClearTypeLevel = 0`, `EnhancedContrastLevel = 0` (`Avalon.Graphics\DISPLAY1`), and `FontSmoothingType = 1` (`Control Panel\Desktop`) within the native `Display P3` profile removed subpixel color fringing and produced natural halftones.
* **Browsers and Studio Audio:** `Chrome` and `Edge` require the `--force-color-profile=display-p3-d65` flag (without it, Chromium falls back to narrow `sRGB`), while `Firefox` uses `ICC v4` (`gfx.color_management.enablev4 = true`, `mode = 1`). An `MMDevices\Audio\Render` snapshot confirmed a **`32-bit / 48000 Hz`** speaker output format with zero quantization loss alongside `Audio Offload`, `Cirrus Logic Smart Amp`, and 5 `MMCSS` profiles (`Priority = 6`, `High` for 4 streaming/audio profiles, `NetworkThrottlingIndex = 0xffffffff`).
* **Independent `read-only` Auditor `ProtocolScanner_v10.2_FINAL.ps1`:** Confirmed active status for all **20 out of 20 protocols (`20 ACTIVE / 0 SLEEPING`)**.
---

## 3. TESTED AND REJECTED / CLOSED (DO NOT PROPOSE AGAIN!)

All solutions listed below were tested live (or via instrumental audit), evaluated through rollback, and **deemed harmful, redundant, or inapplicable on the current display panel**:

1. **Forced 10-Bit `Windows Auto Color Management (ACM)` Pipeline (`AutoColorManagementEnabled = 1`) — CLOSED / REJECTED FOR THIS PANEL (`HYP-1`):**
   * *What was tested:* Enabling the 10-bit / FP16 `DWM` buffer on the `Sharp SHP1590` panel (`2560×1600 @ 240 Hz`) with progressive reduction of SDR white brightness `SDRContentBrightness` (`2500 → 750` / ~60 nits) and `ClearType` disabled.
   * *Outcome:* Causes persistent, fatiguing sharpness and eye strain even at minimum brightness.
   * *Technical Root Cause:* On a 240 Hz `8-bit + FRC` panel, intermediate `sRGB → FP16 scRGB → Display P3` conversion in `DWM` induces high-frequency temporal dithering noise from the `FRC` algorithm. Direct 8-bit output using the custom `Display P3` driver profile with `Grayscale AA` and application-level color management is optimal for this panel *(behavior on native 10-bit OLED panels has not been tested)*.

2. **Hard Affinity Locking of `dwm.exe` and `audiodg.exe` Bridges (`ProcessorAffinity` `3846` / `61448`):**
   * *Outcome:* Eliminated `explorer` noise, but deprived `dwm` and `audiodg` of "freedom and breathing room" during peak loads compared to the `v10.3` asymmetric hybrid (where bridges remain free across all 24 cores + soft `CPU Sets`, while only `explorer` and launchers are hard-locked).

3. **Short Fixed Scheduler Quanta (`Win32PrioritySeparation = 38 / 0x26`):**
   * *Outcome:* Rejected during audit — short fixed quanta increase context switches, flush the L2 cache, and skew scheduling priority toward the foreground window at the expense of `DWM` and `audiodg` bridges. Retained stock `Win32PrioritySeparation = 2`.

4. **Forced Explicit `HighQoS` (`ControlMask = 1, StateMask = 0`) on `dwm.exe` and `audiodg.exe` Bridges:**
   * *Outcome:* Reverted stock `Auto (0/0)` mode combined with `High` priority and `CPU Sets` runs freer and more naturally (forced `HighQoS` interferes with smooth Intel Thread Director frequency modulation between frames).

5. **Disabling Kernel and Driver Code Paging (`DisablePagingExecutive = 1`):**
   * *Outcome:* On 16 GB of RAM, pinning unused driver sections into the non-paged pool bloats memory footprint similarly to `memoryusage = 2`. Retained stock `DisablePagingExecutive = 0`.

6. **Pinning Multi-Queue `NVMe MSI-X` Interrupts to a Single Core (`Core 5`):**
   * *Outcome:* Rejected — funneling multi-queue `MSI-X` interrupts into a single core destroys SSD queue parallelism.

7. **External Splitting and Core-Mask Pinning of Browser Processes (`Chrome`, `Edge`, `Firefox`):**
   * *Outcome:* Breaks `Mojo IPC` synchronization in Chromium and causes entire-browser freezes. Browsers run unrestricted across all 24 cores (`16777215`).

8. **Any WMI Calls (`Get-CimInstance`) Inside the Controller's Main Loop:**
   * *Outcome:* Wakes the `WmiPrvSE` service every 30 seconds and loads the shared L3 bus. Zero WMI calls are permitted inside the controller loop.

9. **Disabling Functional Windows Services and Rewriting Environment Variables (`PATH` / `TEMP`):**
   * *Outcome:* Compromises OS integrity and slows shell alias resolution. Functional services remain enabled and are assigned to `EcoQoS`.

10. **Wi-Fi Enhancer `ThroughputBoosterEnabled = 1`:**
    * *Outcome:* Disabled (`0`) as a software driver enhancer under the "Protocol vs. Enhancer" filter (retaining only the protocol-level `MIMOPowerSaveMode = 3` — No SMPS).

11. **Disabling Hardware-Accelerated GPU Scheduling (`HAGS` — `HwSchMode = 1`):**
    * *Outcome:* Stock `HwSchMode = 2` feels noticeably snappier. Retained stock `HAGS = 2`.

12. **Interfering with Core Parking (`CPMINCORES = 100`), Global Kernel Timer Resolution, `BackgroundOnly` in `MMCSS`, Network `RSS`, `FlipQueueSize = 1`, `IDLERESILIENCY`, and `LatencyHintPerf / EPP`:**
    * *Outcome:* Causes thermal limit (`TDP`) dilution, VRM ripple, a 15× spike in wakeups, or lack of support in the i9-14900HX power plan. Left at stock defaults.

13. **Moving Audio to Cluster `E4` (`15728648`), Compressing the Background Pool into 8/12 Cores, and Inflating Metadata Cache (`memoryusage = 2`):**
    * *Outcome:* Harsh audio timbre, background pool congestion, and eviction of graphics buffers from RAM.

---

## 4. UNRESOLVED ITEMS AND OPEN DEVELOPMENT VECTORS

1. **CPU Quota Throttling for Windows Defender Background Scans (`ScanAvgCPULoadFactor = 15%`) — UNRESOLVED:**
   * *What was tested:* Limiting CPU load percentage for scheduled Defender scans (`Set-MpPreference -ScanAvgCPULoadFactor 15 -EnableLowCpuPriority $true`).
   * *Result:* Inconclusive effect (the parameter acts as a soft guideline and does not apply to manual scans). Restored stock `ScanAvgCPULoadFactor = 50` and `EnableLowCpuPriority = False`.
2. **Verifying `EcoQoS` Flag Inheritance by Games Launched from `Steam` (`HYP-6`):**
   * *Rationale:* `QosCheck` confirmed no `EcoQoS` inheritance for `explorer` and `msedge`. When launching a heavy game from `Steam` (which is isolated in `983040` with `EcoQoS`), it must be verified that the child game process itself does not inherit the "Efficiency mode" (`EcoQoS`) badge in Task Manager.
3. **`IoPriority` Queue Prioritization for Heavy Background Services (`HYP-4`):**
   * *Rationale:* Test targeted lowering of `IoPriority` to `0` (`Very Low`) via `IFEO\PerfOptions` for background update/telemetry services (similar to `SearchIndexer`) to reduce NVMe contention with the latency-sensitive pipeline.
4. **Evolution of `ProtocolScanner` into a Full `Protocol Orchestrator Agent` (`HYP-5`):**
   * *Rationale:* Add **`-Heal`** (targeted restoration of only those protocols reset by Windows or driver updates) and **`-Baseline`** (atomic A/B toggle back to stock defaults for comparative benchmarks) switches to the existing 20-point `read-only` scanner, along with panel EDID parsing for universal detection of `8-bit + FRC`.

---

## 5. QUICK REFERENCE FOR ANY AI ASSISTANT
1. **Do NOT propose** anything from Section 3 (including `ACM = 1` on this panel, hard affinity locking of `dwm`/`audiodg` bridges, `Win32PrioritySeparation = 38`, `HighQoS` `ControlMask = 1` on bridges, `DisablePagingExecutive = 1`, pinning `NVMe MSI-X` to a single core, `ThroughputBoosterEnabled = 1`, splitting browser processes, WMI calls in loops, disabling Windows services, modifying `PATH`/`TEMP`, disabling `HAGS`, modifying `CPMINCORES`, accelerating the global kernel timer, `FlipQueueSize = 1`, or `memoryusage = 2`).
2. **Respect the `v10.3` Asymmetric Hybrid and Empirical Rigor:** Keep bridges (`dwm`, `audiodg`) free across all 24 cores + `CPU Sets`; keep noise sources (`explorer`, launchers) hard-isolated in `E3` + `EcoQoS` for background tasks; keep buses (`PCIe`, `USB`, `NVMe`) continuous strictly on AC power (`AC`) and power-saving on battery (`DC`); always separate hypotheses and subjective impressions from instrumental facts.
3. **File Encoding:** When saving `.ps1` scripts for direct execution from disk, always remind the user to use **`UTF-8 with BOM`** encoding.
