# Launcher JB — documento de concepto

> **Para qué está este archivo:** es la memoria del proyecto. Reúne todo lo que se pensó y decidió
> sobre Launcher JB, lo que falta y las preguntas abiertas, para poder retomarlo en cualquier
> momento (sea Javier o una IA). Si algo cambia, se actualiza acá.
>
> **Estado (24 de diciembre de 2026): PRIMERA VERSIÓN EN MARCHA.** Javier pidió crear la app el
> 24/12. El código está en este repositorio (`lib/`, `android/`) y cada versión se publica en
> Releases. Lo que falta está en la sección 8.

---

## 1. La idea en una línea

**La pantalla de inicio (launcher) de las apps JB para Android.** Es **una app aparte, solo para el
celular**: no tiene datos propios ni se sincroniza con la PC. Las apps JB (Serie JB con Trabajo,
Gastos, Presupuestos y Calendario; Música JB; Música JB Nube; Reseñas JB) **siguen siendo sus
propias apps**, instaladas aparte como siempre, y el launcher **las reconoce solo**: las muestra
listas para abrir, avisa si falta alguna (con el botón para bajarla de GitHub) y si hay una versión
nueva. Le da al
celular **una estética completa y cambiable**: estilos Circuito, Arcano y Rúnico, cada uno en claro
y oscuro. Tiene un inicio **minimalista** con reloj grande y clima, el **Calendario JB entero** a la
derecha y un **Panel** con todas las apps JB y sus avisos a la izquierda. El inicio viene **libre**:
reloj y dock, nada más. Todo se prende o se apaga en Ajustes. **La prioridad es la estética.**

## 2. Lo que pidió Javier (sus palabras, resumidas)

### 19/12/2026 — la idea
- Instaló Serie JB en el celular y las apps quedaron sueltas en la pantalla de inicio, «medio
  feo, aburrido, raro». Quiere algo que integre todo de forma linda y cómoda.
- Primero lo imaginó como «un sistema operativo que no es sistema operativo». Se aclaró que lo que
  quería es un **launcher** (Clean Master no lo era, pero su misma empresa tenía CM Launcher).
- **Distribución:** inicio con reloj arriba, una pantalla completa de calendario a la derecha y, a
  la izquierda, una pantalla como la de noticias de otros launchers, pero con funciones de sus
  apps.
- Claro, oscuro y automático en todo el celular (inicio y bloqueo), según el horario.
- **Android en general**, no solo su Xiaomi: si mañana se compra un Samsung, tiene que andar.
- Seguridad primero, pero si el launcher no trae problemas, priorizar la estética.

### 23/12/2026 — estilos y fondos
- Estilos estéticos de verdad, no solo colores: **cibernético** y **mágico** (runas nórdicas,
  círculos geométricos de magia europea, grimorios), animados.
- Más opciones de fondo, animados, y que funcione con **Wallpaper Engine** (lo tiene en Steam y lo
  sincroniza con el celular).
- Que todo quede guardado **en GitHub** para retomarlo aunque se olvide.

### 23/12/2026 — ajustes después de ver las maquetas
- **Las apps JB vienen integradas de fábrica en el launcher**, todas, no solo las de trabajo. «Es
  como si la Serie JB me creara un launcher únicamente para eso.»
- **Calendario a la derecha:** en vez de un widget, la pantalla entera es una **versión mejorada
  del widget**: el calendario completo.
- **Izquierda:** como las noticias y recomendaciones de Samsung o Google, pero sin publicidad:
  cosas de las apps JB.
- **Dock (las cinco de abajo), su orden de siempre:** **WhatsApp · Música JB · Play Store ·
  navegador (hoy Chrome, puede ser otro) · Mercado Pago.** «Es mi estilo.»
- **Minimalismo:** no le gusta ver muchas apps puestas por defecto en el inicio.
- **Le gustan los fondos.** De **Arcano** no le gustó la posición de los **dos círculos**: prefiere
  **uno solo, grande, en el centro**, que vaya cambiando, y **en modo claro otro estilo de
  círculo**. No borrar la versión anterior: dejarla como opción y sumar más variantes.
- De **Rúnico** le gustan mucho **las runas que giran**, pero que tengan sentido: inspirarse en el
  idioma original, que no sean runas puestas porque sí.
- **Barra de búsqueda de Google abajo de todo** (debajo del dock), sobre todo por **Google Lens**
  y el dictado. Auditar que nunca se rompa el espacio de abajo.
