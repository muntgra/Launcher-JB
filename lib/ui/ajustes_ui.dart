// ═══════════════════════════════════════════════════════════════════════════════════════════
//  AJUSTES DEL LAUNCHER
// ═══════════════════════════════════════════════════════════════════════════════════════════
//  Se abren manteniendo apretado un lugar libre del inicio, o con el engranaje del cajón.
//  Todo lo del inicio son PARTES del launcher (no widgets) y se prenden o apagan acá:
//   Estilo · Tema · Fondo  → cómo se ve (los cambios se ven al instante, hasta en esta pantalla)
//   Inicio y pantallas     → Panel JB, Calendario, reloj (digital/agujas/apagado, 24 h), clima y
//                            su ciudad, próxima alarma, dock y sus cinco apps, barra de búsqueda,
//                            nombres debajo de los íconos, apps puestas en el inicio
//   Apps JB                → avisos de versiones nuevas y qué versión tiene cada una
//   Launcher JB            → elegirlo como pantalla de inicio y los límites reales de Android
// ═══════════════════════════════════════════════════════════════════════════════════════════
import 'package:flutter/material.dart';

import '../datos/ajustes.dart';
import '../datos/jb.dart';
import '../datos/sistema.dart';
import '../estilo/fondos.dart';
import '../estilo/paletas.dart';
import 'comunes.dart';

Route<void> rutaAjustes(Lj lj) => PageRouteBuilder<void>(
      transitionDuration: const Duration(milliseconds: 260),
      pageBuilder: (c, a, b) => PantallaAjustes(base: lj),
      transitionsBuilder: (c, a, b, hijo) => FadeTransition(
        opacity: CurvedAnimation(parent: a, curve: Curves.easeOut),
        child: SlideTransition(position: Tween(begin: const Offset(.06, 0), end: Offset.zero).animate(CurvedAnimation(parent: a, curve: Curves.easeOutCubic)), child: hijo),
      ),
    );

class PantallaAjustes extends StatefulWidget {
  const PantallaAjustes({super.key, required this.base, this.faseFija});
  final Lj base;
  final double? faseFija;
  @override
  State<PantallaAjustes> createState() => _PantallaAjustesState();
}

