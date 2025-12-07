# Instalación en el teléfono

Este proyecto está pensado para usarse en un Android con root (Magisk) y Termux. La idea es copiar los scripts de `modes/` a `/data/local/modes` y llamar a los modos desde Termux.

## Requisitos

- Teléfono Android con:
  - Root (Magisk u otro método equivalente).
  - Acceso a `su` desde Termux.
- Termux instalado.
- ADB opcional, si prefieres copiar archivos desde PC.

Probado en:
- Redmi Note 12 4G (Snapdragon 685).
- ROM crDroid (Android 13/14).

## 1. Copiar los scripts al teléfono

### Opción A: Copiar directamente desde el teléfono

1. Clona o copia este repositorio en el almacenamiento interno.
2. Descomprime o ubica la carpeta `game_stock` en alguna ruta accesible (por ejemplo `/sdcard/game_stock`).

En Termux:
su
mkdir -p /data/local/modes
cp /sdcard/game_stock/modes/.sh /data/local/modes/
chmod +x /data/local/modes/.sh

Ajusta la ruta `/sdcard/game_stock` si usas otra ubicación.

### Opción B: Copiar desde PC por ADB

En el PC (desde la carpeta del repo):

adb push modes /sdcard/game_stock

Luego en Termux, igual que arriba:

su
mkdir -p /data/local/modes
cp /sdcard/game_stock/modes/.sh /data/local/modes/
chmod +x /data/local/modes/.sh

text

## 2. Crear alias en Termux

En Termux (sin `su`):

echo "
alias mode='su -c /data/local/modes/mode.sh'
alias auto='su -c /data/local/modes/auto.sh &'
alias status='su -c /data/local/modes/status.sh'
" >> ~/.bashrc

source ~/.bashrc

text

Con esto podrás usar:

- `mode --normal`
- `mode --gamer`
- `mode --gamerpro`
- `mode --battery`
- `mode --batteryultra`
- `auto`  (lanza el modo automático en segundo plano)
- `status` (muestra el panel de estado)

## 3. Ajustes iniciales recomendados

Después de copiar los scripts:

1. Abre `modes/auto.sh` y ajusta:
   - La lista de juegos (`GAMES` y `HEAVY_GAMES`) con los paquetes reales de tus juegos.
   - Los umbrales de batería (`BATTERY_THRESHOLD` y `ULTRA_THRESHOLD`) a tu gusto.

2. Opcionalmente revisa cada modo (`normal.sh`, `gamer.sh`, `gamerpro.sh`, `battery.sh`, `batteryultra.sh`) y ajusta:
   - Valores de `uclamp`.
   - Límites de frecuencia.
   - Configuración de GPU.

## 4. Advertencia

Estos scripts escriben en rutas como `/sys` y `/proc` que afectan el comportamiento del kernel (CPU, GPU, thermal, etc.). Úsalos bajo tu propio riesgo. Es recomendable:

- Hacer un backup de tu ROM / datos importantes.
- Probar primero en sesiones cortas.
- Vigilar temperatura con `status` y con tus herramientas favoritas.
EOF