- **Reloj central:** hoy tiene el reloj grande centrado con la fecha («mié, 23 de dic»), la hora y
  la próxima alarma. Quiere más estética y **más opciones, como el clima de CABA, Argentina**.
- Su inicio actual (captura del 23/12):
  - arriba, el reloj grande centrado;
  - en el medio, mucho espacio libre;
  - una fila con sus apps JB;
  - el dock de cinco;
  - la barra de Google abajo de todo.
  
  Tiene una segunda pantalla, solo con el widget del calendario.

### 23/12/2026 (más tarde) — inicio libre y reloj
- **Reloj:** que usa el digital no quiere decir que no quiera el otro. Le gustó el **de agujas de
  Arcano**, pero había efectos que tapaban los números: auditarlo y ofrecerlo como opción. En el
  digital, opción **12 / 24 horas**.
- **El inicio, libre.** «Déjala libre, punto»:
  - **sacar la fila de apps JB del inicio**: si quiere alguna, la pone él a mano;
  - **la barra de Google no tiene que venir activada**: la usa, está bien que exista, pero que no
    interfiera con ajustes de Android o de Xiaomi;
  - **el dock**, con su orden, **sin el rectángulo detrás** («no me gusta nada») y sin apps
    bloqueadas.
- **Panel JB (izquierda):** que ahí estén **todas las apps JB de fácil acceso**. Si quiere una en el
  inicio, la pone él.
- **Todo desactivable desde Ajustes**, como el tema y no como widgets: el dock, la barra de
  búsqueda y hasta el reloj. Panel (izquierda), inicio con reloj y Calendario (derecha) vienen por
  defecto, pero se pueden apagar. El Calendario se puede cambiar por **una página con el widget**
  del calendario, y se pueden agregar páginas.
- La página de GitHub tiene que alcanzar para entender todo **sin otro contexto**.

### 24/12/2026 — launcher aparte (decisión final de arquitectura)
- Javier no quiere una versión distinta de Serie JB en el celular y en la PC: **Serie JB queda
  exactamente como está** (la misma app en los dos, con su sincronización) y **el launcher es una
  app aparte, solo de celular**, que no trae las apps adentro.
- Para actualizar no hace falta desinstalar: el APK nuevo se instala encima (misma firma).
- El launcher tiene que ser **inteligente**: reconocer qué apps JB están instaladas, mostrar las
  que faltan como «No instalada» con un botón para bajarlas de GitHub, encenderse solo cuando se
  instalan, no romperse si se desinstala una, y **avisar cuando hay una versión nueva**.
- Es una app común: se instala desde GitHub, Android pregunta cuál usar como inicio y se
  desinstala como cualquier otra; el launcher de Xiaomi queda siempre de respaldo.
- Música JB Nube también va en el Panel.

## 3. Decisiones tomadas

