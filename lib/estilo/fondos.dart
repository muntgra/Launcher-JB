// ═══════════════════════════════════════════════════════════════════════════════════════════
//  FONDOS ANIMADOS DE LOS ESTILOS
// ═══════════════════════════════════════════════════════════════════════════════════════════
//  Traducción a Flutter (CustomPainter) de los fondos de las maquetas (docs/maquetas/maquetas.py →
//  fondo(), circulo_magico(), circulo_alquimico(), anillo_palabras(), anillo_runas()). Mismo dibujo,
//  mismas coordenadas: todo está pensado sobre una pantalla de 412 × 915 y se escala.
//
//   · CIRCUITO — siete pistas de circuito impreso; por cada una corre un pulso de luz y los nodos
//     laten. Dos halos azules (arriba a la derecha, abajo a la izquierda).
//   · ARCANO — oscuro: «círculo mayor» de la magia ceremonial europea (anillos, el lema IGNIS ·
//     AQUA · TERRA · AER · LUX · UMBRA que gira, una estrella de 5/7/8 puntas según la página —
//     pentagrama, heptagrama, octagrama— y un hexagrama que gira al revés). Claro: «círculo
//     alquímico» (SOLVE · ET · COAGULA, el cuadrado de la materia, los cuatro elementos con sus
//     triángulos, los siete planetas y en el centro luna/sol/estrella según la página) sobre
//     pergamino con renglones. Polvo dorado que sube.
//   · RÚNICO — aurora boreal que ondula, montañas, nieve que cae y un anillo de runas que dice
//     palabras reales en protogermánico (de día «dagaz sowilō», de noche «nahts mēnō»), o el
//     futhark completo. Una ola de luz recorre las runas.
//
//  Todas las animaciones son periódicas en un ciclo ([fase] de 0 a 1), como en las maquetas.
//  [FondoAnimado] mueve la fase y se DETIENE cuando el launcher no se ve (otra app abierta o
//  pantalla apagada): no gasta batería de más.
// ═══════════════════════════════════════════════════════════════════════════════════════════
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'paletas.dart';

/// Resuelve la variante del fondo: Arcano 'auto' → mayor de noche, alquímico de día.
String varianteDe(Paleta p, String arcano, String runico) {
  if (p.arcano) return arcano == 'auto' ? (p.oscuro ? 'mayor' : 'alquimico') : arcano;
  if (p.runico) return runico;
  return 'circuito';
}

class FondoAnimado extends StatefulWidget {
  const FondoAnimado({super.key, required this.paleta, required this.variante, required this.pagina, this.animado = true, this.vivo = false, this.sinCirculo = false, this.atenuar = false, this.faseFija});
  final Paleta paleta;
  final String variante;

  /// 0 = Panel JB, 1 = inicio, 2 = Calendario (cambia la estrella / el centro del círculo).
  final int pagina;
  final bool animado, vivo;

  /// Con el reloj de agujas, el reloj ES el círculo: no se dibuja otro detrás.
  final bool sinCirculo;

  /// Detrás de tarjetas o de apps puestas en el inicio, el círculo (o el anillo) va más tenue,
  /// para que se lea lo de adelante.
  final bool atenuar;

  /// Para las capturas de prueba: una fase fija.
  final double? faseFija;

  @override
  State<FondoAnimado> createState() => _FondoAnimadoState();
}

class _FondoAnimadoState extends State<FondoAnimado> with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final Ticker _ticker = createTicker(_tic);
  final _fase = ValueNotifier<double>(.15);
  Duration _ultimo = Duration.zero;
  double _acum = .15;

  // Un ciclo dura 24 s («suave») o 12 s («vivo»): lento, para que acompañe y no distraiga.
  double get _ciclo => widget.vivo ? 12 : 24;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _actualizar();
  }

  @override
  void didUpdateWidget(FondoAnimado old) {
    super.didUpdateWidget(old);
    _actualizar();
  }

  void _actualizar() {
    final mover = widget.animado && widget.faseFija == null && WidgetsBinding.instance.lifecycleState != AppLifecycleState.paused;
    if (mover && !_ticker.isActive) {
      _ultimo = Duration.zero;
      _ticker.start();
    } else if (!mover && _ticker.isActive) {
      _ticker.stop();
    }
    if (widget.faseFija != null) _fase.value = widget.faseFija!;
  }

  void _tic(Duration d) {
    final dt = (d - _ultimo).inMicroseconds / 1e6;
    _ultimo = d;
    // A unos 24 cuadros por segundo alcanza para movimientos tan lentos (la mitad de trabajo).
    _acum = (_acum + dt / _ciclo) % 1;
    if ((_acum - _fase.value).abs() * _ciclo > 1 / 24 || _acum < _fase.value) _fase.value = _acum;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _actualizar();
    } else if (_ticker.isActive) {
      _ticker.stop();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker.dispose();
    _fase.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
        child: CustomPaint(
          painter: PintorFondo(widget.paleta, widget.variante, widget.pagina, _fase, sinCirculo: widget.sinCirculo, atenuar: widget.atenuar),
          size: Size.infinite,
        ),
      );
}

