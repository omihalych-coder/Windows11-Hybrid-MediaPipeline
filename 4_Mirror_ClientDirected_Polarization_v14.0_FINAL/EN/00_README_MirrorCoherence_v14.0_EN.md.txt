# 🌌 CITADEL v14.0 FINAL: MIRROR ENERGY COHERENCE, TWO-POLE LAW & DUAL-STREAM ROUTING

> **Empirical research and reference resource-routing architecture for Windows 11 (`24H2/25H2`)** designed to unlock natural color depth, smooth tonal gradients, spacious soundstage separation, and instantaneous input response — strictly via native OS mechanisms, without gutting Windows services, with zero WMI calls (`Zero-WMI`), and leaving a zero resident RAM footprint (`0 MB RAM`).

---

## ⚠️ Important Upgrade Notice (Upgrading from `v13.6.2 FINAL`)

The **`v14.0 FINAL` branch is incompatible in `E3` cluster masks and `IRQ` layout with `v13.6.2 FINAL`** (`v14.0` introduces a mirrored flip: `E3_Left = 196608` now hosts the Desktop Shell, `E3_Right = 786432` is dedicated to tactile input, and peripheral `IRQs` follow an inverse energy gradient across `Core 4..7`).  
**Before installing `v14.0 FINAL` over `v13.6.2`, you must run `.\Citadel_Cohesion_Master_v13.6.2_EN.ps1 -Rollback` and reboot your PC** to clear the old `Backup` snapshot and reset legacy interrupt policies.

---

## 🎯 Minimal Core (5 Minutes for ~80% of the Effect)

If you want to quickly test the perceptual impact on your system before diving into all 36 rules, start with five foundational steps (assuming your platform has an `iGPU` and `Audio DSP`):
1. **Direct Optical Signal Path:** Disable `MPO` (`OverlayTestMode = 5`), disable panel auto-contrast (`Intel DPST Off = 0x9250`), turn off `Windows ACM` on `8-bit + FRC` panels, and enable luminance-only `Grayscale AA`.
2. **AC Bus Continuity:** Disable power-saving bus sleep states on AC power (`PCIe ASPM = 0`, `USB Selective Suspend = 0`, `Disk Idle = 0`, and `NVMe APST = 0`).
3. **Zero-Millisecond Background I/O Damping:** Throttle 12 periodic updaters and background writers via native `IFEO (CpuPriorityClass = 1 [Idle], IoPriority = 0)` without CPU core masks.
4. **Direct Media Corridors:** Grant `dwm.exe` (`782`, `Eco = Auto`) and `audiodg.exe` (`12304`, `EcoQoS = Off`) client-directed access across their media P-cores and home `L2` cache clusters.
5. **Guaranteed Reversibility:** Always let the script capture a `Backup` snapshot before applying changes, and use `-Rollback` whenever a configuration needs recalculation.

*(Note: This is a reproducible quick-start baseline, not the full standard — maximum scene depth and protection against background leaks require the complete `v14.0 FINAL` suite.)*

---

## ⚡ Full Adaptation to Any Hardware in 5 Minutes (via AI Assistant)

The reference master script is tailored **strictly to a specific motherboard topology** (`ASUS ROG Strix`, `Intel Core i9-14900HX`, 24 threads, `HT Off`). Do not run it blindly on a different CPU without adaptation:

1. **Download the complete 9-file suite** (`00_README`, `01_Concept`, `02_Chronicle`, `03_Manifesto`, `04_Standard`, `05_AI_ANCHOR`, `06_Research_Code`, and both `.ps1` scripts).
2. **Upload them into your AI assistant** *(we recommend **Gemini**, which co-developed the code and theory, while **DeepSeek**, **Claude**, **Mistral**, **Qwen**, and **Copilot** work great for cross-auditing)* and paste the prompt template below:

> **AI Assistant Prompt Template:**  
> *“You are the systems architect for **Citadel v14.0 FINAL**. Provide me with a safe, read-only reconnaissance script to scan my PC's hardware topology, and then adapt the project strictly according to the `05_AI_ANCHOR` §6 algorithm and `06_Research_Code` rules:*  
> *1) Identify the **User Pole**, **Service Pole**, and **Central Media Junction** using the Pole Determination Rule (`dGPU > iGPU > eGPU`; `NVMe MSI-X > SATA > Network`; `Audio DSP > USB Audio > HDMI`).*  
> *2) If my hardware differs from the reference platform (`iGPU`-only, dual `dGPU`, dual `NVMe`, `AMD Ryzen CCD0/CCD1`, `Intel Core Ultra`, `HT/SMT` enabled, or `≤ 3.5 GB RAM`), apply the **Mirror Axis Degeneration Table** (`06_Research_Code` Appendix) and **Rule 13** for multi-role `svchost`/`WUDFHost` hosts.*  
> *3) Calculate Executor masks (`DWM`, `audiodg`) using the **Executor Mask Formula** (`{Client Core} ∪ {Intermediate P-Cores on the same axis side} ∪ {Adjacent E L2-Cluster}`) and enforce **Law 0** / **Rule 12** (prohibition of reverse propagation).*  
> *4) Generate adapted `Master` and `Auditor` scripts with a `-WhatIf` dry-run option, preserving `0 MB RAM` at idle, `Zero Disk Artifacts`, `Verified SID ACL`, and full `-Rollback`.”*

