# UNIFIED ARCHITECTURAL MANIFEST: HYBRID MEDIA PIPELINE & SYSTEM BUSES (`v10.4 FINAL`)
**Documentation Version:** v10.4 FINAL (Meta-Architecture + 5-Level Hierarchy + Asymmetric Isolation + Empirical Rigor) | **Date:** 2026-11-28
**Compatible Scripts:** `EN_02_MediaPipeline_Routing_v10.4_FINAL.ps1` and `EN_01_ProtocolScanner_v10.2_FINAL.ps1` (`20/20 ACTIVE`).

## Hardware Boundary & Target Platform
* **Platform:** ASUS ROG Strix — Intel Core i9-14900HX (`8 P-cores: Core 0–7` + `16 E-cores: Core 8–23`, **Hyper-Threading disabled in BIOS = 24 logical threads**, enforced by script `throw` check).
* **Graphics & Display:** MSHybrid (`Intel UHD Graphics` + `NVIDIA RTX 4060`), `Sharp SHP1590` panel (`2560×1600 @ 240Hz`, `8-bit + FRC`), custom self-signed EDID/ICM `Display P3` monitor driver installed via `pnputil` (without `Test Signing`; rollback via Device Manager → `Generic PnP Monitor`), **Windows ACM disabled**.
* **Audio, Network & Storage:** `Realtek ALC294` (`32-bit / 48kHz`) + `Cirrus Logic CS35L51 Smart Amp` + `Intel Smart Sound DSP`, `Intel Wi-Fi 6E AX211`, `Samsung 990 PRO 1TB` + `Micron 1TB NVMe SSD` (`BypassIO` active), `16 GB RAM`, Windows 11.

## Core Architectural Principles (`v10.4`)
1. **`Principle of Computational & Data Locality`:** *Do not force data, interrupts, and threads to travel across cores, L2 cache clusters, and power states further than necessary.*
2. **`Principle of Tonal Continuity & Cohesion`:** *Do not force image and audio signals to deviate from the source scene more than necessary. More continuous signal flow without intermediate filters = better perceptual fidelity.*

---

## LEVEL 0. META-ARCHITECTURE (`PROTOCOL ORCHESTRATOR` — CONCEPTUAL MODEL)
1. **`Protocol Capability Matrix`:** Hardware capability awareness at device connection (e.g., `Sharp SHP1590`: `240Hz`, `Display P3`, `8-bit + FRC` — Windows `ACM` triggers temporal dithering artifacts; optimal path: native `Display P3` + whole-pixel `Grayscale AA` + unified `DWM` without `MPO`).
2. **`Protocol Registry`:** Curated configurations drawn from 4 engineering disciplines (`Linux RT / PREEMPT_RT`, `Pro Audio / DAW`, `Wayland DRM-KMS / Apple Display Pipeline`, `Xbox DirectStorage / HPC`) with strict AC/DC separation and narrow rollbacks.
3. **`Protocol Orchestrator Agent` / `ProtocolScanner`:** Implemented read-only auditor (`EN_01_ProtocolScanner_v10.2_FINAL.ps1`) verifying 20 protocols across 5 categories (`20 ACTIVE / 0 SLEEPING`).

---