class PintorFondo extends CustomPainter {
  PintorFondo(this.p, this.variante, this.pagina, this.fase, {this.sinCirculo = false, this.atenuar = false}) : super(repaint: fase);
  final Paleta p;
  final String variante;
  final int pagina;
  final ValueListenable<double> fase;
  final bool sinCirculo, atenuar;

  /// El círculo va un poco más abajo que el centro (debajo del reloj, el clima y la alarma).
  static const centroY = 545.0;

  @override
  void paint(Canvas c, Size s) {
    final t = fase.value;
    final g = _Geo(s);
    if (p.arcano) {
      _arcano(c, s, g, t);
    } else if (p.runico) {
      _runico(c, s, g, t);
    } else {
      _circuito(c, s, g, t);
    }
  }

  @override
  bool shouldRepaint(PintorFondo o) => o.p != p || o.variante != variante || o.pagina != pagina || o.sinCirculo != sinCirculo || o.atenuar != atenuar || o.fase != fase;

  // ── CIRCUITO ─────────────────────────────────────────────────────────────────────────
  static const _pistas = [
    [Offset(-10, 140), Offset(120, 140), Offset(150, 170), Offset(260, 170), Offset(300, 130), Offset(430, 130)],
    [Offset(-10, 420), Offset(60, 420), Offset(100, 460), Offset(230, 460), Offset(260, 430), Offset(430, 430)],
    [Offset(330, -10), Offset(330, 60), Offset(300, 90), Offset(300, 250)],
    [Offset(80, 915), Offset(80, 780), Offset(120, 740), Offset(120, 610)],
    [Offset(-10, 690), Offset(150, 690), Offset(180, 660), Offset(300, 660), Offset(340, 700), Offset(430, 700)],
    [Offset(200, 915), Offset(200, 840), Offset(170, 810)],
    [Offset(370, 915), Offset(370, 760), Offset(330, 720), Offset(330, 560)],
  ];
  static Size? _tamPistas;
  static List<Path> _caminos = const [];
  static List<ui.PathMetric> _medidas = const [];
  static const _nodos = [Offset(150, 170), Offset(300, 130), Offset(100, 460), Offset(300, 90), Offset(120, 740), Offset(180, 660), Offset(330, 720), Offset(260, 430)];

  void _circuito(Canvas c, Size s, _Geo g, double t) {
    final o = p.oscuro;
    _lineal(c, s, o ? const [Color(0xFF0C0D12), Color(0xFF050507)] : const [Color(0xFFF8FAFC), Color(0xFFE9EDF3)]);
    _radial(c, s, .85, 0, 1.2, .6, o ? const Color(0x573B82F6) : const Color(0x6660A5FA), .6);
    _radial(c, s, 0, 1, .9, .5, o ? const Color(0x382563EB) : const Color(0x7393C5FD), .65);
    final col = o ? const Color(0xFF93C5FD) : const Color(0xFF2563EB);
    final pulso = o ? const Color(0xFFBFDBFE) : const Color(0xFF1D4ED8);
    final traza = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = col.withValues(alpha: o ? .5 : .35);
    final luz = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..color = pulso;
    final halo = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      // (RENDIMIENTO: el halo es un trazo ancho y tenue, sin desenfoque)
      ..color = col.withValues(alpha: .22);
    // Las pistas y sus medidas se calculan una sola vez por tamaño de pantalla.
    if (_tamPistas != s) {
      _tamPistas = s;
      _caminos = [for (final l in _pistas) Path()..addPolygon([for (final q in l) g.pt(q)], false)];
      _medidas = [for (final c in _caminos) c.computeMetrics().first];
    }
    for (var i = 0; i < _pistas.length; i++) {
      final camino = _caminos[i];
      c.drawPath(camino, traza);
      // El pulso: un tramo del 7 % del recorrido que avanza una vuelta por ciclo.
      final m = _medidas[i];
      final ini = ((t + i / _pistas.length) % 1) * m.length, fin = ini + m.length * .07;
      final tramo = m.extractPath(ini, math.min(fin, m.length));
      c.drawPath(tramo, halo);
      c.drawPath(tramo, luz);
    }
    for (var i = 0; i < _nodos.length; i++) {
      // Laten dos veces por ciclo, cada uno con su desfase (700 ms de 6000 en las maquetas).
      final f = (2 * t + i * .2333) % 1;
      final a = .35 + .65 * (1 - math.cos(2 * math.pi * f)) / 2;
      c.drawCircle(g.pt(_nodos[i]), 3 * g.e, Paint()..color = col.withValues(alpha: .85 * a));
    }
  }

