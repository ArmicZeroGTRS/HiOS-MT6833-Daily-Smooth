#!/system/bin/sh
# HiOS MT6833 Daily Smooth - service.sh
# Dijalankan saat boot oleh KernelSU

MODDIR=${0%/*}

# Tunggu sistem selesai boot
until [ "$(getprop sys.boot_completed)" = "1" ]; do
  sleep 2
done
sleep 5

# 1. CPU: Pertahankan sugov_ext (EAS), turunkan min_freq agar hemat saat idle
#    namun tetap pertahankan max_freq penuh untuk responsivitas UI.
if [ -d /sys/devices/system/cpu/cpufreq/policy0 ]; then
  echo "sugov_ext" > /sys/devices/system/cpu/cpufreq/policy0/scaling_governor 2>/dev/null
  echo 756000 > /sys/devices/system/cpu/cpufreq/policy0/scaling_min_freq 2>/dev/null
  echo 2000000 > /sys/devices/system/cpu/cpufreq/policy0/scaling_max_freq 2>/dev/null
fi

if [ -d /sys/devices/system/cpu/cpufreq/policy6 ]; then
  echo "sugov_ext" > /sys/devices/system/cpu/cpufreq/policy6/scaling_governor 2>/dev/null
  echo 898000 > /sys/devices/system/cpu/cpufreq/policy6/scaling_min_freq 2>/dev/null
  echo 2400000 > /sys/devices/system/cpu/cpufreq/policy6/scaling_max_freq 2>/dev/null
fi

# 2. Tuning Virtual Memory & I/O untuk UI HiOS yang lebih ringan & minim lag
if [ -d /proc/sys/vm ]; then
  echo 60 > /proc/sys/vm/swappiness 2>/dev/null
  echo 80 > /proc/sys/vm/vfs_cache_pressure 2>/dev/null
  echo 5 > /proc/sys/vm/dirty_background_ratio 2>/dev/null
  echo 15 > /proc/sys/vm/dirty_ratio 2>/dev/null
  echo 0 > /proc/sys/vm/page-cluster 2>/dev/null
  echo 10 > /proc/sys/vm/watermark_scale_factor 2>/dev/null
fi

# 3. Optimalisasi khusus Kernel 6.6 (MGLRU, EAS, & I/O)
# Aktifkan Multi-Gen LRU (MGLRU) untuk manajemen RAM lebih efisien
if [ -f /sys/kernel/mm/lru_gen/enabled ]; then
  echo y > /sys/kernel/mm/lru_gen/enabled 2>/dev/null
fi

# Pastikan Energy Aware Scheduling (EAS) aktif
if [ -f /proc/sys/kernel/sched_energy_aware ]; then
  echo 1 > /proc/sys/kernel/sched_energy_aware 2>/dev/null
fi

# Kurangi overhead I/O & atur read_ahead untuk responsivitas buka aplikasi
for q in /sys/block/mmcblk0/queue /sys/block/sda/queue /sys/block/sdb/queue /sys/block/sdc/queue; do
  if [ -d "$q" ]; then
    echo 0 > "$q/iostats" 2>/dev/null
    echo 128 > "$q/read_ahead_kb" 2>/dev/null
  fi
done
