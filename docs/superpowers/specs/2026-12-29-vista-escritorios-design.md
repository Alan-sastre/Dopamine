# Vista de escritorios con miniaturas

Estado: aprobado e implementado el 29 de diciembre de 2026.

Primera función de la fase 3 del [rediseño expresivo](2026-12-29-dopamine-expresivo-design.md).

## Qué es y por qué

Una pantalla que enseña todos los escritorios a la vez, con una miniatura real de cada ventana en su sitio. Hoy la barra solo indica qué escritorios están ocupados: para saber qué hay en cada uno, hay que ir a mirarlo.

Sirve para tres cosas: encontrar una ventana, saltar a ella y moverla a otro escritorio.

## Cómo se vería

```text
┌──────────────────────────────────────────────────────────┐
│  󰍉  Buscar ventanas y aplicaciones…                      │
├──────────────────────────────────────────────────────────┤
│  1              2              3 (actual)                │
│ ┌────────────┐ ┌────────────┐ ┏━━━━━━━━━━━━┓             │
│ │▓▓▓▓▓▓▓▓▓▓▓▓│ │▓▓▓▓▓▓▓▓▓▓▓▓│ ┃▓▓▓▓▓▓░░░░░░┃             │
│ │▓▓▓▓▓▓▓▓▓▓▓▓│ │▓▓▓▓▓▓▓▓▓▓▓▓│ ┃▓▓▓▓▓▓░░░░░░┃             │
│ └────────────┘ └────────────┘ ┗━━━━━━━━━━━━┛             │
│  4              5              6                         │
│ ┌────────────┐ ┌────────────┐ ┌────────────┐             │
│ │▓▓▓▓▓▓▓▓▓▓▓▓│ │   vacío    │ │   vacío    │             │
│ └────────────┘ └────────────┘ └────────────┘             │
│  4 ventanas · ↵ ir · ←↑↓→ moverse · esc cerrar           │
└──────────────────────────────────────────────────────────┘
```

Usa las piezas y formas de las fases 1 y 2. El escritorio actual se marca con el número en una píldora de acento. El recuadro de selección de teclado es el anillo de foco que ya existe.

## Formas de hacerlo

| Opción | A favor | En contra |
|---|---|---|
| A. Vista unida al lanzador (**recomendada**): buscador arriba, escritorios debajo; al escribir, los resultados sustituyen a las miniaturas | Un solo sitio para ir a una ventana o abrir una app; reutiliza el buscador actual | Hay que separar la búsqueda de `Launcher.qml` en una pieza común |
| B. Vista independiente, sin buscador | La más sencilla | Dos pantallas parecidas que no se conocen; se aparta de lo aprobado («unida al lanzador») |
| C. Panel pequeño bajo los números de la barra | Muy discreto | Miniaturas demasiado pequeñas para reconocer nada |

## Comportamiento

**Abrir y cerrar**
- `SUPER + Tab`, que está libre, y clic derecho en los escritorios de la barra. El clic izquierdo sigue cambiando de escritorio.
- `SUPER + A` sigue abriendo el lanzador compacto, igual que ahora.
- Se cierra con Escape, con un clic fuera o al elegir algo.

**Ratón**
- Clic en una ventana: va a ella. Clic en el hueco de un escritorio: va a ese escritorio.
- Arrastrar una ventana a otro escritorio la mueve allí sin cambiar de escritorio ni cerrar la vista. El destino se ilumina.
- Clic central o el botón ✕ que aparece al pasar el ratón: pide a la ventana que se cierre, de la forma normal, para que pueda avisar si hay algo sin guardar.

**Teclado**
- Flechas para moverse entre escritorios, Enter para ir. `SUPER + número` sigue como hasta ahora.
- Al escribir: primero ventanas abiertas que coincidan por título o aplicación, después las aplicaciones y comandos de siempre.

**Qué escritorios salen:** los mismos que en la barra (`workspaceCount` como mínimo, más los ocupados), con el orden de la barra. El escritorio especial (`SUPER + S`) aparece al final solo si tiene ventanas. Con varios monitores se muestran los del monitor enfocado.

## Miniaturas

Comprobado en este equipo con una prueba aparte:

- Quickshell captura también ventanas de escritorios que no están a la vista.
- Las 4 ventanas abiertas tardaron unos 170 ms, contando el arranque de la prueba.
- Una sola captura por ventana deja el consumo en reposo en 0 %. En directo costó en torno al 8 % de un núcleo y dejó avisos en el log cuando se cerró una ventana.

Por eso:

- **Imagen fija** tomada al abrir la vista. No se mueve mientras la miras. Se repite para las ventanas nuevas o que cambian de tamaño.
- Nada se captura con la vista cerrada, y ninguna imagen se guarda en disco.
- Mientras llega la imagen, o si falla, se ve una tarjeta con el icono y el título.

## Ajustes

En la página «Launcher», un interruptor «Miniaturas en la vista de escritorios», activado de fábrica. Apagado, solo se ven iconos y títulos.

## Fuera de alcance

- Vídeo en directo en las miniaturas.
- Reordenar o renombrar escritorios.
- Recolocar o redimensionar ventanas dentro de un escritorio.
- Gestos de panel táctil.
- Las demás funciones de la fase 3.

## Qué sería un fracaso

- Que tarde en aparecer: el panel sale al instante y las imágenes llegan después.
- Que el lanzador de `SUPER + A` pierda algo o vaya más lento.
- Mover o cerrar una ventana por accidente.

## Cambios fuera del proyecto

El atajo `SUPER + Tab` y el desenfoque del fondo van en `~/.config/hypr/hyprland.lua`. Son un atajo y una regla nuevos, sin tocar los existentes. Solo se añaden si apruebas este diseño.

## Verificación

- Abrir, buscar, saltar, mover y cerrar, con ventanas de prueba propias y no con las tuyas.
- 0, 1 y muchas ventanas; ventana flotante, a pantalla completa y en el escritorio especial.
- Ventana que se cierra o se abre con la vista abierta.
- Varios temas, `radius` a 0, `fontScale` a 1,5 y sin animaciones.
- Consumo con la vista cerrada igual que ahora, y log sin errores ni avisos nuevos.
- El lanzador conserva calculadora, comandos, búsqueda difusa y Enter sobre lo seleccionado.

Sin comprobar aún: mover una ventana desde la shell con la configuración Lua de Hyprland, y varios monitores, porque este equipo tiene uno.

## A criterio de quien lo implemente

Tamaño exacto de las miniaturas, columnas según el ancho de pantalla, animación de entrada y estructura interna.