| Tema | Decisión |
|---|---|
| Qué es | Launcher (app de inicio) para Android. Nada de ROMs ni root. |
| Relación con las apps JB | **App aparte** (24/12). No incluye a Serie JB, Música JB, Música JB Nube ni Reseñas JB: las abre como apps instaladas. No lee ni escribe sus datos y no sincroniza nada con la PC. Abre cada sección de Serie JB por sus íconos propios (actividades `.Trabajo`, `.Gastos`, `.Presupuestos`, `.Calendario`). |
| App que falta | Su tarjeta aparece apagada con «No instalada»; al tocarla, una ventanita con **Descargar desde GitHub** (el APK de la última versión). Se enciende sola al instalarla (Android avisa al launcher). Desinstalar una app JB nunca rompe el launcher. |
| Versiones nuevas | El launcher compara la versión instalada de cada app JB (y la suya) con la última publicada en GitHub (`releases/latest`, el número de versión es el de compilación). Si hay una nueva, la tarjeta lo dice con un punto y el botón para bajarla. Se revisa al abrir y cada 6 horas, sin cuentas. |
| Repositorio | `muntgra/Launcher-JB`. |
| Tecnología | Flutter (como las demás apps JB). Solo Android. Compila GitHub Actions; se publica el APK en Releases. |
| Plataformas | **Cualquier Android**, sin depender de una marca. Celular actual: Xiaomi Redmi 14C (HyperOS 3, Android 16). |
| Pantallas | Panel JB (izquierda) · **Inicio** (centro, la primera) · Calendario JB completo (derecha). Cajón de apps deslizando hacia arriba. |
| Inicio | **Libre.** Por defecto solo el reloj (con clima, alarma y evento) y el dock. **Ninguna app puesta**: se ponen a mano desde el Panel JB o el cajón. |
| Dock | **WhatsApp · Música JB · Play Store · navegador · Mercado Pago** (orden de Javier). Íconos flotando, **sin rectángulo detrás**. Editable y apagable; nada bloqueado. |
| Barra de búsqueda | **Opcional, apagada por defecto.** Si se prende, va abajo de todo (Google con dictado y Lens): el widget real de Google alojado o una barra propia con el estilo. No cambia ningún ajuste de Android, Google ni Xiaomi. |
| Reloj | **Digital** (24 h por defecto, o 12 h con «a. m./p. m.») o **de agujas** con la esfera del estilo, o **apagado**. Debajo, a elección: clima (CABA, °C), próxima alarma, próximo evento. En el de agujas, los números van sobre un disco liso propio y, con agujas, el círculo del fondo no se dibuja (el reloj es el círculo). |
| Panel | Dos pestañas: **Hoy** (**todas las apps JB** a mano, música, agenda, lo último que tocaste) y **Para vos** (avisos y sugerencias de las apps JB, sin publicidad). Mantener apretada una app → poner en el inicio / atajos. |
| Ajustes → Inicio y pantallas | Panel JB on/off · Calendario: completo / widget en una página / apagado · agregar páginas · reloj · dock · barra de búsqueda · apps en el inicio. Son partes del launcher, no widgets. |
| Estilos | **Circuito** (cibernético), **Arcano** (círculos mágicos, grimorio), **Rúnico** (runas nórdicas, aurora). Cada uno en claro y oscuro. |
| Qué cambia un estilo | Fondo animado, paleta, tipografías, marco de íconos de otras apps, tinte de íconos JB y reloj. |
| Arcano | Oscuro: **círculo mayor** centrado. Claro: **círculo alquímico**. Variantes: alquímico en oscuro y **dos círculos** (la primera versión). La estrella cambia al deslizar (★5 Panel, ★7 Inicio, ★8 Calendario). |
| Rúnico | Anillo que gira con **palabras protogermánicas en futhark**: «día · sol» en claro, «noche · luna» en oscuro. Variante: la fila completa del futhark. |
| Tema | Claro · Oscuro · Automático (por horario propio, o siguiendo el modo oscuro programado de Android). Independiente del estilo. |
| Fondo | Animado del estilo, fijo del estilo, foto propia (con velo del tema) o **fondo del sistema** (Wallpaper Engine o cualquier fondo animado de Android). |
| Bloqueo | **No se reemplaza** (Android no lo permite y los bloqueos falsos son inseguros). Solo se tematiza: el fondo cambia con estilo y tema. |
| Espacio de abajo | Se arma de abajo hacia arriba según lo que reserva el sistema (gestos o tres botones): navegación → búsqueda (si está) → dock (si está) → puntitos → apps puestas a mano. Nada se pisa. |
| Íconos de otras apps | Sus íconos reales o con el marco del estilo (a elección). En las maquetas, glifos genéricos: nunca logos de marcas ajenas. |
| Batería | Animación pausada cuando no se ve, con ahorro de batería o con una app encima. Movimiento regulable: Quieto · Suave · Vivo. |

## 4. Estilos en detalle

