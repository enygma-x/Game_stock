#!/system/bin/sh
# game_stock – MODO BATTERY (ahorro fuerte)

LOGFILE=/data/local/mode.log

[ "$(id -u)" != "0" ] && {
  echo "[BATTERY][ERROR] Este modo requiere root" >> "$LOGFILE"
  exit 1
}

echo "[BATTERY] $(date)" >> "$LOGFILE" 2>/dev/null

# Governor CPU: powersave si existe, si no schedutil
for cpu_dir in /sys/devices/system/cpu/cpu*/cpufreq; do
  gov="$cpu_dir/scaling_governor"
  avail="$cpu_dir/scaling_available_governors"
  [ -e "$gov" ] || continue
  if [ -e "$avail" ] && grep -q 'powersave' "$avail" 2>/dev/null; then
    echo powersave > "$gov" >/dev/null 2>&1
  elif [ -e "$avail" ] && grep -q 'schedutil' "$avail" 2>/dev/null; then
    echo schedutil > "$gov" >/dev/null 2>&1
  fi
done

# Schedutil rate limits ALTOS
for pol in /sys/devices/system/cpu/cpufreq/policy*; do
  [ -e "$pol/schedutil/up_rate_limit_us" ] && echo 2000 > "$pol/schedutil/up_rate_limit_us" >/dev/null 2>&1
  [ -e "$pol/schedutil/down_rate_limit_us" ] && echo 5000 > "$pol/schedutil/down_rate_limit_us" >/dev/null 2>&1
done

# Limitar techo de frecuencia (~70% del máximo)
for cpu in /sys/devices/system/cpu/cpu*/cpufreq; do
  [ -e "$cpu/cpuinfo_max_freq" ] && [ -e "$cpu/scaling_max_freq" ] || continue
  max=$(cat "$cpu/cpuinfo_max_freq" 2>/dev/null)
  [ -z "$max" ] && continue
  cap=$((max * 70 / 100))
  echo "$cap" > "$cpu/scaling_max_freq" 2>/dev/null
done

# Uclamp global + por política
if [ -e /proc/sys/kernel/sched_util_clamp_min ] && [ -e /proc/sys/kernel/sched_util_clamp_max ]; then
  echo 0 > /proc/sys/kernel/sched_util_clamp_min 2>/dev/null
  echo 600 > /proc/sys/kernel/sched_util_clamp_max 2>/dev/null
fi

for pol in /sys/devices/system/cpu/cpufreq/policy*; do
  [ -e "$pol/sched_util_clamp_min" ] && echo 0 > "$pol/sched_util_clamp_min" >/dev/null 2>&1
  [ -e "$pol/sched_util_clamp_max" ] && echo 600 > "$pol/sched_util_clamp_max" >/dev/null 2>&1
done

# Memoria: ahorro fuerte
[ -e /proc/sys/vm/dirty_ratio ] && echo 10 > /proc/sys/vm/dirty_ratio 2>/dev/null
[ -e /proc/sys/vm/dirty_background_ratio ] && echo 3 > /proc/sys/vm/dirty_background_ratio 2>/dev/null
if [ -e /sys/block/zram0 ]; then
  [ -e /proc/sys/vm/swappiness ] && echo 80 > /proc/sys/vm/swappiness 2>/dev/null
fi

# I/O: scheduler simple + read_ahead bajo
for blk in /sys/block/*; do
  name=$(basename "$blk")
  case "$name" in
    loop*|dm-*|zram*|ram*) continue ;;
  esac
  if [ -e "$blk/queue/scheduler" ]; then
    if grep -q 'noop' "$blk/queue/scheduler" 2>/dev/null; then
      echo noop > "$blk/queue/scheduler" >/dev/null 2>&1
    elif grep -q 'mq-deadline' "$blk/queue/scheduler" 2>/dev/null; then
      echo mq-deadline > "$blk/queue/scheduler" >/dev/null 2>&1
    fi
  fi
  [ -e "$blk/queue/read_ahead_kb" ] && echo 128 > "$blk/queue/read_ahead_kb" >/dev/null 2>&1
done

# GPU 40–80 %
if [ -e /sys/class/kgsl/kgsl-3d0/devfreq/governor ]; then
  gov_file=/sys/class/kgsl/kgsl-3d0/devfreq/governor
  avail_gov=/sys/class/kgsl/kgsl-3d0/devfreq/available_governors
  if [ -e "$avail_gov" ]; then
    if grep -q 'powersave' "$avail_gov" 2>/dev/null; then
      echo powersave > "$gov_file" >/dev/null 2>&1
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
      cap_gpu=$((max_gpu * 80 / 100))
      min_gpu=$((max_gpu * 40 / 100))
      echo "$cap_gpu" > "$max_file" 2>/dev/null
      echo "$min_gpu" > "$min_file" 2>/dev/null
    fi
  fi
fi

# Desactivar input boost / touchboost
[ -e /sys/module/cpu_boost/parameters/input_boost_enabled ] && echo 0 > /sys/module/cpu_boost/parameters/input_boost_enabled >/dev/null 2>&1
[ -e /sys/module/msm_performance/parameters/touchboost ] && echo 0 > /sys/module/msm_performance/parameters/touchboost >/dev/null 2>&1

# Scheduler extra ahorro
[ -e /proc/sys/kernel/sched_idle_mark_ratio ] && echo 60 > /proc/sys/kernel/sched_idle_mark_ratio 2>/dev/null
[ -e /proc/sys/kernel/sched_min_task_util_for_colocation ] && echo 20 > /proc/sys/kernel/sched_min_task_util_for_colocation 2>/dev/null
[ -e /proc/sys/kernel/sched_downmigrate ] && echo 90 > /proc/sys/kernel/sched_downmigrate 2>/dev/null
[ -e /proc/sys/kernel/sched_upmigrate ] && echo 95 > /proc/sys/kernel/sched_upmigrate 2>/dev/null

for f in \
  /proc/sys/kernel/sched_walt_rotate_big_tasks \
  /proc/sys/kernel/sched_walt_cpu_high_irqload \
  /proc/sys/kernel/sched_walt_task_load_tracking; do
  [ -e "$f" ] && echo 0 > "$f" 2>/dev/null
done

# Thermal: asegurar activo
for t in thermal-engine vendor.thermal-engine vendor.thermal vendor.thermal-manager thermalhal-service; do
  if ! pidof "$t" >/dev/null 2>&1; then
    setprop ctl.start "$t" 2>/dev/null
  fi
done

mode_file=/data/local/current_mode
echo "battery" > "$mode_file" 2>/dev/null
echo "[BATTERY] modo establecido en $(cat "$mode_file" 2>/dev/null)" >> "$LOGFILE" 2>/dev/null
echo '🔋 MODO BATTERY (game_stock) ACTIVADO'
