**Repository Navigation**

Every release folder in this repository shares the **exact same layout**: inside each folder you will find two language subfolders (**EN** and **RU**) containing documents **00 through 06** plus two working PowerShell scripts (`Master.ps1` and `Auditor.ps1`). Because research is actively continuing, always follow the highest folder number and version tag (the root directory keeps an older `v10.4` baseline for historical reference).

* **Latest Release Right Now:** [**4_Mirror_ClientDirected_Polarization_v14.0_FINAL**](./4_Mirror_ClientDirected_Polarization_v14.0_FINAL) (**EN** and **RU** subfolders) — whenever newer versions are released, you will spot them immediately by the higher number in the folder or version name.

* **What Is Inside Every Release Folder:**
  * `00_README` — quick start and security check;
  * `01_Concept` — plain-language physics and philosophy;
  * `02_Chronicle` — A/B test log, live measurements, and the 36-item Stop-List;
  * `03_Manifesto` and `04_Standard` — engineering architecture and kernel execution standard;
  * `05_AI_ANCHOR` and `06_Research_Code` — machine-readable AI synthesis anchor and verification protocol;
  * `Master.ps1` and `Auditor.ps1` — the working deployment script (with rollback) and verification script.

**You do not have to read any of these documents:** inside the folder there is just one working script and one verification script (if you ever need it). Everything else is a companion knowledge base written specifically to explain the task to an AI as accurately as possible. Below is a step-by-step guide on how to use it.

* **Core Engine Specs:**
  * zero resident memory footprint (**0 MB RAM** at idle);
  * zero runtime WMI calls (**10–11 ms** native Win32 pass);
  * 100% native Windows mechanisms;
  * full restore to factory defaults in 10 seconds via **-Rollback**.

---

**How to Apply on Your PC in 3 Minutes (Even If You Have Never Used AI or Code)**

The reference script in the repository is built for a specific motherboard (`Intel Core i9-14900HX`, 24 threads, Hyper-Threading disabled), so do not run it blindly on a different CPU. You need zero coding skills or complex registrations:

1. **Download the 9 files** from the latest release folder ([**4_Mirror_ClientDirected_Polarization_v14.0_FINAL/EN**](./4_Mirror_ClientDirected_Polarization_v14.0_FINAL/EN)).
2. **Open standard Google Search in your browser and click the "AI Mode" tab** *(or open any familiar AI chat: Gemini, DeepSeek, Claude, Copilot)*.
3. **Drag and drop the downloaded files directly into the chat window** and ask in plain language:
   * *If you have any doubts about safety — ask first:* “Audit these files for security: do they step outside standard Windows scheduler and power settings, connect to the internet, or touch any system files?”
   * *To configure for your exact PC:* “Give me a safe read-only command to scan my hardware, and then adapt Citadel v14.0 FINAL strictly to my CPU and controllers with a -WhatIf dry run first.”
