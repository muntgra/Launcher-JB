// ═══════════════════════════════════════════════════════════════════════════════════════════
//  EL RELOJ DEL INICIO (digital 24/12 h o de agujas) Y LO QUE VA DEBAJO (clima y alarma)
// ═══════════════════════════════════════════════════════════════════════════════════════════
//  Igual que en las maquetas (reloj_inicio() y esfera()):
//   · Circuito: Inter fina, los dos puntos en azul; esfera con 60 marcas y segundero azul.
//   · Arcano: Cormorant, día en Cinzel; esfera que ES un círculo mágico (HORA · TEMPUS · NOX ·
//     DIES) con números romanos.
//   · Rúnico: Cinzel con halo, el día con su primera palabra en runas; esfera rodeada del anillo de
//     runas.
//  Los números de la esfera van siempre sobre un disco liso propio, así ningún adorno los tapa.
//  Tocar la hora abre las alarmas del celular; tocar el clima lo actualiza.
// ═══════════════════════════════════════════════════════════════════════════════════════════
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../datos/apps.dart';
import '../datos/resumen.dart';
import '../estilo/fondos.dart';
import '../estilo/paletas.dart';
import 'comunes.dart';

class RelojInicio extends StatelessWidget {
  const RelojInicio({super.key, required this.ahora, this.alarma, this.evento, this.faseFija});
  final DateTime ahora;
  final DateTime? alarma;

  /// El próximo evento de la agenda (Serie JB), al lado de la alarma: «10:00 · Cambio de tablero».
  final (DateTime, EventoR)? evento;
  final double? faseFija;

  @override
  Widget build(BuildContext context) {
    final lj = Lj.of(context);
    final p = lj.paleta, a = lj.ajustes;
    final (h, m, ampm) = textoHora(ahora, a.hora24);
    final dia = diaDe(ahora), fecha = '${fechaLarga(ahora)} de ${ahora.year}';
    Widget cab, num, pie;
    Widget sufijo(double tam, Color col) =>
        ampm.isEmpty ? const SizedBox.shrink() : Padding(padding: const EdgeInsets.only(left: 6), child: Text(ampm, style: p.texto(tam, peso: FontWeight.w600, color: col)));
    if (p.arcano) {
      cab = Text(dia.toUpperCase(), style: TextStyle(fontFamily: 'Cinzel', fontWeight: FontWeight.w600, fontSize: 14, letterSpacing: 4.5, color: p.acento));
      num = Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
        Text.rich(TextSpan(children: [TextSpan(text: h), TextSpan(text: ':', style: TextStyle(color: p.acento)), TextSpan(text: m)]),
            style: TextStyle(fontFamily: 'Cormorant', fontWeight: FontWeight.w500, fontSize: esc(context, 112), height: 1, color: p.fuerte)),
        sufijo(22, p.acento),
      ]);
      pie = Text(fecha, style: TextStyle(fontFamily: 'Cormorant', fontStyle: FontStyle.italic, fontWeight: FontWeight.w500, fontSize: 22, color: p.suave));
    } else if (p.runico) {
      final runa = (p.oscuro ? runasNoche : runasDia).split('᛫').first;
      cab = Text.rich(
          TextSpan(children: [
            TextSpan(text: '${dia.toUpperCase()}  '),
            TextSpan(text: runa, style: TextStyle(fontFamily: 'Runic', fontSize: 16, letterSpacing: 2.5, color: p.acento.withValues(alpha: .85))),
          ]),
          style: TextStyle(fontFamily: 'Cinzel', fontWeight: FontWeight.w600, fontSize: 14, letterSpacing: 4.2, color: p.acento));
      num = Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
        Text.rich(TextSpan(children: [TextSpan(text: h), TextSpan(text: '·', style: TextStyle(color: p.acento)), TextSpan(text: m)]),
            style: TextStyle(fontFamily: 'Cinzel', fontWeight: FontWeight.w400, fontSize: esc(context, 96), height: 1.05, color: p.fuerte, shadows: [if (p.brillo != null) Shadow(color: p.brillo!, blurRadius: 22)])),
        sufijo(20, p.acento),
      ]);
      pie = Text(fecha, style: p.texto(16, color: p.suave).copyWith(letterSpacing: .6));
    } else {
      cab = Text(dia.toUpperCase(), style: p.texto(14, peso: FontWeight.w600, color: p.acento).copyWith(letterSpacing: 2.2));
      num = Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
        Text.rich(TextSpan(children: [TextSpan(text: h), TextSpan(text: ':', style: TextStyle(color: p.acento)), TextSpan(text: m)]),
            style: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w300, fontSize: esc(context, 108), height: 1, letterSpacing: -5, color: p.fuerte)),
        sufijo(22, p.acento),
      ]);
      pie = Text(fecha, style: p.texto(18, color: p.suave));
    }
    if (a.reloj == 'agujas') {
      num = Padding(padding: const EdgeInsets.fromLTRB(0, 14, 0, 6), child: Esfera(ahora: ahora, tam: esc(context, 236), faseFija: faseFija));
    }
    return Column(mainAxisSize: MainAxisSize.min, children: [
      cab,
      GestureDetector(onTap: lj.sistema.abrirAlarmas, child: FittedBox(fit: BoxFit.scaleDown, child: num)),
      Padding(padding: const EdgeInsets.only(top: 6), child: pie),
      if (a.clima) const Padding(padding: EdgeInsets.only(top: 16), child: ChipClima()),
      if ((a.alarma && alarma != null) || evento != null)
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Wrap(alignment: WrapAlignment.center, spacing: 22, runSpacing: 6, children: [
            if (a.alarma && alarma != null) _Alarma(alarma!, ahora),
            if (evento != null) _Proximo(evento!.$1, evento!.$2, ahora),
          ]),
        ),
    ]);
  }
}