  // ── ARCANO ───────────────────────────────────────────────────────────────────────────
  void _arcano(Canvas c, Size s, _Geo g, double t) {
    final o = p.oscuro;
    _lineal(c, s, o ? const [Color(0xFF120A22), Color(0xFF07040E)] : const [Color(0xFFF7F0E0), Color(0xFFEADCC0)]);
    if (o) {
      _radial(c, s, .8, .18, .9, .55, const Color(0x737C3AED), .62);
      _radial(c, s, .1, .92, .8, .5, const Color(0x33BE185D), .65);
    } else {
      _radial(c, s, .8, .15, .9, .55, const Color(0x59D6AA5A), .6);
      // Viñeta de pergamino: los bordes se oscurecen apenas.
      final r = Rect.fromLTWH(0, 0, s.width, s.height);
      c.drawRect(
          r,
          Paint()
            ..shader = RadialGradient(colors: const [Color(0x0078501E), Color(0x0078501E), Color(0x3878501E)], stops: const [0, .55, 1], radius: .9)
                .createShader(r));
      final renglon = Paint()
        ..color = const Color(0x126E4619)
        ..strokeWidth = 1;
      for (var y = 560.0; y < 900; y += 22) {
        c.drawLine(g.pt(Offset(40, y)), g.pt(Offset(372, y)), renglon);
      }
    }
    final linea = o ? const Color(0x8CC4B5FD) : const Color(0x736E4619);
    final oro = o ? const Color(0xFFE9C46A) : const Color(0xFF8B5A1C);
    if (!sinCirculo || variante == 'dos') {
      if (variante == 'dos') {
        _circuloMagico(c, g.pt(const Offset(318, 205)), 170 * g.e, linea, oro, t, puntas: 7, k: 4, op: .9);
        _circuloMagico(c, g.pt(const Offset(70, 790)), 120 * g.e, linea, oro, t, puntas: 7, k: 3, op: .6);
      } else if (variante == 'alquimico') {
        _circuloAlquimico(c, g.pt(const Offset(206, centroY)), 156 * g.e, linea, oro, t, op: .85 * (atenuar ? .45 : 1));
      } else {
        _circuloMagico(c, g.pt(const Offset(206, centroY)), 160 * g.e, linea, oro, t, puntas: const [5, 7, 8][pagina.clamp(0, 2)], k: 4, op: .8 * (atenuar ? .45 : 1));
      }
    }
    _particulas(c, s, 34, o ? const Color(0xFFF5D27A) : const Color(0xFFB07A2A), true, 7, t, .8, 2.2, o ? .85 : .55, g);
  }

  /// Dibuja la estrella {n/salto} (n puntas) de radio rr, la primera punta arriba.
  static Path _estrella(Offset cc, int n, int salto, double rr) {
    final pts = [for (var i = 0; i <= n; i++) cc + Offset(rr * math.sin(2 * math.pi * i * salto / n), -rr * math.cos(2 * math.pi * i * salto / n))];
    return Path()..addPolygon(pts, true);
  }

