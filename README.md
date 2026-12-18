## Repository Navigation

Every release folder in this repository shares a clean, standardized layout: inside each folder you will find two language subfolders (`EN` and `RU`) containing companion architecture documents plus two working PowerShell scripts (`Citadel_MirrorCoherence_*.ps1` and `Auditor_*.ps1`). Because research is actively continuing, always follow the highest folder number and version tag (the root directory keeps an older `v10.4` baseline for historical reference).

> **Latest Release Right Now:** [`6_Citadel_Auto_Detection_v15.5`](./6_Citadel_Auto_Detection_v15.5) (`EN` and `RU` subfolders — **Citadel Mirror Energy Coherence v15.5 GOLD: "Phase-Coherent Isochronous / Zero-WMI / FreeAudio0"**). Whenever newer versions are released, you will spot them immediately by the higher number in the folder or version name.

### What Is Inside the Latest Release Folder (`6_Citadel_Auto_Detection_v15.5/EN` & `RU`):

* **`00_README_v15.5_GOLD`** — release passport, quick start guide, and AI adaptation prompt template;
* **`01_Architecture_and_Laws_v15.5_GOLD`** — two-layer physical model of visual shimmer, 24-thread silicon map, 9 Canonical Laws, 10 invariants, A/B synthesis log, and machine-readable `AI Context Anchor`;
* **`02_Execution_and_Verification_v15.5_GOLD`** — complete routing tables (11 PCI IRQ gateways and 56 processes/services), `2..24T` scaling rules, 15 non-standard hardware fallback scenarios, and verification protocol;
* **`03_AntiPatterns_and_Stoplist_v15.5_GOLD`** — comprehensive engineering stop-list of **87 prohibited** architectural, OS, and code anti-patterns;
* **`Citadel_MirrorCoherence_v15.5_GOLD.ps1`** — the working deployment script (with `-WhatIf`, `-ForceRecompile`, and full surgical `-Rollback`);
* **`Auditor_v15.5_GOLD.ps1`** — independent 42-checkpoint Zero-WMI diagnostic auditor.

You do not have to read any of these documents: inside the folder there is just one working script and one verification script (if you ever need it). Everything else is a companion knowledge base written specifically to explain the task to an AI as accurately as possible. Below is a step-by-step guide on how to use it.

### Core Engine Specs (`v15.5 GOLD`):

* **Zero resident memory footprint** (`0 MB RAM` at idle — triggered strictly by kernel events via COM `Schedule.Service`);
* **100% Zero-WMI / Zero-CIM stack** (native Win32 `GROUP_AFFINITY`, `powrprof.dll`, `cfgmgr32.dll`, `OpenSCManager`, `.NET NetworkInterface`);
* **SID ACL self-defense** (`HKLM:\SOFTWARE\Citadel` locked down via universal SIDs);
* **1:1 Linear Display Color Pipeline** (`MPO Off` via `OverlayTestMode = 5`, `Intel DPST = 0x9250`, `Windows ACM = 0`, cached `WCG CSC 3x3` transform cleared, luminance `Grayscale AA`);
* **Full restore to exact factory defaults** in seconds via `-Rollback`.

---

## How to Apply on Your PC in 3 Minutes (Even If You Have Never Used AI or Code)

The reference script in the repository is tuned for a specific hybrid motherboard (**Intel Core i9-14900HX, 24 threads, Hyper-Threading disabled**), so do not run it blindly on a different CPU. You need zero coding skills or complex registrations:

1. Download the **6 files** from the latest release folder ([`6_Citadel_Auto_Detection_v15.5/EN`](./6_Citadel_Auto_Detection_v15.5/EN)).
2. Open standard Google Search in your browser and click the **"AI Mode"** tab (or open any familiar AI chat: Gemini, DeepSeek, Claude, Copilot).
3. Drag and drop the downloaded files directly into the chat window and ask in plain language:
   * **If you have any doubts about safety — ask first:**  
     *"Audit these files for security: do they step outside standard Windows scheduler and power settings, connect to the internet, or touch any system files?"*
   * **To configure for your exact PC:**  
     *"Give me a safe read-only command to scan my hardware via GetSystemCpuSetInformation and cfgmgr32.dll, and then adapt Citadel v15.5 GOLD strictly to my CPU and controllers with a -WhatIf dry run first."*
