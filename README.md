Windows 11 Asymmetric Hybrid Media Pipeline (v10.4 FINAL)
An engineering research repository dedicated to temporal determinism, signal purity across video and audio paths, and visual comfort in Windows 11 on hybrid Intel processors—using strictly native OS methods, without stripping out system services or relying on third-party "boosters."

QUICK START: HARDWARE ADAPTATION VIA AI

The reference script in this repository is tailored for a specific hardware configuration: Intel Core i9-14900HX (8P + 16E with Hyper-Threading disabled in BIOS = 24 logical threads), MSHybrid graphics (Intel UHD + NVIDIA RTX 4060), and a 240 Hz 8-bit + FRC Display P3 panel (Sharp SHP1590).
Do not run the script "as-is" on a different CPU topology, and do not edit the code manually:
1. Download the core repository files and upload them to your AI assistant window (Gemini, Claude, ChatGPT, or Qwen).
2. Ask the AI to generate a safe read-only reconnaissance script to scan your processor, controllers, and display.
3. Pass the scan report back to the AI—it will assemble a custom configuration script and a paired exact rollback script tailored strictly to your PC.

CORE REPOSITORY CONTENTS (CORE PIPELINE)

— 1_CONCEPT_AND_PHILOSOPHY.md
Start here. Explains the project philosophy, why micro-stutters matter more than synthetic benchmark scores, and how to effectively collaborate with AI models on this repository.
— AI_ANCHOR_MediaPipeline_v10.3.txt
System context anchor (prompt and engineering rules) for quickly onboarding any AI model into the project's architecture without having to re-explain the fundamentals.
— MediaPipeline_Routing_v10.4.ps1
The main configuration script: asymmetric isolation (CPU Sets + ProcessorAffinity + EcoQoS), hardware interrupt (IRQ) binding, unified DWM without MPO, grayscale pixel font smoothing (Grayscale AA), and bus continuity (PCIe, USB, NVMe) on AC power. Note: The script is built not as a monolithic, indivisible action, but as a modular set of 5 independent blocks—any researcher can easily extract and apply only the tasks relevant to them.
— MediaPipeline_Manifest_v10.4.md
Complete architectural hierarchy of the project: meta-orchestrator, physical hardware laws (LAW), Windows 11 system corollaries (COR), routing table (RR), open hypotheses, and evaluation criteria.
— MediaPipeline_Experiment_Report_v10.4.md
Log of empirical tests: interrupt measurements (irq_runs.csv), thread and QoS analysis, findings on 8-bit + FRC vs. Windows ACM, as well as a list of 13 rejected settings that failed verification.
— RU/
Directory containing Russian-language versions of the documentation and scripts.
====================================================================

STANDALONE TOOLS AND EARLY DEVELOPMENTS


In addition to the main routing core, the repository includes a standalone diagnostic auditor and early file system optimization modules that can be used independently of the main script.

DIAGNOSTIC TOOL (PROTOCOL SCANNER)

— 2_ProtocolScanner_v10.2.ps1
An independent read-only auditor that checks the status of 20 key pipeline protocols and system buses across 5 categories (ACTIVE vs. SLEEPING) without making any changes to the system. The report is saved to C:\Temp\ProtocolScan_v10.2_EN.txt.
Call to the community: This script was created as a practical quick-check utility, but it has significant potential for expansion (e.g., adding -Heal switches for targeted recovery of reset settings, -Baseline for A/B testing, or display EDID parsing). Any ideas, feedback, and suggestions for improvement via Issues or Pull Requests are welcome.

ADDITIONAL NTFS FILE SYSTEM DEVELOPMENTS (EXTRAS)

