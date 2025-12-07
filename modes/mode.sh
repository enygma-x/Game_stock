#!/system/bin/sh

case "$1" in
  --normal|--reset|"")
    /data/local/modes/normal.sh
    ;;
  --gamer)
    /data/local/modes/gamer.sh
    ;;
  --gamerpro)
    /data/local/modes/gamerpro.sh
    ;;
  --battery|--ahorro)
    /data/local/modes/battery.sh
    ;;
  --batteryultra|--ultra)
    /data/local/modes/batteryultra.sh
    ;;
  *)
    echo 'Uso: mode --normal | --gamer | --gamerpro | --battery | --batteryultra'
    ;;
esac
