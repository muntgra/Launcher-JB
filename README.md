<p align="center">
  <img src="docs/banner.png" alt="Launcher JB — la pantalla de inicio del celular, hecha a medida" width="100%">
</p>

<h3 align="center">La pantalla de inicio de mi celular: todas las apps JB juntas, con estilos que cambian todo.</h3>

<p align="center">
  <img alt="Estado: concepto" src="https://img.shields.io/badge/estado-concepto%20·%20en%20diseño-F59E0B?style=for-the-badge">
  &nbsp;
  <img alt="Android" src="https://img.shields.io/badge/Celular%20·%20Android-pr%C3%B3ximamente-3F3F46?style=for-the-badge&logo=android&logoColor=white">
</p>

<p align="center">
  <img alt="Cualquier Android" src="https://img.shields.io/badge/plataforma-Android%20(cualquier%20marca)-52525B?style=flat-square">
  <img alt="Estilos" src="https://img.shields.io/badge/estilos-Circuito%20·%20Arcano%20·%20R%C3%BAnico-7C3AED?style=flat-square">
  <img alt="Tema" src="https://img.shields.io/badge/tema-claro%20·%20oscuro%20·%20autom%C3%A1tico-2563EB?style=flat-square">
  <img alt="Sin root" src="https://img.shields.io/badge/sin%20root-Android%20intacto-52525B?style=flat-square">
</p>

> **Esta página muestra el concepto.** La app todavía no existe: las imágenes son maquetas de cómo
> se va a ver y funcionar, y pueden cambiar mientras se diseña. Usan datos inventados. Todas las
> decisiones, ideas y pendientes están en **[CONCEPTO.md](CONCEPTO.md)**.

