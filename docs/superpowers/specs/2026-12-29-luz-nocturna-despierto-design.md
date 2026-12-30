# Luz nocturna y «mantener despierto»

Estado: aprobado e implementado el 29 de diciembre de 2026.

Cuarta función de la fase 3 del [rediseño expresivo](2026-12-29-dopamine-expresivo-design.md).

## Qué es y por qué

- **Luz nocturna:** colores más cálidos por la noche, para que la pantalla canse menos. A mano o con horario.
- **Mantener despierto:** un interruptor para que la pantalla no se apague mientras lees, presentas o esperas algo.

## Lo que cambia el planteamiento

Hoy **nada apaga la pantalla ni suspende este equipo** por inactividad: `hypridle` está instalado, pero no se ejecuta ni tiene configuración, y el sistema tiene esa acción desactivada. Un interruptor «mantener despierto» a solas no haría nada.

Por eso el diseño añade lo que le da sentido: un ajuste para **apagar la pantalla tras un rato sin uso**, desactivado de fábrica.

## Cómo se vería

Dos interruptores más en el centro de control:

```text
┌───────────────────────┐ ┌───────────────────────┐
│▓󰖔  Luz nocturna     ⌄▓│ │ 󰅶  Mantener despierto │
│▓   Hasta las 07:00   ▓│ │    Inactivo           │
└───────────────────────┘ └───────────────────────┘
┌─────────────────────────────────────────────────┐
│  Calidez   ▓▓▓▓▓▓▓▓▓▓▓▓░░░░░░░░░░░░░    4000 K  │
│  Horario                                 ( ● )  │
│  De  ‹ 19:00 ›   a  ‹ 07:00 ›                   │
└─────────────────────────────────────────────────┘
```

La flecha despliega la calidez y el horario, como ya hacen Wi-Fi y Bluetooth.

## Formas de hacerlo

**Luz nocturna**

| Opción | A favor | En contra |
|---|---|---|
| A. `hyprsunset` (**recomendada**) | Es la herramienta de Hyprland; no tiñe las capturas; ocupa 261 KiB; está en tus repositorios | Hay que instalarla |
| B. Filtro de pantalla de Hyprland | Sin instalar nada | Tiñe capturas y grabaciones, y obliga a redibujar toda la pantalla |
| C. Programa propio que hable con Hyprland | Sin instalar nada y sin teñir capturas | Más código que mantener para rehacer lo que ya hace la A |

**Mantener despierto**

| Opción | A favor | En contra |
|---|---|---|
| A. Con apagado de pantalla opcional, hecho por Dopamine (**recomendada**) | El interruptor sirve para algo; sin instalar ni configurar nada más | Añade un ajuste |
| B. Solo el interruptor | Lo mínimo | Hoy no haría nada |
| C. Dejarlo fuera | Menos que mantener | Si algún día usas `hypridle`, faltaría |

## Comportamiento

**Luz nocturna**
- Un clic la enciende o la apaga. La calidez va de 2500 K (muy cálida) a 6000 K (casi normal); de inicio, 4000 K. Se ve al mover el control.
- El horario viene desactivado, con 19:00–07:00 propuesto. Las horas las eliges tú: calcular la puesta de sol exigiría saber dónde estás.
- Con horario, un cambio a mano dura hasta la siguiente hora marcada.
- Al reiniciar la shell o la sesión se recupera lo que corresponda. Si se cierra Dopamine, la pantalla vuelve a sus colores normales.
- Si falta `hyprsunset`, el interruptor sale desactivado e indica qué instalar.

**Apagar la pantalla**
- En Ajustes → Avanzado: «Nunca» (de fábrica), 5, 10, 15 o 30 minutos.
- Mover el ratón o pulsar una tecla la enciende. No bloquea la sesión ni suspende el equipo.
- No se apaga si una aplicación pide mantenerla encendida, como suelen hacer los reproductores de vídeo.

**Mantener despierto**
- Un clic lo activa y otro lo quita. Se desactiva solo al cerrar sesión, para que no quede olvidado.
- Impide el apagado automático de la pantalla y también lo que haría `hypridle`, si algún día lo usas. No impide suspender a mano.
- Con el apagado en «Nunca», el interruptor lo dice: «La pantalla no se apaga sola».

**Además:** las dos funciones son acciones del lanzador y órdenes `ipc`, para asignarles un atajo si quieres. No propongo ninguno.

## Fuera de alcance

- Suspender o bloquear por inactividad. El bloqueo tiene su propia fase.
- Atenuar la pantalla: tu monitor no expone su brillo al sistema.
- Calcular la puesta de sol o usar tu ubicación.
- Temporizadores para «mantener despierto».

## Qué sería un fracaso

- Que la pantalla se quede apagada y no vuelva.
- Que quede teñida sin forma visible de quitarlo.
- Que se apague en mitad de un vídeo.
- Que las capturas salgan con otro color.

## Cambios fuera del proyecto

1. **Instalar `hyprsunset`.** Pide tu contraseña de administrador, así que lo ejecutas tú: `sudo pacman -S hyprsunset`.
2. **Una red de seguridad en `~/.config/hypr/hyprland.lua`:** que Hyprland encienda la pantalla con cualquier tecla aunque Dopamine haya fallado (`key_press_enables_dpms`, hoy desactivado).

Aprobar este diseño incluye el punto 2. No hay más cambios.

## Verificación

- Encender, apagar, mover la calidez y cruzar el inicio y el fin del horario, incluido uno que pasa por medianoche.
- Cambio a mano dentro y fuera del horario; reinicio de la shell y cierre inesperado de `hyprsunset`.
- Captura con la luz activa: los colores deben ser los normales.
- Apagado y encendido con tiempos cortos en un Hyprland aislado. En tu pantalla real, una sola prueba y avisándote antes.
- Que un vídeo y «mantener despierto» lo impidan, y que al quitarlos vuelva a contar.
- Cerrar la shell con la pantalla apagada: una tecla debe encenderla.
- Centro de control con dos interruptores más: que quepa con `fontScale` a 1,5, en varios temas, con `radius` a 0 y solo con teclado.
- Consumo en reposo igual que ahora, y log sin errores ni avisos nuevos.

**Comprobado en la RTX 3060:** el filtro llega a la salida de vídeo, no tiñe las capturas y se quita al cerrar `hyprsunset`, también a la fuerza.

**Sin comprobar aún:**
- El apagado en el monitor real; solo se ha probado en un Hyprland aislado.
- La luz nocturna con una ventana a pantalla completa.
- Que tu navegador pida mantener la pantalla encendida. `mpv` sí lo hace.

## A criterio de quien lo implemente

Iconos, saltos de los controles, si el cambio de color por horario es gradual y estructura interna.
