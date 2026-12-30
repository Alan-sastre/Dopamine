# Dopamine expresivo: rediseño visual

Estado: aprobado el 2026-12-29. Fases 1 y 2 implementadas.

## Por qué

Las notificaciones, los menús y el resto de la shell se ven genéricos y cuadrados. Otros proyectos de Quickshell resultan más atractivos y ofrecen más funciones.

Causas encontradas en el código:

- `Colors.radiusSm` (8 px con el ajuste actual) se usa 73 veces: botones, filas, tarjetas y tiles tienen la misma forma.
- Casi toda superficie es un rectángulo gris con borde de 1 px. `surface` y `overlay` apenas se distinguen.
- El estado activo es un tinte del 14-16 % con borde de acento: se nota poco.
- Botones, sliders e interruptores están reimplementados en `BarPopover.qml`, `DynamicIsland.qml` y `Widgets/controls/`.

## Decidido por Alan

- Dirección visual A, «Expresivo»: colores llenos, sliders gruesos, formas que cambian al activarse y animaciones con rebote.

## Propuesto (corregible)

- **Color:** se mantiene Catppuccin Macchiato. Todo sale de `Colors`, así que cambiar de tema o activar `wallpaperSync` funciona sin trabajo extra.
- **Movimiento:** rebote corto, dentro de los 150-250 ms acordados antes. Solo rebotan forma, tamaño y posición; el color no. Con `animationsEnabled` desactivado, todo es instantáneo.
- **Barra:** sigue flotante y con los mismos módulos.

## Objetivos

- Reconocer de un vistazo qué está activo.
- Que cada tipo de elemento tenga su propia forma.
- Que toda la shell use las mismas piezas.

## Fuera de alcance

- Marco alrededor de la pantalla o paneles fusionados con la barra (dirección B).
- Copiar código de otros proyectos.
- Dependencias nuevas en las fases 1 y 2.

## Qué sería un fracaso

- Bonito pero más lento, o con texto poco legible.
- Perder ajustes o funciones actuales.
- Mitad de la shell con el estilo nuevo y mitad con el viejo al cerrar la fase 2.

## Formas de hacerlo

| Opción | A favor | En contra |
|---|---|---|
| 1. Cambiar solo radios y colores | Rápido | Sigue siendo el mismo rectángulo, más redondo |
| 2. Piezas comunes y migrar panel a panel (**recomendada**) | Cambio real, elimina duplicados, se prueba por partes | Durante la fase 1 conviven dos estilos |
| 3. Rehacer la shell desde cero o partir de otra | Libertad total | Se pierde lo que ya funciona |

## Lenguaje visual

**Formas**, derivadas de `Settings.radius` para que el ajuste siga mandando (valores con 14):

| Elemento | Radio |
|---|---|
| Panel | 26 |
| Tarjeta | 20 |
| Control en reposo | píldora |
| Control activo | 13 |
| Control pulsado | 10 |

**Superficies:** sin bordes decorativos. La jerarquía la dan tres niveles de color: panel, tarjeta y control. El borde queda para el foco de teclado y los errores.

**Color:** acento lleno para lo activo, con el texto claro u oscuro según contraste (mínimo 4,5:1). El acento secundario se reserva para música y avatares de notificación. Rojo solo para urgencias y acciones destructivas.

**Tipografía:** se mantiene Inter. Tres niveles claros: título 15 medio, texto 13, apoyo 11, multiplicados por `fontScale`.

## Fase 1: base, notificaciones y centro de control

Piezas nuevas en `Widgets/controls/`: `ExpressiveButton`, `ToggleTile`, `ThickSlider`, `Card` y `SectionHeader`. Todas con hover, pulsado, foco, desactivado y cargando.

- **Notificaciones:** avatar circular con el icono de la app, grupo en una sola tarjeta con esquinas interiores pequeñas y exteriores grandes, hora relativa, barra fina de tiempo restante en los avisos, pausa al pasar el ratón y entrada con rebote. La urgencia tiñe el avatar en vez de usar la raya lateral.
- **Centro de control:** tiles que pasan de píldora gris a bloque de acento, sliders gruesos con el icono dentro, reproductor con carátula, y botones de sesión redondos en una fila.
- **OSD, toasts y tooltips:** mismas piezas y formas.

## Fase 2: el resto de la shell

Isla, lanzador, ajustes, otros popovers y chips de la barra. Al terminar no quedan controles duplicados.

## Fase 3: funciones nuevas

Cada una tendrá su propio diseño corto. Orden propuesto:

1. **Vista general de escritorios** con miniaturas de las ventanas, unida al lanzador.
2. **Capturas:** región o pantalla, con copiar y guardar. Usa `grim` y `slurp`, ya instalados. Grabar vídeo requeriría instalar `wf-recorder`.
3. **Lanzador ampliado:** calculadora, portapapeles, emojis y archivos.
4. **Luz nocturna y «mantener despierto».** La luz nocturna requeriría instalar `hyprsunset`.
5. **Clima** en la isla. Desactivado por defecto, porque consulta un servicio externo con una ubicación aproximada.
6. **Pantalla de bloqueo propia.** Al final: un fallo aquí puede dejar la sesión bloqueada.

## Verificación

- La shell carga sin errores ni warnings nuevos en el log.
- Capturas de cada superficie con Macchiato y con un tema claro, si lo hay.
- Contraste calculado para texto sobre acento en los 10 temas.
- `radius` a 0, `fontScale` a 1,2 y animaciones desactivadas no rompen nada.
- Las funciones comprobadas el 29 de diciembre siguen igual: silencio, historial, respuesta, No molestar, tooltips y toasts.

## A criterio de quien lo implemente

Curvas exactas, sombras, tamaños de icono y estructura interna de las piezas.
