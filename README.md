# 🎨🔊 Asymmetric Hybrid CPU Isolation (i9-14900HX, HT Off) & Windows 11 Media Pipeline Research

An engineering research repository dedicated to timing grid determinism, signal purity in video and audio paths, and perceptual comfort (color, audio, and tonal gradients) in Windows 11 (`24H2/25H2`) on hybrid and multi-core processors—using strictly native OS mechanisms, without stripping system services, without unsigned drivers (`BYOVD`), and with a **zero resident memory footprint (`0 MB RAM`)**.

> **🚀 Latest Release (`v13.6.2 FINAL`):**  
> The main root directory contains older baseline files (`v10.4`) for historical reference.  
> **For the newest research, complete documentation, and production scripts (`Zero Resident Footprint 0 MB RAM`), open:**  
> 👉 **[`03_Color_Audio_Gradients_v13.6.2/EN/`](./03_Color_Audio_Gradients_v13.6.2/EN/)** *(English — Complete 10-File Knowledge Base & Scripts)*  
> 👉 **[`03_Color_Audio_Gradients_v13.6.2/RU/`](./03_Color_Audio_Gradients_v13.6.2/RU/)** *(Русский — Полный комплект из 10 файлов и скриптов)*

---

## ⚡ QUICK START: AI-DRIVEN HARDWARE ADAPTATION (5 MINUTES)

The reference scripts are tailored strictly to a specific motherboard: **Intel Core i9-14900HX** (`8P + 16E`, HT disabled = `24` threads), **MSHybrid** switchable graphics (`Intel UHD` + `NVIDIA RTX 4060`), and a `240 Hz` `8-bit + FRC` `Display P3` panel (**Sharp SHP1590**). Do not run them blindly on a different PC:

1. Download the files from **[`03_Color_Audio_Gradients_v13.6.2/EN/`](./03_Color_Audio_Gradients_v13.6.2/EN/)** (or **`RU/`**) and upload them to your AI assistant (**Gemini** is recommended as the core codebase was written with it; **Claude**, **Qwen**, **Mistral**, and **Copilot** excel at cross-auditing).
2. Prompt: *"Provide a safe read-only reconnaissance script to scan my hardware topology and adapt this project to my PC with a `-WhatIf` dry run first."*
3. Run the reconnaissance script and feed the report back to your assistant—it will generate a custom configuration script tailored to your CPU/motherboard along with a surgical 10-second `-Rollback` switch. *(For legacy dual-core PCs, standalone NTFS `Extras` modules are also included).*

---

## 🌟 LATEST EVOLUTION: `03_Color_Audio_Gradients_v13.6.2/` (`CITADEL: COHESION & SYSTEM OPTICS v13.6.2 FINAL`)

> **Milestone:** The **[`03_Color_Audio_Gradients_v13.6.2/`](./03_Color_Audio_Gradients_v13.6.2/)** release unifies three engineering rulebooks (silicon cache topology, Windows functional role taxonomy, and native kernel task sequencing), achieving **`0 MB RAM` resident footprint at idle**, **`Zero Kernel Trace`**, **`Zero Disk Artifacts`**, and **`6 of 6 PASS`** self-auditing.

### Key Breakthroughs in `v13.6.2 FINAL`
1. **Zero Resident Footprint (`0 MB RAM`) & Fileless `Registry-Native` Core:** Eliminating even `0.00% CPU` resident `.NET` watchers (`~80 MB RAM` + `.NET GC` wakeups) and `ETW` / `Audit 4688` kernel traces. All precompiled Win32 logic (`ModernAffinity.dll`), single-source-of-truth `Routes` (`-Depth 5`), and stock backups reside inside `HKLM:\SOFTWARE\Citadel` secured by locale-independent `SID ACL`s.
2. **Mirrored Intra-Cluster Asymmetry (`E1`, `E2`, `E3` without `EcoQoS`):** Separating real-time engines (`dwm.exe` in `E1_Left`, `audiodg.exe` in `E2_Left`, input bridges in `E3_Left`) from their supporting services on opposite execution edges of the same `4 MB L2` cache module—eliminating local `L1/L2` arbiter contention while preserving `L2` locality and `Planned Freedom` for `Intel Thread Director`.
3. **Short `ALPC` Bus Arm & Exclusive `USB Core 6`:** Shielding 6 system `svchost` services (`DPS`, `InventorySvc`, `camsvc`, `whesvc`, `Winmgmt`, `netprofm`) on a short bus arm (`E2_Right = 49152`) behind the empty `Core 3` Breakwater (`Device IRQ = 0x00`), while isolating `USB 3.20 xHCI` exclusively on `Core 6` (`0x40`).
4. **Six-Class Role Metamodel & Five Kernel Binding Mechanisms:** Differentiating soft `CPU Sets` ("home address" for Executors/Gateways), context-aware routing (`Dyn = true`), hard single-core locking (`Core 23` `Cold` for heavy vendor diagnostics), zero-millisecond `IFEO (Idle + IoPriority = 0)` without core cages for 12 sleeping updaters/loggers, and full scheduler autonomy (`Auto`) for Keepers and power/thermal sensors (`ipf_uf`, `esrv_svc`, `CompatTelRunner`).
5. **Comprehensive 30-Item Stop-List & Cross-AI Verification Protocol:** Documenting 30 tested and rejected tweaks alongside open verification methods (`Signal vs. Time` separation, blind `Leave-One-Out` testing, and cohesion stability telemetry).

