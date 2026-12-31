# Dock

Estado: aprobado e implementado el 30 de diciembre de 2026.

## Cómo se comporta

- Barra flotante centrada en un borde de la pantalla, una por monitor, con los colores de Dopamine.
- Fijadas a la izquierda, abiertas sin fijar en el centro y un botón que abre el lanzador a la derecha.
- Un punto por ventana, hasta cuatro; alargado y con el acento en la aplicación que se usa.
- **Clic:** abre la aplicación, va a su última ventana o pasa a la siguiente.
- **Clic derecho:** «Nueva ventana» o «Abrir», «Fijar en el dock» o «Quitar del dock», y «Cerrar».
- **Arrastrar** una fijada cambia su orden.
- Los iconos crecen bajo el puntero y muestran el nombre. Si no caben todos, se encogen.
- No sale con una ventana a pantalla completa.

## Cuándo se ve

| Opción | A favor | En contra |
| --- | --- | --- |
| **Siempre visible** (elegida de fábrica) | Nada escondido que recordar | Las ventanas pierden unos 74 px de alto |
| Se esconde solo | Más sitio para las ventanas | Hay que llevar el puntero al borde de abajo |

## Qué se puede cambiar

En Ajustes → Dock; con esa página abierta, el dock se queda a la vista.

- **Posición:** abajo, izquierda o derecha, y si se esconde.
- **Aplicaciones fijadas:** añadir por nombre, ordenar y quitar.
- **Iconos:** tamaño, aumento y separación.
- **Fondo:** opacidad, borde, esquinas, margen interior y distancia a la pantalla.
- **Contenido:** abiertas sin fijar, botón del lanzador (principio, final u oculto), separadores, marca de abierta (puntos, línea o ninguna) y nombre.
- **Restablecer** el aspecto sin perder las fijadas.

Los colores salen del tema o del fondo, como en el resto de Dopamine.

## Decisiones

- Las posiciones se calculan sobre el tamaño en reposo y el punto bajo el puntero queda fijo: al crecer, el icono señalado no cambia.
- Las ventanas se activan por Wayland. Con la orden de foco de Hyprland, el dock podía perder el clic siguiente.
- Una fijada que ya no está instalada no se enseña, pero conserva su sitio en los ajustes.

## Fuera

Minimizar al dock (Hyprland no minimiza), papelera y globos con el número de avisos.
