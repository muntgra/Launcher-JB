# Launcher JB — documento de concepto

> **Para qué está este archivo:** es la memoria del proyecto. Reúne todo lo que se pensó y decidió
> sobre Launcher JB, lo que falta y las preguntas abiertas, para poder retomarlo en cualquier
> momento (sea Javier o una IA). Si algo cambia, se actualiza acá.
>
> **Estado (diciembre de 2026): CONCEPTO.** Solo existen la página, las maquetas y este documento.
> **Todavía no se escribió código de la app**, y no se empieza hasta que Javier lo pida.

---

## 1. La idea en una línea

Una **pantalla de inicio (launcher) propia para Android** que junte todas las apps JB en una
colección y le dé al celular **una estética completa y cambiable** (estilos Circuito, Arcano y
Rúnico, cada uno en claro y oscuro), con el calendario siempre a mano y paneles con funciones de
las apps JB. **La prioridad es la estética.**

## 2. De dónde viene (lo que pidió Javier)

- Instaló Serie JB en el celular y las apps quedaron sueltas en la pantalla de inicio, «medio
  feo, aburrido, raro». Quiere algo que integre todo de forma linda y cómoda.
- Primero lo imaginó como «un sistema operativo que no es sistema operativo». Se aclaró que lo que
  quería es un **launcher** (Clean Master no lo era, pero su misma empresa tenía CM Launcher).
- Quiere una **colección de todas sus apps JB** (Serie JB, Música JB, Reseñas JB y las futuras). Las
  secciones de Serie JB no se instalan aparte: para eso está Serie JB.
- Distribución pensada por él:
  - **Inicio (la primera pantalla):** arriba de todo un reloj con día, fecha y mes, y mucho espacio
    para apps.
  - **A la derecha:** una pantalla completa con el **calendario**. Como es un launcher, puede ser
    la app de calendario entera y no solo un widget.
  - **A la izquierda:** como esos celulares que muestran noticias o publicidad al deslizar, pero con
    **funciones integradas de sus apps**: la agenda, «lo último que retoqué», etc.
- **Claro, oscuro y automático** en todo el celular, que afecte al inicio y al bloqueo y cambie
  según el horario.
- **Estilos estéticos**, no solo colores:
  - **cibernético** (el primero que se diseñó);
  - **mágico**: runas nórdicas, círculos geométricos de magia europea, grimorios;
  - ambos **animados**.
- **Fondos animados**, más opciones de fondo y que no haya problema con **Wallpaper Engine** (lo
  tiene en Steam y lo puede sincronizar con el celular).
- **Que sirva para Android en general**, no solo para su Xiaomi: si algún día se compra un Samsung,
  tiene que funcionar igual.
- **Seguridad primero**, pero si el launcher no trae problemas, priorizar la estética.
- Todo esto tiene que **quedar guardado en GitHub** para retomarlo aunque él se olvide.

## 3. Decisiones tomadas

| Tema | Decisión |
|---|---|
| Qué es | Launcher (app de inicio) para Android. Nada de ROMs ni root. |
| Repositorio | `muntgra/Launcher-JB`, aparte de Serie JB. |
| Tecnología | Flutter (como las demás apps JB). Solo Android. Compila GitHub Actions; se publica el APK en Releases. |
| Plataformas | **Cualquier Android**, sin depender de una marca. Celular actual: Xiaomi Redmi 14C (HyperOS 3, Android 16). |
| Pantallas | Panel JB (izquierda) · **Inicio** (centro, la primera) · Calendario (derecha). Cajón de apps deslizando hacia arriba. |
| Colección | Serie JB y sus secciones, Música JB, Reseñas JB y lugares libres («Próxima») para apps futuras. |
| Estilos | **Circuito** (cibernético), **Arcano** (círculos mágicos, grimorio), **Rúnico** (runas nórdicas, aurora). Cada uno en claro y oscuro. |
| Qué cambia un estilo | Fondo animado, paleta, tipografías, marco de íconos de otras apps, tinte de íconos JB y reloj. |
| Tema | Claro · Oscuro · Automático (por horario propio, o siguiendo el modo oscuro programado de Android). Independiente del estilo. |
| Fondo | Opciones: animado del estilo, fijo del estilo, foto propia (con velo del tema), **fondo del sistema** (Wallpaper Engine o cualquier fondo animado de Android). |
| Bloqueo | **No se reemplaza** (Android no lo permite y los bloqueos falsos son inseguros). Solo se tematiza: el fondo cambia con estilo y tema. |
| Íconos de otras apps | Dibujo en un color sobre el marco del estilo (se puede apagar). Nunca se dibujan logos de marcas ajenas en las maquetas. |
| Batería | Animación pausada cuando no se ve, con ahorro de batería o con una app encima. Movimiento regulable: Quieto · Suave · Vivo. |

