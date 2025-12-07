# Ejemplo de configuración de dispositivo

Dispositivo objetivo principal:
- Modelo: Redmi Note 12 4G
- SoC: Snapdragon 685
- ROM: crDroid (Android 13/14)
- Kernel: stock de la ROM (sin kernel custom)

Características relevantes:
- 2 clústeres de CPU:
  - policy0 → CPU 0–3 (LITTLE)
  - policy4 → CPU 4–7 (BIG)
- Frecuencias típicas:
  - LITTLE: 300 MHz – 1.9 GHz
  - BIG: 300 MHz – 2.8 GHz
- GPU: Adreno (ruta estándar `/sys/class/kgsl/kgsl-3d0`)

Para otros dispositivos:
- Verificar `policy*` y `related_cpus`.
- Ajustar min/max de CPU y GPU según frecuencias disponibles.
EOF
