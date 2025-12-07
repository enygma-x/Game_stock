#!/system/bin/sh
# game_stock – MODO GAMER PRO (agresivo, uso corto)

LOGFILE=/data/local/mode.log
[ "$(id -u)" != "0" ] && {
  echo "[GAMERPRO][ERROR] Requiere root" >> "$LOGFILE"
  exit 1
}

echo "[GAMERPRO] $(date)" >> "$LOGFILE" 2>/dev/null

# Governor: schedutil en todos los núcleos
for cpu_dir in /sys/devices/system/cpu/cpu*/cpufreq; do
  gov="$cpu_dir/scaling_governor"
  avail="$cpu_dir/scaling_available_governors"
  [ -e "$gov" ] || continue
  if [ -e "$avail" ] && grep -q 'schedutil' "$avail" 2>/dev/null; then
    echo schedutil > "$gov" >/dev/null 2>&1
  fi
done

# Schedutil muy rápido, pero no 0
for pol in /sys/devices/system/cpu/cpufreq/policy*; do
  [ -e "$pol/schedutil/up_rate_limit_us" ] && echo 100 > "$pol/schedutil/up_rate_limit_us" >/dev/null 2>&1
  [ -e "$pol/schedutil/down_rate_limit_us" ] && echo 200 > "$pol/schedutil/down_rate_limit_us" >/dev/null 2>&1
done

# Frecuencias por clúster: LITTLE (policy0) y BIG (policy4) para Snapdragon 685
pol0=/sys/devices/system/cpu/cpufreq/policy0
if [ -e "$pol0/cpuinfo_max_freq" ]; then
  max0=$(cat "$pol0/cpuinfo_max_freq" 2>/dev/null)
  if [ -n "$max0" ]; then
    echo "$max0" > "$pol0/scaling_max_freq" 2>/dev/null
    new_min0=$((max0 * 30 / 100))
    echo "$new_min0" > "$pol0/scaling_min_freq" 2>/dev/null
  fi
fi

pol4=/sys/devices/system/cpu/cpufreq/policy4
if [ -e "$pol4/cpuinfo_max_freq" ]; then
  max4=$(cat "$pol4/cpuinfo_max_freq" 2>/dev/null)
  if [ -n "$max4" ]; then
    echo "$max4" > "$pol4/scaling_max_freq" 2>/dev/null
    new_min4=$((max4 * 55 / 100))
    echo "$new_min4" > "$pol4/scaling_min_freq" 2>/dev/null
  fi
fi

# Activar todos los núcleos
for cpu in /sys/devices/system/cpu/cpu*/online; do
  echo 1 > "$cpu" 2>/dev/null
done

# Uclamp: boost fuerte pero controlado
if [ -e /proc/sys/kernel/sched_util_clamp_min ] && [ -e /proc/sys/kernel/sched_util_clamp_max ]; then
  echo 200 > /proc/sys/kernel/sched_util_clamp_min 2>/dev/null
  echo 1024 > /proc/sys/kernel/sched_util_clamp_max 2>/dev/null
fi

if [ -d "$pol0" ]; then
  [ -e "$pol0/sched_util_clamp_min" ] && echo 128 > "$pol0/sched_util_clamp_min" 2>/dev/null
  [ -e "$pol0/sched_util_clamp_max" ] && echo 1024 > "$pol0/sched_util_clamp_max" 2>/dev/null
fi

if [ -d "$pol4" ]; then
  [ -e "$pol4/sched_util_clamp_min" ] && echo 384 > "$pol4/sched_util_clamp_min" 2>/dev/null
  [ -e "$pol4/sched_util_clamp_max" ] && echo 1024 > "$pol4/sched_util_clamp_max" 2>/dev/null
fi

# CPU boost / touchboost ON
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
  [ -e "$blk/queue/read_ahead_kb" ] && echo 1024 > "$blk/queue/read_ahead_kb" >/dev/null 2>&1
done

# GPU fuerte, pero no suicida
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
      cap_gpu=$max_gpu
      min_gpu=$((max_gpu * 70 / 100))
      echo "$cap_gpu" > "$max_file" 2>/dev/null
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

mode_file=/data/local/current_mode
echo "gamerpro" > "$mode_file" 2>/dev/null
echo "[GAMERPRO] modo establecido en $(cat "$mode_file" 2>/dev/null)" >> "$LOGFILE" 2>/dev/null

echo '🔥 MODO GAMER PRO (game_stock) ACTIVADO – uso recomendado 10–20 min'