## 4. Estilos en detalle

### Circuito (cibernético)
- **Oscuro:** negro azulado (#09090B), brillo azul arriba a la derecha, trazas finas tipo plano
  eléctrico con nodos. **Animación:** pulsos de luz que recorren las trazas y nodos que laten.
- **Claro:** blanco frío con trazas azules.
- **Tipografía:** Inter (reloj fino, 300). **Acento:** azul #60A5FA / #2563EB.
- **Íconos:** vidrio oscuro / blanco. **Reloj:** digital con dos puntos en azul y línea de luz.

### Arcano (magia europea, grimorio)
- **Oscuro:** violeta profundo (#0c0816) con brillo violeta y magenta. Dos círculos de
  transmutación dorados: anillos, texto latino (*IGNIS · AQUA · TERRA · AER · LUX · UMBRA*),
  heptagrama {7/3} con orbes y hexagrama. **Animación:** las capas giran en sentidos opuestos y el
  polvo dorado sube.
- **Claro:** **pergamino** (#F3EAD7) con viñeta, tinta sepia y renglones de libro.
- **Tipografía:** Cormorant Garamond (reloj y fecha en cursiva) y Cinzel (títulos en versalitas).
  **Acento:** oro #E3BC57 / sepia #8B5A1C.
- **Íconos:** medallones redondos con doble filete dorado. Íconos JB teñidos a violeta.
- **Reloj alternativo:** esfera con números romanos dentro de un círculo mágico.

### Rúnico (nórdico)
- **Oscuro:** noche polar (#061014) con **aurora boreal** (turquesa, verde y violeta), montañas,
  nieve que cae y un **anillo con las 24 runas del futhark antiguo** (ᚠᚢᚦᚨᚱᚲᚷᚹᚺᚾᛁᛃᛇᛈᛉᛊᛏᛒᛖᛗᛚᛜᛞᛟ)
  asomando detrás de las montañas. **Animación:** la aurora ondula, la nieve cae y las runas se
  encienden una por una en ola.
- **Claro:** **escarcha**: cielo pálido, montañas nevadas, runas en azul acero.
- **Tipografía:** Cinzel (letras talladas) y Noto Sans Runic. **Acento:** turquesa #5EEAD4 / azul acero #1F6F8B.
- **Íconos:** piedra con escarcha y brillo turquesa. Íconos JB teñidos a turquesa.
- **Reloj alternativo:** anillo de runas con la hora en el centro.
- **Cuidado:** usar el futhark completo como decoración. **No** usar runas sueltas o combinaciones
  apropiadas por grupos extremistas (por ejemplo, la sowilo doble, o la othala con «patas» o
  aislada como emblema).

## Ideas para más estilos

Ninguna está decidida; quedan anotadas por si Javier quiere sumar:
- **Forja / Taller eléctrico:** metal, chispas, tableros y cables (muy de su oficio).
- **Souls / Gótico:** piedra, velas, hogueras, ceniza (por su gusto por los juegos de FromSoftware).
- **Minimal:** sin fondo animado, solo color y tipografía; ideal para ahorrar batería.
- **Estelar:** constelaciones que se dibujan solas.

## 5. Pantallas y funciones

- **Inicio:** reloj del estilo, chips (próximo evento de la agenda, clima), colección JB, apps,
  indicador de páginas y dock (teléfono, mensajes, Serie JB, Música JB, cámara).
- **Calendario (derecha):** mes con puntos por tipo (trabajos, cumpleaños, recordatorios,
  feriados), hoy marcado, lista «Hoy y lo próximo», botones *Hoy* y *+ Evento*. Lee los datos del
  Calendario de Serie JB.
- **Panel JB (izquierda):** accesos rápidos (Nueva jornada, Anotar gasto, Nuevo presupuesto, Nuevo
  evento), reproductor de Música JB, agenda del día, «Lo último que tocaste», «Para revisar».
- **Cajón de apps:** alfabético, con filtros (JB, Trabajo, Comunicación, Dinero, Ocio, Herramientas).
- **Buscar en todo:** apps, contactos, jornadas, presupuestos, eventos y cobros de Serie JB, más
  acciones (llamar, cómo llegar, nuevo presupuesto para ese cliente).
- **Modo Obra (opcional):** por horario o manual. Muestra el trabajo de ahora (cómo llegar, llamar,
  empezar jornada), la lista de materiales y solo las apps de la obra; oculta juegos y redes hasta
  que termina, con opción «Mostrar igual».
- **Ajustes:**
  - **Tema:** claro, oscuro, automático y horario.
  - **Estilo:** tarjetas con vista previa de cada estilo.
  - **Fondo:** de dónde sale, movimiento y pausa con ahorro de batería.
  - **Bloqueo y extras:** fondo de bloqueo automático e íconos de otras apps.

## 6. Límites conocidos (Android)

- **Xiaomi / HyperOS:** los gestos de navegación están atados al launcher de fábrica. Con un
  launcher propio, HyperOS fuerza la **barra de tres botones**, y la pantalla de recientes sigue
  siendo la de Xiaomi. Hay trucos (segundo espacio, apps de gestos con ADB), pero son frágiles y en
  Android 16 andan peor. El launcher tiene que dejar ese espacio libre.
  En Samsung (desde One UI 2.5) y en la mayoría de las marcas, los gestos funcionan con launchers
  de terceros.
- **Pantalla de bloqueo:** no se puede reemplazar. Solo se cambia su fondo (WallpaperManager con
  `FLAG_LOCK`). Que el bloqueo muestre fondos animados depende de cada marca; si no se puede, va la
  versión fija.
- **Barra de estado y panel de notificaciones:** son del sistema.
- **Modo oscuro del sistema:** una app común no lo puede cambiar. El launcher tiene su propio
  automático, o sigue al programado de Android.
- **Globitos sobre los íconos:** necesitan el permiso de acceso a notificaciones (opcional).

## 7. Notas técnicas para cuando se implemente

- **Ser launcher:** en `AndroidManifest.xml`, actividad con `intent-filter` `MAIN` +
  `category.HOME` + `category.DEFAULT`, `launchMode="singleTask"` y que no se cierre con «atrás».
- **Listar apps:** en Android 11 y posteriores, declarar `<queries>` con el intent
  `MAIN/LAUNCHER`; abrirlas por su intent de lanzamiento. Escuchar instalaciones y
  desinstalaciones para actualizar el cajón.
- **Fondo del sistema / Wallpaper Engine:** usar un tema de ventana transparente con
  `android:windowShowWallpaper="true"` y fondo transparente en Flutter. Así se ve el fondo animado
  que el usuario tenga puesto (Wallpaper Engine u otro). Se puede pasar el desplazamiento entre
  páginas al fondo con `WallpaperManager.setWallpaperOffsets` para el efecto de paralaje.
- **Fondos animados propios:** dos caminos posibles.
  1. Dibujarlos **dentro del launcher**, en Flutter (CustomPainter/shaders), lo más simple.
  2. Además, ofrecerlos como **fondo animado del sistema** (un `WallpaperService` en Kotlin), para
     que también se vean detrás de otras apps y, donde la marca lo permita, en el bloqueo.
  Pausar siempre la animación cuando no se ve.
- **Fondo de bloqueo automático:** generar la imagen fija del estilo (clara u oscura) y aplicarla
  con `WallpaperManager.setBitmap(..., FLAG_LOCK)` cuando cambia el tema. Para el cambio por
  horario, usar WorkManager o una alarma.
- **Datos de las apps JB:** cada app guarda sus datos en su carpeta privada. Para mostrarlos en el
  launcher hay que exponerlos: un `ContentProvider` de solo lectura en Serie JB, Música JB y
  Reseñas JB, protegido con un permiso de firma, ya que todas las apps JB se firman con la misma
  clave. La alternativa es un resumen que cada app escriba en una carpeta compartida. A decidir.
- **Accesos a secciones:** Serie JB ya tiene accesos directos por sección; el launcher los abre
  por intent.
- **Abrir pantallas de Serie JB desde el Panel** (Nueva jornada, Anotar gasto…): Serie JB tiene
  que aceptar intents o enlaces internos para esas pantallas. Hoy no existen.
- **Tipografías:** Inter, Cinzel, Cormorant Garamond y Noto Sans Runic, todas con licencia OFL
  (van incluidas en la app).
- **Pruebas:** capturas automáticas de cada pantalla en cada estilo y tema, como en Serie JB
  (golden tests en CI).

## 8. Pendientes y preguntas abiertas

- [ ] Que Javier revise las maquetas y diga qué cambiar (colores, orden, qué va en cada pantalla).
- [ ] Decidir si se suman más estilos (ver ideas) y cuáles primero.
- [ ] ¿El estilo cambia también por horario? (Por ejemplo, Rúnico de noche y Circuito de día.)
- [ ] ¿Qué apps van en el dock y en «Apps» por defecto?
- [ ] ¿Clima en el inicio? Necesitaría internet y una fuente de datos: definir cuál o sacarlo.
- [ ] ¿Modo Obra sí o no? ¿Con qué horario?
- [ ] Cómo comparte datos cada app JB con el launcher (ContentProvider o archivo de resumen).
- [ ] Probar en el Redmi 14C cómo se lleva HyperOS con el launcher (botones, recientes, carrusel de fondos).
- [ ] Revisar que las apps JB acepten abrirse directo en una pantalla (para los accesos rápidos).

## 9. Imágenes de la página (docs/)

| Archivo | Qué muestra |
|---|---|
| `banner.png` | Portada: logo, frase y el inicio en los tres estilos. |
| `pantallas.png` | Panel ← Inicio → Calendario (Circuito oscuro). |
| `estilos.png` / `estilos-claro.png` | El inicio en los tres estilos, en oscuro y en claro. |
| `arcano.png` / `runico.png` | Panel, calendario y bloqueo en cada estilo. |
| `fondo-circuito.gif` / `fondo-arcano.gif` / `fondo-runico.gif` | Los fondos animados. |
| `capas.png` | Cómo se apilan fondo (propio o Wallpaper Engine), launcher y sistema. |
| `estilo-y-fondo.png` | Ajustes de estilo y de fondo; ajustes de tema. |
| `claro-oscuro.png` / `claro-oscuro-panel.png` | El tema claro y el oscuro. |
| `iconos-estilos.png` / `relojes.png` | Íconos y relojes de cada estilo. |
| `cajon.png` | Cajón de apps y ajustes del tema. |
| `ideas.png` | Buscar en todo y Modo Obra. |
| `bloqueo.png` | Fondo de bloqueo de día y de noche. |
| `android.png` | Con gestos (la mayoría) y con tres botones (Xiaomi). |

Todas salen de `docs/maquetas/maquetas.py`, con datos inventados.

## 10. Historial

- **19/12/2026:** nace la idea («un sistema operativo que no es sistema operativo») y se aclara que
  es un launcher.
- **19/12/2026:** se crea el repositorio y la primera página: tres pantallas, claro y oscuro, cajón
  y bloqueo.
- **23/12/2026:** se amplía el concepto: estilos Circuito, Arcano y Rúnico con fondos animados,
  Wallpaper Engine (fondo del sistema), íconos y relojes por estilo, buscar en todo, Modo Obra,
  compatibilidad con cualquier Android, y este documento.