  void _girar(Canvas c, Offset cc, double grados, void Function() dibujo) {
    c.save();
    c.translate(cc.dx, cc.dy);
    c.rotate(grados * math.pi / 180);
    c.translate(-cc.dx, -cc.dy);
    dibujo();
    c.restore();
  }

  void _circuloMagico(Canvas c, Offset cc, double r, Color linea, Color oro, double t, {required int puntas, required int k, double op = 1}) {
    const grosor = 1.2;
    final tinta = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = grosor
      ..color = linea.withValues(alpha: linea.a * op);
    final dorado = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = grosor
      ..color = oro.withValues(alpha: op);
    final relleno = Paint()..color = oro.withValues(alpha: op);
    if (p.oscuro) {
      // El brillo dorado de las maquetas: un trazo ancho y tenue debajo de los anillos (sin
      // desenfoque, que en un celular común traba).
      final halo = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7
        ..color = const Color(0xFFE9C46A).withValues(alpha: .07 * op);
      c.drawCircle(cc, r, halo);
      c.drawCircle(cc, r * .79, halo);
    }
    c.drawCircle(cc, r, tinta);
    c.drawCircle(cc, r * .93, tinta..strokeWidth = grosor * .6);
    tinta.strokeWidth = grosor;
    c.drawCircle(cc, r * .79, tinta);
    // El lema latino, k veces, gira 360/k por ciclo.
    _girar(c, cc, 360 / k * t, () {
      _textoEnCirculo(c, cc, r * .86, ('IGNIS · AQUA · TERRA · AER · LUX · UMBRA · ' * k).trim(),
          TextStyle(fontFamily: 'Cinzel', fontWeight: FontWeight.w600, fontSize: r * .085, color: oro.withValues(alpha: op)));
    });
    final salto = const {5: 2, 7: 3, 8: 3, 9: 4}[puntas]!;
    _girar(c, cc, -360 / puntas * t, () {
      c.drawPath(_estrella(cc, puntas, salto, r * .79), dorado);
      for (var i = 0; i < puntas; i++) {
        final a = 2 * math.pi * i / puntas;
        c.drawCircle(cc + Offset(r * .79 * math.sin(a), -r * .79 * math.cos(a)), r * .045, relleno);
      }
    });
    _girar(c, cc, 30 * t, () {
      for (var i = 0; i < 12; i++) {
        final a = 2 * math.pi * i / 12;
        final u = Offset(math.sin(a), -math.cos(a));
        c.drawLine(cc + u * r * .62, cc + u * r * .56, tinta);
      }
      c.drawCircle(cc, r * .5, tinta);
    });
    _girar(c, cc, -60 * t, () {
      c.drawPath(_estrella(cc, 6, 1, r * .47), tinta..strokeWidth = grosor * .8);
      tinta.strokeWidth = grosor;
      c.drawPath(_estrella(cc, 3, 1, r * .47), tinta);
      _girar(c, cc, 60, () => c.drawPath(_estrella(cc, 3, 1, r * .47), tinta));
    });
    c.drawCircle(cc, r * .16, dorado);
    final late = .35 + .65 * (1 - math.cos(2 * math.pi * ((2 * t) % 1))) / 2;
    c.drawCircle(cc, r * .06, Paint()..color = oro.withValues(alpha: op * late));
  }