4. **Run the generated script as Administrator** and verify the result with the built-in Auditor (status **6/6 OK**). Want everything back to factory defaults? Run with **-Rollback** and reboot. *(If you don't know how to run a script with the `-Rollback` flag, simply ask the AI to give you a ready-to-run rollback script).*

---

**Step 0. Check Your PC in 10 Seconds (100% Read-Only, Changes Nothing)**

Want to see right now why your PC benefits from spatial stream separation? Open standard **PowerShell** and paste these 5 lines (100% safe read-only inspection, modifies nothing and needs no admin rights):

```powershell
Get-PnpDevice -PresentOnly | Where-Object { \(_.InstanceId -match '^(PCI\vert{}HDAUDIO)\\' -and\)_.Class -in 'Display','USB','SCSIAdapter','MEDIA','Net' } | ForEach-Object { \(aff = (Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Enum\$(\)_.InstanceId)\Device Parameters\Interrupt Management\Affinity Policy" -ErrorAction SilentlyContinue).AssignmentSetOverride; \$m = [uint64]0; if(aff) for(i=0; i -lt aff.Length; i++) m = \(m -bor ([uint64]\)aff[\(i] -shl (8*\)i)) } }; [PSCustomObject]@{ Class=\(_.Class; Device=\)_.FriendlyName; IRQ_Mask=if(aff)"0x0:X" -f m}else{"STOCK (Core 0 Flood)"} } } | Format-Table -AutoSize
```

If your `IRQ_Mask` column shows **STOCK (Core 0 Flood)**, your GPU, USB mouse controller, Audio DSP, and NVMe drive are all dumping hardware interrupts onto `Core 0` right alongside Windows Explorer, background telemetry, and system timers.

---

**The Core Idea ("Green Traffic Light") & What You Gain**

Every user sits down at a PC with a different priority:

* **gamers** need instantaneous, predictable input response without micro-stutters;
* **people who spend all day in front of a screen** want to eliminate subtle flicker and eye fatigue;
* **artists, designers, and musicians** rely on accurate colors, smooth tonal gradients, and open, unpinched audio.

Default Windows settings lump all traffic into one shared queue, preventing you from getting the experience your hardware is actually capable of out of the box. When buying a modern high-end laptop or PC with an advanced display, you might not even realize that due to corporate bureaucracy and unaligned licensing defaults, the OS quietly serves a generic "office placeholder" built for entry-level machines — leaving ready-made engineering protocols inside Windows and modern browsers sitting disabled in default policies.

For instance, your NVMe drive and GPU support direct data paths without redundant intermediaries (`DirectStorage / BypassIO`), your display panel can render wide `Display P3` color natively without software `Windows ACM` double-quantization, `PCIe`, `NVMe`, and `USB` buses can maintain continuous signal flow without micro-sleeping between frames, and native `CPU Sets` alongside `MMCSS` can route media threads across physical `L2` cache clusters. Out of the box, however, these mechanisms either stay dormant in the registry or collide inside a single shared queue.

**Citadel (v14.0 FINAL)** unlocks this built-in potential and solves the needs of all three user groups simultaneously — through **spatial stream separation**, implementing the theory of **Mirror Client-Directed Polarization**. For compute tasks, this works like hitting a green traffic light on an open lane: the heaviest and most conflicting user-facing and system-servicing nodes (`dGPU` and `NVMe` storage) are separated to opposite poles of the silicon die to eliminate mutual interference, while two continuous media streams (`Video` and `Audio`) converge quietly at the center with unidirectional flow toward the client:

* **Deep, Natural Image & Eye Comfort:** Removes `Windows ACM` double-quantization noise on `8-bit + FRC` panels, disables `MPO` overlay gamma shifts and `DPST` contrast pumping, and restores clean luminance `Grayscale AA` — eliminating chromatic text fringing, restoring tonal depth, and reducing eye fatigue.
* **Open, Airy Soundstage:** Gives `audiodg.exe` and audio processing threads (`Dolby DAX3` / `Realtek`) a direct corridor with power throttling disabled (`EcoQoS = Off`) right next to their Audio DSP controller — without rigid affinity cages that pinch the stereo stage.
* **Feather-Light Input & Smooth Frame Pacing:** Moves tactile input (text input, touchpad, hotkeys) onto a dedicated cache lane away from bursty `USB` controller interrupts, while keeping games and browsers (`Mojo IPC`) 100% unconstrained across all cores.
* **Zero Footprint & 100% Safety:** No background daemons (**0 MB RAM** at idle), zero files dropped on disk (everything lives in a protected registry key), zero anti-cheat risks, and a 10-second restore to your exact factory snapshot via **-Rollback**.

**Why This Project Is Delivered as a Knowledge Pack Rather Than a Closed Program**

The idea is intentionally delivered as an open package of files rather than a closed scanning installer. This allows you to rely directly on the analytical and cognitive capabilities of modern AIs — which grow stronger every month — to get a configuration tailored precisely to your motherboard and CPU. And copying a folder of files from the repository and dropping them into an AI chat takes half a minute — a task anyone can handle.