## LEVEL I. PHYSICAL & HARDWARE LAWS (`LAW-1` — `LAW-9`)
* **`LAW-1` (Migration Cost):** Minimizing `ISR + DPC` and thread migrations across 4-core L2 cache modules reduces `Ring Bus` coherency traffic and improves `Temporal Determinism`.
* **`LAW-2` (Cross-Domain Interference):** Sharing a core or L2 cluster between asynchronous noise (network, WMI, background tasks) and latency-sensitive media pipelines creates temporal and power interference *(working model: `Scheduling-Induced Power & Clock Jitter`)*.
* **`LAW-3` (Directed Producer-Consumer Locality):** Co-locating a coupled producer-consumer pair (`iGPU` + screen compositor) inside one L2 module reduces cross-cluster transfers, whereas co-locating unrelated threads causes L2 cache thrashing.
* **`LAW-4` (`State-Transition Penalty`):** Putting active buses (`PCIe ASPM L1`, `Wi-Fi SMPS`, `USB Selective Suspend`, `NVMe DISKIDLE/APST`) to sleep during micro-idle gaps saves milliwatts on battery (`DC`), but introduces wake-up latency and `DPC` spikes on `AC` power.
* **`LAW-5` (`Signal-Path Interception`):** Intermediate filters altering gamma, brightness, overlay planes, or subpixel geometry (`Intel DPST`, `MPO`, subpixel RGB `ClearType`, double `sRGB → FP16 scRGB → P3` conversion on `8-bit + FRC` panels) degrade tonal continuity.
* **`LAW-6` (Luminance Adaptation):** Expanding color gamut requires matching SDR white luminance to ambient lighting; excessive white luminance destroys halftone plasticity and induces visual fatigue.
* **`LAW-7` (Single-Threaded Legacy Loops):** Legacy single-threaded engines (`RDTSC` timers + input polling) require a P-core free from display composition (`Core 1–2`) and heavy storage `DPC` queues (`Core 4–5`).
* **`LAW-8` (IPC Barrier Integrity):** Multi-process pipelines with tight internal synchronization (`Chromium Mojo IPC`) must never be split across disjoint core affinity masks.
* **`LAW-9` (RAM Buffer Optimum):** Locking unused driver sections or bloating metadata caches on 16 GB RAM evicts active media and graphics buffers.
---

## LEVEL II. WINDOWS 11 & BROWSER COROLLARIES (`COR-1` — `COR-9`)
* **`COR-1` (Asymmetric Hybrid Isolation `v10.4`):** Sensitive bridges (`dwm.exe`, `fontdrvhost.exe`, `audiodg.exe`) retain **full 24-core freedom (`16777215`) + soft `CPU Sets` hints (`3846`, `61448`) + `Auto (0/0)` QoS**. Background noise sources (`explorer/Shell = 983105`, game launchers `983040` in clean `E3` without `Core 4/5`, cold image viewer `15728640`) are hard-pinned via `ProcessorAffinity`, while **`AUTO-UNINHERIT`** automatically restores all 24 cores (`16777215`) to any child process/game/browser, and 46 background services run in hardware **`EcoQoS`**.
* **`COR-2` (Unified `DWM` without `MPO`):** Setting `OverlayTestMode = 5` routes video playback and desktop composition through a single unified `dwm.exe` (`High`) pipeline.
* **`COR-3` (Direct `Display P3` & Whole-Pixel `Grayscale AA`):** Custom EDID/ICM `Display P3` driver (without `ACM`), `Intel DPST` disabled (`0x9250`), and pure luminance whole-pixel grayscale anti-aliasing (`ClearTypeLevel = 0`, `EnhancedContrastLevel = 0`, `FontSmoothingType = 1`) eliminate subpixel fringing and preserve smooth halftones.
* **`COR-4` (Bus Continuity on AC Power without Enhancers):** On AC power, `PCIe ASPM = 0`, `USB Selective Suspend = 0`, `NVMe DISKIDLE = 0`, and `NVMe APST = 0` (via GUID `d639518a`) are disabled while DC battery power saving remains intact. On `Intel Wi-Fi 6E AX211`, protocol `MIMOPowerSaveMode = 3` (No SMPS) is enabled with the driver enhancer `ThroughputBoosterEnabled = 0` disabled.
* **`COR-5` (Bit-Transparent Audio & `MMCSS`):** `32-bit / 48kHz` output without software resampling + `Intel Smart Sound DSP` `Audio Offload` + `Cirrus Logic Smart Amp` + aligned `MMCSS` profiles (`Priority = 6`, `High` scheduling for `Playback`, `Audio`, `Pro Audio`, `Distribution`; `NetworkThrottlingIndex = 0xffffffff`; `ClockRate = 10000`).
* **`COR-6` (Browser Integrity & Native Color Management):** Multi-process browsers (`Chrome`, `Edge`, `Firefox`) run freely on all 24 cores (`16777215`) with `Intel Quick Sync` (`GpuPreference = 1`), `--force-color-profile=display-p3-d65` in Chromium, and `ICC v4` (`gfx.color_management.enablev4 = true`, `mode = 1`) in Firefox.
* **`COR-7` (Zero-WMI Passive Controller):** `PinMediaProcesses.ps1` runs on `Core 23` (`8388608`, `Idle`, `EcoQoS`) with two fast startup passes (`2s + 5s`) followed by a `30s` polling interval and zero WMI calls in the loop.
* **`COR-8` (`DirectStorage / BypassIO` & Clean Storage):** `BypassIO` verified active on `C:`, `disablelastaccess = 3`, `disable8dot3 = 1`, `memoryusage = 1`, `DisablePagingExecutive = 0`, and `MemoryCompression = False`.
* **`COR-9` (Preservation of OS Power Budget & Services):** Default core parking (`CPMINCORES = 5`), `HAGS = 2`, default kernel timer resolution, `RSS`, driver `FlipQueueSize`, `Win32PrioritySeparation = 2`, and all functional Windows services remain untouched.

