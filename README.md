# Asymmetric Hybrid CPU Isolation (i9-14900HX, HT Off) & Windows 11 Media Pipeline Research

An engineering research repository dedicated to timing grid determinism, signal purity in video and audio paths, and visual comfort in Windows 11 on hybrid Intel processors—using strictly native OS mechanisms, without stripping system services or relying on third-party "boosters."

---

## QUICK START: AI-DRIVEN HARDWARE ADAPTATION

The reference script is tailored for the following configuration: **Intel Core i9-14900HX** (`8P + 16E`, HT disabled = `24` threads), **MSHybrid** switchable graphics (`Intel UHD` + `NVIDIA RTX 4060`), and a 240 Hz `8-bit + FRC` `Display P3` panel (**Sharp SHP1590**).

1. Upload the repository files to your AI assistant (Gemini, Claude, ChatGPT, or Qwen).
2. Ask the AI to generate a safe, `read-only` reconnaissance script to scan your PC.
3. Feed the resulting report back to the AI—it will assemble a custom configuration script along with a paired rollback script.

---

## BASELINE ARCHITECTURE (`v10.4 FINAL` — PROJECT FOUNDATION)

> **Note:** The current next-generation architecture is located in the **`Citadel/` (`v11.1 FINAL`)** directory.

* **`1_CONCEPT_AND_PHILOSOPHY.md`** — Project philosophy and AI collaboration workflow.
* **`AI_ANCHOR_MediaPipeline_v10.3.txt`** — System context anchor and engineering rules for AI assistants.
* **`MediaPipeline_Routing_v10.4.ps1`** — Core routing script (5 independent modular blocks): asymmetric isolation (`CPU Sets` / `EcoQoS`), interrupt affinity (`IRQ`), unified `DWM` without `MPO`, `Grayscale AA` font smoothing, and `AC` bus power continuity.
* **`MediaPipeline_Manifest_v10.4.md`** — Architectural hierarchy of the project (`LAW`, `COR`, `RR`, hypotheses).
* **`MediaPipeline_Experiment_Report_v10.4.md`** — Log of empirical tests and benchmarks.
* **`RU/`** — Russian-language documentation and scripts.

### Additional Utilities & Modules (`Extras` / `Protocol Scanner`)
* **`2_ProtocolScanner_v10.2.ps1`** — `read-only` auditor checking the status of 20 key pipeline and bus protocols.
* **`Extras/`** — Standalone optimization modules for NTFS and file "hot zones" (`NoIndex`, `ACL`), plus a deep maintenance script (`$UsnJrnl`, `MuiCache`, `WinSxS`, `defrag /X`, `ReTrim`).

---

## CORE ARCHITECTURAL PRINCIPLES

1. **Asymmetric Hybrid Isolation (`CPU Sets` + `Affinity` + `EcoQoS`):** Critical processes (`dwm.exe`, `fontdrvhost.exe`, `audiodg.exe`) retain access to all 24 threads via soft vectors, while background noise generators are confined to E-clusters.
2. **Producer–Consumer Locality (L2/L3 Cache):** Interrupt distribution aligned with cache topology (`Intel UHD` + `DWM` in an adjacent node; `RTX 4060`, networking, `USB`, and audio distributed across P-cores).
3. **Direct End-to-End Display Path:** Disabling `MPO`, `Intel DPST` dynamic backlight, and redundant color transformations in favor of a unified `DWM` and native `Display P3`.
4. **Grayscale Font Smoothing (`Grayscale AA`):** Switching to whole-pixel luminance antialiasing (`ClearTypeLevel = 0`, `FontSmoothingType = 1`) instead of subpixel `ClearType`.
5. **Clean Audio Path:** The audio bus (`Intel Smart Sound` + `Cirrus Logic`) is isolated on a dedicated P-core (`Core 7`) in `32-bit / 48 kHz` format with hardware `Audio Offload` and `MMCSS`.
6. **Browser Integrity (`Mojo IPC`):** Full browser access to all 24 threads paired with `Intel Quick Sync` and a `Display P3` / `ICC v4` color profile.
7. **Direct Storage Access & `EcoQoS`:** Leveraging `DirectStorage / BypassIO` and offloading background telemetry into `EcoQoS` via `Intel Thread Director`.
8. **Active Bus Continuity (`AC`):** Disabling dynamic micro-sleeps on `PCIe`, `USB`, `NVMe`, and `Wi-Fi` while running on AC power.

---

## NEXT-GENERATION EVOLUTION: `Citadel/` ARCHITECTURE (`v11.1 FINAL`)

> **Important:** The implementation in the **[`Citadel/`](./Citadel) (`v11.1 FINAL`)** folder delivers significantly higher image clarity, audio depth, and system responsiveness compared to the baseline loop.

### Key Breakthroughs in `v11.1 FINAL`
1. **"Citadel" Topology & `Guard Core` (`Core 0` and `Core 3`):** P-cores are cleared of shell bindings; `Core 3` acts as a `Guard Core` separating the visual domain (`Core 1–2 + E1`) from peripherals (`Core 4–7`), while `Core 0`—closest to the Integrated Memory Controller (`IMC`)—is reserved for games and active foreground workloads.
2. **Local Audio Citadel (`Core 7 + E2` / `61568`) & Event Triggering:** Co-locating `audiodg.exe` with audio interrupts (`0x80`) and switching to an event-driven Task Scheduler trigger with zero polling loops.
3. **Bidirectional Session Bridges (`v11.1`):** Unified `CPU Sets` vectors without `EcoQoS` for shell, graphics, and audio service chains (`fontdrvhost`, `igfxEM`, `AsusOSD`, `NVDisplay.Container`, `RtkAudUService64`).
4. **Functional E-Cluster Zoning (`E1–E4`):** Separating display (`E1`), audio services (`E2`), and UI brokers (`E3`), while isolating heavy web/telemetry services into `E4` with `EcoQoS`.
5. **`Zero-Loop One-Shot` Mode:** Replacing background polling with a two-pass startup configurator (`0.0%` background CPU overhead at idle).

### Contents of `Citadel/`
* **`Citadel/02_MediaPipeline_Citadel_v11.1_FINAL_2026-11-30.ps1`** — Reference "Citadel" master script.
* **`Citadel/ProtocolScanner_v11.1_FINAL.ps1`** — **22-protocol** auditor (target status: `22 ACTIVE / 0 SLEEPING`).
* **`Citadel/02.1_MediaPipeline_Manifest_v11.1_FINAL_2026-11-30.md`** — Complete architectural manifest (`Level 0` + `LAW-1..11` → `COR-1..11` → `RR-1..16` → `HYP-1..9` → `PER-1..8`).
* **`Citadel/02.2_MediaPipeline_Experiment_Report_v11.1_FINAL_2026-11-30.md`** — Log of empirical tests and profiling data.
* **`Citadel/00_AI_ANCHOR_MediaPipeline_v11.1.txt`** — Up-to-date system context anchor for the `v11.1 FINAL` release.

