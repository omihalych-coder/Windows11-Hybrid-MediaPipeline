Windows 11 Asymmetric Hybrid Media Pipeline (v10.4 FINAL)

An engineering research repository exploring temporal determinism, DWM and audio pipeline cleanliness, and visual eye comfort on hybrid Intel systems — achieved strictly through native Windows 11 mechanisms without stripping OS services.


HOW TO USE THIS REPOSITORY (5-MINUTE AI ADAPTATION)

The routing masks and IRQ policies in the reference script are tailored to a specific hardware setup: Intel Core i9-14900HX (8P + 16E with Hyper-Threading disabled = 24 threads), MSHybrid graphics (Intel UHD + RTX 4060), and a 240Hz 8-bit + FRC Display P3 panel (Sharp SHP1590).

You do not need to edit any code manually or run the script blindly on a different PC:
1. Download the repository files and upload them to your preferred AI assistant (Gemini, Claude, ChatGPT, or Qwen).
2. Ask the AI for a safe, read-only reconnaissance script to scan your CPU topology, controllers, and display panel.
3. Send the scan report back to the AI — it will generate a personalized configuration script and a paired rollback script tailored strictly to your hardware.


REPOSITORY CONTENTS

— CONCEPT_AND_PHILOSOPHY.md
Start here. The philosophy behind the project, why micro-latencies matter more than benchmark numbers, and how to work with AI to adapt these rules to any machine.

— 02_MediaPipeline_Routing_v10.4_FINAL_2026-11-28.ps1
The main modular configuration script: asymmetric CPU Sets, ProcessorAffinity, EcoQoS, DWM without MPO, whole-pixel grayscale anti-aliasing, and AC-only bus continuity for PCIe, USB, and NVMe.

— ProtocolScanner_v10.2_FINAL.ps1
A safe, read-only diagnostic auditor that checks 20 pipeline and bus states across 5 categories (ACTIVE vs. SLEEPING) without modifying your system.

— 02.1_MediaPipeline_Manifest_v10.3_FINAL_2026-11-28.md
The full architectural hierarchy: meta-orchestrator, hardware laws, Windows corollaries, routing tables, hypotheses, and perceptual criteria.

— 02.2_MediaPipeline_Experiment_Report_v10.3_FINAL_2026-11-28.md
Empirical test logs, interrupt routing breakdowns, 8-bit + FRC vs. Windows ACM display findings, and 13 rejected tweaks that failed verification.


CORE ARCHITECTURAL PRINCIPLES

1. Asymmetric Hybrid Isolation
Sensitive output and audio bridges (dwm.exe, audiodg.exe) retain full access to all 24 threads with soft CPU Sets hints and Auto QoS. Meanwhile, sources of background noise (explorer.exe, game launchers) are pinned to isolated E-clusters with automatic child-process un-inheritance (AUTO-UNINHERIT) so games and browsers launch unrestricted.

2. Direct Signal Path and Bus Continuity
Power-saving sleep transitions on active buses (PCIe ASPM, USB Selective Suspend, NVMe DISKIDLE/APST) are disabled strictly on AC power while remaining preserved on battery (DC). At the same time, intermediate signal interceptors (MPO, Intel DPST, subpixel ClearType, and DWM FP16 scRGB tone-mapping on 8-bit + FRC panels) are bypassed in favor of clean, direct native signal paths.