The Extras folder houses earlier standalone modules that are not tied to hybrid core topologies. They focus on reducing NTFS file system overhead and provide a noticeable boost in responsiveness even on low-end or older dual-core machines:
— Extras/03_MediaPipeline_HotZones_NoIndex_ACL_2026-11-23.txt
A file system barrier for "hot zones" on the system drive C:. For dynamic write zones (DeliveryOptimization, SoftwareDistribution), it sets the NotContentIndexed flag recursively inside and builds a targeted upward chain disabling indexing all the way to the C:\ root (without affecting neighboring folders). For static read zones (DirectX, MediaFoundation, and VC++ libraries in WinSxS, and drivers in DriverStore), it converts target directories to direct access permissions (Explicit ACE), sparing the kernel from recalculating long ACL inheritance chains.
— Extras/04_MediaPipeline_DiskCompact_MFT_2026-11-23.txt
A one-time deep NTFS maintenance script: cleans up orphaned (dead) SIDs in working zone permissions, rebuilds the bloated NTFS transaction journal ($UsnJrnl) and MuiCache, cleans the WinSxS component store (DISM) and DeliveryOptimization cache, compacts the Master File Table (defrag /X), and triggers a hardware ReTrim on the system NVMe volume. (If you want the script to run very quickly, simply delete or comment out Step 3, which performs the standard WinSxS DISM and DeliveryOptimization cache cleanup).

CORE ARCHITECTURAL PRINCIPLES

1. Asymmetric Hybrid Isolation Instead of "Clamping Everything" (CPU Sets + Affinity + AUTO-UNINHERIT)
Sensitive output bridges (dwm.exe, fontdrvhost.exe, audiodg.exe) do not need a cage—they need full freedom across all 24 threads with soft CPU Set hints and standard Auto QoS so they never choke during load spikes. Conversely, background noise generators (explorer.exe, game launchers) are strictly locked into dedicated E-clusters—while the script automatically strips mask inheritance (AUTO-UNINHERIT) so that games and browsers launched from them receive access to the entire processor.
2. L2-Cache-Level Locality of "Producer–Consumer" Pairs
Core interrupt distribution follows cache topology: integrated Intel UHD graphics and the DWM compositor are kept on adjacent nodes to exchange frames without unnecessary trips across the ring bus, while the discrete RTX 4060, network, USB, and audio controllers are separated onto distinct physical P-cores so they do not disrupt each other's timing grid.
3. Direct End-to-End Image Path Without Extra Conversions (Unified DWM + Native Display P3)
The primary enemy of image purity and naturalness is intermediate software color-space conversions, overlays, and brightness "enhancers": on modern systems, even reading Look-Up Tables (LUTs) is a rudimentary, harmful intermediate operation. Disabling Multi-Plane Overlays (MPO), dynamic backlight adjustment (Intel DPST), and double software color conversions (such as sRGB -> FP16 scRGB -> P3 in Windows ACM) in favor of a unified DWM pipeline and a direct Display P3 profile eliminates temporal shimmer (FRC dithering), prevents gamma shifts, and restores depth and smooth tonal gradation to the image.
4. Grayscale Pixel Font Smoothing (Grayscale AA) Instead of Subpixel ClearType
On a wide-gamut Display P3 panel, classic subpixel text rendering creates parasitic color fringing along character edges. Switching to pure luminance-based pixel smoothing (ClearTypeLevel = 0, FontSmoothingType = 1) removes chromatic "sand" around fonts and preserves natural halftones.
5. Clean Audio Stream Without Resampling or Core "Neighbors"
The audio bus (Intel Smart Sound + Cirrus Logic Smart Amp) is isolated on a dedicated P-core (Core 7), operating in native 32-bit / 48 kHz format with hardware Audio Offload and elevated MMCSS profiles, while background Explorer processes are physically fenced off from this core.
6. Integrity of Multi-Process Browsers (Mojo IPC)
Unlike aggressive "tweakers," this system does not slice browsers (Chrome, Edge, Firefox) across specific cores (which breaks internal Mojo IPC synchronization and causes tab freezes); instead, it grants them full access to all threads alongside Intel Quick Sync hardware decoding and proper Display P3 / ICC v4 color profiling.
7. Direct Storage Path (DirectStorage / BypassIO) and Kernel Offloading via EcoQoS
Instead of dangerously stripping out Windows services, 46 background processes and telemetry tasks are shifted into hardware-level EcoQoS power-efficiency mode managed by Intel Thread Director, while NVMe data reads operate directly via BypassIO without redundant metadata caching.
---

## NEXT-GENERATION EVOLUTION: THE `Citadel/` ARCHITECTURE (`v11.1 FINAL`)

