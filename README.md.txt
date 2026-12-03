# Asymmetric Hybrid CPU Isolation (i9-14900HX, HT Off) & Windows 11 Media Pipeline Research

An engineering research repository dedicated to timing grid determinism, signal purity in video and audio paths, and visual comfort in Windows 11 on hybrid Intel processors—using strictly native OS mechanisms, without stripping system services or relying on third-party "boosters."

> **Latest Release (`v11.2`):** The final, most advanced evolution of this research branch—focusing on processor bus data-transfer roles, intra-cluster core relationships, and the "Inverse-First" background decoupling model—is now available in the **[`Cohesion/`](./Cohesion) (`Citadel: Cohesion v11.2`)** directory.

---

## QUICK START: AI-DRIVEN HARDWARE ADAPTATION

The reference scripts are tailored for the following configuration: **Intel Core i9-14900HX** (`8P + 16E`, HT disabled = `24` threads), **MSHybrid** switchable graphics (`Intel UHD` + `NVIDIA RTX 4060`), and a 240 Hz `8-bit + FRC` `Display P3` panel (**Sharp SHP1590**).

1. Upload the files from **`Cohesion/`** (starting with `Citadel_Cohesion_AI_ANCHOR_v11.2_EN.txt` and `Citadel_Cohesion_Manifest_v11.2_EN.md`) to your software assistant (Gemini, Claude, ChatGPT, or Qwen).
2. Run the one-line hardware diagnostic command from the anchor (`Get-CimInstance Win32_Processor` + `Get-PnpDevice`) to capture a `read-only` snapshot of your CPU and PCIe layout.
3. Feed the resulting report back to your assistant—it will generate a custom configuration script tailored to your motherboard along with a paired `-Rollback` option.

---

## LATEST EVOLUTION: `Cohesion/` ARCHITECTURE (`CITADEL: COHESION v11.2`)

> **Milestone:** The **[`Cohesion/`](./Cohesion) (`v11.2`)** suite completes the CPU architecture and bus-jitter branch, achieving **`0.00s` background CPU leakage onto P-cores**, **`0` resident polling loops in RAM**, and **`7 of 7` bus-cluster cohesion criteria**.

### Key Breakthroughs in `Citadel: Cohesion v11.2`
1. **Bus-Cluster Cohesion & The "Inverse-First" Principle:** Shifting from fast-cache protection alone to analyzing processor bus data-transfer paths and intra-cluster links—proving that ordering the outermost background pool (`E4`) eliminates cross-cluster phase turbulence.
2. **4-Lane Intra-Cluster `E4` Decoupling (`Core 20–23`):** Separating 43 background services into four dedicated lanes (`Core 20` driver hosts, `Core 21` heavy telemetry/WMI, `Core 22` storage/cloud sync, `Core 23` lightweight UI & login brokers) with `EcoQoS` and inherited parent affinity (`esrv_svc → Core 21`, `AsusAppService → Core 23`).
3. **Storage Queue Isolation (`IoPriority = 0`):** Restricting 6 background NVMe writers (`esrv_svc`, `esrv`, `telemetry_agent`, `OneDrive`, `OneDrive.Sync.Service`, `msedgewebview2`) to `Very Low` I/O priority—strictly **without lowering `PagePriority`**—eliminating storage bus micro-stalls while preserving RAM buffers.
4. **3-Pass `Zero-Loop One-Shot` (`5s + 35s + 95s`, `PT5M`):** Captures delayed startup and session-login agents (`DataExchangeHost`, `backgroundTaskHost`, `LockApp`) and unloads completely from memory.
5. **Verified Field Gains (`v11.2` vs. `v11.1`):**
   * **2D Color & White Point Purity:** Natural sunlit white tone and exact Red-to-Green channel balance (`R/G → pure yellow`) visible across Explorer, 2D UIs, and multi-tab web browsers.
   * **Pinpoint 3D Rendering & `8-bit + FRC` Halftones:** Sub-millisecond 3D frame delivery into the `240 Hz` scanout window, unlocking smoother halftone gradations in complex textures.
   * **Zero-Inertia Input & Storage Response:** Instantaneous keyboard and mouse response in games alongside near-instantaneous loading of full-resolution high-definition photographs in `FSViewer`.