---

## LEVEL III. PLATFORM ROUTING TABLE (`RR-1` — `RR-14` — ASUS ROG STRIX `i9-14900HX`)

| Rule & Domain | Hardware Cores / L2 Island | Mask & Mechanism | Bound Devices, Services & Processes |
| :--- | :--- | :--- | :--- |
| **`RR-1` (32-bit Fallback)** | P-core `Core 0` | `1` (`0x01`) `WinAPI` | Compromise reserve for legacy single-threaded 32-bit games (free from `Core 1–2` display and `Core 4–5` storage `DPC`; baseline timer/input `25–78 IRQ/s`). |
| **`RR-2` (Discrete GPU)** | P-core `Core 1` | `2` (`0x02`) `IRQ Affinity` | **NVIDIA RTX 4060** `ISR + DPC` (`MSI`, `ASPM = 0` on AC). |
| **`RR-3` (Display Bridge)** | All 24 cores + hint `P1–2 + E1` | `16777215` + **`CPU Sets` `3846`** | `dwm.exe` (`High`), `fontdrvhost.exe` (unified `DWM` without `MPO`, `Grayscale AA`, `Auto 0/0`) — full 24-core freedom + L2 locality near `Intel UHD (0x06)`. |
| **`RR-4` (Audio Bridge)** | All 24 cores + hint `P3 + E2` | `16777215` + **`CPU Sets` `61448`** | `audiodg.exe` (`High`, `32-bit/48kHz`, `Audio Offload` + `Cirrus Logic Smart Amp`, `MMCSS = High`, `Auto 0/0`). |
| **`RR-5` (Network Bridge)** | P-core `Core 4` | `16` (`0x10`) `IRQ Affinity` | **Intel Wi-Fi 6E AX211** (`No SMPS`, `ThroughputBooster = 0`) & **Realtek Ethernet** `ISR + DPC`; also absorbs storage `DPC` spikes during heavy disk reads (`127 DPC/s`). |
| **`RR-6` (Background IRQ + NVMe DPC)** | P-core `Core 5` (observed) | Multi-queue `MSI-X` | Exhibits constant baseline `IRQ` (`296–524 IRQ/s`, source unisolated) and absorbs `NVMe` `DPC` spikes (`135 DPC/s`); `DISKIDLE = 0` & `NVMe APST = 0` on AC. |
| **`RR-7` (Game Launchers)** | Clean **E3 (`Core 16–19`)** | `983040` (`0x0F0000`) **`Affinity` + `EcoQoS`** | `steam`, `steamwebhelper`, `EpicGamesLauncher`, `GalaxyClient` hard-isolated in clean `E3` (excluded `Core 4` & `Core 5`). |
| **`RR-8` (USB / xHCI Bus)** | P-core `Core 6` | `64` (`0x40`) `IRQ Affinity` | **Intel USB 3.20 / xHCI (`DEV_7A60`)** `ISR + DPC` (`USB Selective Suspend = 0` on AC; serves HID input, external drives & internal USB-Bluetooth). |
| **`RR-9` (Shell & Input)** | `Core 0, 6` + **E3 (`Core 16–19`)** | `983105` (`0x0F0041`) **`Affinity`** | `explorer.exe` (`AboveNormal`, `Auto 0/0`), `ctfmon`, `StartMenuExperienceHost`, `ShellHost`, `TextInputHost`, `AsusHotkey`, `AsusPTPService`, `AsusOSD` — hard-isolated from `Core 7` (Audio) and `Core 1` (GPU). |
| **`RR-10` (Audio BUS)** | P-core `Core 7` | `128` (`0x80`) `IRQ Affinity` | **Intel Smart Sound (`DEV_7A50`)** & **NVIDIA HDMI Audio (`DEV_22BE`)** `ISR + DPC`. |
| **`RR-11` (`Housekeeping`)** | **E-clusters `Core 8–23`** | `16777215` + **`EcoQoS`** | 46 background services and XAML brokers (`$LightProcs`) running in hardware `EcoQoS` managed by Intel Thread Director. |
| **`RR-12` (Cold Cluster)** | Far **E4 (`Core 20–23`)** | `15728640` (`0xF00000`) `Affinity` + **`EcoQoS`** | Static image/document viewers (`FSViewer.exe`, `SumatraPDF`, `notepad` — `BelowNormal`, `Low I/O`). |
| **`RR-13` (Controller)** | Far E-core `Core 23` | `8388608` + **`EcoQoS`** | Background watcher `PinMediaProcesses.ps1` (`Idle`, `EcoQoS`, `2s + 5s` → `30s` cadence, zero WMI in loop). |
| **`RR-14` (Free 24-Core Pool)** | All 24 cores `Core 0–23` | `16777215` (`0xFFFFFF`) | Multi-process browsers (`Chrome`, `Edge`, `Firefox`), all child processes/games via **`AUTO-UNINHERIT`**, `NVMe SSD (MSI-X, BypassIO)`, kernel (`System`, `Registry`, `svchost`), `Audiosrv`. |