class _PantallaAjustesState extends State<PantallaAjustes> with WidgetsBindingObserver {
  bool? _esInicio;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _revisarInicio();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    // Al volver de los ajustes de Android, ver si ya quedó elegido como inicio.
    if (s == AppLifecycleState.resumed) _revisarInicio();
  }

  Future<void> _revisarInicio() async {
    final e = await widget.base.sistema.esInicio();
    if (mounted) setState(() => _esInicio = e);
  }

  @override
  Widget build(BuildContext context) {
    final b = widget.base;
    return ListenableBuilder(
      listenable: Listenable.merge([b.ajustes, b.jb, b.lanzador, b.clima, b.resumen, b.musica]),
      builder: (c, _) {
        final a = b.ajustes;
        final p = paletaDe(a.estilo, a.tema, b.ahora.valor);
        return b.con(
          paleta: p,
          child: Theme(
            data: p.tema,
            child: Builder(builder: (c) => _cuerpo(c, p, a)),
          ),
        );
      },
    );
  }

  Widget _cuerpo(BuildContext context, Paleta p, Ajustes a) {
    final lj = Lj.of(context);
    final m = MediaQuery.of(context);
    return Scaffold(
      backgroundColor: p.bg,
      body: Stack(children: [
        Positioned.fill(
          child: a.fondo == 'sistema'
              ? const SizedBox()
              : FondoAnimado(paleta: p, variante: varianteDe(p, a.varianteArcano, a.varianteRunico), pagina: 1, animado: false, faseFija: widget.faseFija ?? .15),
        ),
        Positioned.fill(child: ColoredBox(color: p.bg.withValues(alpha: a.fondo == 'sistema' ? .9 : .55))),
        ListView(
          padding: EdgeInsets.fromLTRB(16, m.viewPadding.top + 8, 16, m.viewPadding.bottom + 30),
          children: [
            Row(children: [
              IconButton(onPressed: () => Navigator.of(context).maybePop(), tooltip: 'Volver', icon: Icon(Icons.arrow_back_rounded, color: p.fuerte)),
              const SizedBox(width: 4),
              Text(p.circuito ? 'Ajustes' : 'AJUSTES',
                  style: p.circuito ? p.texto(26, peso: FontWeight.w300) : TextStyle(fontFamily: 'Cinzel', fontSize: 22, fontWeight: FontWeight.w600, letterSpacing: 3, color: p.fuerte)),
            ]),
            if (_esInicio == false) ...[const SizedBox(height: 8), _AvisoInicio(alTocar: _elegirInicio)],
            const TituloGrupo('Estilo'),
            for (final e in nombresEstilo.keys) _TarjetaEstilo(e, elegido: a.estilo == e, alElegir: () => a.estilo = e),
            const TituloGrupo('Tema'),
            Vidrio(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Opciones({'auto': 'Automático', 'claro': 'Claro', 'oscuro': 'Oscuro'}, a.tema, (v) => a.tema = v),
                const SizedBox(height: 8),
                Text(a.tema == 'auto' ? 'Claro de 7 a 19 h y oscuro de noche.' : 'Siempre ${a.tema}.', style: p.texto(12.5, color: p.tenue)),
              ]),
            ),
            const TituloGrupo('Fondo'),
            Vidrio(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Opciones({'animado': 'Del estilo, animado', 'fijo': 'Del estilo, quieto', 'sistema': 'El del celular'}, a.fondo, (v) => a.fondo = v),
                const SizedBox(height: 8),
                Text(
                    a.fondo == 'sistema'
                        ? 'Se ve el fondo de pantalla de Android, también los animados de Wallpaper Engine. El launcher pone encima solo sus partes.'
                        : a.fondo == 'fijo'
                            ? 'El dibujo del estilo, sin movimiento (gasta menos batería).'
                            : 'Se mueve solo mientras ves el inicio; con otra app abierta o la pantalla apagada, se detiene.',
                    style: p.texto(12.5, color: p.tenue, alto: 1.35)),
                if (a.fondo == 'animado') ...[
                  const SizedBox(height: 14),
                  Text('Movimiento', style: p.texto(14, peso: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Opciones({'suave': 'Suave', 'vivo': 'Vivo'}, a.movimiento, (v) => a.movimiento = v),
                ],
                if (a.fondo != 'sistema' && a.estilo == 'arcano') ...[
                  const SizedBox(height: 14),
                  Text('Círculo', style: p.texto(14, peso: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Opciones({'auto': 'Según la hora', 'mayor': 'Círculo mayor', 'alquimico': 'Alquímico', 'dos': 'Dos círculos'}, a.varianteArcano, (v) => a.varianteArcano = v),
                  const SizedBox(height: 6),
                  Text('Según la hora: el círculo mayor de la magia de noche y el alquímico de día.', style: p.texto(12.5, color: p.tenue)),
                ],
                if (a.fondo != 'sistema' && a.estilo == 'runico') ...[
                  const SizedBox(height: 14),
                  Text('Anillo de runas', style: p.texto(14, peso: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Opciones({'palabras': 'Palabras', 'futhark': 'Futhark completo'}, a.varianteRunico, (v) => a.varianteRunico = v),
                  const SizedBox(height: 6),
                  Text(
                      a.varianteRunico == 'palabras'
                          ? 'En protogermánico: de día «dagaz sowilō» (día · sol), de noche «nahts mēnō» (noche · luna).'
                          : 'Las 24 runas del futhark antiguo, en orden.',
                      style: p.texto(12.5, color: p.tenue, alto: 1.35)),
                ],
              ]),
            ),
            const TituloGrupo('Inicio y pantallas'),
            Vidrio(
              padding: const EdgeInsets.fromLTRB(16, 8, 10, 8),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Interruptor('Panel JB a la izquierda', a.panel, (v) => a.panel = v, detalle: 'Tus apps JB, tu día (Hoy) y tus avisos (Para vos)'),
                const SizedBox(height: 6),
                Text('Calendario a la derecha', style: p.texto(15, peso: FontWeight.w600)),
                const SizedBox(height: 8),
                Opciones({'completo': 'Completo', 'widget': 'Widget en una página', 'apagado': 'Apagado'}, a.calendario ? a.calendarioModo : 'apagado', (v) {
                  if (v == 'apagado') {
                    a.calendario = false;
                  } else {
                    a.calendarioModo = v;
                    a.calendario = true;
                  }
                }),
                const SizedBox(height: 6),
                Text(
                    !a.calendario
                        ? 'Sin pantalla de Calendario.'
                        : a.calendarioModo == 'widget'
                            ? 'El widget del Calendario JB de Serie JB, en toda la pantalla.'
                            : 'El mes con los puntitos de cada día y «Hoy y lo próximo», con tu agenda de Serie JB.',
                    style: p.texto(12.5, color: p.tenue, alto: 1.35)),
                const SizedBox(height: 8),
                const SizedBox(height: 6),
                Text('Reloj', style: p.texto(15, peso: FontWeight.w600)),
                const SizedBox(height: 8),
                Opciones({'digital': 'Digital', 'agujas': 'De agujas', 'apagado': 'Sin reloj'}, a.reloj, (v) => a.reloj = v),
                if (a.reloj != 'apagado') ...[
                  const SizedBox(height: 4),
                  Interruptor('Formato de 24 horas', a.hora24, (v) => a.hora24 = v, detalle: a.hora24 ? '21:40' : '9:40 p. m.'),
                  Interruptor('Clima', a.clima, (v) {
                    a.clima = v;
                    if (v) lj.clima.actualizar();
                  }, detalle: 'Temperatura, estado del cielo, máxima y mínima'),
                  if (a.clima)
                    _Fila('Ciudad del clima', a.ciudad.nombre, Icons.location_city_rounded, () => _elegirCiudad(context)),
                  Interruptor('Próxima alarma', a.alarma, (v) => a.alarma = v, detalle: 'La que está puesta en el reloj del celular'),
                ],
                const Divider(height: 18),
                Interruptor('Dock', a.dock, (v) => a.dock = v, detalle: 'Las cinco de abajo, sin rectángulo detrás'),
                if (a.dock) _Fila('Apps del dock', 'Tocá una para cambiarla', Icons.view_column_rounded, null, abajo: const _EditorDock()),
                Interruptor('Barra de búsqueda', a.busqueda, (v) => a.busqueda = v, detalle: 'Abajo de todo: buscar, dictar y Lens'),
                Interruptor('Nombres debajo de los íconos', a.nombres, (v) => a.nombres = v),
                _Fila('Apps puestas en el inicio', a.inicioApps.isEmpty ? 'Ninguna. Mantené apretada una app → «Poner en el inicio».' : '${a.inicioApps.length}',
                    Icons.grid_view_rounded, a.inicioApps.isEmpty ? null : () => a.inicioApps = const [],
                    accion: a.inicioApps.isEmpty ? null : 'Sacar todas'),
              ]),
            ),
            const TituloGrupo('Apps JB'),
            Vidrio(
              padding: const EdgeInsets.fromLTRB(16, 8, 10, 12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                _Fila('Tu agenda de Serie JB', _textoResumen(lj.resumen.estado), Icons.event_note_rounded, null),
                _Fila('Ahora suena', lj.musica.permiso ? 'Con permiso: el Panel muestra lo que está sonando' : 'Falta el «Acceso a notificaciones» (solo para ver qué suena)',
                    Icons.music_note_rounded, lj.musica.permiso ? null : lj.sistema.permisoMusica,
                    accion: lj.musica.permiso ? null : 'Permitir'),
                Interruptor('Avisar las versiones nuevas', a.avisarVersiones, (v) => a.avisarVersiones = v, detalle: 'Se fija en GitHub al abrir y cada 6 horas'),
                for (final prod in productosJb) _FilaVersion(prod),
                const SizedBox(height: 8),
                BotonAcento(lj.jb.revisando ? 'Buscando…' : 'Buscar novedades ahora', chico: true, secundario: true, icono: Icons.refresh_rounded,
                    onTap: lj.jb.revisando ? null : () => lj.jb.revisarVersiones(forzar: true)),
              ]),
            ),
            const TituloGrupo('Launcher JB'),
            Vidrio(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                _Fila(
                    'Pantalla de inicio',
                    _esInicio == null
                        ? '…'
                        : _esInicio!
                            ? 'Launcher JB es tu pantalla de inicio'
                            : 'Todavía no está elegido',
                    Icons.home_outlined,
                    _elegirInicio,
                    accion: 'Cambiar'),
                const SizedBox(height: 10),
                Text('Para volver al launcher de fábrica, elegilo en «Pantalla de inicio» o desinstalá Launcher JB: Android vuelve solo al de siempre.',
                    style: p.texto(12.5, color: p.tenue, alto: 1.4)),
                const SizedBox(height: 10),
                Text('Límites de Android: en algunos celulares (por ejemplo Xiaomi con HyperOS) la navegación por gestos solo anda con el launcher de fábrica; con otro, Android pasa a los tres botones de abajo. La pantalla de bloqueo no se puede reemplazar.',
                    style: p.texto(12.5, color: p.tenue, alto: 1.4)),
                const SizedBox(height: 10),
                Text('Versión ${lj.jb.versionInstalada(launcherJb)?.nombre ?? '—'}', style: p.texto(12, peso: FontWeight.w600, color: p.suave)),
              ]),
            ),
          ],
        ),
      ]),
    );
  }

  Future<void> _elegirInicio() async {
    final es = await widget.base.sistema.pedirInicio();
    if (mounted) setState(() => _esInicio = es);
  }

  static String _textoResumen(String e) => switch (e) {
        'ok' => 'Conectada: el Panel y el Calendario muestran tu agenda (solo lectura)',
        'noInstalada' => 'Serie JB no está instalada',
        'viejo' => 'Actualizá Serie JB para ver tu agenda acá',
        'sinPermiso' => 'Sin permiso: desinstalá y volvé a instalar Launcher JB (después de actualizar Serie JB)',
        'cargando' => 'Leyendo…',
        _ => 'No se pudo leer: abrí Serie JB una vez',
      };

  Future<void> _elegirCiudad(BuildContext context) {
    final lj = Lj.of(context);
    return hoja(context, (c) => _BuscadorCiudad(lj: lj));
  }
}

