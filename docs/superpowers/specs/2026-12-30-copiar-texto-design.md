# Copiar texto de la pantalla

Estado: aprobado e implementado el 30 de diciembre de 2026.

Tercer modo del panel de [capturas](2026-12-29-capturas-design.md) y [grabación](2026-12-30-grabar-pantalla-design.md).

## Cómo se comporta

- **Texto** en el panel, o `Super+Mayús+T`. Se marca zona, ventana o pantalla y el texto queda copiado; un aviso muestra el principio.
- Conserva los saltos de línea y, con letra de ancho fijo, la sangría del código.
- Si no hay texto, lo dice y no toca lo copiado antes.
- Español e inglés a la vez.

## Privacidad

Se lee en el equipo. La imagen pasa por la carpeta temporal de la sesión, en memoria, y se borra al leerla. El texto entra en el historial del portapapeles, como cualquier otro.

## Medidas

Con textos de prueba de 12 a 18 px, en fondo claro y oscuro, acierta entre el 98 y el 100 % de los caracteres y tarda alrededor de medio segundo. Ampliar la imagen antes apenas mejoraba, así que se lee tal cual.

## Formas de hacerlo

| Opción | A favor | En contra |
| --- | --- | --- |
| **`tesseract`** (elegida) | Rápido, sin internet y en los repositorios | Le cuestan los fondos complicados |
| Una IA de reconocimiento local | Acierta más en imágenes difíciles | Ocupa mucho más y es más lenta |
| Un servicio de internet | Muy preciso | Enviaría lo que hay en la pantalla |
