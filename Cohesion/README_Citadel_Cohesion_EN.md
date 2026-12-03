# CITADEL: COHESION — Asymmetric Core Topology, Bus Locality & Background Rejection (Windows 11)

## Quick Start: 5-Step Deployment Guide

1. **Capture a Baseline ("Before"):** Run `Citadel_Cohesion_Auditor_v11.2_EN.ps1` as Administrator to record the current state of hardware interrupts (`IRQ`), bus power policies, and background CPU leaks.
2. **Adapt or Run the Master Setup:**
   * On the reference hybrid platform (`Intel Core i9-14900HX`, `8P+16E`, `HT Off`), the script is ready out of the box.
   * For any other CPU (other Intel `12th–15th Gen` models, AMD Ryzen, or HEDT/server chips), capture a 10-second hardware snapshot (command included in `AI_ANCHOR`) and pass it along with the Manifest to your **Software Assistant** — it will compute exact bitmasks tailored to your motherboard and PCIe layout.
3. **Apply Configuration & Reboot:** Run `Citadel_Cohesion_Master_v11.2_EN.ps1` as Administrator and reboot your PC so hardware interrupt routing (`MSI / MSI-X`) takes effect.
4. **Wait for the 3rd Pass (~2.5–3 minutes after login):** The low-priority controller executes binding in 3 staggered passes (`5s + 35s + 95s`) and completely unloads from RAM (`0` resident polling loops).
5. **Verify Results:** Run `Citadel_Cohesion_Auditor_v11.2_EN.ps1` again and confirm that all 7 cohesion criteria report **`OK`** (`0.00s` background leakage onto P-cores).
   * *Safety:* Every single change is 100% reversible in 5 seconds via `Citadel_Cohesion_Master_v11.2_EN.ps1 -Rollback`.

---

## Why the `Cohesion` Architecture Works on Any Modern CPU

Most Windows tuning guides rely on hardcoded "magic numbers" tied to a single processor model. **`Citadel: Cohesion`** is built on **the physical laws of data movement across processor buses, shared caches, and intra-cluster links**—the bitmasks are simply a projection of those laws onto your specific silicon.

Here is why **`Cohesion`** delivers reproducible gains across any modern multi-core CPU (Intel Core, Intel Core Ultra, AMD Ryzen):

### 1. Half of the Rules Are Completely Core-Count Independent
A major share of Windows 11 micro-stutter and jitter happens **before** a thread even reaches an execution core—at the bus and I/O queue level. These rules work identically on a 6-core laptop and a 24-core workstation:
* **Bus Clock Continuity (`AC Power`):** Disabling `PCIe ASPM`, `USB Selective Suspend`, `NVMe APST`, and `Wi-Fi SMPS` eliminates controller wake-up penalties on every network packet or mouse poll.
* **Zero Signal Interception:** Keeping `DWM` on a unified composition path without Multi-Plane Overlays (`OverlayTestMode = 5`) prevents display scanout mode switching and gamma shifts.
* **Storage Queue Isolation (`IoPriority = 0`):** Restricting background telemetry and cloud sync writers to `Very Low` I/O priority (strictly **without** lowering `PagePriority`) eliminates NVMe bus congestion without evicting memory pages.

### 2. Bus Cohesion & Carrier Separation Apply to Every Topology
Whether your processor uses an Intel Ring Bus with shared L2 E-core modules or AMD Ryzen CCD chiplets over Infinity Fabric:
* **Separating Clock Carriers (Video vs. Audio):** Display (`240Hz`) and audio (`48kHz`) run on independent clock grids. Isolating their hardware `IRQ` gateways and system consumers (`DWM` and `audiodg`) on opposite ends of the die—separated by a silent **`Guard Core`**—eliminates cache-line eviction and bus contention.
* **Producer-Consumer Locality:** Placing the system handler (`DWM` or `audiodg`) and its synchronous session bridges inside the same local cache node as the controller's hardware interrupts shortens data paths on any multi-core chip.

### 3. The "Inverse-First" Principle & 4-Lane Background Decoupling
The classic mistake of system tweakers is trying to "speed up" games or media players by locking them into rigid `ProcessorAffinity` cages—which starves modern engines and multi-process browsers (`Mojo IPC`).

**`Citadel: Cohesion`** approaches the system **from the opposite side**:
* Games, browsers, and foreground applications remain **100% unlocked** across all logical threads (`CPU Set = 0`), allowing the hardware scheduler (`Intel Thread Director` / `AMD CPPC`) to utilize the entire die dynamically.
* Instead, we bring strict order to the **far periphery**—what is normally treated as "background junk." By routing 40+ background services, telemetry collectors, and login brokers to the farthest cores (`E4` cluster or far `CCD / SMT` tail) and separating them into **4 dedicated lanes** (driver hosts, heavy telemetry/WMI, disk/cloud sync, and lightweight UI), we eliminate queue congestion at cluster boundaries and free the rest of the silicon for real work.

### 4. Effortless Adaptation to Any Motherboard via a Software Assistant
You do not need to be a kernel developer to port this topology to your rig. The repository provides **six formalized laws (`COH-1` – `COH-6`)** and a one-line hardware diagnostic command:
* Capture a brief text snapshot of your CPU and `PCIe` devices (GPU, audio, NIC, NVMe) and pass it along with the Manifest to your **Software Assistant**.
* Your assistant will automatically calculate the exact bitmasks for your core layout and generate a ready-to-run script with full `-Rollback` support.
