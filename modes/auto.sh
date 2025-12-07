#!/system/bin/sh

LOGFILE=/data/local/mode.log

[ "$(id -u)" != "0" ] && {
  echo "[AUTO][ERROR] Requiere root" >> "$LOGFILE"
  exit 1
}

if [ -f "$LOGFILE" ] && [ $(wc -c < "$LOGFILE") -gt 200000 ]; then
  echo "[AUTO] Log rotado en $(date)" > "$LOGFILE"
fi

echo "[AUTO] Iniciado en $(date)" >> "$LOGFILE" 2>/dev/null

GAMES='com.dts.freefireth|com.activision.callofduty.shooter|com.tencent.ig|com.proximabeta.mf.uamo|com.miHoYo.GenshinImpact'
HEAVY_GAMES='com.miHoYo.GenshinImpact|com.activision.callofduty.shooter'

BATTERY_THRESHOLD=20
ULTRA_THRESHOLD=10

COOLDOWN=20
LAST_CHANGE_FILE=/data/local/auto_last_change
CURRENT_MODE_FILE=/data/local/current_mode

get_fg() {
  FG=$(dumpsys activity activities 2>/dev/null | grep 'mResumedActivity' | sed -n 's/.* //p' | sed 's/\/.*//g' | tail -n 1)
  if [ -z "$FG" ]; then
    FG=$(dumpsys window windows 2>/dev/null | sed -n 's/.*mCurrentFocus.* //p' | sed 's/\/.*//g' | tail -n 1)
  fi
  echo "$FG"
}

get_bat() {
  dumpsys battery 2>/dev/null | awk '/level/{print $2}' | head -n 1
}

run_mode() {
  [ -x "/data/local/modes/$1.sh" ] && /data/local/modes/"$1".sh
}

while sleep 7; do
  FG_APP=$(get_fg)
  BAT_LEVEL=$(get_bat)
  [ -z "$BAT_LEVEL" ] && BAT_LEVEL=100

  TEMP=$(cat /sys/class/thermal/thermal_zone*/temp 2>/dev/null | head -n 1)

  NEW_MODE="normal"

  if [ "$BAT_LEVEL" -le "$ULTRA_THRESHOLD" ]; then
    NEW_MODE="batteryultra"
  elif [ "$BAT_LEVEL" -le "$BATTERY_THRESHOLD" ]; then
    NEW_MODE="battery"
  else
    if echo "$FG_APP" | grep -E "$HEAVY_GAMES" >/dev/null 2>&1; then
      NEW_MODE="gamerpro"
    elif echo "$FG_APP" | grep -E "$GAMES" >/dev/null 2>&1; then
      NEW_MODE="gamer"
    else
      NEW_MODE="normal"
    fi
  fi

  OLD_MODE=""
  [ -e "$CURRENT_MODE_FILE" ] && OLD_MODE=$(cat "$CURRENT_MODE_FILE" 2>/dev/null)

  NOW=$(date +%s)
  LAST_CHANGE=0
  [ -e "$LAST_CHANGE_FILE" ] && LAST_CHANGE=$(cat "$LAST_CHANGE_FILE" 2>/dev/null || echo 0)

  if [ "$NEW_MODE" != "$OLD_MODE" ] && [ $((NOW - LAST_CHANGE)) -ge "$COOLDOWN" ]; then
    echo "$NOW" > "$LAST_CHANGE_FILE" 2>/dev/null
    echo "$NEW_MODE" > "$CURRENT_MODE_FILE" 2>/dev/null
    echo "[AUTO] FG=$FG_APP BAT=${BAT_LEVEL}% TEMP=${TEMP} -> $NEW_MODE" >> "$LOGFILE" 2>/dev/null

    case "$NEW_MODE" in
      normal|battery|batteryultra|gamer|gamerpro)
        run_mode "$NEW_MODE"
        ;;
    esac
  fi
done