### Contents of `03_Color_Audio_Gradients_v13.6.2/` (`EN/` and `RU/`)
* **`00_README_EN.md` (`_RU.md`)** — Directory map and 5-minute AI quick-start guide.
* **`01_Concept_and_Philosophy_ColorAudioGradients_EN.md` (`_RU.md`)** — Accessible, jargon-free guide for artists, designers, musicians, and gamers.
* **`02_Chronicle_and_Negative_Results_Log_EN.md` (`_RU.md`)** — End-to-end chronicle (`Stages 1–9`: `v10.2 → v13.6.2 FINAL`), `PDH` benchmarks, and the 30-item Stop-List.
* **`03_Architectural_Manifesto_ColorAudioGradients_EN.md` (`_RU.md`)** — Technical manifesto: 3 laws of topological noise, pipeline physics, and the 6-class functional role metamodel.
* **`04_Execution_Evolution_Standard_EN.md` (`_RU.md`)** — Windows kernel execution standard (12 evolutionary stages and 8 engineering rules).
* **`05_AI_ANCHOR_and_Hardware_Synthesis_EN.txt` (`_RU.txt`)** — Machine-readable context anchor (`Routes`, hardware *Errata*, and 5-step synthesis algorithm for any CPU).
* **`06_Research_Code_and_Verification_EN.md` (`_RU.md`)** — Three-tier research code and verification protocols for testers and developers.
* **`07_Process_Binding_Mechanisms_and_Philosophy_EN.md` (`_RU.md`)** — Guide and decision matrix for the 5 native Windows 11 process binding mechanisms.
* **`Citadel_Cohesion_Master_v13.6.2_EN.ps1` (`_RU.ps1`)** — Reference `Registry-Native` master script with surgical `-Rollback`.
* **`Citadel_Cohesion_Auditor_v13.6.2_EN.ps1` (`_RU.ps1`)** — Locale-independent self-auditor (`6/6 PASS` + `proc_cover`).
---

## PREVIOUS EVOLUTION: `Cohesion/` ARCHITECTURE (`CITADEL: COHESION v11.2`)

> **Milestone:** The **[`Cohesion/`](./Cohesion) (`v11.2`)** suite established the bus-cluster cohesion branch, achieving **`0.00s` background CPU leakage onto P-cores**, **`0` resident polling loops in RAM**, and **`7 of 7` bus-cluster cohesion criteria**.

### Key Breakthroughs in `Citadel: Cohesion v11.2`
1. **Bus-Cluster Cohesion & The "Inverse-First" Principle:** Shifting from fast-cache protection alone to analyzing processor bus data-transfer paths and intra-cluster links—proving that ordering the outermost background pool (`E4`) eliminates cross-cluster phase turbulence.
2. **4-Lane Intra-Cluster `E4` Decoupling (`Core 20–23`):** Separating 43 background services into four dedicated lanes (`Core 20` driver hosts, `Core 21` heavy telemetry/WMI, `Core 22` storage/cloud sync, `Core 23` lightweight UI & login brokers).
3. **Storage Queue Isolation (`IoPriority = 0`):** Restricting background NVMe writers to `Very Low` I/O priority—strictly **without lowering `PagePriority`**—eliminating storage bus micro-stalls while preserving RAM buffers.
4. **Verified Field Gains (`v11.2` vs. `v11.1`):** Natural sunlit white tone, exact Red-to-Green channel balance (`R/G → pure yellow`), sub-millisecond 3D frame delivery into the `240 Hz` scanout window (`8-bit + FRC`), and zero-inertia input.

### Contents of `Cohesion/`
* **`Cohesion/README_Citadel_Cohesion_EN.md`** — 5-step quick start and architectural rationale.
* **`Cohesion/Citadel_Cohesion_vs_Citadel_EN.md`** — Comparative overview (`MediaPipeline → Citadel v11.1 → Cohesion v11.2`).
* **`Cohesion/Citadel_Cohesion_Master_v11.2_EN.ps1`** & **`Cohesion/Citadel_Cohesion_Auditor_v11.2_EN.ps1`** — `v11.2` master script and 7-criteria auditor.
* **`Cohesion/Citadel_Cohesion_Manifest_v11.2_EN.md`**, **`Cohesion/Citadel_Cohesion_Report_v11.2_EN.md`**, **`Cohesion/Citadel_Cohesion_AI_ANCHOR_v11.2_EN.txt`**, and **`Cohesion/RU/`** — `v11.2` documentation and Russian localization.

