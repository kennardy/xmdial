<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/screenshots/banner-dark.webp">
  <img src="docs/screenshots/banner-light.webp" width="100%" alt="XMDial — control de los Sony WH-1000XM6 en Mac">
</picture>

<div align="center">

**[Descargar para Mac](https://kennardy.github.io/xmdial/es/#install)** · [Sitio web](https://kennardy.github.io/xmdial/es/) · [Guías](https://kennardy.github.io/xmdial/es/#guides)

[English](README.md)&nbsp; [Deutsch](README.de.md)&nbsp; **Español**&nbsp; [Français](README.fr.md)&nbsp; [Italiano](README.it.md)&nbsp; [Português (Brasil)](README.pt-BR.md)&nbsp; [हिन्दी](README.hi.md)&nbsp; [日本語](README.ja.md)&nbsp; [한국어](README.ko.md)&nbsp; [Русский](README.ru.md)&nbsp; [简体中文](README.zh-Hans.md)&nbsp; [繁體中文](README.zh-Hant.md)

</div>

# XMDial — control de los Sony WH-1000XM6 en Mac

**Configura tus auriculares sin usar el móvil.** XMDial es una aplicación gratuita para la barra de menús de macOS. Activa la cancelación de ruido, regula el sonido ambiente, ajusta el ecualizador de diez bandas y elige qué dispositivo reproduce el audio con Multipoint.

**¿Puedes cambiar el volumen, pero al tocar dos veces el auricular derecho la música no se pausa?** XMDial puede recuperar las órdenes de reproducción, pausa y cambio de pista que el Mac ha pasado por alto. También ayuda a pausar la música al quitarte los auriculares sin tener que volver a conectar el Bluetooth. [Comprobar la pausa y el cambio de pista](https://kennardy.github.io/xmdial/es/touch-controls/)

<p align="center">
  <img src="docs/screenshots/es-home.png" width="328" alt="Ajustes de sonido en la barra de menús del Mac">
  <picture>
    <source media="(prefers-reduced-motion: reduce)" srcset="site/assets/screens/es-gestures.webp">
    <img src="docs/screenshots/es-gesture.gif" width="328" alt="XMDial comprueba el doble toque, envía la orden de reproducir o pausar y procesa el deslizamiento para pasar a la pista siguiente.">
  </picture>
</p>

*Los paneles muestran datos de ejemplo. En el historial de gestos se ve un doble toque seguido de un deslizamiento hacia delante.*

<details>
<summary>Ver el ecualizador, el historial de escucha, las fuentes Multipoint y el temporizador de apagado</summary>

<p align="center">
  <img src="site/assets/screens/es-eq.webp" width="328" alt="XMDial · Ecualizador">
  <img src="site/assets/screens/es-stats.webp" width="328" alt="XMDial · Batería">
</p>
<p align="center">
  <img src="site/assets/screens/es-sources.webp" width="328" alt="XMDial · Fuentes">
  <img src="site/assets/screens/es-power.webp" width="328" alt="XMDial · Energía">
</p>

</details>

<details>
<summary>¿Cómo uso el seguimiento de cabeza con mi reproductor?</summary>

Desde macOS 14.2 puedes seguir usando tu reproductor habitual. Activa el audio espacial para todo el Mac o solo para algunas apps. Elige los XM6 como salida estéreo y abre Audio espacial. Selecciona las apps y después Seguimiento de cabeza. Mira al frente y pulsa Volver a centrar. El modo Fijo funciona sin sensor. Desactiva el audio espacial para volver al sonido normal.

Arrastra Anchura de la escena a la derecha para separar L y R. El gráfico muestra el ángulo medido de la cabeza. XMDial anticipa los giros uniformes para reducir el retardo de Bluetooth. Los movimientos bruscos aún pueden causar desfase.

El modo Fijo amplía la imagen estéreo sin desplazar las voces centradas. El sonido mono no cambia. El seguimiento ahora empieza cuando la señal es estable y conserva la calibración durante los cortes breves. Por encima del 50 %, se percibe una mayor separación entre los instrumentos.

En «Calibración de audio» puedes medir la latencia, ajustarla a mano o elegir «Usar valor de macOS» para borrar el valor guardado. La calibración ayuda a anticipar los giros de cabeza. La latencia Bluetooth no cambia.

Incluye avisos y llamadas que se oyen en los XM6. Se procesan todos los sonidos de las apps seleccionadas.

<p align="center">
  <img src="site/assets/screens/es-spatial.webp" width="328" alt="XMDial · Audio espacial">
</p>

</details>

Si XMDial te resulta útil, puedes darle una estrella en [GitHub](https://github.com/kennardy/xmdial).

## Qué comprobar antes de instalar la app

1. Ponte los auriculares, selecciona WH-1000XM6 como salida estéreo y reproduce una canción en el Mac. Si usas Multipoint, comprueba qué dispositivo está enviando el audio.
2. Prueba la tecla de reproducción y pausa del Mac. Si tampoco funciona, comprueba qué reproductor controla macOS.
3. Si no oyes ningún pitido, revisa el [panel táctil](https://helpguide.sony.net/mdr/2984/v1/en/contents/TP1001856848.html) en Sony | Sound Connect. Para la pausa automática, activa la opción de pausa al quitarte los auriculares y comprueba el [sensor de uso](https://helpguide.sony.net/mdr/2984/v1/en/contents/TP1001861255.html).

XMDial detecta los gestos por un canal independiente de Sony. Si parece que el Mac ha dejado de recibir las órdenes Bluetooth del perfil AVRCP, espera un instante antes de enviarlas para evitar duplicados. Durante las llamadas se suspende el control. Los cortes de audio requieren un diagnóstico aparte.

Abre **Gestos** y toca dos veces el auricular. **Vía macOS** indica que se ha detectado una orden del sistema. **XMDial** indica que la ha enviado la app. Si ves **Sin enviar comando**, es posible que no se haya podido determinar el estado del reproductor.

## Instalación en un Mac con chip de Apple y macOS 14 o posterior

<details>
<summary>Novedades de 1.1.0</summary>

- Desde macOS 14.2 puedes seguir usando tu reproductor habitual. Activa el audio espacial para todo el Mac o solo para algunas apps.
- Elige los XM6 como salida estéreo y abre Audio espacial. Selecciona las apps y después Seguimiento de cabeza. Mira al frente y pulsa Volver a centrar. El modo Fijo funciona sin sensor. Desactiva el audio espacial para volver al sonido normal.
- Arrastra Anchura de la escena a la derecha para separar L y R. El gráfico muestra el ángulo medido de la cabeza. XMDial anticipa los giros uniformes para reducir el retardo de Bluetooth. Los movimientos bruscos aún pueden causar desfase.
- El modo Fijo amplía la imagen estéreo sin desplazar las voces centradas. El sonido mono no cambia. El seguimiento ahora empieza cuando la señal es estable y conserva la calibración durante los cortes breves. Por encima del 50 %, se percibe una mayor separación entre los instrumentos.
- En «Calibración de audio» puedes medir la latencia, ajustarla a mano o elegir «Usar valor de macOS» para borrar el valor guardado. La calibración ayuda a anticipar los giros de cabeza. La latencia Bluetooth no cambia.

</details>

1. Descarga `XMDial-1.1.0-macOS-arm64.zip` y su archivo `.sha256` desde [Releases](https://github.com/kennardy/xmdial/releases). Comprueba la suma en la carpeta de descarga. Si falla, detén la instalación.

   ```sh
   shasum -a 256 -c XMDial-1.1.0-macOS-arm64.zip.sha256
   ```

2. Cierra la versión anterior, descomprime el ZIP y mueve la app a Aplicaciones. La firma es ad hoc y la app no está certificada por Apple. Consulta la [guía de Apple](https://support.apple.com/en-us/102445). No ignores avisos de software malicioso o archivos dañados.
3. Permite el acceso a Bluetooth y pulsa el icono de los auriculares en la barra de menús. Conserva el nombre Bluetooth de fábrica. Solo los WH-1000XM6 admiten el control desde XMDial. Para otros modelos detectados se ofrece un diagnóstico pasivo.

## Qué puedes ajustar

- Cambia entre cancelación de ruido y sonido ambiente, destaca las voces o elige el modo estándar, BGM o cine. Controla Speak-to-Chat, DSEE Extreme y la fuente de audio de Multipoint.
- Ajusta los graves y las diez bandas del ecualizador. Al guardar, se sobrescribe el perfil personalizado seleccionado en los auriculares.
- Puedes programar el apagado entre 1 y 1440 minutos después de quitarte los auriculares. Un intervalo personalizado requiere que el Mac siga activo y XMDial conectado. Los 15 minutos de Sony funcionan sin el Mac. El botón ∞ desactiva el apagado automático en los propios auriculares.

## Guías

- [Alternativas a Sony Sound Connect para Mac](https://kennardy.github.io/xmdial/es/sony-sound-connect-mac/)
- [Ajustar el ecualizador y los graves](https://kennardy.github.io/xmdial/es/equalizer/)
- [Cancelación de ruido y sonido ambiente](https://kennardy.github.io/xmdial/es/noise-cancelling/)
- [Cambiar el tiempo de apagado automático](https://kennardy.github.io/xmdial/es/auto-power-off/)
- [Cambiar entre Mac y iPhone con Multipoint](https://kennardy.github.io/xmdial/es/multipoint/)

<a name="privacy"></a>

## Permisos y privacidad

**Audio espacial** — Requiere acceso al audio del sistema. El sonido y los datos de movimiento solo permanecen en la memoria del Mac. El micrófono integrado solo se usa durante unos cuatro segundos cuando inicias una medición automática. XMDial no guarda ni envía audio y nunca usa la cámara. Al iniciar, el procesamiento está desactivado. La lista de apps y la selección se mantienen en memoria hasta salir. Si eliges un navegador, se incluyen sus pestañas. Algunos contenidos protegidos y procesos de audio independientes pueden no estar disponibles. Tras la calibración, el retardo de salida se guarda en este Mac para cada par de auriculares y frecuencia de muestreo.

La estimación de batería se adapta al consumo. XMDial cuenta el tiempo de escucha en este Mac mientras llevas los auriculares puestos. Guarda 30 días de sesiones en local, sin títulos de canciones. Lee eventos filtrados de Bluetooth y usa la API privada MediaRemote. Revisa el informe en **Ajustes → Diagnóstico** antes de compartirlo. La búsqueda de actualizaciones en GitHub es manual.

Para evitar órdenes duplicadas, XMDial lee los eventos de Bluetooth de las últimas seis horas y los nuevos a medida que se producen. No guarda el audio ni envía telemetría o informes de diagnóstico. Al buscar actualizaciones, GitHub puede ver tu dirección IP. Las actualizaciones no se descargan ni se instalan automáticamente.

## Ayuda a mejorar XMDial

¿Tienes otro modelo de auriculares Sony? Indica el modelo, la versión del firmware y las funciones que puedes probar. No hace falta saber programar.

Aceptamos pull requests para añadir compatibilidad con otros modelos, corregir errores y mejorar la interfaz, las traducciones o la documentación.

Para incorporar tus cambios necesitamos tu consentimiento para su uso comercial sin participación en los ingresos. [CLA 1.0 (EN)](CLA.md)

[Proponer un modelo](https://github.com/kennardy/xmdial/issues/new?template=device_support.yml) · [Añadir un perfil de dispositivo (RU)](docs/adding-device-support.md) · [Cómo colaborar (EN)](.github/CONTRIBUTING.md)

## Compilación con Xcode Command Line Tools, Swift 6.1 o posterior y Python 3

```sh
scripts/test.sh
scripts/build.sh
scripts/package.sh v1.1.0
```

Proyecto independiente de Sony, gratuito para uso personal y profesional. La

## Licencia y condiciones de colaboración

[XMDial Community License 1.1 (EN)](LICENSE) · [CLA 1.0 (EN)](CLA.md) · [xmdial@icloud.com](mailto:xmdial@icloud.com)

Esta versión es gratuita para uso personal y profesional. Puedes distribuir versiones modificadas sin cobrar, con el código fuente completo, los créditos y las mismas condiciones. La venta, el acceso de pago, la integración en otros productos y las versiones de código cerrado requieren autorización expresa por escrito.

Con el CLA conservas tus derechos de autor y permites al creador de XMDial usar tu trabajo en versiones de código cerrado, funciones de pago y suscripciones. El acuerdo no prevé regalías ni participación en los ingresos.

Este es un resumen. Prevalecen los textos íntegros en inglés.

[GitHub Issues](https://github.com/kennardy/xmdial/issues) · [SECURITY](SECURITY.md) · [CHANGELOG](CHANGELOG.md)
