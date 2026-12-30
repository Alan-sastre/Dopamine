# Grabar la pantalla

Estado: aprobado e implementado el 30 de diciembre de 2026.

Amplía el selector de las [capturas](2026-12-29-capturas-design.md).

## Cómo se comporta

- Un solo panel dice qué hacer y tiene **Foto** y **Vídeo**, y **Zona**, **Ventana** y **Pantalla**. La foto se guarda al elegir; el vídeo espera a que se pulse **Grabar**. `Super+P` lo abre en Foto; `Super+Mayús+P`, en Vídeo, y si ya se graba, para y guarda.
- De una ventana se graba la zona que ocupa al empezar: el vídeo no la sigue.
- La barra muestra, solo mientras se graba, el tiempo, la pausa, el botón de parar y un aviso si entra el micrófono.
- Sonido del equipo activado y micrófono desactivado de fábrica; se recuerda lo último elegido.
- MP4 a 60 fps en `Vídeos/Grabaciones`. Al acabar aparece la tarjeta de las capturas.

## Decisiones

- `scripts/record.py` vigila la grabación en un proceso aparte, así que recargar la shell no la corta. Si ese proceso muere, el grabador para y guarda: nunca queda grabando sin indicador.
- Con menos de 1 GB libre, para y guarda lo grabado.

## Formas de hacerlo

| Opción | A favor | En contra |
| --- | --- | --- |
| **`gpu-screen-recorder`** (elegida) | Usa la gráfica, tiene pausa y mezcla equipo y micrófono | Su ayudante para leer la pantalla tiene permisos elevados |
| `wf-recorder` | Más pequeño y sin permisos especiales | Mezclar micrófono y equipo es más complicado |
| OBS | Muy completo | Pesado para grabar algo rápido |
