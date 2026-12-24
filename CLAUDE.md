# Instrucciones para Claude (y cualquier IA) en este repositorio

**Launcher JB** es una pantalla de inicio (launcher) para Android que diseña Javier Boccanera.
Es **una app aparte, solo para el celular**: las apps «JB» (Serie JB, Música JB, Música JB Nube,
Reseñas JB) siguen siendo sus propias apps y el launcher las **reconoce instaladas**, avisa las que
faltan y las versiones nuevas. De Serie JB **lee un resumen de solo lectura** (agenda, lo último que
tocaste, avisos) para el Panel y el Calendario; nunca escribe nada ni sincroniza con la PC. Le da al
celular estilos visuales completos (Circuito, Arcano, Rúnico), cada uno en claro y oscuro.

## Antes de hacer cualquier cosa

1. **Leé [CONCEPTO.md](CONCEPTO.md) completo.** Es la memoria del proyecto: qué pidió Javier, qué
   se decidió, los límites de Android, las notas técnicas y los pendientes.
2. Mirá el [README.md](README.md) y las imágenes de `docs/` para ver cómo se imaginó cada pantalla.
3. Si Javier pregunta «¿te acordás de este proyecto?», resumile en castellano el estado, lo
   decidido y los pendientes de la sección 8 de CONCEPTO.md.

## Estado y reglas

- **La app existe desde el 24/12/2026** (Javier pidió crearla). Código en `lib/` y `android/`.
  Nunca meter adentro el código de Serie JB u otras apps JB: se abren como apps (con «ir directo» a
  una jornada, un presupuesto, un movimiento o un día). Sus datos solo se LEEN del resumen.
- **Prioridad: la estética.** Nada de interfaces genéricas: cada estilo tiene que sentirse propio
  (paleta, tipografía, materiales, animación).
- **El inicio, libre:** por defecto solo el reloj (con clima) y el dock de cinco **sin rectángulo
  detrás** (WhatsApp · Música JB · Play Store · navegador · Mercado Pago). **Ninguna app puesta**
  (las apps JB viven en el Panel JB; se ponen en el inicio a mano) y la **barra de Google apagada**.
  Todo (reloj, dock, búsqueda, Panel, Calendario) se prende o se apaga en *Ajustes → Inicio y
  pantallas*: son partes del launcher, no widgets. El reloj puede ser digital (24/12 h) o de agujas.
- **Nada de símbolos al azar:** las runas escriben palabras reales (ver CONCEPTO.md); los círculos
  de Arcano siguen la tradición de la magia y la alquimia europeas.
- **El espacio de abajo no se rompe nunca** (navegación → búsqueda, si está → dock → puntitos → apps puestas a mano):
  verificalo con gestos y con tres botones cada vez que cambie algo.
- **Android en general**, no solo su Xiaomi: nada que dependa de una marca. Avisá siempre de los
  límites reales (gestos en HyperOS, bloqueo no reemplazable).
- **Seguridad:** sin root, sin bloqueos falsos, permisos mínimos y explicados.
- **Respondé en castellano rioplatense**, claro y detallado.
- **Datos inventados** en maquetas y pruebas. Nunca datos reales de Javier ni de sus clientes
  (DNI, teléfono, correo, direcciones).
- **Sin logos de marcas ajenas** en las maquetas: las apps de otros usan glifos genéricos.
- **Runas:** usar el futhark completo como decoración; evitar runas sueltas o combinaciones
  asociadas a grupos extremistas (ver CONCEPTO.md, estilo Rúnico).
- Cuando se decida algo nuevo, **actualizá CONCEPTO.md** (decisiones, pendientes e historial) y,
  si cambia lo que se ve, el README y las maquetas.

## Maquetas

- Se generan con `python docs/maquetas/maquetas.py` (Playwright + Chrome; `ffmpeg` para los GIF).
  Recursos (íconos JB, tipografías OFL) en `docs/maquetas/recursos/`.
- Los estilos se definen en `PAL` (paletas) y `fondo()` (fondos animados). Todas las animaciones son
  periódicas en `L` ms para que los GIF empalmen sin salto.
- Después de regenerar, **mirá cada imagen** antes de publicar (superposiciones, textos cortados).

## Cómo se trabaja el código

- Flutter, solo Android; Flutter no está instalado en las sesiones de Claude: compila y prueba
  GitHub Actions (`.github/workflows/compilar.yml`). La rama principal es `main` y **no se crean
  ramas nuevas** (GitHub muestra el cartel de «Compare & pull request»). Cada subida a `main`
  corre el análisis, las pruebas, las capturas (rama `capturas-pruebas`) y compila el APK; **solo
  publica una versión en Releases si el asunto del último commit NO empieza con «Revisión»**. O sea:
  commits «Revisión: …» para probar; con todo en verde y las capturas revisadas, un commit vacío
  (`--allow-empty`) con el asunto en castellano que describe la versión.
- Firma fija: **la misma llave que Serie JB** (`android/app/firma-seriejb.jks`, contraseña pública
  «android»; desde el 24/12/2026). Así Android le da el permiso de firma para leer el resumen de solo
  lectura de Serie JB. NO cambiarla, o habría que desinstalar para actualizar y se perdería el permiso.
- Seguir las notas técnicas de CONCEPTO.md (sección 7): actividad HOME, `<queries>`,
  `windowShowWallpaper` para Wallpaper Engine, `WallpaperManager` para el bloqueo. Las apps JB se
  reconocen por su paquete (lib/datos/jb.dart) y se abren como cualquier app.