---

## PREVIOUS EVOLUTION: `Citadel/` ARCHITECTURE (`v11.1 FINAL`)

> **Note:** The **[`Citadel/`](./Citadel) (`v11.1 FINAL`)** directory preserves the foundational "Citadel" milestone that introduced `Guard Core` isolation, local audio co-location, and bidirectional session bridges.

* **`Citadel/02_MediaPipeline_Citadel_v11.1_FINAL_2026-11-30.ps1`** — Reference `v11.1` master script.
* **`Citadel/ProtocolScanner_v11.1_FINAL.ps1`** — **22-protocol** auditor (target status: `22 ACTIVE / 0 SLEEPING`).
* **`Citadel/02.1_MediaPipeline_Manifest_v11.1_FINAL_2026-11-30.md`**, **`Citadel/02.2_MediaPipeline_Experiment_Report_v11.1_FINAL_2026-11-30.md`**, and **`Citadel/00_AI_ANCHOR_MediaPipeline_v11.1.txt`** — `v11.1` manifest, experiment log, and system context anchor.

---

## BASELINE ARCHITECTURE (`v10.4 FINAL` — PROJECT FOUNDATION)

* **`1_CONCEPT_AND_PHILOSOPHY.md`** — Early project philosophy and AI collaboration workflow.
* **`AI_ANCHOR_MediaPipeline_v10.3.txt`** — Baseline context anchor for AI assistants.
* **`MediaPipeline_Routing_v10.4.ps1`** — Core modular routing script (`CPU Sets` / `EcoQoS`, `IRQ` affinity, `DWM` without `MPO`, `Grayscale AA`, and `AC` bus continuity).
* **`MediaPipeline_Manifest_v10.4.md`**, **`MediaPipeline_Experiment_Report_v10.4.md`**, and **`RU/`** — Baseline documentation and Russian files.
* **`2_ProtocolScanner_v10.2.ps1` & `Extras/`** — `read-only` 20-protocol auditor and standalone NTFS optimization modules (`HotZones_NoIndex_ACL`, `DiskCompact_MFT`).

---

## CORE ARCHITECTURAL PRINCIPLES

1. **Asymmetric Hybrid Isolation (`CPU Sets` + `Planned Freedom` + `EcoQoS`):** Critical processes (`dwm.exe`, `fontdrvhost.exe`, `audiodg.exe`) retain scheduler freedom via soft `CPU Sets` without `EcoQoS`, while heavy vendor diagnostics are hard-locked on `Core 23` (`Cold`) and background noise is split across 4 lanes inside `E4`.
2. **Mirrored Intra-Cluster Locality (`L2` / `Ring Bus`):** Real-time engines and their supporting services sit on opposite execution edges of the same `4 MB L2` cluster (`E1`, `E2`, `E3`), while `Core 0` and `Core 3` (`Guard Core Breakwater`) remain completely clear of external `IRQ`s (`0x00`).
3. **Direct End-to-End Display Path:** Disabling `MPO`, `Intel DPST` dynamic backlight, and redundant `Windows ACM` double quantization on `8-bit + FRC` panels in favor of native `Display P3`.
4. **Grayscale Font Smoothing (`Grayscale AA`):** Whole-pixel luminance antialiasing (`ClearTypeLevel = 0`, `FontSmoothingType = 1`) eliminating chromatic subpixel fringing.
5. **Bit-Transparent Audio Path:** Isolating audio interrupts (`Core 7`, `0x80`) and `audiodg.exe` (`E2_Left = 12416`) in `32-bit / 48 kHz` pass-through with hardware `Audio Offload` and `MMCSS High`.
6. **Browser Integrity (`Mojo IPC`):** Full browser access to all 24 threads (`CpuSet = 0`) paired with `Intel Quick Sync` (`GpuPreference = 1`) and `Display P3` / `ICC v4` color management.
7. **Direct Storage Access & Zero-Millisecond Queue Isolation:** Leveraging `DirectStorage / BypassIO` and restricting 12 sleeping updaters/loggers via native `IFEO (Idle + IoPriority = 0)` without touching `PagePriority`.
8. **Active Bus Continuity (`AC`) & Zero Resident Footprint (`0 MB RAM`):** Disabling dynamic micro-sleeps on `PCIe ASPM`, `USB`, `NVMe APST`, and `Wi-Fi 6E` on AC power, enforced by a fileless `Registry-Native` event-driven core with `0 MB RAM` idle overhead.
