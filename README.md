<p align="center">
  <img src="docs/banner.png" alt="Launcher JB — la pantalla de inicio del celular, hecha a medida" width="100%">
</p>

<h3 align="center">La pantalla de inicio de mi celular: todas las apps JB juntas, con estilos que cambian todo.</h3>

<p align="center">
  <img alt="Estado: primera versión" src="https://img.shields.io/badge/estado-primera%20versi%C3%B3n-10B981?style=for-the-badge">
  &nbsp;
  <a href="https://github.com/muntgra/Launcher-JB/releases/latest/download/Launcher-JB-Celular.apk"><img alt="Descargar para Android" src="https://img.shields.io/badge/Descargar-Launcher--JB--Celular.apk-2563EB?style=for-the-badge&logo=android&logoColor=white"></a>
</p>

<p align="center">
  <img alt="Cualquier Android" src="https://img.shields.io/badge/plataforma-Android%20(cualquier%20marca)-52525B?style=flat-square">
  <img alt="Estilos" src="https://img.shields.io/badge/estilos-Circuito%20·%20Arcano%20·%20R%C3%BAnico-7C3AED?style=flat-square">
  <img alt="Tema" src="https://img.shields.io/badge/tema-claro%20·%20oscuro%20·%20autom%C3%A1tico-2563EB?style=flat-square">
  <img alt="Sin root" src="https://img.shields.io/badge/sin%20root-Android%20intacto-52525B?style=flat-square">
</p>