### Contents of `Cohesion/`
* **`Cohesion/README_Citadel_Cohesion_EN.md`** — 5-step quick start and architectural rationale explaining why `Cohesion` works on any modern CPU.
* **`Cohesion/Citadel_Cohesion_vs_Citadel_EN.md`** — Comparative overview (`MediaPipeline → Citadel v11.1 → Cohesion v11.2`) and detailed field observations.
* **`Cohesion/Citadel_Cohesion_Master_v11.2_EN.ps1`** — Standalone master setup script (AC bus continuity, `MPO Off`, `IoPriority=0`, 7 `IRQ` gateways, 5 session bridges, audio event hook, 3-pass controller with 4 `E4` lanes, and full `-Rollback`).
* **`Cohesion/Citadel_Cohesion_Auditor_v11.2_EN.ps1`** — 7-criteria `read-only` cohesion auditor (target verdict: `7 of 7 OK | 0.00s leaks`).
* **`Cohesion/Citadel_Cohesion_Manifest_v11.2_EN.md`** — Complete 6-level architectural manifest (`Level 0` + `LAW-1..12` → `COR-1..12` → `RR-1..19` → `HYP-1..12` → `PER-1..10`).
* **`Cohesion/Citadel_Cohesion_Report_v11.2_EN.md`** — End-to-end experiment log (`v10.4 → v11.2`), 24-thread allocation map, and A/B benchmarks.
* **`Cohesion/Citadel_Cohesion_AI_ANCHOR_v11.2_EN.txt`** — System context anchor, 6 laws (`COH-1..6`), and one-line hardware diagnostic command for adapting to any CPU.
* **`Cohesion/RU/`** — Complete Russian-language documentation and scripts.

---

## PREVIOUS EVOLUTION: `Citadel/` ARCHITECTURE (`v11.1 FINAL`)

> **Note:** The **[`Citadel/`](./Citadel) (`v11.1 FINAL`)** directory preserves the foundational "Citadel" milestone that introduced `Guard Core` isolation, local audio co-location, and bidirectional session bridges.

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

---

## BASELINE ARCHITECTURE (`v10.4 FINAL` — PROJECT FOUNDATION)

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

1. **Asymmetric Hybrid Isolation (`CPU Sets` + `Affinity` + `EcoQoS`):** Critical processes (`dwm.exe`, `fontdrvhost.exe`, `audiodg.exe`) retain access to all 24 threads via soft vectors, while background noise generators are confined to 4 specialized lanes inside `E4`.
2. **Producer–Consumer Locality (L2/L3 Cache):** Interrupt distribution aligned with cache topology (`Intel UHD` + `DWM` in an adjacent node; `RTX 4060`, networking, `USB`, and audio distributed across P-cores).
3. **Direct End-to-End Display Path:** Disabling `MPO`, `Intel DPST` dynamic backlight, and redundant color transformations in favor of a unified `DWM` and native `Display P3`.
4. **Grayscale Font Smoothing (`Grayscale AA`):** Switching to whole-pixel luminance antialiasing (`ClearTypeLevel = 0`, `FontSmoothingType = 1`) instead of subpixel `ClearType`.
5. **Clean Audio Path:** The audio bus (`Intel Smart Sound` + `Cirrus Logic`) is isolated on a dedicated P-core (`Core 7`) in `32-bit / 48 kHz` format with hardware `Audio Offload` and `MMCSS`.
6. **Browser Integrity (`Mojo IPC`):** Full browser access to all 24 threads paired with `Intel Quick Sync` and a `Display P3` / `ICC v4` color profile.
7. **Direct Storage Access & Queue Isolation:** Leveraging `DirectStorage / BypassIO` and restricting background writers to `IoPriority = 0` + `EcoQoS` via `Intel Thread Director`.
8. **Active Bus Continuity (`AC`):** Disabling dynamic micro-sleeps on `PCIe`, `USB`, `NVMe`, and `Wi-Fi` while running on AC power.
