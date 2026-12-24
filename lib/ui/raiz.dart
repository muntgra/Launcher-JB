// ═══════════════════════════════════════════════════════════════════════════════════════════
//  LA PANTALLA PRINCIPAL: fondo + tres pantallas que se deslizan + franja de abajo
// ═══════════════════════════════════════════════════════════════════════════════════════════
//    [Panel JB]  ←  [INICIO]  →  [Calendario]        (Panel y Calendario se pueden apagar)
//  Gestos en el inicio: deslizar hacia ARRIBA abre el cajón; hacia ABAJO baja las notificaciones;
//  mantener apretado un lugar libre abre los Ajustes. En la franja de abajo (dock), deslizar hacia
//  arriba también abre el cajón.
//  «Atrás» nunca saca del launcher: cierra lo que esté abierto y vuelve al inicio. El botón de
//  inicio (Android lo avisa) cierra todo y vuelve al inicio con una animación.
//  El fondo es uno solo para las tres pantallas; en Arcano la estrella del círculo cambia según la
//  pantalla (5, 7 u 8 puntas), como en las maquetas.
// ═══════════════════════════════════════════════════════════════════════════════════════════
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../estilo/fondos.dart';
import 'ajustes_ui.dart';
import 'cajon.dart';
import 'calendario.dart';
import 'comunes.dart';
import 'inicio.dart';
import 'panel.dart';

class Raiz extends StatefulWidget {
  const Raiz({super.key, this.faseFija, this.paginaInicial});
  final double? faseFija;

  /// Para las capturas: 'panel', 'inicio' o 'calendario'.
  final String? paginaInicial;
  @override
  State<Raiz> createState() => _RaizState();
}

class _RaizState extends State<Raiz> with WidgetsBindingObserver {
  PageController? _paginas;
  final _pagina = ValueNotifier<double>(0);
  String _forma = '';
  DateTime? _alarma;
  StreamSubscription<String>? _sub;
  double _tirar = 0;
  Timer? _cadaMinuto;

  /// ¿Launcher JB es la pantalla de inicio? (null = todavía no se sabe)
  bool? _esInicio;

  List<String> _lista(Lj lj) => [if (lj.ajustes.panel) 'panel', 'inicio', if (lj.ajustes.calendario) 'calendario'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final lj = Lj.of(context);
    _sub ??= lj.lanzador.eventos.listen((e) {
      if (e == 'inicio') _volverAlInicio();
      if (e == 'ajustes') {
        _volverAlInicio();
        _abrirAjustes();
      }
    });
    if (_cadaMinuto == null) {
      _arranque();
      _leerAlarma();
      _cadaMinuto = Timer.periodic(const Duration(minutes: 1), (_) => _leerAlarma());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _sub?.cancel();
    _cadaMinuto?.cancel();
    _paginas?.dispose();
    _pagina.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s == AppLifecycleState.resumed && mounted) {
      final lj = Lj.of(context);
      lj.ahora.refrescar();
      lj.jb.revisarInstaladas();
      lj.resumen.cargar();
      lj.musica.actualizar();
      _leerAlarma();
      _revisarInicio();
    }
  }

  /// Al abrir: si se tocó el ícono «Launcher JB» del cajón, los Ajustes; y si todavía no es la
  /// pantalla de inicio, la ventanita de Android para elegirlo (sola, una vez; después queda el
  /// cartel arriba del reloj y el botón en Ajustes).
  Future<void> _arranque() async {
    final lj = Lj.of(context);
    final s = lj.sistema;
    if (await s.intentInicial() == 'ajustes' && mounted) _abrirAjustes();
    final es = await s.esInicio();
    if (!mounted) return;
    setState(() => _esInicio = es);
    if (!es && !lj.ajustes.inicioPedido) {
      lj.ajustes.inicioPedido = true;
      _elegirInicio();
    }
  }

  Future<void> _revisarInicio() async {
    final es = await Lj.of(context).sistema.esInicio();
    if (mounted && es != _esInicio) setState(() => _esInicio = es);
  }

  Future<void> _elegirInicio() async {
    final es = await Lj.of(context).sistema.pedirInicio();
    if (mounted) setState(() => _esInicio = es);
  }

  Future<void> _leerAlarma() async {
    if (!mounted) return;
    final a = await Lj.of(context).sistema.proximaAlarma();
    if (mounted && a != _alarma) setState(() => _alarma = a);
  }

  void _volverAlInicio() {
    if (!mounted) return;
    Navigator.of(context).popUntil((r) => r.isFirst);
    final lista = _lista(Lj.of(context));
    final i = lista.indexOf('inicio');
    if (_paginas?.hasClients == true && (_paginas!.page ?? i) != i) {
      _paginas!.animateToPage(i, duration: const Duration(milliseconds: 380), curve: Curves.easeOutCubic);
    }
  }

  void _abrirCajon() {
    HapticFeedback.lightImpact();
    final lj = Lj.of(context);
    Navigator.of(context).push(rutaCajon(lj, _abrirAjustes));
  }

  void _abrirAjustes() {
    final lj = Lj.of(context);
    Navigator.of(context).push(rutaAjustes(lj));
  }