class _AvisoInicio extends StatelessWidget {
  const _AvisoInicio({required this.alTocar});
  final VoidCallback alTocar;
  @override
  Widget build(BuildContext context) {
    final p = Lj.of(context).paleta;
    return Vidrio(
      child: Row(children: [
        Icon(Icons.home_rounded, color: p.acento),
        const SizedBox(width: 12),
        Expanded(child: Text('Para usarlo de verdad, elegí Launcher JB como pantalla de inicio.', style: p.texto(13.5, peso: FontWeight.w600, alto: 1.35))),
        const SizedBox(width: 8),
        BotonAcento('Elegir', chico: true, onTap: alTocar),
      ]),
    );
  }
}

class _TarjetaEstilo extends StatelessWidget {
  const _TarjetaEstilo(this.estilo, {required this.elegido, required this.alElegir});
  final String estilo;
  final bool elegido;
  final VoidCallback alElegir;
  @override
  Widget build(BuildContext context) {
    final lj = Lj.of(context);
    final p = lj.paleta;
    final muestraO = paletaFija(estilo, true), muestraC = paletaFija(estilo, false);
    Widget muestra(Paleta m) => ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: SizedBox(
            width: 46,
            height: 82,
            child: IgnorePointer(child: FondoAnimado(paleta: m, variante: varianteDe(m, 'auto', 'palabras'), pagina: 1, animado: false, faseFija: .15)),
          ),
        );
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GestureDetector(
        onTap: alElegir,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(p.arcano ? 18 : 22), border: Border.all(color: elegido ? p.acento : Colors.transparent, width: 2)),
          child: Vidrio(
            padding: const EdgeInsets.all(10),
            child: Row(children: [
              muestra(muestraO),
              const SizedBox(width: 6),
              muestra(muestraC),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(nombresEstilo[estilo]!,
                      style: estilo == 'circuito'
                          ? TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w300, fontSize: 22, color: p.fuerte)
                          : estilo == 'arcano'
                              ? TextStyle(fontFamily: 'Cormorant', fontWeight: FontWeight.w600, fontSize: 24, color: p.fuerte)
                              : TextStyle(fontFamily: 'Cinzel', fontSize: 19, letterSpacing: 1.5, color: p.fuerte)),
                  const SizedBox(height: 3),
                  Text(descripcionEstilo[estilo]!, style: p.texto(12.5, color: p.suave, alto: 1.35)),
                ]),
              ),
              Icon(elegido ? Icons.check_circle_rounded : Icons.circle_outlined, color: elegido ? p.acento : p.tenue),
            ]),
          ),
        ),
      ),
    );
  }
}

