# game_stock

game_stock es un conjunto de scripts shell para Android (root + Termux) que crean modos de rendimiento y batería tipo "perfil de energía" para dispositivos con SoC Snapdragon (probado en Redmi Note 12 4G con crDroid).

El objetivo es tener:
- Modos manuales: normal, gamer, gamerpro, battery, batteryultra.
- Un modo automático (auto.sh) que cambia entre ellos según batería y app en primer plano.
- Un panel de estado (status.sh) para ver modo, batería, temperatura y clocks.

## Estructura del proyecto

- modes/  
  Scripts shell que se copian a `/data/local/modes` en el teléfono.
- docs/  
  Documentación de instalación y explicación de cada modo.
- config/  
  Ejemplos de configuración (listas de juegos, umbrales, etc.).
- tools/  
  Scripts auxiliares futuros (por ejemplo, empaquetar ZIP para Magisk).
- assets/  
  Iconos, capturas de pantalla, plantillas de UI.
- logs/  
  Carpeta sugerida para logs locales (en el repo se usa solo .gitkeep).
- tests/  
  Espacio para pruebas automáticas o notas de validación.

## Estado

- Diseñado y probado en: Redmi Note 12 4G (Snapdragon 685) con crDroid (Android 13/14).
- Uso avanzado: requiere root (Magisk) y Termux en el dispositivo.

Para la instalación y uso, ver `docs/INSTALL.md`.
