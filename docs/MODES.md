# Descripción de modos

Resumen de qué hace cada script dentro de `modes/`.

## normal.sh

Objetivo:
- Uso diario.
- Comportamiento cercano a stock, pero con pequeños ajustes de I/O y memoria para fluidez.

Características:
- Governor CPU: schedutil o interactive si la ROM tiene powerhal.
- Frecuencias: max al valor de fábrica, min sin tocar.
- Schedutil: rate limits moderados.
- Uclamp: neutro (min=0, max=1024).
- GPU: governor tipo simple_ondemand/ondemand si está disponible.
- Thermal: asegura que thermal-engine y servicios relacionados estén activos.

Uso típico:
- Navegación, redes sociales, multimedia, uso general del teléfono.

## gamer.sh

Objetivo:
- Mejorar consistencia de FPS en juegos sin ir al extremo.

Características:
- Governor: schedutil en todos los núcleos.
- Schedutil: up/down agresivos (100/200 µs).
- CPU: max_freq al máximo, min_freq moderado (según versión).
- Uclamp: ligero boost para priorizar respuesta.
- GPU: governor performance/simple_ondemand y min_freq elevado (~75% del máximo).
- I/O: scheduler de baja latencia y read_ahead algo alto.

Uso típico:
- Juegos como Free Fire, PUBG, etc., sesiones medianas.

## gamerpro.sh

Objetivo:
- Exprimir el rendimiento en juegos pesados, con uso recomendado corto.

Características:
- Governor: schedutil muy agresivo.
- Clúster BIG: min_freq elevado (~55% del máximo) y uclamp_min alto.
- Todos los núcleos online.
- Uclamp global y por clúster con valores pensados para priorizar el rendimiento.
- GPU: governor performance/simple_ondemand y min_freq alto (~70%).
- Pensado para sesiones de 10–20 minutos.

Advertencia:
- Puede aumentar temperatura y provocar throttling si se usa durante mucho tiempo.

## battery.sh

Objetivo:
- Ahorro de batería fuerte, pero con teléfono todavía cómodo para uso diario ligero.

Características:
- Governor: powersave si existe, si no schedutil “perezoso”.
- Schedutil: rate limits altos (reacción más lenta).
- CPU: límite de frecuencia ~70% del máximo.
- Uclamp: recorte suave (max ~600).
- Memoria: swappiness alto si hay ZRAM.
- I/O: read_ahead reducido (128 KB) y scheduler simple.
- GPU: governor de ahorro, max_freq limitada (40–80% según ajuste).

Uso típico:
- Cuando quieres maximizar batería pero seguir usando redes, chat, navegación y multimedia ligera.

## batteryultra.sh

Objetivo:
- Ahorro extremo, manteniendo datos/Wi‑Fi usables.

Características:
- CPU: techo de frecuencia ~50% del máximo.
- Schedutil: subida/bajada muy lenta (valores muy altos).
- Uclamp: max bajo (~400).
- Memoria: swappiness muy alto (80–100) con ZRAM.
- I/O: read_ahead muy bajo (64 KB).
- GPU: frecuencia muy recortada (20–60% del máximo).
- Boosts: input_boost y touchboost desactivados.

Uso típico:
- Batería baja (<10–15%), quieres mantener WhatsApp/navegador/llamadas el máximo tiempo posible.

## auto.sh

Objetivo:
- Cambiar de modo automáticamente según batería y app foreground.

Lógica básica (ejemplo):
- Batería < 10% → batteryultra.
- Batería entre 10–20% → battery.
- Batería > 20% y juego pesado (HEAVY_GAMES) → gamerpro.
- Batería > 20% y juego normal (GAMES) → gamer.
- Resto → normal.

Además:
- Usa cooldown para evitar cambios demasiado frecuentes.
- Guarda modo actual en `/data/local/current_mode`.
- Registra log en `/data/local/mode.log`.

## mode.sh

Objetivo:
- Gestor de modos.

Ejemplo de uso:
- `mode --normal`
- `mode --gamer`
- `mode --gamerpro`
- `mode --battery`
- `mode --batteryultra`

## status.sh

Objetivo:
- Mostrar panel de estado.

Información mostrada:
- Modo actual.
- Batería.
- Temperatura promedio.
- App en foreground.
- Frecuencias y governors de CPU.
- Clocks y governor de GPU.
- Uclamp min/max aproximados.
- Estado de thermal-engine y posible info de throttling.
EOF