class _Alarma extends StatelessWidget {
  const _Alarma(this.alarma, this.ahora);
  final DateTime alarma, ahora;
  @override
  Widget build(BuildContext context) {
    final lj = Lj.of(context);
    final p = lj.paleta;
    final (h, m, ampm) = textoHora(alarma, lj.ajustes.hora24);
    final hoy = DateTime(ahora.year, ahora.month, ahora.day);
    final dif = DateTime(alarma.year, alarma.month, alarma.day).difference(hoy).inDays;
    final cuando = dif == 0 ? '' : dif == 1 ? 'mañana ' : '${diaDe(alarma)} ';
    return GestureDetector(
      onTap: lj.sistema.abrirAlarmas,
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.alarm_rounded, size: 15, color: p.suave),
        const SizedBox(width: 6),
        Text('$cuando$h:$m${ampm.isEmpty ? '' : ' $ampm'}', style: p.texto(13, peso: FontWeight.w600, color: p.suave)),
      ]),
    );
  }
}

/// El próximo evento de la agenda (tocar abre Calendario JB en ese día).
class _Proximo extends StatelessWidget {
  const _Proximo(this.dia, this.e, this.ahora);
  final DateTime dia, ahora;
  final EventoR e;
  @override
  Widget build(BuildContext context) {
    final lj = Lj.of(context);
    final p = lj.paleta;
    final manana = dia.day != ahora.day ? 'mañana ' : '';
    return GestureDetector(
      onTap: () => abrirEnSerie(lj.sistema, 'dia:${isoDe(dia)}'),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.event_rounded, size: 15, color: colorTipo(p, e.tipo)),
        const SizedBox(width: 6),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 270),
          child: Text('$manana${e.hora} · ${e.titulo}', maxLines: 1, overflow: TextOverflow.ellipsis, style: p.texto(13, peso: FontWeight.w600, color: p.suave)),
        ),
      ]),
    );
  }
}

/// El clima en una píldora de vidrio: ícono, temperatura, estado, ciudad, máxima y mínima.
class ChipClima extends StatelessWidget {
  const ChipClima({super.key});
  @override
  Widget build(BuildContext context) {
    final lj = Lj.of(context);
    final p = lj.paleta;
    return ListenableBuilder(
      listenable: lj.clima,
      builder: (c, _) {
        final d = lj.clima.dato;
        final ciudad = lj.ajustes.ciudad.nombre;
        return GestureDetector(
          onTap: lj.clima.actualizar,
          child: Vidrio(
            radio: 999,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(d == null ? Icons.cloud_off_outlined : iconoClima(d.codigo, d.esDia), size: 22, color: p.ambar),
              const SizedBox(width: 10),
              if (d == null)
                Text('Clima de $ciudad: sin datos todavía', style: p.texto(13, color: p.suave))
              else ...[
                Text('${d.temp.round()}°', style: p.texto(17, peso: FontWeight.w700)),
                const SizedBox(width: 10),
                Flexible(child: Text('${d.descripcion} · $ciudad', overflow: TextOverflow.ellipsis, style: p.texto(13, color: p.suave))),
                const SizedBox(width: 10),
                Text('↑${d.max.round()}° ↓${d.min.round()}°', style: p.texto(12, peso: FontWeight.w600, color: p.tenue)),
              ],
            ]),
          ),
        );
      },
    );
  }
}