> **Important Note:** The files in the root directory (`v10.4 FINAL`) serve strictly as the **foundational baseline** of the project. Through further empirical research, 60-second idle CPU profiling, and per-process A/B testing, the architecture has evolved significantly further. **The next-generation implementation inside the [`Citadel/`](./Citadel) directory delivers substantially superior visual purity, audio depth, and system responsiveness.**

### Key Architectural Leaps in `Citadel/` (`v11.1 FINAL`)
1. **Citadel & Guard Core Topology (`Core 0` & `Core 3`):** Clears all background shell bindings (`explorer.exe`, ASUS utilities) off all 8 P-cores. `Core 3` acts as a silent physical buffer (`Guard Core`) isolating the Visual Citadel (`Core 1–2 + E1` / `3846`) from peripheral buses (`Core 4–7`), while `Core 0` (closest to the IMC) remains a clean first-line reserve for active workloads and games.
2. **Local Audio Citadel (`Core 7 + E2` / `61568`) & Event-Driven Audio Hook:** Moves `audiodg.exe` off `Core 3` onto `Core 7 + E2` (`61568`) alongside hardware audio IRQs (`0x80`), eliminating cross-bus audio traffic past the video cores. An event-driven scheduled task (`MediaPipeline_AudioEvent_Pin`, triggered by `Microsoft-Windows-Audio/Operational`) instantly re-applies `61568` whenever `audiodg.exe` respawns after silence—with **zero background polling loops**.
3. **Bidirectional User-Session Bridges (`v11.1`):** Event-driven session agents bridging the user shell (`E3`) with graphics (`E1`) or audio (`E2`) receive dual-cluster `CPU Set` masks without `EcoQoS` (`fontdrvhost` → `986886`; `igfxEM`, `AsusOSD`, session `NVDisplay.Container` → `986880`; session `RtkAudUService64 -background` → `1044480`), removing cross-cluster IPC latency during window, font, and OSD updates.
4. **Functional Zoning of All 4 E-Clusters (`E1–E4`):** Separates local display helpers (`E1 = 3840`), local audio services (`E2 = 61440`), the interactive shell and native UI brokers (`E3 = 983040`), and heavy background/web/telemetry processes (`msedgewebview2`, `Widgets`, `NVDisplay.Container LocalSystem`, `WUDFHost`, and 30 background services locked into `E4 = 15728640 + EcoQoS`).
5. **True `Zero-Loop One-Shot` Execution:** Replaces the 30-second background polling loop with a two-pass startup configurator (`5s + 35s`) that exits RAM completely (`0.0%` idle scheduler overhead).

### Contents of `Citadel/`
* **`Citadel/02_MediaPipeline_Citadel_v11.1_FINAL_2026-11-30.ps1`** — Master configuration script implementing Citadel routing, Session Bridges, Event-Driven Audio, and `Zero-Loop One-Shot`.
* **`Citadel/ProtocolScanner_v11.1_FINAL.ps1`** — Standalone read-only auditor verifying **22 protocols across 5 categories** (target: `22 ACTIVE / 0 SLEEPING`).
* **`Citadel/02.1_MediaPipeline_Manifest_v11.1_FINAL_2026-11-30.md`** — Complete 6-level architectural manifest (`Level 0` + `LAW-1..11` → `COR-1..11` → `RR-1..16` → `HYP-1..9` → `PER-1..8`).
* **`Citadel/02.2_MediaPipeline_Experiment_Report_v11.1_FINAL_2026-11-30.md`** — Empirical test log, 60-second idle CPU profiling, `Session 1` audit, and rejected hypotheses.
* **`Citadel/00_AI_ANCHOR_MediaPipeline_v11.1.txt`** — Updated AI context anchor and engineering ruleset for `v11.1 FINAL`.

9. Continuity of Active Buses on AC Power
An additional measure for response stability: disabling dynamic micro-sleep states on active buses (PCIe ASPM, USB Selective Suspend, NVMe DISKIDLE/APST, Wi-Fi SMPS) strictly when plugged into AC power, while fully preserving default power-saving behavior on battery (DC).