> **La primera versión ya existe (24/12/2026).** Se descarga desde **[Releases](https://github.com/muntgra/Launcher-JB/releases/latest)**
> (**Launcher-JB-Celular.apk**). Las imágenes de esta página son las maquetas con las que se diseñó:
> usan datos inventados. Lo que ya está hecho, lo decidido y lo que falta está en **[CONCEPTO.md](CONCEPTO.md)**.

**En esta página:** [Qué es](#qué-es) · [Tres pantallas](#tres-pantallas-un-deslizamiento) · [Inicio libre y ajustes](#el-inicio-libre-y-cada-parte-se-prende-o-se-apaga) · [Reloj y clima](#reloj-y-clima) ·
[Estilos](#estilos-circuito-arcano-y-rúnico) · [Fondos animados](#fondos-animados) ·
[Wallpaper Engine](#wallpaper-engine-y-otros-fondos-animados) · [Claro y oscuro](#claro-oscuro-y-automático) ·
[Íconos y reloj](#íconos-y-reloj-a-juego) · [Todas las apps](#todas-las-apps-y-buscar-en-todo) ·
[Modo Obra](#modo-obra) · [Bloqueo](#la-pantalla-de-bloqueo) · [Cualquier Android](#cualquier-android) ·
[Lo que hay que saber](#lo-que-hay-que-saber) · [Qué trae y qué sigue](#qué-trae-la-primera-versión-y-qué-sigue)

---

## Qué es

**Launcher JB** es una **pantalla de inicio** (un *launcher*) para Android. No es un sistema
operativo: es una app que Android usa como «Inicio», y cambia **todo lo que ves al desbloquear
el celular**. El fondo, el reloj, los íconos, la distribución, los paneles y hasta las
tipografías quedan con la estética que elijas, y debajo sigue el Android de siempre, con sus
actualizaciones, su seguridad y tus apps.

Nació de algo simple. Al instalar Serie JB, Música JB y Reseñas JB, cada una queda suelta en la
pantalla de inicio del celular, mezclada con todo lo demás, «medio feo, aburrido».

**Launcher JB es una app aparte, solo para el celular.** Las apps JB (Serie JB, Música JB, Música
JB Nube, Reseñas JB) **siguen siendo sus propias apps**, iguales en la PC y en el celular. El
launcher **las reconoce cuando están instaladas** y las junta en su **Panel JB**, con el estilo
visual que elijas, que puede ser cibernético, mágico o nórdico:

- si una app JB **no está instalada**, aparece igual, apagada, con **«Descargar desde GitHub»**;
  apenas se instala, se prende sola;
- si hay una **versión nueva** en GitHub, lo avisa (también la del propio launcher), y se instala
  encima, sin perder nada;
- desinstalar una app JB **nunca rompe** el launcher;
- el launcher **no guarda ni lee datos** de esas apps y **no sincroniza nada con la PC**: las abre
  como cualquier app (cada sección de Serie JB, directo).

La pantalla del **Calendario** muestra adentro el **widget del Calendario JB** de Serie JB (lo dibuja
Serie JB misma; Android pide permiso una sola vez).

**El inicio, libre:** arranca casi vacío. Solo trae el **reloj** (con clima, alarma y evento) y el
**dock de cinco**, flotando sobre el fondo y sin rectángulo detrás. **Ninguna app viene puesta en
el inicio**: las apps JB viven en el **Panel JB** y las demás en el cajón. Si querés una en el
inicio, la ponés vos, a mano. La **barra de búsqueda** existe, pero viene **apagada**. Y todo,
hasta el reloj, se puede apagar desde Ajustes.

|  | App JB (se instala aparte) | Dónde aparece (en el inicio, solo si la ponés vos) |
|:---:|---|---|
| <img src="docs/maquetas/recursos/trabajo.png" width="44"> | **Trabajo** | Panel JB (con el globito de «Para revisar»), Para vos y búsqueda. |
| <img src="docs/maquetas/recursos/gastos.png" width="44"> | **Gastos** | Panel JB (atajo «Anotar gasto», resumen del mes). |
| <img src="docs/maquetas/recursos/presupuestos.png" width="44"> | **Presupuestos** | Panel JB (seguimientos en Para vos), búsqueda. |
| <img src="docs/maquetas/recursos/calendario.png" width="44"> | **Calendario** | **La pantalla de la derecha, entera**, más el próximo evento debajo del reloj. |
| <img src="docs/maquetas/recursos/musica.svg" width="44"> | **Música JB** | En el dock, y con el reproductor en el Panel. |
| <img src="docs/maquetas/recursos/resenas.png" width="44"> | **Reseñas JB** | Panel JB y borradores en Para vos. |
| <img src="docs/logo.png" width="44"> | **Las que vengan** | Cada app JB nueva se suma al Panel JB. |

## Tres pantallas, un deslizamiento

<p align="center"><img src="docs/pantallas.png" alt="Panel JB, Inicio y Calendario" width="100%"></p>

### ⏺ Inicio, la del medio

Es la primera que ves siempre, y viene **libre**:

- **Arriba, el reloj grande y centrado** con el día y la fecha, digital o de agujas. Debajo, **el
  clima de CABA** (temperatura, estado, máxima y mínima), **la próxima alarma** y **el próximo
  evento** del Calendario JB.
- **Todo el resto, aire:** se ve el fondo animado del estilo. **No viene ninguna app puesta**: las
  que quieras ahí, las ponés vos (desde el Panel JB o el cajón).
- **El dock de cinco**, en el orden de siempre: **WhatsApp · Música JB · Play Store · navegador
  (Chrome u otro) · Mercado Pago**. Los íconos **flotan sobre el fondo, sin rectángulo detrás**, y
  ninguno está bloqueado: se cambian, se reordenan o se saca el dock entero.
- **La barra de búsqueda de Google** (con dictado y Lens) es **opcional y viene apagada**. Se
  prende en *Ajustes → Inicio y pantallas* y va abajo de todo, debajo del dock.

<sub>En las maquetas, las apps de otras marcas (WhatsApp, Play Store, Chrome, Mercado Pago, Google) se muestran con íconos genéricos: en la app se ven sus íconos reales, o con el marco del estilo.</sub>

### ⏵ Calendario, a la derecha

Arriba, **el mes** con hoy marcado (y flechas para moverse). Abajo, **la agenda de Serie JB**: el
**widget del Calendario JB** (trabajos, cumpleaños y recordatorios) se muestra adentro de esta
pantalla, dibujado por Serie JB misma, así que tocar un evento lo abre ahí. Si Serie JB no está
instalada, aparece una tarjeta para descargarla.

### ⏴ Panel JB, a la izquierda

En muchos launchers (Samsung, Google), deslizar hacia la izquierda abre noticias,
recomendaciones y publicidad. En Launcher JB ahí está el **Panel JB**: la misma idea, pero **sin
publicidad**, con tus propias apps. Tiene dos partes:

- **Apps JB:** acá están **todas las apps JB, a mano**: Trabajo, Gastos, Presupuestos,
  Calendario, Música JB, Música Nube y Reseñas. Cada sección de Serie JB abre directo su pantalla.
  Si querés una en el inicio, la mantenés apretada → *Poner en el inicio*. Las que no están
  instaladas se ven apagadas, con «No instalada»; un toque explica qué son y ofrece descargarlas.
- **Para vos:** solo lo que pide atención: **versiones nuevas** (con «Bajar», que la instala encima
  sin perder nada, también la del launcher) y **apps JB que faltan**. Si no hay nada, «Todo al día».

> La maqueta de abajo muestra ideas que necesitarían leer datos de las apps JB (avisos de jornadas,
> presupuestos o gastos). El 24/12/2026 se decidió que el launcher **no lea datos** de esas apps,
> así que eso queda fuera; ver [CONCEPTO.md](CONCEPTO.md).

<p align="center"><img src="docs/panel-para-vos.png" alt="Panel JB: pestañas Hoy y Para vos" width="100%"></p>

## El inicio libre, y cada parte se prende o se apaga

<p align="center"><img src="docs/inicio-libre.png" alt="El inicio por defecto, con reloj de agujas, en 12 horas y con todo apagado" width="100%"></p>

Lo que viene **por defecto** es poco: el reloj, el dock de cinco, el **Panel JB** a la izquierda y
el **Calendario** a la derecha. Todo lo demás lo agregás vos. Y cada una de esas partes se puede
apagar.

<p align="center"><img src="docs/ajustes-inicio.png" alt="Ajustes: Inicio y pantallas; Panel JB con todas las apps JB" width="100%"></p>

En **Ajustes → Inicio y pantallas**, igual que se elige el tema o el estilo:

| Parte | Por defecto | Qué se puede hacer |
|---|---|---|
| **Panel JB** (izquierda) | Prendido | Apagarlo. |
| **Calendario** (derecha) | Completo | *Completo* · *Widget en una página* (una página común con el widget del calendario, como hoy) · *Apagado*. |
| **Páginas extra** | Ninguna | Agregar páginas vacías para poner apps o widgets a mano. |
| **Reloj** | Digital · 24 h | Digital (24 o 12 h) · Agujas · Apagado. |
| **Dock** | WhatsApp · Música JB · Play Store · navegador · Mercado Pago | Cambiar, reordenar o apagar. Sin rectángulo detrás. |
| **Barra de búsqueda** | **Apagada** | Prenderla (Google: búsqueda, voz y Lens). |
| **Apps en el inicio** | **Ninguna** | Ponerlas a mano desde el Panel JB o el cajón. |

Estas partes **son del launcher, no widgets sueltos**: no se rompen, se acomodan solas y se prenden
o apagan desde Ajustes.

**¿La barra de Google cambia algo del celular?** No. Prenderla o apagarla solo decide si se ve en
el inicio de Launcher JB. **No toca ningún ajuste de Android, de Google ni de Xiaomi**:

- el asistente que se abre al mantener el botón de inicio o de encendido sigue configurado en
  Android;
- Lens y la búsqueda por voz siguen en la app de Google;
- el launcher de Xiaomi guarda su propia barra y su configuración por separado.

Si un día volvés al launcher de fábrica, todo está como lo dejaste.

## Reloj y clima

<p align="center"><img src="docs/reloj-y-clima.png" alt="Ajustes del reloj y pronóstico del clima" width="100%"></p>

El reloj del centro es el protagonista del inicio, como en el celular de Javier, pero con más datos
y más opciones:

- **Tipo de reloj:** **digital** (grande y centrado), **de agujas** (con la esfera del estilo) o
  **ninguno** (inicio vacío).
- **Formato del digital:** **24 horas** (21:40) o **12 horas** (9:40 p. m.). La próxima alarma sigue
  el mismo formato.
- **Debajo del reloj** se elige qué mostrar:
  - **el clima** (ciudad: CABA, Argentina; en °C; se actualiza cada hora);
  - **la próxima alarma**;
  - **el próximo evento**.
- **Tocar el reloj** abre las alarmas; **tocar el clima** abre el **pronóstico**: por hora, los
  próximos días, humedad, viento e índice UV.
- El clima necesita internet: se usaría un servicio gratuito y la ciudad elegida a mano, así **no
  hace falta el permiso de ubicación**.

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
| **Arcano** · círculos mágicos, grimorio | Violeta profundo, **un círculo de transmutación grande** en el centro que gira, polvo dorado | **Pergamino** con un **círculo alquímico** en tinta sepia | Cinzel y Cormorant (de libro antiguo) | Medallones redondos con filigrana dorada |
| **Rúnico** · nórdico | Noche polar con **aurora boreal**, nieve y un anillo que dice «noche · luna» en runas | **Escarcha**, con el anillo que dice «día · sol» | Cinzel (letras talladas) y runas del futhark | Piedra con escarcha y brillo turquesa |

<table>
  <tr>
    <td width="50%"><img src="docs/arcano.png" alt="Estilo Arcano: panel, calendario y bloqueo" width="100%"></td>
    <td width="50%"><img src="docs/runico.png" alt="Estilo Rúnico: panel, calendario y bloqueo" width="100%"></td>
  </tr>
</table>

### Arcano: un círculo grande, y otro para el modo claro

<p align="center"><img src="docs/arcano-variantes.png" alt="Variantes del fondo Arcano" width="100%"></p>

El fondo predeterminado de Arcano es **un solo círculo grande en el centro**, en el espacio libre
del inicio. Tiene anillos con palabras latinas (*ignis, aqua, terra, aer, lux, umbra*), una estrella
con orbes y un hexagrama que giran en sentidos opuestos, como un círculo de transmutación de
grimorio europeo.

En **modo claro** cambia a **otro estilo de círculo**: el **círculo alquímico**, en tinta sepia
sobre pergamino. Lleva:

- el lema *solve et coagula*;
- el cuadrado de la materia;
- los cuatro elementos (fuego, aire, agua y tierra);
- siete planetas que orbitan.

Las variantes se eligen en Ajustes:

- **Círculo mayor** (oscuro, predeterminado);
- **Círculo alquímico** (claro, predeterminado; también se puede usar en oscuro);
- **Dos círculos**, la primera versión, que queda como opción.

<p align="center"><img src="docs/arcano-deslizar.png" alt="El círculo cambia al deslizar entre pantallas" width="100%"></p>

**Mientras deslizás**, el círculo gira con el dedo y su estrella se transforma: **pentagrama** en el
Panel, **heptagrama** en el Inicio y **octagrama** en el Calendario. En el círculo alquímico cambia
el centro: luna, sol o estrella.

### Rúnico: runas que dicen algo

<p align="center"><img src="docs/runas.png" alt="Las palabras del anillo rúnico, runa por runa" width="100%"></p>

En **Rúnico**, el anillo de runas que gira **no es decoración al azar**. Escribe en **futhark
antiguo** palabras **protogermánicas** que cambian con el tema:

| Tema | Runas | Se lee | Significa |
|---|---|---|---|
| Claro (de día) | ᛞᚨᚷᚨᛉ · ᛊᛟᚹᛁᛚᛟ | *dagaz · sōwilō* | **día · sol** |
| Oscuro (de noche) | ᚾᚨᚺᛏᛊ · ᛗᛖᚾᛟ | *nahts · mēnô* | **noche · luna** |

*Dagaz* y *sōwilō* son además los nombres de las runas ᛞ y ᛊ. De *mēnô* (luna) viene la palabra
«mes»: el mes era una luna. Junto al día de la semana aparece también la palabra del momento
(ᛞᚨᚷᚨᛉ o ᚾᚨᚺᛏᛊ). Como variante queda la **fila completa del futhark**, en el orden en que la
grabaron en la piedra de Kylver.

Los estilos se eligen en **Ajustes → Estilo**, y la idea es que se puedan sumar más con el tiempo
(ver ideas en [CONCEPTO.md](CONCEPTO.md#ideas-para-más-estilos)).

## Fondos animados

<table>
  <tr>
    <td width="33%" align="center"><img src="docs/fondo-circuito.gif" alt="Fondo animado Circuito" width="100%"><br><sub><b>Circuito</b> · pulsos de luz que recorren las trazas</sub></td>
    <td width="33%" align="center"><img src="docs/fondo-arcano.gif" alt="Fondo animado Arcano" width="100%"><br><sub><b>Arcano</b> · el círculo mayor gira y sube polvo dorado</sub></td>
    <td width="33%" align="center"><img src="docs/fondo-runico.gif" alt="Fondo animado Rúnico" width="100%"><br><sub><b>Rúnico</b> · aurora, nieve y «noche · luna» en runas que giran</sub></td>
  </tr>
  <tr>
    <td width="33%" align="center"><img src="docs/fondo-arcano-claro.gif" alt="Fondo animado Arcano claro" width="100%"><br><sub><b>Arcano claro</b> · círculo alquímico sobre pergamino</sub></td>
    <td colspan="2"><sub>Cada estilo tiene su versión clara y su versión oscura, y en modo automático pasa de una a otra según la hora. El fondo se mueve suave a propósito, para que se vea sin distraer.</sub></td>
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

<p align="center"><img src="docs/relojes.png" alt="El reloj digital (24 y 12 h) y de agujas en cada estilo" width="100%"></p>

El reloj sigue al estilo, tanto **digital** (24 o 12 h) como **de agujas**:

- **Circuito:** esfera limpia con 60 marcas y segundero azul.
- **Arcano:** esfera de grimorio, con números romanos dentro de un círculo mágico.
- **Rúnico:** anillo de runas que gira alrededor de la esfera.

En el de agujas, **los números van siempre sobre un disco liso propio, por dentro de los
adornos**, para que ningún efecto los tape. Además, con el reloj de agujas el círculo del fondo no
se dibuja: **el reloj pasa a ser el círculo**.

## Todas las apps y buscar en todo

<p align="center"><img src="docs/cajon.png" alt="El cajón de apps y los ajustes del tema" width="100%"></p>

- **Cajón de apps:** deslizando hacia arriba desde el inicio aparecen todas, en orden alfabético y
  con filtros (*JB*, *Trabajo*, *Comunicación*, *Dinero*, *Ocio*, *Herramientas*).
- **Buscar en todo:** una sola búsqueda encuentra **apps, contactos y lo que guardaste en las
  apps JB** (jornadas, presupuestos, eventos, cobros) y ofrece **acciones**: llamar, cómo llegar o
  hacer un presupuesto nuevo para ese cliente.
- **La barra de Google** (opcional, apagada por defecto) sirve para buscar en internet, dictar y
  usar **Lens**. Si se prende, hay dos formas de tenerla:
  1. **el widget original de Google**, alojado en el launcher (si el celular tiene la app de Google);
  2. **una barra propia con el estilo**, que abre la búsqueda, el dictado y Lens de Google.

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
  pantalla de «recientes» sigue siendo la de Xiaomi.

**El espacio de abajo nunca se rompe.** El launcher arma la parte inferior desde abajo hacia arriba,
según lo que reserve el sistema en ese celular:

1. la barra de navegación (gestos o tres botones);
2. la barra de búsqueda, si está prendida;
3. el dock, si está prendido;
4. los puntitos de página;
5. las apps que hayas puesto a mano.

Así nada se pisa ni queda tapado, con gestos o con botones, en pantallas largas o cortas (ver la
imagen de arriba: es el mismo inicio en las dos navegaciones, en el peor caso, con la barra de
búsqueda y una fila de apps prendidas).

## Lo que hay que saber

- **La barra de arriba y el panel de notificaciones** son del sistema: se ven como siempre.
- **Seguridad:** sin root, sin desbloquear el celular y sin cuentas. Permisos, y para qué:
  *ver las apps instaladas* (para el cajón y para reconocer las apps JB), *Internet* (el clima de
  Open-Meteo y las versiones de GitHub; nada tuyo sale del celular), *pedir desinstalar* (el
  menú «Desinstalar», que Android siempre confirma) y *bajar la barra de notificaciones* (deslizar
  hacia abajo en el inicio).
- **Batería:** los fondos animados se detienen cuando no se ven, y hay versión fija de cada estilo.
- **Volver atrás:** es una app normal. Para volver al launcher de fábrica, elegilo en *Pantalla de
  inicio* o desinstalá Launcher JB.

## Qué trae la primera versión, y qué sigue

**Ya está (v1):** inicio libre con reloj digital (24/12 h) o de agujas, clima (CABA o la ciudad que
elijas) y próxima alarma · dock de cinco sin rectángulo, con sus apps a elección · barra de búsqueda
opcional (buscar, dictar y Lens) · Panel JB con las apps JB, sus versiones y las que faltan · Calendario
con el mes y el widget del Calendario JB · cajón con buscador · poner y sacar apps del inicio ·
los tres estilos (Circuito, Arcano y Rúnico) en claro, oscuro y automático, con sus fondos animados y
sus variantes · el fondo del celular (Wallpaper Engine) como opción · *Ajustes → Inicio y pantallas*.

**Sigue:** probarlo a fondo en el Redmi · fondo de bloqueo automático · foto propia de fondo ·
Modo Obra · pulido estético pantalla por pantalla. El detalle está en [CONCEPTO.md](CONCEPTO.md).

## Para desarrollar

Hecho en **Flutter**, solo para Android (código en `lib/` y `android/`; el mapa del código está al
principio de `lib/main.dart`). Flutter no hace falta en la compu: cada subida a `main` la prueba
GitHub Actions (análisis, pruebas y capturas de cada pantalla en la rama `capturas-pruebas`) y, si el
asunto del commit no empieza con «Revisión», publica la versión en **Releases**.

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