---

## LEVELS IV & V. HYPOTHESES (`HYP`) & PERCEPTUAL CRITERIA (`PER`)
* **`HYP-1` (Windows `ACM` on `8-bit + FRC` Panel — CLOSED / REJECTED FOR THIS PANEL):** Enabling `AutoColorManagementEnabled = 1` on `Sharp SHP1590` (`240Hz 8-bit + FRC`) induces persistent eye strain due to `sRGB → FP16 scRGB → Display P3` quantization triggering high-frequency `FRC` temporal dithering *(untested on native 10-bit OLED panels)*.
* **`HYP-2` — `HYP-6` (Working / Open):** VRM ripple reduction via `EcoQoS` (`HYP-2`), bit-transparent `32-bit/48kHz` + `Audio Offload` stage separation (`HYP-3`), background updater `IoPriority = 0` (`HYP-4`), `ProtocolScanner` `-Heal` / `-Baseline` modes (`HYP-5`), and verifying Steam game child-process `EcoQoS` non-inheritance (`HYP-6`).
* **`PER-1` — `PER-6` (Perceptual Benchmarks):** Unified `DWM` + `Display P3` depth without gamma shifts (`PER-1`), natural halftones via whole-pixel `Grayscale AA` (`PER-2`), balance of responsiveness and clean output under asymmetric `v10.4` isolation (`PER-3`), transparent audio imaging (`PER-4`), pixel-accurate static image viewing (`PER-5`), and stall-free multi-tab browsing (`PER-6`).
