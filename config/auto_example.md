# Ejemplo de configuración para auto.sh

Variables principales a ajustar en `modes/auto.sh`:

- GAMES:
  Lista de paquetes de juegos que usarán modo `gamer`.

  Ejemplo:
  GAMES='com.dts.freefireth|com.tencent.ig'

- HEAVY_GAMES:
  Lista de paquetes de juegos que usarán modo `gamerpro`.

  Ejemplo:
  HEAVY_GAMES='com.miHoYo.GenshinImpact|com.activision.callofduty.shooter'

- BATTERY_THRESHOLD:
  Umbral de batería (en %) por debajo del cual se activa `battery`.

  Ejemplo:
  BATTERY_THRESHOLD=20

- ULTRA_THRESHOLD:
  Umbral de batería (en %) por debajo del cual se activa `batteryultra`.

  Ejemplo:
  ULTRA_THRESHOLD=10

- COOLDOWN:
  Tiempo mínimo (en segundos) entre cambios de modo automáticos.

  Ejemplo:
  COOLDOWN=20

- Intervalo del bucle:
  Determinado por la línea `while sleep N; do` (N en segundos).

  Ejemplo:
  while sleep 7; do

Ajusta estos valores a tus hábitos:
- Más gaming → más juegos en GAMES/HEAVY_GAMES.
- Más ahorro → BATTERY_THRESHOLD y ULTRA_THRESHOLD más altos.
EOF
