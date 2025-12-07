#!/system/bin/sh
# game_stock – MODO NORMAL (balanceado, cercano a stock)

LOGFILE=/data/local/mode.log
echo "[NORMAL] $(date)" >> "$LOGFILE" 2>/dev/null

# Governor CPU: schedutil o interactive si hay powerhal
for cpu_dir in /sys/devices/system/cpu/cpu*/cpufreq; do
  gov="$cpu_dir/scaling_governor"
  avail="$cpu_dir/scaling_available_governors"
  [ -e "$gov" ] || continue
  if [ -e "$avail" ]; then
    if grep -q 'schedutil' "$avail" 2>/dev/null; then
      echo schedutil > "$gov" >/dev/null 2>&1
    fi
    if grep -q 'interactive' "$avail" 2>/dev/null && getprop | grep -qi 'powerhal'; then
      echo interactive > "$gov" >/dev/null 2>&1
    fi
  fi
done

# Restaurar max freq, no tocar min
for cpu in /sys/devices/system/cpu/cpu*/cpufreq; do
  if [ -e "$cpu/cpuinfo_max_freq" ] && [ -e "$cpu/scaling_max_freq" ]; then
    cat "$cpu/cpuinfo_max_freq" > "$cpu/scaling_max_freq" 2>/dev/null
  fi
done

# Schedutil: rate limits moderados
for pol in /sys/devices/system/cpu/cpufreq/policy*; do
  [ -e "$pol/schedutil/up_rate_limit_us" ] && echo 500 > "$pol/schedutil/up_rate_limit_us" >/dev/null 2>&1
  [ -e "$pol/schedutil/down_rate_limit_us" ] && echo 1000 > "$pol/schedutil/down_rate_limit_us" >/dev/null 2>&1
done

# Uclamp neutro
if [ -e /proc/sys/kernel/sched_util_clamp_min ] && [ -e /proc/sys/kernel/sched_util_clamp_max ]; then
  echo 0 > /proc/sys/kernel/sched_util_clamp_min 2>/dev/null
  echo 1024 > /proc/sys/kernel/sched_util_clamp_max 2>/dev/null
fi
for pol in /sys/devices/system/cpu/cpufreq/policy*; do
  [ -e "$pol/sched_util_clamp_min" ] && echo 0 > "$pol/sched_util_clamp_min" >/dev/null 2>&1
  [ -e "$pol/sched_util_clamp_max" ] && echo 1024 > "$pol/sched_util_clamp_max" >/dev/null 2>&1
done

# CPU boost / touchboost ON
[ -e /sys/module/cpu_boost/parameters/input_boost_enabled ] && echo 1 > /sys/module/cpu_boost/parameters/input_boost_enabled >/dev/null 2>&1
[ -e /sys/module/msm_performance/parameters/touchboost ] && echo 1 > /sys/module/msm_performance/parameters/touchboost >/dev/null 2>&1

# Memoria
[ -e /proc/sys/vm/dirty_ratio ] && echo 15 > /proc/sys/vm/dirty_ratio 2>/dev/null
[ -e /proc/sys/vm/dirty_background_ratio ] && echo 5 > /proc/sys/vm/dirty_background_ratio 2>/dev/null
if [ -e /sys/block/zram0 ]; then
  [ -e /proc/sys/vm/swappiness ] && echo 40 > /proc/sys/vm/swappiness 2>/dev/null
fi

# I/O scheduler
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
  [ -e "$blk/queue/read_ahead_kb" ] && echo 512 > "$blk/queue/read_ahead_kb" >/dev/null 2>&1
done

# GPU: volver a simple_ondemand / ondemand si están
if [ -e /sys/class/kgsl/kgsl-3d0/devfreq/governor ]; then
  gov_file=/sys/class/kgsl/kgsl-3d0/devfreq/governor
  avail_gov=/sys/class/kgsl/kgsl-3d0/devfreq/available_governors
  if [ -e "$avail_gov" ]; then
    if grep -q 'simple_ondemand' "$avail_gov" 2>/dev/null; then
      echo simple_ondemand > "$gov_file" >/dev/null 2>&1
    elif grep -q 'ondemand' "$avail_gov" 2>/dev/null; then
      echo ondemand > "$gov_file" >/dev/null 2>&1
    fi
  fi
fi

# Thermal: asegurar activo
for t in thermal-engine vendor.thermal-engine vendor.thermal vendor.thermal-manager thermalhal-service; do
  (start "$t" 2>/dev/null || setprop ctl.start "$t" 2>/dev/null)
done

echo 'normal' > /data/local/current_mode 2>/dev/null
echo '✅ MODO NORMAL (game_stock) APLICADO'
