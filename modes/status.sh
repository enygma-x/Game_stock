#!/system/bin/sh

MODE='desconocido'
[ -e /data/local/current_mode ] && MODE=$(cat /data/local/current_mode 2>/dev/null)

BAT=$(dumpsys battery 2>/dev/null | awk '/level/{print $2}' | head -n 1)

AVG_RAW=$(cat /sys/class/thermal/thermal_zone*/temp 2>/dev/null)
if [ -n "$AVG_RAW" ]; then
  AVG_TEMP=$(echo "$AVG_RAW" | awk '{s+=$1} END {if(NR>0) printf "%.1f", (s/NR)/1000}')
else
  AVG_TEMP='?'
fi

FG=$(dumpsys activity activities 2>/dev/null | grep 'mResumedActivity' | sed -n 's/.* //p' | sed 's/\/.*//g' | tail -n 1)
if [ -z "$FG" ]; then
  FG=$(dumpsys window windows 2>/dev/null | sed -n 's/.*mCurrentFocus.* //p' | sed 's/\/.*//g' | tail -n 1)
fi

CPU0=$(cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_cur_freq 2>/dev/null)
[ -n "$CPU0" ] && CPU0_MHZ=$((CPU0 / 1000)) || CPU0_MHZ='?'

BIGCPU_NAME=$(ls /sys/devices/system/cpu/ | grep '^cpu[0-9]\+' | sort -V | tail -n 1)
CPU_BIG_CUR=$(cat /sys/devices/system/cpu/$BIGCPU_NAME/cpufreq/scaling_cur_freq 2>/dev/null)
[ -n "$CPU_BIG_CUR" ] && CPU_BIG_MHZ=$((CPU_BIG_CUR / 1000)) || CPU_BIG_MHZ='?'

GOV0=$(cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_governor 2>/dev/null)
GOVBIG=$(cat /sys/devices/system/cpu/$BIGCPU_NAME/cpufreq/scaling_governor 2>/dev/null)

GPUCLK=$(cat /sys/class/kgsl/kgsl-3d0/gpuclk 2>/dev/null)
[ -n "$GPUCLK" ] && GPU_MHZ=$((GPUCLK / 1000000)) || GPU_MHZ='?'

GPUMAX=$(cat /sys/class/kgsl/kgsl-3d0/max_gpuclk 2>/dev/null)
[ -n "$GPUMAX" ] && GPUMAX_MHZ=$((GPUMAX / 1000000)) || GPUMAX_MHZ='?'

GPUGOV=$(cat /sys/class/kgsl/kgsl-3d0/devfreq/governor 2>/dev/null)

UCLAMP_MIN=$(cat /dev/cpuctl/*/cpu.uclamp.min 2>/dev/null | head -n 1)
UCLAMP_MAX=$(cat /dev/cpuctl/*/cpu.uclamp.max 2>/dev/null | head -n 1)
[ -z "$UCLAMP_MIN" ] && UCLAMP_MIN='?'
[ -z "$UCLAMP_MAX" ] && UCLAMP_MAX='?'

THERMAL=$(pidof thermal-engine >/dev/null 2>&1 && echo 'activo' || echo 'apagado')

THROTTLE=$(cat /sys/class/thermal/thermal_message/sconfig 2>/dev/null)
[ -z "$THROTTLE" ] && THROTTLE='(no info)'

echo "--------------------------"
echo "  STATUS DEL SISTEMA"
echo "--------------------------"
echo "Modo actual    : $MODE"
echo "Batería        : ${BAT}%"
echo "Temp promedio  : ${AVG_TEMP} °C"
echo "Foreground App : $FG"
echo "CPU Little     : ${CPU0_MHZ} MHz (cpu0)"
echo "CPU Big ($BIGCPU_NAME): ${CPU_BIG_MHZ} MHz"
echo "Gov LITTLE     : $GOV0"
echo "Gov BIG        : $GOVBIG"
echo "GPU Clock      : ${GPU_MHZ} MHz"
echo "GPU Max        : ${GPUMAX_MHZ} MHz"
echo "GPU Governor   : $GPUGOV"
echo "Uclamp (min)   : ${UCLAMP_MIN}"
echo "Uclamp (max)   : ${UCLAMP_MAX}"
echo "ThermalEngine  : $THERMAL"
echo "Thermal status : $THROTTLE"
echo "--------------------------"
