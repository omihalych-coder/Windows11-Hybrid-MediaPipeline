## 1. Repository Guide

Every release folder in this repository uses the same layout: `EN` and `RU` subfolders with architecture notes plus two PowerShell tools—one to apply the setup and one to verify it. Always pick the folder with the highest number.

> **Current Release:** [`7_Citadel_Fileless_CSharp_L2_Isolation_Rules_v18.6`](./7_Citadel_Fileless_CSharp_L2_Isolation_Rules_v18.6) (`EN` & `RU` — **Citadel v18.6: Fileless C# & L2 Isolation Rules**).

**What is inside the latest folder:**

1. **4 Architecture Guides (`00`–`03`):** Plain-language hardware rules, 28 isolation laws, 140 common pitfalls to avoid, and a ready-to-use prompt for AI assistants.
2. **Deployment Script (`Citadel_v18.6_PureFileless_GOLD.ps1`):** Applies the configuration, supports a safe dry run (`-WhatIf`), and includes a one-command factory restore (`-Rollback`).
3. **Diagnostic Auditor (`Citadel_Auditor_v18.6_Precision.ps1`):** Checks every setting and confirms zero errors.

You do not need to read the guides yourself—they exist so an AI can adapt the scripts to your exact motherboard and processor.

**What makes v18.6 different:**

1. **Zero Background Footprint:** Leaves zero files on your drive and uses `0 MB RAM` when idle. The compiled C# engine lives inside a protected Windows registry key and wakes up only when system events happen.
2. **Clean L2 Cache Boundaries:** Keeps background Windows tasks separated from display and audio threads so shared CPU cache modules never collide.
3. **True 1:1 Image & Natural Sound:** Turns off hidden Windows color filters, contrast pumping, and overlay shifts while letting Windows schedule audio freely without bus congestion.
4. **Instant Factory Undo:** Running the script with `-Rollback` restores your original Windows settings in seconds.

## 2. Setup in 3 Minutes (No Coding Required)

The reference scripts are tuned for an **Intel Core i9-14900HX (24 threads, Hyper-Threading off)**. Do not run them directly on a different CPU—let an AI tailor them first:

1. Download all **6 files** from `7_Citadel_Fileless_CSharp_L2_Isolation_Rules_v18.6/EN` (or `RU`).
2. Open any AI chat (Gemini, Claude, ChatGPT, DeepSeek, or Copilot) and drag the files into the message box.
3. Ask the AI to verify safety first: *"Check these scripts—do they touch system files, connect to the internet, or use anything outside standard Windows scheduler and power tools?"*
4. Ask the AI to adapt the config: *"Give me a read-only PowerShell command to inspect my CPU cores and PCI devices, then adapt Citadel v18.6 to my hardware with a -WhatIf preview first."*
5. Run your tailored script as **Administrator**, then run the auditor script to confirm `[FAIL]: 0`. To undo everything later, run the script with `-Rollback` and reboot.

## 3. Quick Hardware Check (Read-Only, 5 Seconds)

Open standard PowerShell (no admin rights needed) and run `Get-PnpDevice -PresentOnly | Where-Object { $_.InstanceId -match '^(PCI|HDAUDIO)\\' }` to see your active hardware devices and check if your GPU, USB controllers, audio, and SSD are sharing interrupts on **Core 0**.

## 4. Why Stream Separation Matters ("Green Traffic Light")

Out of the box, Windows routes hardware interrupts, background updates, desktop compositing, and audio through overlapping queues. Separating them solves three problems at once:

1. **Daily Work & Reading:** Removing double color processing and panel contrast shifts restores crisp text and natural tones without eye strain.
2. **Gaming & Fast Input:** Isolating network bursts and background indexers from the desktop compositor and USB controllers keeps frame pacing steady and mouse response crisp.
3. **Music & Video:** Separating audio hardware interrupts while keeping the audio engine unconstrained keeps the stereo stage open and clean.
