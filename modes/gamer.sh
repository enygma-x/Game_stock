#!/system/bin/sh
# game_stock – MODO GAMER ESTABLE (RN12 4G / Snapdragon)

LOGFILE=/data/local/mode.log
echo "[GAMER] $(date)" >> "$LOGFILE" 2>/dev/null

# Governor: schedutil
for cpu_dir in /sys/devices/system/cpu/cpu*/cpufreq; do
  gov="$cpu_dir/scaling_governor"
  avail="$cpu_dir/scaling_available_governors"
  [ -e "$gov" ] || continue
  if [ -e "$avail" ] && grep -q 'schedutil' "$avail" 2>/dev/null; then
    echo schedutil > "$gov" >/dev/null 2>&1
  fi
done

# Schedutil tuning gaming
for pol in /sys/devices/system/cpu/cpufreq/policy*; do
  [ -e "$pol/schedutil/up_rate_limit_us" ] && echo 100 > "$pol/schedutil/up_rate_limit_us" >/dev/null 2>&1
  [ -e "$pol/schedutil/down_rate_limit_us" ] && echo 200 > "$pol/schedutil/down_rate_limit_us" >/dev/null 2>&1
done

# Max freq al tope
for cpu in /sys/devices/system/cpu/cpu*/cpufreq; do
  [ -e "$cpu/cpuinfo_max_freq" ] && [ -e "$cpu/scaling_max_freq" ] || continue
  cat "$cpu/cpuinfo_max_freq" > "$cpu/scaling_max_freq" 2>/dev/null
done

# Uclamp ligero
if [ -e /proc/sys/kernel/sched_util_clamp_min ] && [ -e /proc/sys/kernel/sched_util_clamp_max ]; then
  echo 200 > /proc/sys/kernel/sched_util_clamp_min 2>/dev/null
  echo 1024 > /proc/sys/kernel/sched_util_clamp_max 2>/dev/null
fi
for pol in /sys/devices/system/cpu/cpufreq/policy*; do
  [ -e "$pol/sched_util_clamp_min" ] && echo 256 > "$pol/sched_util_clamp_min" >/dev/null 2>&1
  [ -e "$pol/sched_util_clamp_max" ] && echo 1024 > "$pol/sched_util_clamp_max" >/dev/null 2>&1
done

# CPU boost / touchboost ON (para respuesta de input)
[ -e /sys/module/cpu_boost/parameters/input_boost_enabled ] && echo 1 > /sys/module/cpu_boost/parameters/input_boost_enabled >/dev/null 2>&1
[ -e /sys/module/msm_performance/parameters/touchboost ] && echo 1 > /sys/module/msm_performance/parameters/touchboost >/dev/null 2>&1

# Memoria
[ -e /proc/sys/vm/dirty_ratio ] && echo 20 > /proc/sys/vm/dirty_ratio 2>/dev/null
[ -e /proc/sys/vm/dirty_background_ratio ] && echo 5 > /proc/sys/vm/dirty_background_ratio 2>/dev/null
if [ -e /sys/block/zram0 ]; then
  [ -e /proc/sys/vm/swappiness ] && echo 20 > /proc/sys/vm/swappiness 2>/dev/null
fi

# I/O
for blk in /sys/block/*; do
  name=$(basename "$blk")
  case "$name" in
    loop*|dm-*|zram*|ram*) continue ;;
  esac
  if [ -e "$blk/queue/scheduler" ]; then
    if grep -q 'kyber' "$blk/queue/scheduler" 2>/dev/null; then
      echo kyber > "$blk/queue/scheduler" >/dev/null 2>&1
    elif grep -q 'mq-deadline' "$blk/queue/scheduler" 2>/dev/null; then
      echo mq-deadline > "$blk/queue/scheduler" >/dev/null 2>&1
    fi
  fi
  [ -e "$blk/queue/read_ahead_kb" ] && echo 768 > "$blk/queue/read_ahead_kb" >/dev/null 2>&1
done

# GPU
if [ -e /sys/class/kgsl/kgsl-3d0/devfreq/governor ]; then
  gov_file=/sys/class/kgsl/kgsl-3d0/devfreq/governor
  avail_gov=/sys/class/kgsl/kgsl-3d0/devfreq/available_governors
  if [ -e "$avail_gov" ]; then
    if grep -q 'performance' "$avail_gov" 2>/dev/null; then
      echo performance > "$gov_file" >/dev/null 2>&1
    elif grep -q 'simple_ondemand' "$avail_gov" 2>/dev/null; then
      echo simple_ondemand > "$gov_file" >/dev/null 2>&1
    fi
  fi
  gpu_path=/sys/class/kgsl/kgsl-3d0/devfreq
  max_file="$gpu_path/max_freq"
  min_file="$gpu_path/min_freq"
  if [ -e "$max_file" ] && [ -e "$min_file" ]; then
    max_gpu=$(cat "$max_file" 2>/dev/null)
    if [ -n "$max_gpu" ]; then
      min_gpu=$((max_gpu * 75 / 100))
      echo "$min_gpu" > "$min_file" 2>/dev/null
    fi
  fi
fi

# Thermal seguro
for t in thermal-engine vendor.thermal-engine vendor.thermal vendor.thermal-manager thermalhal-service; do
  if ! pidof "$t" >/dev/null 2>&1; then
    setprop ctl.start "$t" 2>/dev/null
  fi
done

echo 'gamer' > /data/local/current_mode 2>/dev/null
echo '🎮 MODO GAMER (game_stock) ACTIVADO'