  void _circuloAlquimico(Canvas c, Offset cc, double r, Color linea, Color acento, double t, {double op = 1}) {
    const grosor = 1.2;
    final tinta = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = grosor
      ..color = linea.withValues(alpha: linea.a * op);
    final ac = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = grosor
      ..color = acento.withValues(alpha: op);
    c.drawCircle(cc, r, tinta);
    c.drawCircle(cc, r * .95, tinta..strokeWidth = grosor * .5);
    tinta.strokeWidth = grosor;
    c.drawCircle(cc, r * .77, tinta);
    _girar(c, cc, 90 * t, () {
      _textoEnCirculo(c, cc, r * .86, ('SOLVE · ET · COAGULA · ' * 4).trim(),
          TextStyle(fontFamily: 'Cinzel', fontWeight: FontWeight.w600, fontSize: r * .08, color: acento.withValues(alpha: op)));
    });
    _girar(c, cc, -90 * t, () => c.drawRect(Rect.fromCenter(center: cc, width: r * 1.09, height: r * 1.09), ac));
    // Círculo punteado (stroke-dasharray 2 5).
    final punteado = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = grosor * .6
      ..color = tinta.color;
    final rr = r * .69, n = (2 * math.pi * rr / 7).floor();
    for (var i = 0; i < n; i++) {
      final a0 = 2 * math.pi * i / n;
      c.drawArc(Rect.fromCircle(center: cc, radius: rr), a0, 2 / rr, false, punteado);
    }
    // Los cuatro elementos: fuego △ arriba, aire △ con barra a la derecha, agua ▽ abajo, tierra ▽ con barra a la izquierda.
    final el = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = grosor * 1.3
      ..strokeJoin = StrokeJoin.round
      ..color = acento.withValues(alpha: op);
    final lado = r * .16, dist = r * .6;
    void tri(Offset q, bool arriba, bool barra) {
      final h = lado * .87, d = arriba ? -1 : 1;
      c.drawPath(Path()..addPolygon([q + Offset(0, -d * h * .6), q + Offset(-lado / 2, d * h * .4), q + Offset(lado / 2, d * h * .4)], true), el);
      if (barra) c.drawLine(q + Offset(-lado * .32, 0), q + Offset(lado * .32, 0), el);
    }

    tri(cc + Offset(0, -dist), true, false);
    tri(cc + Offset(dist, 0), true, true);
    tri(cc + Offset(0, dist), false, false);
    tri(cc + Offset(-dist, 0), false, true);
    c.drawCircle(cc, r * .4, tinta..strokeWidth = grosor * .7);
    tinta.strokeWidth = grosor;
    final relleno = Paint()..color = acento.withValues(alpha: op);
    _girar(c, cc, 360 / 7 * t, () {
      for (var i = 0; i < 7; i++) {
        final a = 2 * math.pi * i / 7;
        c.drawCircle(cc + Offset(r * .4 * math.sin(a), -r * .4 * math.cos(a)), r * (i.isOdd ? .03 : .045), relleno);
      }
    });
    c.drawCircle(cc, r * .24, tinta);
    switch (pagina) {
      case 0: // luna creciente
        final luna = Path()..addOval(Rect.fromCircle(center: cc + Offset(-r * .02, 0), radius: r * .15));
        final hueco = Path()..addOval(Rect.fromCircle(center: cc + Offset(r * .06, -r * .02), radius: r * .13));
        c.drawPath(Path.combine(PathOperation.difference, luna, hueco), relleno);
      case 2: // estrella de ocho rayos
        final rayo = Paint()
          ..strokeWidth = grosor * 1.6
          ..color = acento.withValues(alpha: op);
        for (var i = 0; i < 8; i++) {
          final a = math.pi / 4 * i, l = r * (i.isEven ? .16 : .09);
          c.drawLine(cc, cc + Offset(l * math.sin(a), -l * math.cos(a)), rayo);
        }
      default: // sol: círculo con punto
        c.drawCircle(cc, r * .13, ac);
        c.drawCircle(cc, r * .035, relleno);
    }
  }

