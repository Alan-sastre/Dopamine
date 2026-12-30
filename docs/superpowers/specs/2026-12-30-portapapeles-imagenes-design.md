# Imágenes en el portapapeles

Estado: aprobado e implementado el 30 de diciembre de 2026.

## Qué es y por qué

El historial solo guardaba texto: las capturas y las imágenes copiadas del navegador se perdían con la copia siguiente. Ahora aparecen junto a los textos y se pueden volver a copiar.

## Cómo se comporta

- Se ven con miniatura, medidas, formato y tamaño en el panel de la barra y en la sección «Portapapeles» del lanzador.
- Al elegir una se copia el archivo original, sin perder calidad.
- Si una copia trae texto e imagen, como en una hoja de cálculo, se guarda el texto.
- Formatos: PNG, JPEG, WebP y GIF, reconocidos por su contenido.

## Límites y privacidad

- 15 imágenes de hasta 10 MB dentro de las 40 entradas del historial. Las mayores no se guardan.
- Quedan sin cifrar en `$XDG_STATE_HOME/dopamine/clipboard`, accesibles solo para el usuario. Se ignora lo que los gestores de contraseñas marcan como secreto.

## Formas de hacerlo

| Opción | A favor | En contra |
| --- | --- | --- |
| **Guardar la original y reducirla al mostrarla** (elegida) | Sencillo, sin dependencias nuevas | Ocupa algo más de disco |
| Guardar además una miniatura | Abre algo más rápido | Depende de ImageMagick y duplica archivos |
| Guardarlas solo en memoria | No deja nada en el disco | Se pierden al reiniciar |
