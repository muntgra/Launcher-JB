# Instrucciones para Claude (y cualquier IA) en este repositorio

**Launcher JB** es una pantalla de inicio (launcher) para Android que diseña Javier Boccanera:
**la Serie JB hecha launcher**, con todas sus apps «JB» integradas de fábrica (Trabajo, Gastos,
Presupuestos, Calendario, Música, Reseñas). Le da al celular estilos visuales completos
(Circuito, Arcano, Rúnico), cada uno en claro y oscuro.

## Antes de hacer cualquier cosa

1. **Leé [CONCEPTO.md](CONCEPTO.md) completo.** Es la memoria del proyecto: qué pidió Javier, qué
   se decidió, los límites de Android, las notas técnicas y los pendientes.
2. Mirá el [README.md](README.md) y las imágenes de `docs/` para ver cómo se imaginó cada pantalla.
3. Si Javier pregunta «¿te acordás de este proyecto?», resumile en castellano el estado, lo
   decidido y los pendientes de la sección 8 de CONCEPTO.md.

## Estado y reglas

- **Es un CONCEPTO.** No hay código de la app. **No empieces a implementarla hasta que Javier lo
  pida explícitamente.** Mientras tanto se trabaja sobre la página, las maquetas y CONCEPTO.md.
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

## Cuando llegue el momento de implementar

- Flutter, solo Android; compila GitHub Actions y se publica el APK en Releases (mismo sistema que
  Serie JB: ramas `revisar/…` con pruebas y capturas, y luego `main`).
- Seguir las notas técnicas de CONCEPTO.md (sección 7): actividad HOME, `<queries>`,
  `windowShowWallpaper` para Wallpaper Engine, `WallpaperManager` para el bloqueo, datos de las
  apps JB por ContentProvider con permiso de firma.