class _Fila extends StatelessWidget {
  const _Fila(this.titulo, this.detalle, this.icono, this.onTap, {this.accion, this.abajo});
  final String titulo, detalle;
  final IconData icono;
  final VoidCallback? onTap;
  final String? accion;
  final Widget? abajo;
  @override
  Widget build(BuildContext context) {
    final p = Lj.of(context).paleta;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(icono, size: 20, color: p.acento),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(titulo, style: p.texto(15, peso: FontWeight.w600)),
                Text(detalle, style: p.texto(12.5, color: p.tenue, alto: 1.3)),
              ]),
            ),
            if (accion != null) Padding(padding: const EdgeInsets.only(right: 6), child: Text(accion!, style: p.texto(12.5, peso: FontWeight.w700, color: p.acento))),
            if (accion == null && onTap != null) Icon(Icons.chevron_right_rounded, color: p.tenue),
          ]),
          if (abajo != null) Padding(padding: const EdgeInsets.only(top: 12), child: abajo),
        ]),
      ),
    );
  }
}

const _nombreDeFabrica = {'whatsapp': 'WhatsApp', 'musica': 'Música JB', 'playstore': 'Play Store', 'navegador': 'Navegador', 'mercadopago': 'Mercado Pago'};

/// Las cinco del dock: tocar una para elegir otra app, dejar el lugar libre o volver a la de fábrica.
class _EditorDock extends StatelessWidget {
  const _EditorDock();
  @override
  Widget build(BuildContext context) {
    final lj = Lj.of(context);
    final p = lj.paleta;
    final claves = lj.ajustes.dockApps;
    return Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
      for (var i = 0; i < 5; i++)
        GestureDetector(
          onTap: () => _elegir(context, i),
          child: Column(children: [
            SizedBox(
              width: 46,
              height: 46,
              child: switch (lj.lanzador.resolverDock(claves[i])) {
                final AppInfo a => IconoApp(a, tam: 46),
                null => DecoratedBox(
                    decoration: BoxDecoration(borderRadius: BorderRadius.circular(p.radioIcono(46)), border: Border.all(color: p.tenue.withValues(alpha: .6))),
                    child: Icon(Icons.add_rounded, color: p.tenue)),
              },
            ),
            const SizedBox(height: 4),
            Text('${i + 1}', style: p.texto(11, color: p.tenue)),
          ]),
        ),
    ]);
  }

  Future<void> _elegir(BuildContext context, int i) {
    final lj = Lj.of(context);
    return hoja(context, (c) {
      final p = lj.paleta;
      void poner(String k) {
        final l = [...lj.ajustes.dockApps];
        l[i] = k;
        lj.ajustes.dockApps = l;
        Navigator.pop(c);
      }

      final fabrica = dockDeFabrica[i];
      return SizedBox(
        height: MediaQuery.sizeOf(c).height * .62,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text('Lugar ${i + 1} del dock', style: p.texto(17, peso: FontWeight.w700)),
          const SizedBox(height: 6),
          OpcionHoja(Icons.restart_alt_rounded, 'La de fábrica: ${_nombreDeFabrica[fabrica]}', () => poner(fabrica)),
          OpcionHoja(Icons.crop_square_rounded, 'Dejar el lugar libre', () => poner('')),
          const Divider(),
          Expanded(
            child: ListView.builder(
              itemCount: lj.lanzador.apps.length,
              itemBuilder: (c2, j) {
                final a = lj.lanzador.apps[j];
                return InkWell(
                  onTap: () => poner(a.clave),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 7),
                    child: Row(children: [IconoApp(a, tam: 36), const SizedBox(width: 14), Expanded(child: Text(a.nombre, style: p.texto(14.5, peso: FontWeight.w600)))]),
                  ),
                );
              },
            ),
          ),
        ]),
      );
    });
  }
}