IconData iconoClima(int c, bool dia) {
  if (c == 0 || c == 1) return dia ? Icons.wb_sunny_outlined : Icons.nightlight_outlined;
  if (c == 2) return dia ? Icons.wb_cloudy_outlined : Icons.nights_stay_outlined;
  if (c == 3 || c == 45 || c == 48) return Icons.cloud_outlined;
  if (c >= 95) return Icons.thunderstorm_outlined;
  if (c >= 71 && c <= 77 || c == 85 || c == 86) return Icons.ac_unit_rounded;
  return Icons.water_drop_outlined;
}

/// El reloj de agujas del estilo.
class Esfera extends StatelessWidget {
  const Esfera({super.key, required this.ahora, this.tam = 236, this.faseFija});
  final DateTime ahora;
  final double tam;
  final double? faseFija;
  @override
  Widget build(BuildContext context) {
    final p = Lj.of(context).paleta;
    return SizedBox(
      width: tam,
      height: tam,
      child: _Giro(
        faseFija: faseFija,
        builder: (fase) => CustomPaint(painter: _PintorEsfera(p, ahora, fase)),
      ),
    );
  }
}

/// Mueve suavemente los adornos de la esfera (el círculo o el anillo de runas): una vuelta cada 24 s.
class _Giro extends StatefulWidget {
  const _Giro({required this.builder, this.faseFija});
  final Widget Function(double) builder;
  final double? faseFija;
  @override
  State<_Giro> createState() => _GiroState();
}

