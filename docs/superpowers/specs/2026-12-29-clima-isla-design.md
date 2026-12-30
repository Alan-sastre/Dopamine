# Clima en la isla

Estado: aprobado e implementado el 29 de diciembre de 2026.

Quinta función de la fase 3 del [rediseño expresivo](2026-12-29-dopamine-expresivo-design.md).

## Qué es y por qué

Saber de un vistazo si hace falta paraguas o abrigo, sin abrir el navegador ni el móvil.

Es la primera función que necesita decir dónde estás a un servicio de internet. Por eso viene **desactivada**, y la ciudad la escribes tú.

## Cómo se vería

Una fila más en el inicio de la isla:

```text
│  󰖕  24° · Parcialmente nublado        27° / 16°  › │
│  󰂚  Sin notificaciones                           › │
```

Al pulsarla, su panel:

```text
┌──────────────────────────────────────────┐
│ ←  Clima                               ✕ │
│                                          │
│  󰖕  24°   Parcialmente nublado           │
│           Madrid · sensación de 25°      │
│                                          │
│  Lluvia 20 %   Viento 8 km/h   Hum. 61 % │
│                                          │
│  19 h   20 h   21 h   22 h   23 h   0 h  │
│   󰖕      󰖔      󰖔      󰖗      󰖗      󰖔   │
│  23°    21°    20°    19°    18°    18°  │
│                                          │
│  Mañana      󰖗  70 %          22° / 15°  │
│  Jueves      󰖙   5 %          26° / 14°  │
│  Viernes     󰖕  10 %          25° / 15°  │
│                                          │
│  Open-Meteo · hace 12 min             󰑐  │
└──────────────────────────────────────────┘
```

## Formas de hacerlo

**De dónde salen los datos**

| Opción | A favor | En contra |
|---|---|---|
| A. Open-Meteo (**recomendada**) | Sin cuenta ni clave; busca ciudades en español; datos por horas y días | Gratis solo para uso no comercial; hay que citarlo |
| B. wttr.in | Muy sencillo | Si no se le da una ciudad, la deduce de tu conexión; no he comprobado su fiabilidad |
| C. OpenWeather u otro con cuenta | Muy conocido | Tendrías que registrarte y guardar una clave en el equipo |

**Cómo se sabe dónde estás**

| Opción | A favor | En contra |
|---|---|---|
| A. Escribes tu ciudad (**recomendada**) | Tú decides qué se envía | Hay que cambiarla si viajas |
| B. Deducirla de tu conexión | Automática | Implica a otro servicio más y a menudo falla de ciudad, sobre todo con VPN |

## Comportamiento

**Activarlo**
- En Ajustes → Isla, sección «Clima»: un interruptor, tu ciudad y las unidades (°C o °F).
- Al escribir la ciudad y pulsar Enter salen las coincidencias con su región y país, porque hay nombres repetidos: hay un Madrid en España y otro en Colombia. No se busca mientras escribes.
- Hasta que eliges una ciudad no se piden datos.

**Cuándo se consulta**
- Al abrir la isla, si los datos tienen más de 30 minutos. También con el botón de actualizar.
- Además hay un módulo «Clima» para la barra, con icono y temperatura. No se añade solo. Si lo pones, se consulta cada 30 minutos.

**Si algo falla**
- Sin conexión, se mantiene lo último con su hora: «hace 2 h». Pasadas 6 horas deja de mostrarse como actual y pone «Sin datos recientes».
- La isla se abre igual de rápido: nunca espera a la respuesta.

**Además:** «Clima» es también una acción del lanzador, cuando está activado.

## Privacidad

**Qué se envía a Open-Meteo**
- Al buscar, el nombre de la ciudad que escribes.
- Después, sus coordenadas redondeadas a unos 11 km.
- Como en cualquier conexión, tu dirección IP.

No se envía tu usuario ni ningún identificador.

**Qué dicen ellos:** sus condiciones indican que guardan registros que pueden incluir coordenadas, que no los comparten y que los borran a los 90 días.

**En tu equipo** se guardan la ciudad elegida y el último resultado. Al desactivarlo se borra el resultado y no se hace ninguna consulta más.

## Fuera de alcance

- Avisos de tormenta o notificaciones de lluvia.
- Varias ciudades, mapas o radar.
- Detectar tu ubicación.
- Usarlo para el horario de la luz nocturna.

## Qué sería un fracaso

- Que se conecte sin que lo hayas activado.
- Que muestre un dato viejo como si fuera de ahora.
- Que la isla tarde más en abrirse.

## Cambios fuera del proyecto

Ninguno. Tampoco hay que instalar nada: se usa Python, que ya usan otros servicios de Dopamine.

En el Readme, el clima figura como «no previsto para v1». Si apruebas el diseño, lo quito de esa lista.

## Verificación

- Desactivado o sin ciudad: ninguna conexión, comprobado en los procesos y no solo en el código.
- Respuestas de prueba guardadas: todos los tipos de tiempo, de día y de noche, temperaturas bajo cero, datos incompletos y texto que no es lo esperado.
- Sin red, respuesta lenta, error del servicio y límite de consultas superado.
- Ciudades con tildes, repetidas e inexistentes.
- Cambio de ciudad con una consulta en marcha: no debe ganar la vieja.
- °C y °F, horas en 12 y 24 h, y una ciudad con otra zona horaria.
- Varios temas, `radius` a 0, `fontScale` a 1,5, sin animaciones; solo con teclado y solo con ratón.
- Consumo en reposo igual que ahora, y log sin errores ni avisos nuevos.
- Las pruebas usarán ciudades inventadas o grandes, nunca la tuya.

**Comprobado:** Open-Meteo respondió bien a dos consultas de prueba con Madrid, sin clave, en unos 0,7 s y con menos de 2 KB cada una.

**Sin comprobar aún:** qué tal acierta en tu zona. Lo verás tú al elegir tu ciudad.

## A criterio de quien lo implemente

Iconos de cada tipo de tiempo, medidas del panel, cómo se agrupan los códigos del servicio y estructura interna.