class _FilaVersion extends StatelessWidget {
  const _FilaVersion(this.prod);
  final ProductoJb prod;
  @override
  Widget build(BuildContext context) {
    final lj = Lj.of(context);
    final p = lj.paleta;
    final v = lj.jb.versionInstalada(prod), u = lj.jb.ultima(prod);
    final nueva = lj.jb.hayNueva(prod);
    final estado = v == null ? 'No instalada' : 'Instalada ${v.nombre.isEmpty ? v.codigo : v.nombre}';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(shape: BoxShape.circle, color: v == null ? p.tenue : nueva ? const Color(0xFFF59E0B) : p.verde)),
        const SizedBox(width: 10),
        Expanded(child: Text(prod.nombre, style: p.texto(14, peso: FontWeight.w600))),
        Text(u == null ? estado : '$estado · última 1.0.$u', style: p.texto(12, color: nueva ? p.ambar : p.tenue)),
      ]),
    );
  }
}

class _BuscadorCiudad extends StatefulWidget {
  const _BuscadorCiudad({required this.lj});
  final Lj lj;
  @override
  State<_BuscadorCiudad> createState() => _BuscadorCiudadState();
}

class _BuscadorCiudadState extends State<_BuscadorCiudad> {
  final _t = TextEditingController();
  List<({String nombre, String detalle, double lat, double lon})> _res = const [];
  bool _buscando = false;

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  Future<void> _buscar() async {
    setState(() => _buscando = true);
    final r = await widget.lj.clima.buscarCiudad(_t.text);
    if (mounted) {
      setState(() {
        _res = r;
        _buscando = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.lj.paleta;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text('Ciudad del clima', style: p.texto(17, peso: FontWeight.w700)),
        const SizedBox(height: 10),
        TextField(
          controller: _t,
          autofocus: true,
          textInputAction: TextInputAction.search,
          onSubmitted: (_) => _buscar(),
          style: p.texto(15),
          decoration: InputDecoration(
            hintText: 'Por ejemplo: Rosario, Córdoba, Mar del Plata',
            hintStyle: p.texto(14, color: p.tenue),
            suffixIcon: IconButton(onPressed: _buscar, tooltip: 'Buscar', icon: Icon(Icons.search_rounded, color: p.acento)),
          ),
        ),
        const SizedBox(height: 8),
        if (_buscando) Padding(padding: const EdgeInsets.all(12), child: Center(child: CircularProgressIndicator(color: p.acento))),
        OpcionHoja(Icons.restart_alt_rounded, 'CABA (la de fábrica)', () {
          widget.lj.ajustes.ponerCiudad(ciudadDeFabrica.nombre, ciudadDeFabrica.lat, ciudadDeFabrica.lon);
          Navigator.pop(context);
        }),
        for (final r in _res)
          OpcionHoja(Icons.place_outlined, r.nombre, () {
            widget.lj.ajustes.ponerCiudad(r.nombre, r.lat, r.lon);
            Navigator.pop(context);
          }, detalle: r.detalle),
      ]),
    );
  }
}