  // ── RÚNICO ───────────────────────────────────────────────────────────────────────────
  void _runico(Canvas c, Size s, _Geo g, double t) {
    final o = p.oscuro;
    final r = Offset.zero & s;
    c.drawRect(
        r,
        Paint()
          ..shader = LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: o ? const [Color(0xFF04121A), Color(0xFF0A1D26), Color(0xFF081419)] : const [Color(0xFFDBE9F0), Color(0xFFEEF4F6), Color(0xFFE4EDF1)],
                  stops: const [0, .45, 1])
              .createShader(r));
    // Aurora: tres velos que ondulan (desfasados un tercio de ciclo).
    final aur = o ? const [Color(0xFF2DD4BF), Color(0xFF34D399), Color(0xFF818CF8)] : const [Color(0xFF7DD3FC), Color(0xFF99F6E4), Color(0xFFC7D2FE)];
    const velos = [(130.0, 150.0, 260.0, 60.0, .45, 0.0), (300.0, 230.0, 230.0, 50.0, .35, 1 / 3), (220.0, 90.0, 200.0, 40.0, .3, 2 / 3)];
    for (var i = 0; i < velos.length; i++) {
      final (x, y, rx, ry, op, d) = velos[i];
      final f = (1 - math.cos(2 * math.pi * ((t + d) % 1))) / 2;
      final centro = g.pt(Offset(x - 30 + 70 * f, y + 14 * f));
      c.save();
      c.translate(centro.dx, centro.dy);
      c.scale(rx * g.sx * (1 + .15 * f), ry * g.sy * (1 - .15 * f));
      c.drawCircle(
          Offset.zero,
          1.6,
          Paint()
            ..shader = RadialGradient(colors: [aur[i].withValues(alpha: op), aur[i].withValues(alpha: op * .45), aur[i].withValues(alpha: 0)], stops: const [0, .45, 1])
                .createShader(Rect.fromCircle(center: Offset.zero, radius: 1.6)));
      c.restore();
    }
    if (!sinCirculo) {
      final color = o ? const Color(0xFF7FF5E3) : const Color(0xFF2F7E98);
      final brillo = o ? const Color(0xCC5EEAD4) : const Color(0x591F6F8B);
      final cc = g.pt(const Offset(206, centroY + 3));
      final at = atenuar ? .45 : 1.0;
      if (variante == 'futhark') {
        anilloRunas(c, cc, 122 * g.e, color, brillo, futhark, 20 * g.e, .75 * at, t);
      } else {
        anilloRunas(c, cc, 122 * g.e, color, brillo, o ? runasNoche : runasDia, 21 * g.e, .8 * at, t);
      }
    }
    final montes = o ? const [Color(0xFF0B1A21), Color(0xFF08141A)] : const [Color(0xFFC9DBE3), Color(0xFFB7CDD6)];
    c.drawPath(
        Path()
          ..addPolygon([
            for (final q in const [Offset(0, 760), Offset(70, 690), Offset(120, 730), Offset(190, 640), Offset(250, 715), Offset(300, 670), Offset(360, 720), Offset(412, 680), Offset(412, 915), Offset(0, 915)]) g.pt(q)
          ], true),
        Paint()..color = montes[0]);
    c.drawPath(
        Path()
          ..addPolygon([
            for (final q in const [Offset(0, 820), Offset(90, 770), Offset(160, 805), Offset(240, 750), Offset(320, 800), Offset(412, 770), Offset(412, 915), Offset(0, 915)]) g.pt(q)
          ], true),
        Paint()..color = montes[1]);
    _particulas(c, s, 46, Colors.white, false, 11, t, .7, 2.0, o ? .75 : .95, g);
  }

  // ── PIEZAS COMUNES ───────────────────────────────────────────────────────────────────
  void _lineal(Canvas c, Size s, List<Color> cols) {
    final r = Offset.zero & s;
    c.drawRect(r, Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: cols).createShader(r));
  }

  /// Un «radial-gradient(rx ry at x y, color, transparent stop)» de CSS: elipse de radios rx·ancho,
  /// ry·alto centrada en (x·ancho, y·alto), que se apaga en [stop].
  void _radial(Canvas c, Size s, double x, double y, double rx, double ry, Color col, double stop) {
    c.save();
    c.translate(x * s.width, y * s.height);
    c.scale(rx * s.width, ry * s.height);
    c.drawCircle(
        Offset.zero,
        1,
        Paint()
          ..shader = RadialGradient(colors: [col, col.withValues(alpha: 0)], stops: [0, stop]).createShader(Rect.fromCircle(center: Offset.zero, radius: 1)));
    c.restore();
  }

  /// Polvo que sube (Arcano) o nieve que cae (Rúnico): siempre las mismas partículas (semilla fija),
  /// cada una cruza la pantalla una o dos veces por ciclo.
  void _particulas(Canvas c, Size s, int n, Color col, bool sube, int semilla, double t, double rmin, double rmax, double op, _Geo g) {
    final rnd = math.Random(semilla);
    final pincel = Paint();
    for (var i = 0; i < n; i++) {
      final x = rnd.nextDouble() * 412, r = rmin + rnd.nextDouble() * (rmax - rmin);
      final veces = rnd.nextBool() ? 1 : 2, desfase = rnd.nextDouble(), deriva = -30 + rnd.nextDouble() * 60;
      final f = (t * veces + desfase) % 1;
      double y, a = op;
      if (sube) {
        y = 915 * (1 - f);
        a *= f < .15 ? f / .15 : (f > .85 ? (1 - f) / .15 : 1);
      } else {
        y = -10 + 925 * f;
      }
      pincel.color = col.withValues(alpha: a);
      c.drawCircle(g.pt(Offset(x + deriva * f, y)), r * g.e, pincel);
    }
  }

  // Los textos que giran se dibujan UNA vez como imagen vectorial (Picture) y después solo se rotan.
  static final _cacheTexto = <String, ui.Picture>{};

  static void _textoEnCirculo(Canvas c, Offset cc, double radio, String texto, TextStyle st) {
    final clave = '$texto|${radio.toStringAsFixed(1)}|${st.color?.toARGB32()}|${st.fontSize?.toStringAsFixed(1)}';
    final pic = _cacheTexto[clave] ??= () {
      final rec = ui.PictureRecorder();
      final k = Canvas(rec);
      final letras = texto.characters.toList();
      // Como el «textLength» de las maquetas: las letras se reparten parejo por toda la vuelta.
      for (var i = 0; i < letras.length; i++) {
        final tp = TextPainter(text: TextSpan(text: letras[i], style: st), textDirection: TextDirection.ltr)..layout();
        k.save();
        k.rotate(2 * math.pi * i / letras.length - math.pi / 2);
        k.translate(0, -radio);
        tp.paint(k, Offset(-tp.width / 2, -tp.height / 2));
        k.restore();
      }
      if (_cacheTexto.length > 24) _cacheTexto.clear();
      return rec.endRecording();
    }();
    c.save();
    c.translate(cc.dx, cc.dy);
    c.drawPicture(pic);
    c.restore();
  }

  static final _cacheRuna = <String, TextPainter>{};

  /// Anillo de runas (también lo usa el reloj de agujas del estilo Rúnico): cada runa en su lugar,
  /// una ola de luz que las recorre y el anillo gira un lugar por ciclo.
  static void anilloRunas(Canvas c, Offset cc, double r, Color color, Color brillo, String texto, double tam, double op, double t) {
    final base = texto.characters.toList();
    final vueltas = math.max(1, (26 / base.length).round());
    final glifos = [for (var v = 0; v < vueltas; v++) ...base];
    final n = glifos.length;
    final paso = 2 * math.pi / n;
    final aro = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = color.withValues(alpha: .55 * op);
    c.drawCircle(cc, r + tam * .9, aro);
    c.drawCircle(cc, r - tam * .9, aro);
    c.save();
    c.translate(cc.dx, cc.dy);
    c.rotate(paso * t);
    for (var i = 0; i < n; i++) {
      // La ola: cada runa se enciende un instante (8 % del ciclo) y vuelve a quedar tenue.
      final f = (t + (n - i) / n) % 1;
      final luz = f < .08 ? .35 + .65 * f / .08 : (f < .22 ? 1 - .65 * (f - .08) / .14 : .35);
      final ch = glifos[i];
      final tm = tam * (ch == '᛫' ? .7 : 1);
      // La transparencia va en el color (en 20 escalones, guardados): más liviano que una capa por runa.
      final nivel = (op * luz * 20).round();
      final clave = '$ch|${tm.toStringAsFixed(1)}|${color.toARGB32()}|$nivel';
      final tp = _cacheRuna[clave] ??= (TextPainter(
          text: TextSpan(text: ch, style: TextStyle(fontFamily: 'Runic', fontSize: tm, color: color.withValues(alpha: nivel / 20), height: 1)),
          textDirection: TextDirection.ltr)
        ..layout());
      if (_cacheRuna.length > 600) _cacheRuna.clear();
      c.save();
      c.rotate(paso * i);
      if (luz > .6) {
        // El brillo de la runa encendida.
        c.drawCircle(
            Offset(0, -r),
            tm * .55,
            Paint()
              ..color = brillo.withValues(alpha: brillo.a * (luz - .6) * .6 * op));
      }
      tp.paint(c, Offset(-tp.width / 2, -r - tp.height / 2));
      c.restore();
    }
    c.restore();
  }
}

/// Pasa coordenadas de las maquetas (412 × 915) al tamaño real de la pantalla.
class _Geo {
  _Geo(Size s)
      : sx = s.width / 412,
        sy = s.height / 915,
        e = math.min(s.width / 412, s.height / 915);
  final double sx, sy, e;
  Offset pt(Offset q) => Offset(q.dx * sx, q.dy * sy);
}
