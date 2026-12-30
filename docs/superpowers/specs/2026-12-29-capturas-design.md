# Capturas de pantalla

Estado: aprobado e implementado el 29 de diciembre de 2026.

Segunda función de la fase 3 del [rediseño expresivo](2026-12-29-dopamine-expresivo-design.md).

## Qué es y por qué

Un selector propio para capturar una región, una ventana o la pantalla entera, y una tarjeta con la miniatura del resultado.

Hoy `SUPER + P` ejecuta `~/.local/bin/captura-region`: eliges una región con `slurp`, se guarda en `~/Imágenes/Capturas` y se copia. Eso funciona y se conserva. Le faltan tres cosas:

- Solo hace regiones: para una ventana hay que ajustar los bordes a mano.
- La pantalla sigue moviéndose mientras eliges, así que lo que querías captar puede cambiar.
- El selector no usa el tema de Dopamine, y el aviso final no deja abrir la imagen.

## Cómo se vería

```text
Al elegir                                   Después (abajo a la derecha)
┌──────────────────────────────────────┐
│░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░│    ┌───────────────────────────┐
│░░░░░┏━━━━━━━━━━━━━━━━━┓░░░░░░░░░░░░░░│    │ ┌───────────────────────┐ │
│░░░░░┃                 ┃░░░░░░░░░░░░░░│    │ │      (miniatura)      │ │
│░░░░░┃   zona nítida   ┃░░░░░░░░░░░░░░│    │ └───────────────────────┘ │
│░░░░░┃                 ┃░░░░░░░░░░░░░░│    │ Guardada y copiada      ✕ │
│░░░░░┗━━━━━━━━━━━━━━━━━┛ 640 × 420 ░░░│    │ ( Abrir )  ( Carpeta )    │
│░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░│    └───────────────────────────┘
│░ arrastra región · clic ventana ·   ░│
│░ ↵ pantalla · esc cancelar          ░│
└──────────────────────────────────────┘
```

## Formas de hacerlo

| Opción | A favor | En contra |
|---|---|---|
| A. Selector propio con la pantalla congelada (**recomendada**) | Región, ventana y pantalla en un solo gesto; mismo aspecto que el resto; captas justo lo que veías | Más código; sustituye a `slurp`, que el diseño general daba por hecho |
| B. Seguir con `slurp` y `grim`, con los colores del tema, y añadir la tarjeta | Lo más barato | La pantalla no se congela y elegir ventana pide otro atajo |
| C. Menú en la isla para elegir modo antes de capturar | Todo a la vista | Un paso más en cada captura; peor que lo que tienes hoy |

## Comportamiento

**Atajos**
- `SUPER + P`: abre el selector. Es tu atajo actual; cambia lo que ejecuta.
- `Impr Pant`, que está libre: captura al momento la pantalla enfocada, sin selector.

**En el selector**
- Arrastrar: región, con su tamaño en píxeles. Al soltar, se captura.
- Pasar el ratón ilumina la ventana que hay debajo; un clic la captura.
- Enter: la pantalla entera donde está el ratón.
- Escape o clic derecho: cancela sin guardar ni copiar nada.
- Un arrastre de pocos píxeles cuenta como clic, no como una región diminuta.

**Qué se captura:** lo que se veía al pulsar el atajo, sin el puntero, el selector ni la tarjeta de la captura anterior. Una ventana tapada en parte sale tal como se veía. Cada región pertenece a un solo monitor.

**Resultado**
- Siempre se guarda y se copia, como hoy. Misma carpeta y mismo formato de nombre: `captura-20261229-153000.png`. Nunca se sobrescribe un archivo.
- La tarjeta dura unos 5 segundos y no se cierra con el ratón encima. «Abrir» usa tu visor habitual; «Carpeta», el gestor de archivos.
- La tarjeta sustituye a la notificación actual: la captura deja de aparecer en el historial y se ve aunque esté activo «No molestar».
- Si no se puede guardar o copiar, un aviso de error dice cuál de las dos cosas falló. Nunca se muestra «Guardada» sin comprobarlo.

No hay ajustes nuevos.

## Comprobado en este equipo

En un Hyprland aparte, con ventanas de prueba:

- Quickshell congela una pantalla de 1920 × 1080 en unos 120-140 ms.
- El recorte tarda unos 10 ms. A escala 1, la de tu monitor, es idéntico píxel a píxel al de `grim`.
- A escala 1,5 el recorte también es idéntico; la zona se ajusta a puntos enteros.
- Un menú abierto al pulsar el atajo sigue visible en la imagen congelada.

No hace falta instalar nada.

## Fuera de alcance

- Grabar vídeo: requiere instalar `wf-recorder`.
- Dibujar, recortar después, leer texto de la imagen o capturar con temporizador.
- Imágenes en el historial del portapapeles, que hoy solo guarda texto.
- Borrar capturas desde la tarjeta.

## Qué sería un fracaso

- Que capturar una región cueste más pasos o se note más lento que hoy.
- Perder una captura sin avisar.
- Que el selector se quede abierto y bloquee la pantalla.

## Cambios fuera del proyecto

En `~/.config/hypr/hyprland.lua`: cambiar lo que ejecuta `SUPER + P` y añadir `Impr Pant`. Solo si apruebas este diseño. `captura-region` se queda donde está, sin tocarlo, para poder volver atrás.

## Verificación

- Región, ventana, pantalla y cancelar, con ventanas de prueba propias y una carpeta de prueba.
- Recorte comparado con `grim`, a escala 1 y 1,5, y en dos monitores.
- Región arrastrada en las cuatro direcciones y hasta el borde; ventana flotante, a pantalla completa y escritorio vacío.
- Carpeta sin permiso de escritura, dos capturas en el mismo segundo y pulsar el atajo dos veces.
- Pegar la imagen en otra aplicación.
- Varios temas, `radius` a 0, `fontScale` a 1,5 y sin animaciones.
- Consumo en reposo igual que ahora, y log sin errores ni avisos nuevos.

## A criterio de quien lo implemente

Oscurecido del fondo, tamaño de la tarjeta, animaciones y estructura interna.