  @override
  Widget build(BuildContext context) {
    final lj = Lj.of(context);
    final p = lj.paleta, a = lj.ajustes;
    final lista = _lista(lj);
    final forma = lista.join(',');
    final inicio = lista.indexOf('inicio');
    if (forma != _forma) {
      // Se prendió o apagó una pantalla: se arma de nuevo, parado en el inicio.
      final ini = widget.paginaInicial != null && lista.contains(widget.paginaInicial) && _forma.isEmpty ? lista.indexOf(widget.paginaInicial!) : inicio;
      final viejo = _paginas;
      WidgetsBinding.instance.addPostFrameCallback((_) => viejo?.dispose());
      _paginas = PageController(initialPage: ini);
      _pagina.value = ini.toDouble();
      _forma = forma;
    }
    final nav = MediaQuery.viewPaddingOf(context).bottom;
    // El inicio deja lugar para la franja entera (dock y búsqueda); el Panel y el Calendario, solo
    // para la barra de Android (ahí el dock no se muestra, como en las maquetas).
    final abajo = nav + alturaFranja(context, a.dock, a.busqueda);
    final abajoOtras = nav + 16;
    final estilo = SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarContrastEnforced: false,
      statusBarIconBrightness: p.oscuro ? Brightness.light : Brightness.dark,
      statusBarBrightness: p.oscuro ? Brightness.dark : Brightness.light,
      systemNavigationBarIconBrightness: p.oscuro ? Brightness.light : Brightness.dark,
    );
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: estilo,
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (hecho, _) {
          if (!hecho) _volverAlInicio();
        },
        child: Scaffold(
          backgroundColor: Colors.transparent,
          resizeToAvoidBottomInset: false,
          body: Stack(children: [
            // ── Fondo ──
            Positioned.fill(
              child: a.fondo == 'sistema'
                  ? const _VeloSistema()
                  : ValueListenableBuilder<double>(
                      valueListenable: _pagina,
                      builder: (c, v, _) {
                        final cual = lista[v.round().clamp(0, lista.length - 1)];
                        return FondoAnimado(
                          paleta: p,
                          variante: varianteDe(p, a.varianteArcano, a.varianteRunico),
                          pagina: cual == 'panel' ? 0 : cual == 'inicio' ? 1 : 2,
                          // (se mueve solo en el inicio: detrás del Panel y del Calendario queda quieto, más liviano)
                          animado: a.fondo == 'animado' && cual == 'inicio',
                          vivo: a.movimiento == 'vivo',
                          sinCirculo: cual == 'inicio' && a.reloj == 'agujas',
                          atenuar: cual != 'inicio' || a.inicioApps.isNotEmpty,
                          faseFija: widget.faseFija,
                        );
                      },
                    ),
            ),
            // ── Pantallas ──
            Positioned.fill(
              child: NotificationListener<ScrollNotification>(
                onNotification: (n) {
                  if (n.metrics.axis == Axis.horizontal && n.depth == 0) _pagina.value = _paginas?.hasClients == true ? (_paginas!.page ?? _pagina.value) : _pagina.value;
                  return false;
                },
                child: PageView(
                  controller: _paginas,
                  children: [
                    for (final cual in lista)
                      (switch (cual) {
                        'panel' => PantallaPanel(abajo: abajoOtras, abrirCajon: _abrirCajon, abrirAjustes: _abrirAjustes),
                        'calendario' => PantallaCalendario(abajo: abajoOtras),
                        _ => _GestosInicio(
                            alSubir: _abrirCajon,
                            alBajar: lj.sistema.bajarNotificaciones,
                            alMantener: _abrirAjustes,
                            child: PantallaInicio(abajo: abajo, alarma: _alarma, faseFija: widget.faseFija, noEsInicio: _esInicio == false, elegirInicio: _elegirInicio),
                          ),
                      }),
                  ],
                ),
              ),
            ),
            // ── Franja de abajo ──
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onVerticalDragUpdate: (d) => _tirar += d.delta.dy,
                onVerticalDragEnd: (d) {
                  if (_tirar < -40 || (d.primaryVelocity ?? 0) < -400) _abrirCajon();
                  _tirar = 0;
                },
                child: ValueListenableBuilder<double>(
                  valueListenable: _pagina,
                  builder: (c, v, _) => FranjaAbajo(
                    pagina: v,
                    paginas: lista.length,
                    inicio: inicio,
                    irA: (i) => _paginas?.animateToPage(i, duration: const Duration(milliseconds: 320), curve: Curves.easeOutCubic),
                  ),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

/// Con el fondo del celular (Wallpaper Engine u otro): un velo suave arriba y abajo para que el
/// reloj y el dock se lean sobre cualquier imagen.
class _VeloSistema extends StatelessWidget {
  const _VeloSistema();
  @override
  Widget build(BuildContext context) {
    final p = Lj.of(context).paleta;
    final c = p.oscuro ? Colors.black : Colors.white;
    return IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [c.withValues(alpha: .28), c.withValues(alpha: 0), c.withValues(alpha: 0), c.withValues(alpha: .32)],
            stops: const [0, .3, .7, 1],
          ),
        ),
      ),
    );
  }
}

class _GestosInicio extends StatefulWidget {
  const _GestosInicio({required this.child, required this.alSubir, required this.alBajar, required this.alMantener});
  final Widget child;
  final VoidCallback alSubir, alMantener;
  final Future<bool> Function() alBajar;
  @override
  State<_GestosInicio> createState() => _GestosInicioState();
}

class _GestosInicioState extends State<_GestosInicio> {
  double _dy = 0;
  @override
  Widget build(BuildContext context) => GestureDetector(
        behavior: HitTestBehavior.translucent,
        onVerticalDragStart: (_) => _dy = 0,
        onVerticalDragUpdate: (d) => _dy += d.delta.dy,
        onVerticalDragEnd: (d) {
          final v = d.primaryVelocity ?? 0;
          if (_dy < -50 || v < -500) {
            widget.alSubir();
          } else if (_dy > 50 || v > 500) {
            widget.alBajar();
          }
        },
        onLongPress: () {
          HapticFeedback.mediumImpact();
          widget.alMantener();
        },
        child: widget.child,
      );
}
