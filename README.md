# Windows 11 Asymmetric Hybrid Media Pipeline (`v10.4 FINAL`)

An engineering research repository exploring **temporal determinism, DWM/audio pipeline cleanliness, and eye comfort** on a hybrid Intel laptop without stripping native Windows 11 services.

> **Hardware Boundary Warning:** The routing masks and IRQ policies in this repository are specifically engineered for **Intel Core i9-14900HX (8P + 16E with Hyper-Threading disabled in BIOS = 24 logical threads)**, MSHybrid (Intel UHD + RTX 4060), and a 240Hz `8-bit + FRC` `Display P3` panel (`Sharp SHP1590`). **Do not run the routing script blindly on a different CPU core topology.**

## Repository Contents
* **`02_MediaPipeline_Routing_v10.4_FINAL_2026-11-28.ps1`** — Main routing & bus-continuity script (Asymmetric `CPU Sets` + `ProcessorAffinity` + `EcoQoS`, `DWM` without `MPO`, whole-pixel grayscale anti-aliasing, AC-only bus continuity for `PCIe`, `USB`, and `NVMe`).
* **`ProtocolScanner_v10.2_FINAL.ps1`** — Safe **read-only** diagnostic auditor that checks 20 pipeline and bus states across 5 categories (`ACTIVE` vs `SLEEPING`) without modifying the system.
* **`02.1_MediaPipeline_Manifest_v10.3_FINAL_2026-11-28.md`** — Full architectural hierarchy (Meta-Orchestrator, Hardware Laws, Windows Corollaries, Routing Table, Hypotheses, and Perceptual Criteria).
* **`02.2_MediaPipeline_Experiment_Report_v10.3_FINAL_2026-11-28.md`** — Empirical test log, `irq_runs.csv` breakdown, `8-bit + FRC` vs `Windows ACM` findings, and **13 rejected tweaks**.

## Core Principles
1. **Asymmetric Hybrid Isolation:** Sensitive bridges (`dwm.exe`, `audiodg.exe`) retain full 24-core freedom (`0xFFFFFF`) with soft `CPU Sets` hints and `Auto` QoS, while background noise sources (`explorer.exe`, game launchers) are hard-pinned to isolated E-clusters with automatic child-process un-inheritance (`AUTO-UNINHERIT`).
2. **Protocol vs. Enhancer Filter:** Power-saving sleep transitions on active buses (`PCIe ASPM`, `USB Selective Suspend`, `NVMe DISKIDLE/APST`) are disabled strictly on AC power (preserved on DC), while intermediate signal interceptors (`MPO`, `Intel DPST`, subpixel `ClearType`, and `DWM FP16 scRGB` tone-mapping on `8-bit + FRC` panels) are bypassed in favor of direct native paths.