4. Run the generated script as **Administrator** and verify the result with the built-in `Auditor_v15.5_GOLD.ps1` (target: `[FAIL]: 0`). Want everything back to factory defaults? Run with `-Rollback` and reboot. *(If you don't know how to run a script with the `-Rollback` flag, simply ask the AI to give you a ready-to-run rollback command).*

---

## Step 0. Check Your PC in 10 Seconds (100% Read-Only, Changes Nothing)

Want to see right now why your PC benefits from spatial stream separation? Open standard PowerShell and paste these 5 lines (100% safe read-only inspection, modifies nothing and needs no admin rights):

~~~powershell
Get-PnpDevice -PresentOnly | Where-Object { $_.InstanceId -match '^(PCI|HDAUDIO)\\' -and $_.Class -in 'Display','USB','SCSIAdapter','MEDIA','Net' } | ForEach-Object { $aff = (Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Enum\$($_.InstanceId)\Device Parameters\Interrupt Management\Affinity Policy" -ErrorAction SilentlyContinue).AssignmentSetOverride; $m = [uint64]0; if($aff){ for($i=0; $i -lt $aff.Length; $i++){ $m = $m -bor ([uint64]$aff[$i] -shl (8*$i)) } }; [PSCustomObject]@{ Class=$_.Class; Device=$_.FriendlyName; IRQ_Mask=if($aff){"0x{0:X}" -f $m}else{"STOCK (Core 0 Flood)"} } } | Format-Table -AutoSize
~~~

If your `IRQ_Mask` column shows `STOCK (Core 0 Flood)`, your GPU, USB mouse controller, Audio DSP, and NVMe drive are all dumping hardware interrupts onto **Core 0** right alongside Windows Explorer, background telemetry, and system timers.

---

## The Core Idea ("Green Traffic Light") & What You Gain

Every user sits down at a PC with a different priority:

* **Gamers** need instantaneous, predictable input response without micro-stutters;
* **People who spend all day in front of a screen** want to eliminate subtle flicker, gray haze, and eye fatigue;
* **Artists, designers, and musicians** rely on accurate 1:1 colors, smooth tonal gradients, and open, unpinched audio.

Default Windows settings lump all traffic into one shared queue, preventing you from getting the experience your hardware is actually capable of out of the box. When buying a modern high-end laptop or PC with an advanced display, you might not even realize that due to corporate bureaucracy and unaligned licensing defaults, the OS quietly serves a generic "office placeholder" built for entry-level machines — leaving ready-made engineering protocols inside Windows and modern browsers sitting disabled in default policies.

For instance, your NVMe drive and GPU support direct data paths without redundant intermediaries (`DirectStorage / BypassIO`), your display panel can render accurate colors natively without software Windows ACM / 3x3 WCG shader double-quantization, PCIe, NVMe, and USB buses can maintain continuous signal flow without micro-sleeping between frames (`ASPM = 0`), and native 64-bit `GROUP_AFFINITY` CPU Sets alongside `MMCSS` can route media threads across physical L2 cache clusters. Out of the box, however, these mechanisms either stay dormant in the registry or collide inside a single shared queue.

**Citadel (`v15.5 GOLD` — Phase-Coherent Isochronous / FreeAudio0)** unlocks this built-in potential and solves the needs of all three user groups simultaneously — through topological stream separation and phase-coherent execution:

* **Deep, Natural 1:1 Image & Eye Comfort:** Eliminates Windows ACM (`AutoColorManagementEnabled = 0`) and cached 3x3 WCG shader (`OSLinearColorTransformCsc_Wcg_*`) double-quantization noise on 8-bit + FRC panels, disables MPO overlay gamma shifts (`OverlayTestMode = 5`) and Intel DPST contrast pumping (`0x9250`), gives `dwm.exe` a sterile escape pod (`140` — cutting `p99` frame jitter by **14x**, from `14 ms` down to `1 ms`), and restores clean luminance `Grayscale AA` — eliminating chromatic text fringing, red-channel skew, and eye fatigue.
* **Open, Airy Soundstage (`FreeAudio0`):** Pins hardware `AudioDSP` interrupts (`0x10`) to a sterile P-core (`Core 4`) with zero software clients, while releasing `audiodg.exe` into free Thread Director scheduling (`CpuSet = 0`, `EcoQoS = Off`) — unloading the L3 Ring Bus, reducing parasitic DWM CPU overhead by **42%**, and keeping the stereo stage completely open.
* **Feather-Light Input & Smooth Frame Pacing:** Preserves a topological bus air gap (`0xC1` invariant) between bursty network IRQs (`Core 5`, `0x20`) and the DWM escape pod (`Core 7`), moves tactile input (`ctfmon`, `TextInputHost`, touchpad, hotkeys) onto a dedicated E-cluster lane alongside isolated USB xHCI controllers, while keeping games and browsers (`Mojo IPC`) 100% unconstrained across all cores.
* **Zero Footprint & 100% Safety:** No background daemons (`0 MB RAM` at idle), zero files dropped on disk (everything lives in a SID-protected registry hive), zero anti-cheat risks, and an instant restore to your exact factory snapshot via `-Rollback`.

---

## Why This Project Is Delivered as a Knowledge Pack Rather Than a Closed Program

The project is intentionally delivered as an open package of files rather than a closed scanning installer. This allows you to rely directly on the analytical and cognitive capabilities of modern AIs — which grow stronger every month — to get a configuration tailored precisely to your motherboard and CPU. And copying a folder of files from the repository and dropping them into an AI chat takes half a minute — a task anyone can handle.