---

## 🛡️ Transparency, Boundaries & Independent AI Security Audit

All project code is 100% open-source (zero compiled binaries from external sources, zero network calls) and operates **strictly within standard Windows 11 user and administrative boundaries**:

* **Documented Win32 APIs & Native OS Tools Only:** Uses exclusively built-in Windows resource management mechanisms — `SetProcessDefaultCpuSetMasks` (soft `CPU Sets`), `SetProcessInformation` (`EcoQoS`), `SetProcessAffinityMask`, native `IFEO` keys (`CpuPriorityClass` / `IoPriority`), `MSI-X Affinity Policy`, `MMCSS`, and `powercfg`.
* **OS Security & Integrity Untouched:** The script **does not** disable `Defender`, `UAC`, `SmartScreen`, `Secure Boot`, or `HVCI`, uses no unsigned drivers (`BYOVD`), makes zero network connections, and modifies no Windows system binaries.
* **Verify via Any Independent AI Before Running:** Upload `Citadel_MirrorCoherence_Master_v14.0_EN.ps1` and `05_AI_ANCHOR_and_Hardware_Synthesis_v14.0_EN.txt` into any AI chat and ask:  
  > *“Perform a strict security audit of this script: does it step outside standard Windows scheduler, power management, and process resource allocation mechanisms? Does it contain any network activity, hidden downloads, or boundary violations?”*

---

## 🗂️ Repository File Map (`v14.0 FINAL` — 9 Files)

* **`00_README_MirrorCoherence_v14.0_EN.md`** — Quick-start guide, 5-minute minimal core, AI adaptation prompt template, and security guarantees.
* **`01_Concept_and_Philosophy_MirrorCoherence_v14.0_EN.md`** — **For artists, designers, musicians, and general users.** A plain-language narrative on how two silicon poles, unidirectional output, and the duplex human-in-the-loop ring restore natural light, tonal gradients, and audio clarity.
* **`02_Chronicle_and_Negative_Results_Log_v14.0_EN.md`** — **Research Chronicle (`v10.2` $\rightarrow$ `v14.0 FINAL`) & Stop-List of 36 Rejected Tweaks.** Complete log of A/B tests, including retiring the empty `Core 3` buffer, transitioning to the mirrored `v14.0` architecture, and documenting `HYP-7A/7B/7C`.
* **`03_Architectural_Manifesto_MirrorCoherence_v14.0_EN.md`** — **Technical Manifesto for engineers and architects.** Two-Pole Theory (`Law 0`), stream duality (`Simplex` vs `Duplex`), 7-class role metamodel with Windows architectural rationale, and bitmask breakdowns.
* **`04_Execution_Evolution_Standard_v14.0_EN.md`** — **Windows 11 Kernel Policy Delivery Standard.** Evolution of policy delivery mechanisms (14 stages, `Zero Resident Footprint 0 MB RAM`, `SID ACL`, `Backup`) and the 5-mechanism binding matrix.
* **`05_AI_ANCHOR_and_Hardware_Synthesis_v14.0_EN.txt`** — **Machine-readable AI Context Anchor.** Mirrored `IRQ` map, full `Routes v14.0` table, `Dyn-1..Dyn-5` rules, Pole Determination Rule, 36-item Stop-List, and step-by-step synthesis algorithm for any hardware.
* **`06_Research_Code_and_Verification_v14.0_EN.md`** — **Research Code & Verification Protocol.** Four-tier rulebook (`6 Laws`, `13 Rules` including `Rule 12` and `Rule 13`, `5 Verification Methods` with the rapid degeneration test, `Dyn-1..Dyn-5`), 10-configuration degeneration table, and rule hierarchy.
* **`Citadel_MirrorCoherence_Master_v14.0_EN.ps1` & `Citadel_MirrorCoherence_Auditor_v14.0_EN.ps1`** — Unified production master script (`Registry-Native`, `Zero-WMI ServicePid`, auto-hashed `SHA-256 DllHash`, `-Rollback`) and locale-independent auditor (`6/6 OK`). *(For legacy 2-core PCs, standalone NTFS `Extras` modules for `MFT` compaction and indexing barriers also apply.)*