**En esta página:** [Qué es](#qué-es) · [Tres pantallas](#tres-pantallas-un-deslizamiento) ·
[Estilos](#estilos-circuito-arcano-y-rúnico) · [Fondos animados](#fondos-animados) ·
[Wallpaper Engine](#wallpaper-engine-y-otros-fondos-animados) · [Claro y oscuro](#claro-oscuro-y-automático) ·
[Íconos y reloj](#íconos-y-reloj-a-juego) · [Todas las apps](#todas-las-apps-y-buscar-en-todo) ·
[Modo Obra](#modo-obra) · [Bloqueo](#la-pantalla-de-bloqueo) · [Cualquier Android](#cualquier-android) ·
[Lo que hay que saber](#lo-que-hay-que-saber) · [Plan](#cómo-se-va-a-hacer)

---

## Qué es

**Launcher JB** es una **pantalla de inicio** (un *launcher*) para Android. No es un sistema
operativo: es una app que Android usa como «Inicio», y cambia **todo lo que ves al desbloquear
el celular**. El fondo, el reloj, los íconos, la distribución, los paneles y hasta las
tipografías quedan con la estética que elijas, y debajo sigue el Android de siempre, con sus
actualizaciones, su seguridad y tus apps.

Nació de algo simple. Al instalar Serie JB, Música JB y Reseñas JB, cada una queda suelta en la
pantalla de inicio del celular, mezclada con todo lo demás. Launcher JB las junta en una
**colección** con su propio lugar, y arma alrededor una pantalla de inicio pensada para el día a
día: el reloj grande, el calendario a un deslizamiento, lo último que hiciste siempre a mano, y
un **estilo visual completo**, que puede ser cibernético, mágico o nórdico.

|  | App de la colección | Qué hace en el launcher |
|:---:|---|---|
| <img src="docs/maquetas/recursos/logo.png" width="48"> | **Serie JB** (Trabajo · Gastos · Presupuestos · Calendario) | Ícono principal más un acceso directo a cada sección. Su Calendario ocupa una pantalla entera y sus datos alimentan el Panel y la búsqueda. |
| <img src="docs/maquetas/recursos/musica.svg" width="48"> | **Música JB** | En el dock, y con el reproductor en el Panel (tema actual, pausa, siguiente). |
| <img src="docs/maquetas/recursos/resenas.png" width="48"> | **Reseñas JB** | En la colección, y su último borrador en «Lo último que tocaste». |
| <img src="docs/logo.png" width="48"> | **Las que vengan** | Cada app JB nueva ocupa un lugar libre en la colección («Próxima»). |

## Tres pantallas, un deslizamiento

<p align="center"><img src="docs/pantallas.png" alt="Panel JB, Inicio y Calendario" width="100%"></p>

### ⏺ Inicio, la del medio

Es la primera que ves siempre. Arriba de todo, **el reloj grande** con el día, la fecha completa y
dos datos chicos: **lo próximo de la agenda** y el clima. Debajo, mucho espacio para las apps:

- **Colección JB:** Serie JB y sus secciones, Música JB, Reseñas JB y los lugares libres para las
  apps futuras. El globito naranja de Serie JB muestra lo que está **«Para revisar»**.
- **Apps:** las que más usás de las demás, ordenadas a tu gusto.
- **Dock fijo abajo:** teléfono, mensajes, Serie JB, Música JB y cámara.

### ⏵ Calendario, a la derecha

Una **pantalla completa con el Calendario JB**, no un widget chiquito. Como el launcher es propio,
el calendario puede vivir ahí entero: el mes con los puntos de colores (trabajos, cumpleaños,
recordatorios y feriados), **hoy marcado** y la lista de **lo próximo**. Tocar un día o un evento
lo abre en Serie JB, y **«+ Evento»** agenda uno nuevo sin salir del inicio.

### ⏴ Panel JB, a la izquierda

En muchos celulares, deslizar hacia la izquierda abre noticias y publicidad. En Launcher JB ahí
está el **Panel JB**, con funciones de tus propias apps:

- **Accesos rápidos:** *Nueva jornada*, *Anotar gasto*, *Nuevo presupuesto* y *Nuevo evento*, que
  abren Serie JB directo en esa pantalla.
- **Ahora suena:** el reproductor de Música JB.
- **Hoy en la agenda:** lo que queda del día.
- **Lo último que tocaste:** la última jornada, presupuesto, gasto o reseña que editaste. Un toque
  y volvés justo ahí.
- **Para revisar:** cobros sin anotar en Gastos y lo cobrado en el mes, igual que la pantalla
  general de Serie JB.

## Estilos: Circuito, Arcano y Rúnico

<p align="center"><img src="docs/estilos.png" alt="El inicio en los tres estilos, en oscuro" width="100%"></p>
<p align="center"><img src="docs/estilos-claro.png" alt="El inicio en los tres estilos, en claro" width="100%"></p>

El **estilo** es la estética completa del launcher, y va **aparte del tema claro / oscuro**: cada
estilo tiene su versión clara y su versión oscura. Un estilo cambia a la vez:

- **el fondo animado**;
- **la paleta** (color de acento, tarjetas, bordes);
- **las tipografías** del reloj y de los títulos;
- **el marco de los íconos** de las apps que no son JB;
- **el tinte de los íconos JB**, que se adaptan al color del estilo;
- **el reloj** del inicio y del bloqueo.

| Estilo | Oscuro | Claro | Tipografía | Íconos |
|---|---|---|---|---|
| **Circuito** · cibernético | Negro azulado, trazas de circuito con pulsos de luz | Blanco frío con trazas azules | Inter fina | Vidrio oscuro / blanco |
| **Arcano** · círculos mágicos, grimorio | Violeta profundo, círculos de transmutación dorados que giran, polvo dorado | **Pergamino**, tinta sepia y renglones de grimorio | Cinzel y Cormorant (de libro antiguo) | Medallones redondos con filigrana dorada |
| **Rúnico** · nórdico | Noche polar con **aurora boreal**, montañas y nieve que cae | **Escarcha**: cielo pálido, montañas nevadas | Cinzel (letras talladas) y runas del futhark | Piedra con escarcha y brillo turquesa |

<table>
  <tr>
    <td width="50%"><img src="docs/arcano.png" alt="Estilo Arcano: panel, calendario y bloqueo" width="100%"></td>
    <td width="50%"><img src="docs/runico.png" alt="Estilo Rúnico: panel, calendario y bloqueo" width="100%"></td>
  </tr>
</table>

En **Arcano**, los círculos combinan anillos con palabras latinas (*ignis, aqua, terra, aer, lux,
umbra*), un heptagrama y un hexagrama que giran en sentidos opuestos, como un círculo de
transmutación de grimorio europeo. En **Rúnico**, un anillo con **las 24 runas del futhark
antiguo** asoma detrás de las montañas y se enciende runa por runa, como una ola de luz.

Los estilos se eligen en **Ajustes → Estilo**, y la idea es que se puedan sumar más con el tiempo
(ver ideas en [CONCEPTO.md](CONCEPTO.md#ideas-para-más-estilos)).

## Fondos animados

<table>
  <tr>
    <td width="33%" align="center"><img src="docs/fondo-circuito.gif" alt="Fondo animado Circuito" width="100%"><br><sub><b>Circuito</b> · pulsos de luz que recorren las trazas</sub></td>
    <td width="33%" align="center"><img src="docs/fondo-arcano.gif" alt="Fondo animado Arcano" width="100%"><br><sub><b>Arcano</b> · círculos que giran y polvo dorado que sube</sub></td>
    <td width="33%" align="center"><img src="docs/fondo-runico.gif" alt="Fondo animado Rúnico" width="100%"><br><sub><b>Rúnico</b> · aurora que ondula, nieve y runas que se encienden</sub></td>
  </tr>
</table>

Cada estilo trae su **fondo animado**, con versión clara y oscura: en automático cambia solo
según la hora. El movimiento es **suave** a propósito, para acompañar sin distraer, y se puede
regular (*Quieto · Suave · Vivo*). Para cuidar la batería, la animación **se pausa** cuando hay una
app abierta encima, con la pantalla apagada y con el ahorro de batería activado. También se
puede usar la versión **fija** del estilo, sin animación.

<sub>Los GIF de esta página son livianos y tienen pocos colores; en el celular el movimiento es fluido y sin cortes.</sub>

## Wallpaper Engine y otros fondos animados

<p align="center"><img src="docs/capas.png" alt="Cómo se apila la pantalla: fondo, launcher y sistema" width="100%"></p>

El launcher se dibuja **con fondo transparente**, así que debajo puede ir:

1. **El fondo animado del estilo** (Circuito, Arcano, Rúnico).
2. **El fondo fijo del estilo**, o **una foto tuya**, con un velo del tema para que se lea todo.
3. **El fondo del sistema:** cualquier *fondo animado* (live wallpaper) de Android. Ahí entra
   **Wallpaper Engine**: su app para Android **recibe por Wi-Fi los fondos de la versión de Steam
   de la PC** y los pone como fondo del celular. Launcher JB simplemente lo muestra detrás de todo,
   con los íconos y paneles del estilo elegido encima.

<p align="center"><img src="docs/estilo-y-fondo.png" alt="Elegir estilo y fondo; tema claro y oscuro" width="100%"></p>

## Claro, oscuro y automático

<p align="center"><img src="docs/claro-oscuro.png" alt="El inicio en tema claro y en tema oscuro" width="100%"></p>
<p align="center"><img src="docs/claro-oscuro-panel.png" alt="El Panel y el Calendario en tema claro" width="100%"></p>

Todo el launcher tiene **tres modos**: **Claro**, **Oscuro** y **Automático**. En automático cambia
solo según el horario que elijas (por ejemplo, claro de 07:00 a 20:00), o sigue al modo oscuro
programado de Android. Cambian juntos **el inicio, el Panel, el Calendario, el cajón de apps y los
fondos de inicio y de bloqueo**, sea cual sea el estilo.

## Íconos y reloj, a juego

<p align="center"><img src="docs/iconos-estilos.png" alt="Los íconos en cada estilo, en oscuro y en claro" width="100%"></p>

- **Íconos JB** con el tinte del estilo: azules en Circuito, violetas en Arcano, turquesa en Rúnico.
- **Íconos de las demás apps** con el **marco del estilo** y el dibujo en un solo color, para que
  toda la pantalla combine. Se puede apagar en *Tema → Íconos de otras apps*.

<p align="center"><img src="docs/relojes.png" alt="El reloj en cada estilo: digital, esfera de grimorio y anillo de runas" width="100%"></p>

El reloj grande también cambia: **digital** con línea de luz (Circuito), **esfera de grimorio** con
números romanos dentro de un círculo mágico (Arcano) o **anillo de runas** (Rúnico).

## Todas las apps y buscar en todo

<p align="center"><img src="docs/cajon.png" alt="El cajón de apps y los ajustes del tema" width="100%"></p>

- **Cajón de apps:** deslizando hacia arriba desde el inicio aparecen todas, en orden alfabético y
  con filtros (*JB*, *Trabajo*, *Comunicación*, *Dinero*, *Ocio*, *Herramientas*).
- **Buscar en todo:** una sola búsqueda encuentra **apps, contactos y lo que guardaste en Serie
  JB** (jornadas, presupuestos, eventos, cobros) y ofrece **acciones**: llamar, cómo llegar o hacer
  un presupuesto nuevo para ese cliente.

## Modo Obra

<p align="center"><img src="docs/ideas.png" alt="Buscar en todo y Modo Obra" width="100%"></p>

Una idea opcional para los días de trabajo. Por horario (o con un toque), el inicio pasa a
**Modo Obra** y muestra:

- **el trabajo de ahora**, con *Cómo llegar*, *Llamar* y *Empezar jornada*;
- **la lista de materiales** para ir tildando;
- **solo las apps de la obra** (Trabajo, Gastos, Presupuestos, Calendario, calculadora, linterna,
  cámara, mapas).

Mientras dura, juegos y redes quedan ocultos, aunque se pueden mostrar igual con un toque.

## La pantalla de bloqueo

<p align="center"><img src="docs/bloqueo.png" alt="Fondo de bloqueo de día y de noche" width="100%"></p>

Android **no deja que ninguna app reemplace la pantalla de bloqueo**, por seguridad, y Launcher JB
no lo va a intentar: las apps que «simulan» un bloqueo son inseguras. Lo que sí hace es
**tematizarla**: cambia **el fondo de bloqueo** junto con el estilo y el tema (claro de día, oscuro
de noche). El reloj, la huella y el PIN siguen siendo los de Android.

- **Fondo animado también en el bloqueo:** depende de la marca. Algunas permiten fondos animados en
  el bloqueo y otras solo imágenes fijas; en ese caso el launcher pone ahí la versión fija del
  estilo. Lo mismo pasa con Wallpaper Engine.
- **En Xiaomi:** conviene elegir un estilo de reloj que combine (Ajustes → Pantalla de bloqueo) y
  apagar el *carrusel de fondos*, para que no pise el fondo del launcher.

## Cualquier Android

<p align="center"><img src="docs/android.png" alt="El mismo launcher con gestos y con la barra de tres botones" width="100%"></p>

Ser pantalla de inicio es una **función estándar de Android**, así que Launcher JB funciona igual
en Samsung, Motorola, Pixel, Xiaomi y el resto. Se instala con un `.apk`, se elige en *Ajustes →
Aplicaciones predeterminadas → Pantalla de inicio* y se vuelve al launcher original en dos toques.
Lo único que cambia entre marcas es la **navegación**:

- **En la mayoría** (Samsung, Motorola, Pixel…) los gestos funcionan normalmente.
- **En Xiaomi (HyperOS)** los gestos de navegación están atados al launcher de fábrica: con
  cualquier otro launcher aparece la **barra de tres botones** (atrás, inicio, recientes), y la
  pantalla de «recientes» sigue siendo la de Xiaomi. El launcher deja ese espacio libre para que
  nada quede tapado.

## Lo que hay que saber

- **La barra de arriba y el panel de notificaciones** son del sistema: se ven como siempre.
- **Seguridad:** sin root, sin desbloquear el celular y sin cuentas. Los permisos que usaría son
  *ver las apps instaladas* (para mostrarlas), *cambiar el fondo de pantalla* y, solo si lo activás,
  *acceso a notificaciones* (para los globitos sobre los íconos). Los datos de las apps JB se leen
  en el celular; nada sale a internet.
- **Batería:** los fondos animados se pausan cuando no se ven, y hay versión fija de cada estilo.

## Cómo se va a hacer

1. **Primera versión:** las tres pantallas, el dock, el cajón de apps con búsqueda, la colección
   JB, el tema claro / oscuro / automático y el estilo **Circuito**.
2. **Estilos Arcano y Rúnico** con sus fondos animados, íconos, relojes y tipografías.
3. **Fondos:** animados del estilo, fijos, foto propia y **el fondo del sistema** (Wallpaper Engine);
   fondo de bloqueo automático.
4. **Datos vivos de las apps JB** en el Panel, el Calendario y la búsqueda.
5. **Extras:** Modo Obra y el pulido estético, pantalla por pantalla.

El detalle de cada punto, las decisiones tomadas y las preguntas abiertas están en
[CONCEPTO.md](CONCEPTO.md).

## Para desarrollar

Se va a hacer en **Flutter**, solo para Android, con el mismo sistema que las demás apps JB: cada
cambio se prueba en GitHub y la versión se publica en **Releases**.

Las maquetas de esta página (imágenes y GIF) se generan con
[`docs/maquetas/maquetas.py`](docs/maquetas/maquetas.py): cada pantalla se dibuja en HTML, CSS y SVG,
con las tipografías y los íconos de las apps JB, y se fotografía con Chrome mediante Playwright.
Los GIF necesitan `ffmpeg`.

```
python docs/maquetas/maquetas.py              # todas las imágenes y los GIF
python docs/maquetas/maquetas.py estilos      # solo una (los nombres están en TRABAJOS)
python docs/maquetas/maquetas.py gifs         # solo los fondos animados
```

<sub>Tipografías de las maquetas: Inter, Cinzel, Cormorant Garamond y Noto Sans Runic, todas con licencia SIL Open Font License.</sub>

<p align="center"><sub>Launcher JB · Javier Boccanera</sub></p>
