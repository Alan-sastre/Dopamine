# Lanzador ampliado

Estado: aprobado e implementado el 29 de diciembre de 2026.

Tercera función de la fase 3 del [rediseño expresivo](2026-12-29-dopamine-expresivo-design.md).

## Qué es y por qué

Que desde el mismo buscador de `SUPER + A` se pueda encontrar también un archivo, algo que copiaste antes o un emoji.

Hoy el lanzador busca aplicaciones, ejecuta acciones de Dopamine y calcula. El portapapeles solo tiene un panel aparte, sin búsqueda y con las 6 últimas entradas de las 40 que se guardan. Para archivos y emojis no hay nada.

## Cómo se vería

```text
┌────────────────────────────────────────────────┐
│  󰍉  Buscar archivos…                           │
│ ( Todo ) (▓Archivos▓) ( Portapapeles ) ( Emojis )
├────────────────────────────────────────────────┤
│ ▓ factura-luz.pdf      Documentos/Casa   ayer ▓│
│   facturas             Documentos              │
│   factura-movil.png    Descargas        12 nov │
├────────────────────────────────────────────────┤
│  3 archivos · ↵ abrir · ctrl ↵ carpeta · ⇥ sección
└────────────────────────────────────────────────┘
```

En «Emojis», los resultados son una cuadrícula que se recorre con las cuatro flechas.

## Formas de hacerlo

| Opción | A favor | En contra |
|---|---|---|
| A. Secciones bajo el buscador (**recomendada**) | «Todo» se queda como ahora; se ve qué se puede buscar; el portapapeles no aparece sin pedirlo | Un paso más para llegar a un archivo |
| B. Todo mezclado en una sola lista | Escribir y ya | Los archivos estorbarían a las aplicaciones, y textos copiados saldrían en pantalla al buscar otra cosa |
| C. Solo prefijos, como `:` para emojis | Muy rápido si te los sabes | Nadie los descubre solo |

La A incluye los prefijos como atajo, sin depender de ellos.

## Comportamiento

**Secciones**
- Tab y Mayús + Tab, o un clic, cambian de sección. El texto escrito se conserva.
- Prefijos con el buscador vacío: `/` archivos, `:` emojis y `;` portapapeles. El prefijo desaparece y se activa la sección. Retroceso con el buscador vacío vuelve a «Todo».
- Siempre se abre en «Todo».

**Todo:** igual que hoy, en orden y velocidad. Si no hay ningún resultado, ofrece «Buscar en archivos» con lo que has escrito.

**Archivos**
- Busca por nombre de archivo o carpeta en tu carpeta personal, desde 2 letras, sin distinguir mayúsculas ni tildes.
- Deja fuera lo oculto, lo que ignora Git y carpetas como `node_modules`.
- Primero los nombres que empiezan por lo escrito y, entre ellos, los modificados hace menos.
- Enter abre con tu aplicación habitual. Ctrl + Enter abre la carpeta que lo contiene.

**Portapapeles**
- Las 40 entradas guardadas, de la más reciente a la más antigua. Enter copia la elegida.
- Busca en lo que se ve de cada entrada: su primera línea, hasta 90 caracteres.
- El panel actual y el comando «Portapapeles» siguen igual. Para borrar entradas, se usa ese panel.

**Emojis**
- Por nombre en español o en inglés: «risa», «corazón», «thumbs up».
- Sin texto, primero los que has usado hace poco.
- Enter lo copia y un aviso lo confirma. No lo escribe directamente en la otra ventana: eso requeriría instalar `wtype`.

**Calculadora:** ya existe. Se corrige un fallo: con coma decimal, como `1,5*2`, hoy no da resultado. Aceptará coma y punto, y responderá con el que hayas usado.

**Atajos:** `SUPER + .`, que está libre, abre directamente los emojis. `SUPER + A` y `SUPER + Tab` no cambian, y la vista de escritorios no lleva secciones.

No hay ajustes nuevos.

## Comprobado en este equipo

- **Archivos:** `fd`, ya instalado, recorre tu carpeta personal en unos 50 ms, sin índice ni nada en segundo plano.
- **Emojis:** GTK 4, ya instalado, trae 1918 emojis con nombres y palabras clave en español e inglés. Se leen en unos 40 ms. Se usan los del sistema, sin copiarlos al proyecto.

No hace falta instalar nada. Si en otro equipo falta `fd` o esos datos, su sección no aparece.

## Privacidad

- El contenido del portapapeles solo se ve en su sección, nunca en «Todo».
- No se guarda qué buscas ni qué archivos abres. Solo se guardan los últimos 24 emojis usados, en tu equipo.
- Nada sale a internet.

## Fuera de alcance

- Buscar dentro del contenido de los archivos o fuera de tu carpeta personal.
- Mover, renombrar o borrar archivos.
- Imágenes en el portapapeles.
- Conversión de unidades o monedas, y búsqueda web.
- Elegir tono de piel con un menú: las variantes salen como resultados.

## Qué sería un fracaso

- Que abrir una aplicación con `SUPER + A` cueste más pasos o vaya más lento.
- Que aparezca algo copiado sin pedirlo.
- Que escribir vaya a tirones mientras se buscan archivos.

## Cambios fuera del proyecto

El atajo `SUPER + .` en `~/.config/hypr/hyprland.lua`. Solo si apruebas este diseño.

## Verificación

- «Todo» da los mismos resultados y en el mismo orden que antes, con una lista de búsquedas comparada antes y después.
- Archivos con carpeta de prueba propia: tildes, espacios, comillas, emojis y nombres que empiezan por guion; ninguno, uno y miles de resultados; escribir rápido sin que gane una búsqueda vieja.
- Portapapeles y emojis con un historial de prueba, no con el tuyo.
- Calculadora con coma, punto, paréntesis, porcentajes y texto que no es una cuenta.
- Todo manejable solo con teclado, y también solo con ratón.
- Varios temas, `radius` a 0, `fontScale` a 1,5 y sin animaciones; tamaño mínimo del lanzador.
- Consumo en reposo igual que ahora, y log sin errores ni avisos nuevos.

Sin comprobar aún: cuánto tarda la primera búsqueda de archivos justo después de encender el equipo, con el disco sin memoria caché.

## A criterio de quien lo implemente

Tamaño de la cuadrícula de emojis, cuántos resultados se cargan, iconos por tipo de archivo y estructura interna.