class _GiroState extends State<_Giro> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 24));
  @override
  void initState() {
    super.initState();
    if (widget.faseFija == null) {
      _c.repeat();
    } else {
      _c.value = widget.faseFija!;
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(animation: _c, builder: (c, _) => widget.builder(_c.value));
}

class _PintorEsfera extends CustomPainter {
  _PintorEsfera(this.p, this.ahora, this.fase);
  final Paleta p;
  final DateTime ahora;
  final double fase;

  @override
  void paint(Canvas c, Size s) {
    final cc = s.center(Offset.zero);
    final r = s.width / 2, disco = r * .62;
    void mano(double grados, double largo, double grosor, Color col) {
      final a = grados * math.pi / 180;
      c.drawLine(cc, cc + Offset(largo * math.sin(a), -largo * math.cos(a)), Paint()
        ..color = col
        ..strokeWidth = grosor
        ..strokeCap = StrokeCap.round);
    }

    void texto(String t, Offset centro, TextStyle st) {
      final tp = TextPainter(text: TextSpan(text: t, style: st), textDirection: TextDirection.ltr)..layout();
      tp.paint(c, centro - Offset(tp.width / 2, tp.height / 2));
    }

    if (p.arcano) {
      // El adorno: un círculo mágico chico con su lema del tiempo.
      final linea = p.oscuro ? const Color(0x73C4B5FD) : const Color(0x666E4619);
      final tinta = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = linea;
      c.drawCircle(cc, r * .98, tinta);
      c.drawCircle(cc, r * .91, tinta);
      c.drawCircle(cc, r * .77, tinta);
      c.save();
      c.translate(cc.dx, cc.dy);
      c.rotate(2 * math.pi / 3 * fase);
      final letras = ('HORA · TEMPUS · NOX · DIES · ' * 3).trim().characters.toList();
      for (var i = 0; i < letras.length; i++) {
        c.save();
        c.rotate(2 * math.pi * i / letras.length);
        final tp = TextPainter(text: TextSpan(text: letras[i], style: TextStyle(fontFamily: 'Cinzel', fontWeight: FontWeight.w600, fontSize: r * .07, color: p.acento.withValues(alpha: .8))), textDirection: TextDirection.ltr)..layout();
        tp.paint(c, Offset(-tp.width / 2, -r * .845 - tp.height / 2));
        c.restore();
      }
      c.restore();
      // Heptagrama que gira al revés.
      c.save();
      c.translate(cc.dx, cc.dy);
      c.rotate(-2 * math.pi / 7 * fase);
      final pts = [for (var i = 0; i <= 7; i++) Offset(r * .77 * math.sin(2 * math.pi * i * 3 / 7), -r * .77 * math.cos(2 * math.pi * i * 3 / 7))];
      c.drawPath(Path()..addPolygon(pts, true), Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = p.acento.withValues(alpha: .55));
      c.restore();
      c.drawCircle(cc, disco, Paint()..color = p.oscuro ? const Color(0xF00E091A) : const Color(0xF5FBF6EA));
      c.drawCircle(cc, disco, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = p.acento);
      const romanos = ['XII', 'I', 'II', 'III', 'IV', 'V', 'VI', 'VII', 'VIII', 'IX', 'X', 'XI'];
      for (var i = 0; i < 12; i++) {
        final a = i * math.pi / 6;
        texto(romanos[i], cc + Offset(disco * .8 * math.sin(a), -disco * .8 * math.cos(a)), TextStyle(fontFamily: 'Cinzel', fontWeight: FontWeight.w600, fontSize: r * .085, color: p.acento));
      }
      texto('${diaDe(ahora)} ${ahora.day}', cc + Offset(0, disco * .42), TextStyle(fontFamily: 'Cormorant', fontStyle: FontStyle.italic, fontWeight: FontWeight.w500, fontSize: r * .085, color: p.suave));
    } else if (p.runico) {
      PintorFondo.anilloRunas(c, cc, r * .86, p.acento, p.brillo ?? const Color(0x4D1F6F8B), p.oscuro ? runasNoche : runasDia, r * .11, 1, fase);
      c.drawCircle(cc, disco, Paint()..color = p.oscuro ? const Color(0xEB061014) : const Color(0xF2F8FBFC));
      c.drawCircle(cc, disco, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = p.acento);
      for (var i = 0; i < 12; i++) {
        final a = i * math.pi / 6, u = Offset(math.sin(a), -math.cos(a));
        c.drawLine(cc + u * disco * .92, cc + u * disco * (i % 3 == 0 ? .78 : .85), Paint()
          ..color = i % 3 == 0 ? p.acento : p.tenue
          ..strokeWidth = i % 3 == 0 ? 3 : 1.5);
      }
      const n = ['XII', 'III', 'VI', 'IX'];
      for (var i = 0; i < 4; i++) {
        final a = i * math.pi / 2;
        texto(n[i], cc + Offset(disco * .6 * math.sin(a), -disco * .6 * math.cos(a)), TextStyle(fontFamily: 'Cinzel', fontSize: r * .11, color: p.fuerte));
      }
    } else {
      for (var i = 0; i < 60; i++) {
        final a = i * math.pi / 30, u = Offset(math.sin(a), -math.cos(a));
        final grande = i % 5 == 0;
        c.drawLine(cc + u * r * .97, cc + u * r * (grande ? .86 : .92), Paint()
          ..color = (grande ? p.fuerte : p.tenue).withValues(alpha: grande ? 1 : .6)
          ..strokeWidth = grande ? 2.4 : 1);
      }
      const n = ['12', '3', '6', '9'];
      for (var i = 0; i < 4; i++) {
        final a = i * math.pi / 2;
        texto(n[i], cc + Offset(disco * .82 * math.sin(a), -disco * .82 * math.cos(a)), TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w300, fontSize: r * .15, color: p.fuerte));
      }
    }
    final angH = (ahora.hour % 12 + ahora.minute / 60) * 30, angM = ahora.minute * 6.0;
    mano(angH, disco * .5, r * .035, p.fuerte);
    mano(angM, disco * .78, r * .022, p.circuito ? p.fuerte : p.acento);
    // (Sin segundero: la hora se actualiza una vez por minuto y así no gasta batería.)
    c.drawCircle(cc, r * .03, Paint()..color = p.acento);
  }

  @override
  bool shouldRepaint(_PintorEsfera o) => o.p != p || o.ahora != ahora || o.fase != fase;
}