### Circuito (cibernético)
- **Oscuro:** negro azulado (#09090B), brillo azul arriba a la derecha, trazas finas tipo plano
  eléctrico con nodos. **Animación:** pulsos de luz que recorren las trazas y nodos que laten.
- **Claro:** blanco frío con trazas azules.
- **Tipografía:** Inter (reloj fino, 300). **Acento:** azul #60A5FA / #2563EB.
- **Íconos:** vidrio oscuro / blanco. **Reloj:** digital con dos puntos en azul y línea de luz.

### Arcano (magia europea, grimorio)
- **Oscuro (predeterminado: «círculo mayor»):** violeta profundo (#0c0816) con brillo violeta y
  magenta. **Un solo círculo de transmutación grande en el centro** del espacio libre del inicio.
  Tiene anillos, texto latino (*IGNIS · AQUA · TERRA · AER · LUX · UMBRA*), una estrella con orbes
  y un hexagrama. **Animación:** las capas giran en sentidos opuestos y el polvo dorado sube.
  **Al deslizar** gira con el dedo y la estrella cambia: pentagrama {5/2} en el Panel, heptagrama
  {7/3} en el Inicio, octagrama {8/3} en el Calendario.
- **Claro (predeterminado: «círculo alquímico»):** **pergamino** (#F3EAD7) con viñeta y renglones
  de libro, y un **círculo alquímico** en tinta sepia con:
  - el lema *SOLVE · ET · COAGULA* que gira;
  - el cuadrado de la materia;
  - los cuatro elementos en los puntos cardinales (fuego △, aire △ con barra, agua ▽, tierra ▽ con
    barra);
  - siete planetas que orbitan;
  - en el centro, luna, sol o estrella según la pantalla.
- **Variantes elegibles:** círculo mayor · círculo alquímico (claro u oscuro) · **dos círculos**
  (la primera versión: uno arriba a la derecha y otro abajo a la izquierda).
- **Tipografía:** Cormorant Garamond (reloj y fecha en cursiva, con números «de línea») y Cinzel
  (títulos en versalitas). **Acento:** oro #E3BC57 / sepia #8B5A1C.
- **Íconos:** medallones redondos con doble filete dorado. Íconos JB teñidos a violeta.
- **Reloj alternativo:** esfera con números romanos dentro de un círculo mágico.

### Rúnico (nórdico)
- **Oscuro:** noche polar (#061014) con **aurora boreal** (turquesa, verde y violeta), montañas y
  nieve que cae. En el centro, un **anillo de runas que gira** y escribe **ᚾᚨᚺᛏᛊ · ᛗᛖᚾᛟ** (*nahts ·
  mēnô*, «noche · luna»). **Animación:** la aurora ondula, la nieve cae y una ola de luz recorre las
  runas mientras el anillo gira.
- **Claro:** **escarcha**: cielo pálido y montañas nevadas. El anillo escribe **ᛞᚨᚷᚨᛉ · ᛊᛟᚹᛁᛚᛟ**
  (*dagaz · sōwilō*, «día · sol»).
- **Por qué esas palabras:** son formas **protogermánicas reconstruidas** (la lengua de la época
  del futhark antiguo) y tienen que ver con la hora del día. *Dagaz* y *sōwilō* son además los
  nombres de las runas ᛞ y ᛊ. De *mēnô* (luna) viene «mes», y los germanos contaban el tiempo por
  noches. Transliteración: ō → ᛟ, ē → ᛖ, h → ᚺ, z → ᛉ. El separador es ᛫.
- **Junto al día de la semana** se muestra la palabra del momento (ᛞᚨᚷᚨᛉ de día, ᚾᚨᚺᛏᛊ de noche).
- **Variante:** la fila completa de las 24 runas del futhark (ᚠᚢᚦᚨᚱᚲᚷᚹᚺᚾᛁᛃᛇᛈᛉᛊᛏᛒᛖᛗᛚᛜᛞᛟ), en el
  orden de la piedra de Kylver.
- **Tipografía:** Cinzel (letras talladas) y Noto Sans Runic. **Acento:** turquesa #5EEAD4 / azul acero #1F6F8B.
- **Íconos:** piedra con escarcha y brillo turquesa. Íconos JB teñidos a turquesa.
- **Reloj alternativo:** anillo de runas con la hora en el centro.
- **Cuidado:** las runas se usan como letras, en palabras o en la fila completa. **No** usar runas
  sueltas como emblema ni combinaciones apropiadas por grupos extremistas (por ejemplo, la sowilo
  doble, o la othala con «patas»).

## Ideas para más estilos

Ninguna está decidida; quedan anotadas por si Javier quiere sumar:
- **Forja / Taller eléctrico:** metal, chispas, tableros y cables (muy de su oficio).
- **Souls / Gótico:** piedra, velas, hogueras, ceniza (por su gusto por los juegos de FromSoftware).
- **Minimal:** sin fondo animado, solo color y tipografía; ideal para ahorrar batería.
- **Estelar:** constelaciones que se dibujan solas.
- **Más variantes de Arcano:** sello lunar, página de grimorio abierta, círculo que se dibuja trazo a trazo.

## 5. Pantallas y funciones

- **Inicio (por defecto):**
  - Reloj grande centrado (digital o de agujas): día, hora y fecha. Debajo, el **clima** (27° ·
    Parcialmente nublado · CABA · máx./mín.), la **próxima alarma** y el **próximo evento**.
  - Todo el resto libre, con el fondo del estilo.
  - Puntitos de página.
  - **Dock** sin rectángulo: WhatsApp, Música JB, Play Store, navegador, Mercado Pago.
- **Opcionales del inicio:** la **barra de búsqueda** (Buscar · micrófono · Lens) y **apps puestas a
  mano** (en filas, arriba del dock).
- **Calendario (derecha):** la versión mejorada del widget, en pantalla completa, con todo el
  Calendario JB integrado:
  - el mes con puntos por tipo (trabajos, cumpleaños, recordatorios, feriados) y hoy marcado;
  - la lista «Hoy y lo próximo»;
  - los botones *Hoy* y *+ Evento*.
- **Panel JB (izquierda):**
  - **Hoy:**
    - **tus apps JB, todas** (Trabajo, Gastos, Presupuestos, Calendario, Música, Reseñas); al
      mantenerlas apretadas aparecen sus atajos (Nueva jornada, Anotar gasto…) y *Poner en el
      inicio*;
    - reproductor de Música JB;
    - agenda del día;
    - «Lo último que tocaste».
  - **Para vos:** tarjetas de aviso con acción, por ejemplo:
    - trabajos de mañana → ver materiales;
    - presupuesto sin respuesta → hacer seguimiento;
    - cumpleaños → recordarme;
    - resumen de gastos del mes;
    - reseña en borrador → terminarla.
- **Cajón de apps:** alfabético, con filtros (JB, Trabajo, Comunicación, Dinero, Ocio, Herramientas).
- **Buscar en todo:** apps, contactos, jornadas, presupuestos, eventos y cobros, más acciones
  (llamar, cómo llegar, nuevo presupuesto para ese cliente).
- **Reloj y clima (ajustes):**
  - formato del reloj;
  - ciudad del clima;
  - qué datos se muestran debajo (alarma, evento, segundos);
  - qué abre al tocarlo.
  
  Tocar el clima abre el **pronóstico**: por hora, próximos días, humedad, viento, UV.
- **Modo Obra (opcional):** por horario o manual. Muestra el trabajo de ahora, la lista de
  materiales y solo las apps de la obra.
- **Ajustes:**
  - Tema: claro, oscuro, automático y horario.
  - Estilo: tarjetas con vista previa.
  - Fondo: de dónde sale, movimiento y pausa con batería.
  - Variante de fondo de cada estilo.
  - Fondo de bloqueo automático.
  - Íconos de otras apps.
  - Dock.

## 6. Límites conocidos (Android)

- **Xiaomi / HyperOS:** los gestos de navegación están atados al launcher de fábrica. Con un
  launcher propio, HyperOS fuerza la **barra de tres botones**, y la pantalla de recientes sigue
  siendo la de Xiaomi. Hay trucos (segundo espacio, apps de gestos con ADB), pero son frágiles y en
  Android 16 andan peor. En Samsung (desde One UI 2.5) y en la mayoría de las marcas, los gestos
  funcionan con launchers de terceros.
- **Pantalla de bloqueo:** no se puede reemplazar. Solo se cambia su fondo. Que el bloqueo muestre
  fondos animados depende de cada marca (también con Wallpaper Engine); si no se puede, va la
  versión fija.
- **Barra de estado y panel de notificaciones:** son del sistema.
- **Modo oscuro del sistema:** una app común no lo puede cambiar. El launcher tiene su propio
  automático, o sigue al programado de Android.
- **Globitos sobre los íconos:** necesitan el permiso de acceso a notificaciones (opcional).
- **Widget de Google:** alojarlo requiere que el usuario lo autorice una vez (como en cualquier
  launcher) y que esté instalada la app de Google.

## 7. Notas técnicas para cuando se implemente

- **App aparte (decidido el 24/12).** Las apps JB son apps instaladas: el launcher las encuentra
  por su paquete (`com.boccanera.seriejb`, `app.musica.reproductor`, `app.musica.nube`,
  `com.boccanera.resenas`), las abre por su intent y lee su número de versión
  (`PackageManager`). Las descargas salen de
  `https://github.com/muntgra/<repo>/releases/latest/download/<apk>`.
- **La página del Calendario:** muestra el mes y, si Javier lo autoriza una vez, **aloja el widget
  real del Calendario JB** (el de Serie JB, con sus trabajos y cumpleaños) con `AppWidgetHost`;
  sin autorizar o sin Serie JB, un mes limpio con los botones para abrir el Calendario.
- **Ser launcher:** en `AndroidManifest.xml`, actividad con `intent-filter` `MAIN` +
  `category.HOME` + `category.DEFAULT`, `launchMode="singleTask"` y que no se cierre con «atrás».
- **Listar apps:** en Android 11 y posteriores, declarar `<queries>` con el intent
  `MAIN/LAUNCHER`; abrirlas por su intent de lanzamiento. Escuchar instalaciones y
  desinstalaciones.
- **Espacio de abajo:** usar los *insets* del sistema (`MediaQuery.viewPadding` /
  `WindowInsets`) para la barra de navegación, y apilar desde abajo solo lo que esté prendido:
  navegación → barra de búsqueda (≈50 dp + margen, si está) → dock (≈58 dp, sin fondo) → puntitos →
  apps puestas a mano. Probar con gestos, con tres
  botones, en pantallas cortas y largas, y con letra grande del sistema.
- **Barra de Google:** dos opciones.
  1. Alojar el widget real con `AppWidgetHost` / `AppWidgetManager`: el usuario lo autoriza una
     vez con `ACTION_APPWIDGET_BIND`.
  2. Una barra propia que abre la búsqueda de Google (`Intent.ACTION_WEB_SEARCH` o la app de
     Google), el dictado (búsqueda por voz de Google, con `RecognizerIntent` como respaldo) y
     **Lens** (por la app de Google; probar el enlace en cada marca y, si no está, abrir la cámara
     de búsqueda de Google).
- **Clima:** servicio gratuito sin cuenta (por ejemplo, Open-Meteo), con la ciudad elegida a mano
  (CABA por defecto): sin permiso de ubicación. Guardar el último dato para mostrarlo sin conexión
  y actualizar cada hora.
- **Próxima alarma:** `AlarmManager.getNextAlarmClock()`.
- **Fondo del sistema / Wallpaper Engine:** tema de ventana transparente con
  `android:windowShowWallpaper="true"` y fondo transparente en Flutter. El paralaje entre páginas
  se logra con `WallpaperManager.setWallpaperOffsets`.
- **Fondos animados propios:** dibujarlos en Flutter (CustomPainter o shaders) y, opcionalmente,
  ofrecerlos como fondo animado del sistema (`WallpaperService` en Kotlin). Pausar cuando no se ven.
  En Arcano, el giro y la estrella siguen al desplazamiento entre páginas.
- **Fondo de bloqueo automático:** generar la imagen fija del estilo y aplicarla con
  `WallpaperManager.setBitmap(..., FLAG_LOCK)` cuando cambia el tema (WorkManager o alarma para el
  horario).
- **Accesos rápidos del Panel** (Nueva jornada, Anotar gasto…): con todo integrado son rutas
  internas; si quedaran apps aparte, harían falta intents o enlaces internos.
- **Tipografías:** Inter, Cinzel, Cormorant Garamond y Noto Sans Runic (licencia OFL). En Cormorant,
  forzar números «de línea» (`lnum`).
- **Pruebas:** capturas automáticas de cada pantalla en cada estilo, tema y navegación (gestos /
  tres botones), como en Serie JB (golden tests en CI).

## 8. Pendientes y preguntas abiertas

**Primera versión (24/12/2026) — hecha:** inicio libre (reloj digital 24/12 h o de agujas, clima
de Open-Meteo con CABA de fábrica y ciudad elegible, próxima alarma), dock de cinco sin rectángulo
con apps elegibles, barra de búsqueda propia opcional (texto, voz, Lens), Panel JB (apps JB con su
estado: instalada / No instalada / versión nueva; «Para vos» con versiones nuevas y apps que
faltan), Calendario (mes + widget del Calendario JB de Serie JB alojado con AppWidgetHost), cajón
con buscador sin tildes, menú de mantener apretado (abrir, poner/sacar del inicio, información,
desinstalar), los tres estilos en claro/oscuro/automático con fondos animados que se pausan solos,
variantes (Arcano: según la hora / mayor / alquímico / dos; Rúnico: palabras / futhark), fondo del
sistema (Wallpaper Engine), Ajustes completos, botón de inicio y «atrás» que nunca sacan del launcher.

- [x] Arquitectura: **app aparte** que reconoce las apps JB instaladas (24/12).
- [x] Barra de Google: **barra propia con el estilo** (abre la búsqueda, el dictado y Lens de Google).
      El widget real de Google queda para después, si hace falta.
- [x] Poner apps en el inicio: mantener apretada (cajón o Panel) → *Poner en el inicio*.
      Falta: arrastrar para ordenar.
- [ ] Probar la primera versión en el Redmi 14C (HyperOS: tres botones, recientes, carrusel de
      fondos, permiso del widget del Calendario JB) y ajustar lo que haga falta.
- [ ] Ordenar arrastrando las apps del inicio y del dock.
- [ ] Fondo de bloqueo automático con el estilo (WallpaperManager), y foto propia de fondo.
- [ ] ¿El estilo cambia también por horario? (Por ejemplo, Rúnico de noche y Circuito de día.)
- [ ] ¿Más estilos o variantes de Arcano? (Ver ideas.)
- [ ] ¿Modo Obra sí o no? ¿Con qué horario?
- [x] Datos de Serie JB en el Panel y el Calendario: resumen de solo lectura con permiso de firma
      (24/12, mediodía).
- [ ] «Buscar en todo» (jornadas, presupuestos, eventos) desde la lupa del Panel.
- [ ] Reseñas JB: borradores en «Para vos» (Reseñas tiene otra llave; haría falta otro camino).

## 9. Imágenes de la página (docs/)

| Archivo | Qué muestra |
|---|---|
| `banner.png` | Portada: logo, frase y el inicio en los tres estilos. |
| `pantallas.png` | Panel ← Inicio → Calendario (Circuito oscuro). |
| `panel-para-vos.png` | Panel JB: pestañas Hoy y Para vos. |
| `reloj-y-clima.png` | Ajustes del reloj y pronóstico del clima. |
| `estilos.png` / `estilos-claro.png` | El inicio minimalista en los tres estilos, en oscuro y en claro. |
| `arcano.png` / `runico.png` | Panel, calendario y bloqueo en cada estilo. |
| `arcano-variantes.png` | Círculo mayor, alquímico (claro y oscuro) y dos círculos. |
| `arcano-deslizar.png` | El círculo cambia de estrella al deslizar. |
| `runas.png` | Las palabras del anillo rúnico, runa por runa. |
| `fondo-circuito.gif` / `fondo-arcano.gif` / `fondo-arcano-claro.gif` / `fondo-runico.gif` | Los fondos animados. |
| `capas.png` | Cómo se apilan fondo (propio o Wallpaper Engine), launcher y sistema. |
| `estilo-y-fondo.png` | Ajustes de estilo y de fondo; ajustes de tema. |
| `claro-oscuro.png` / `claro-oscuro-panel.png` | El tema claro y el oscuro. |
| `iconos-estilos.png` / `relojes.png` | Íconos de cada estilo; relojes digital (24/12 h) y de agujas en cada estilo. |
| `cajon.png` | Cajón de apps y ajustes del tema. |
| `ideas.png` | Buscar en todo y Modo Obra. |
| `bloqueo.png` | Fondo de bloqueo de día y de noche. |
| `android.png` | Peor caso (búsqueda y una fila de apps prendidas) con gestos y con tres botones: el espacio de abajo no se rompe. |
| `inicio-libre.png` | Inicio por defecto, con reloj de agujas, en 12 h y con todo apagado. |
| `ajustes-inicio.png` | Ajustes → Inicio y pantallas, y el Panel JB con todas las apps JB. |

Todas salen de `docs/maquetas/maquetas.py`, con datos inventados (fecha de las maquetas:
miércoles 23 de diciembre, 9:40).

## 10. Historial

- **19/12/2026:** nace la idea («un sistema operativo que no es sistema operativo») y se aclara que
  es un launcher.
- **19/12/2026:** se crea el repositorio y la primera página: tres pantallas, claro y oscuro, cajón
  y bloqueo.
- **23/12/2026:** se amplía el concepto: estilos Circuito, Arcano y Rúnico con fondos animados,
  Wallpaper Engine (fondo del sistema), íconos y relojes por estilo, buscar en todo, Modo Obra,
  compatibilidad con cualquier Android, y este documento.
- **23/12/2026 (noche):** ajustes de Javier.
  - Las apps JB vienen integradas: es la Serie JB hecha launcher.
  - Inicio minimalista con reloj centrado, clima de CABA, alarma y evento.
  - Dock con su orden (WhatsApp, Música JB, Play Store, navegador, Mercado Pago) y barra de Google
    abajo de todo, con el espacio de abajo auditado con gestos y con tres botones.
  - Calendario completo a la derecha y Panel con «Hoy» y «Para vos».
  - Arcano con un solo círculo grande, círculo alquímico en claro, variantes y la estrella que
    cambia al deslizar.
  - Rúnico con palabras protogermánicas reales: «día · sol» y «noche · luna».
- **23/12/2026 (más tarde):** el inicio libre.
  - Por defecto, solo reloj y dock (sin rectángulo); se sacó la fila de apps JB.
  - La barra de Google es opcional y viene apagada (no toca ajustes del sistema).
  - Todas las apps JB pasan al Panel JB.
  - *Ajustes → Inicio y pantallas* para prender o apagar cada parte: Panel, Calendario (completo /
    widget / apagado), páginas extra, reloj, dock, búsqueda.
  - Reloj digital 24/12 h y de agujas en cada estilo, con los números auditados para que nada los tape.
- **24/12/2026:** decisión final: **app aparte** (Serie JB queda igual en PC y celular). El launcher
  reconoce las apps JB instaladas, avisa las que faltan y las versiones nuevas. Se escribe la
  primera versión de la app.
- **24/12/2026 (mañana):** **se creó la app** (Flutter, solo Android), con todo lo de la primera
  versión de la sección 8. La compila, prueba y publica GitHub Actions en cada subida a `main`
  (los commits «Revisión: …» no publican). En los títulos del estilo Rúnico se usa el separador
  «᛫» (puntuación), nunca una runa suelta.
- **24/12/2026 (mediodía):** Javier probó la v1.0.4 y no le gustó: se comportaba como una app común
  (no estaba elegido como pantalla de inicio y el botón para elegirlo no andaba en HyperOS), los Ajustes
  estaban escondidos, y el Panel y el Calendario no se parecían a las maquetas. Decisiones:
  - **El launcher LEE un resumen de Serie JB** (cambia la decisión de la mañana): Serie JB lo comparte
    con un ContentProvider de solo lectura y permiso de firma; el launcher usa la misma llave que Serie
    JB (hubo que desinstalarlo e instalarlo una vez). Para editar, abre Serie JB justo en el lugar.
  - **«Ahora suena»** con el «Acceso a notificaciones» que da el usuario (solo para ver qué suena).
  - Panel con **Hoy / Para vos** y Calendario **a pantalla completa**, como en docs/pantallas.png y
    docs/panel-para-vos.png; el dock solo en el inicio.
  - Al abrir, la ventanita de Android **«¿Usar Launcher JB como app de inicio?»** (RoleManager), y un
    cartel en el inicio mientras no lo sea. **El ícono «Launcher JB» abre los Ajustes.**
  - APK solo de 64 bits (la mitad de pesado; Play Protect lo analiza más rápido).
- **24/12/2026 (tarde):** Play Protect **bloqueó la instalación** de la v1.0.8 («puede solicitar acceso a
  datos sensibles»): bloquea los APK que declaran el «Acceso a notificaciones». Se sacó; «Ahora suena»
  ahora se conecta al servicio de música de Música JB y Música JB Nube (MediaBrowser), sin permisos.
  Por eso muestra solo lo de esos dos reproductores.
- **24/12/2026 (noche):** con la v1.0.10 instalada, Javier marcó: íconos grandes, todo trabado, tres
  botones en vez de gestos, no encontraba el launcher para configurarlo ni desinstalarlo, los
  puntitos de pantallas encima del texto y un Panel incómodo. Cambios:
  - **Rendimiento:** sin desenfoques (tarjetas y cajón más opacos), fondo animado solo en el inicio y
    sin brillos borrosos, íconos JB ya entonados en archivos (sin capas de color), menos cuadros por
    segundo y medidas guardadas.
  - **Medidas:** todo se achica en celulares de 360 de ancho como el Redmi 14C; íconos más chicos; la
    letra del sistema se limita entre 90 % y 110 %. Las pruebas ahora usan la pantalla del Redmi.
  - **Sin puntitos** de pantallas.
  - **Launcher JB aparece entre las apps** (abre los Ajustes y se desinstala como cualquiera);
    engranaje en el Panel; arriba de los Ajustes: elegirlo, volver al de antes y **desinstalar**; un
    cartelito la primera vez explica dónde están los Ajustes.
  - **«Ahora suena»** ahora lo avisan Música JB y Música JB Nube (mensaje directo al launcher); el
    launcher ya no se conecta al reproductor (eso lo despertaba aunque no se usara).
  - **Gestos:** límite de HyperOS sin arreglo desde una app (la navegación por gestos vive dentro del
    launcher de Xiaomi); queda explicado en Ajustes.
