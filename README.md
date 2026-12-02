# HiOS MT6833 Daily Smooth

A KernelSU module for daily optimization and UI smoothness on **HiOS 15** powered by **MediaTek Dimensity 6080 (MT6833)**.

## Module Info

- **ID**: `hios_mt6833_daily_smooth`
- **Version**: `v1.3` (`versionCode=4`)
- **Author**: `ArmicZeroGTRS`

## What It Does

### 1. SurfaceFlinger & GPU Rendering (`system.prop`)
- Enables `debug.sf.latch_unsignaled=1` and `persist.sys.scrollingcache=3` for smoother scrolling and UI responsiveness.
- Configures HWUI/GPU rendering for Mali-G57 MC2 (`debug.hwui.renderer=skiagl`, `debug.sf.hw=1`, `debug.egl.hw=1`).

### 2. CPU Governor & Frequency Tuning (`service.sh`)
- Keeps `sugov_ext` (EAS) governor active on both clusters (`policy0` and `policy6`).
- Lowers minimum frequencies (`756 MHz` on `policy0`, `898 MHz` on `policy6`) for idle battery efficiency while preserving full maximum frequencies (`2.0 GHz` / `2.4 GHz`) for UI responsiveness.

### 3. Virtual Memory & Kernel 6.6 Optimizations (`service.sh`)
- Tunes VM parameters (`swappiness=60`, `vfs_cache_pressure=80`, `dirty_background_ratio=5`, `dirty_ratio=15`, `page-cluster=0`, `watermark_scale_factor=10`).
- Enables **Multi-Gen LRU (MGLRU)** (`/sys/kernel/mm/lru_gen/enabled`) for more efficient RAM management on Kernel 6.6.
- Ensures **Energy Aware Scheduling (EAS)** (`/proc/sys/kernel/sched_energy_aware`) is enabled.
- Reduces I/O overhead (`iostats=0`) and sets `read_ahead_kb=128` on block devices (`mmcblk0`, `sda`, `sdb`, `sdc`).

## Installation

1. Download `HiOS-MT6833-Daily-Smooth.zip` from [Releases](../../releases).
2. Open **KernelSU** Manager → **Modules** → **Install**.
3. Select the `.zip` file and reboot your device.
