// ═══════════════════════════════════════════════════════════════════════════════════════════
//  CALENDARIO (la pantalla de la derecha, ENTERA) — como en docs/pantallas.png
// ═══════════════════════════════════════════════════════════════════════════════════════════
//  Arriba: el ícono del Calendario JB, el mes («Diciembre» / «2026 · Calendario JB») y los botones
//  «Hoy» y «+ Evento» (abre Calendario JB para agendar). Después, el mes: cada día con sus puntitos
//  de colores (trabajos, cumpleaños, recordatorios, feriados) y hoy resaltado; la leyenda; y
//  «HOY Y LO PRÓXIMO»: tarjetas con la barrita del color del tipo, título, dónde / con quién, y a la
//  derecha la hora o el día y el tipo. Tocar un día muestra ese día; tocar un evento abre Calendario
//  JB en ese día. Sin dock: la pantalla es toda del calendario.
//  Los datos vienen del resumen de SOLO LECTURA de Serie JB (lib/datos/resumen.dart).
//  En Ajustes se puede elegir «Widget en una página»: el widget del Calendario JB de Serie JB,
//  alojado acá (AppWidgetHost en MainActivity.kt).
// ═══════════════════════════════════════════════════════════════════════════════════════════
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

import '../datos/apps.dart';
import '../datos/jb.dart';
import '../datos/resumen.dart';
import 'comunes.dart';
import 'panel.dart';

const _diasCortos = ['Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom'];

class PantallaCalendario extends StatefulWidget {
  const PantallaCalendario({super.key, required this.abajo});
  final double abajo;
  @override
  State<PantallaCalendario> createState() => _PantallaCalendarioState();
}

class _PantallaCalendarioState extends State<PantallaCalendario> {
  int _desfase = 0; // meses desde el actual
  DateTime? _elegido; // día tocado (null = hoy y lo próximo)

  @override
  Widget build(BuildContext context) {
    final lj = Lj.of(context);
    if (lj.ajustes.calendarioModo == 'widget') return _PaginaWidget(abajo: widget.abajo);
    final p = lj.paleta;
    final ahora = lj.ahora.valor;
    final hoy = DateTime(ahora.year, ahora.month, ahora.day);
    final mes = DateTime(hoy.year, hoy.month + _desfase);
    final arriba = MediaQuery.viewPaddingOf(context).top;
    final r = lj.resumen;
    final calAct = appsJb.firstWhere((a) => a.id == 'calendario');
    final titulo = p.circuito
        ? p.texto(26, peso: FontWeight.w700).copyWith(letterSpacing: -.4, height: 1.1)
        : p.arcano
            ? TextStyle(fontFamily: 'Cormorant', fontWeight: FontWeight.w600, fontSize: 30, color: p.fuerte, height: 1)
            : TextStyle(fontFamily: 'Cinzel', fontSize: 22, letterSpacing: 1.6, color: p.fuerte, height: 1.1);
    Widget pildora(String texto, {IconData? icono, bool lleno = false, required VoidCallback onTap}) => Material(
          color: lleno ? p.acento : p.card,
          shape: StadiumBorder(side: BorderSide(color: lleno ? p.acento : p.borde)),
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: onTap,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: texto.isEmpty ? 10 : 14, vertical: 9),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                if (icono != null) Icon(icono, size: texto.isEmpty ? 22 : 18, color: lleno ? p.sobreAcento : p.fuerte),
                if (icono != null && texto.isNotEmpty) const SizedBox(width: 4),
                if (texto.isNotEmpty) Text(texto, style: p.texto(14, peso: FontWeight.w600, color: lleno ? p.sobreAcento : p.fuerte)),
              ]),
            ),
          ),
        );

    // ── La lista de abajo ──
    final elegido = _elegido;
    final List<(DateTime, EventoR)> lista = elegido == null ? r.proximos(ahora) : [for (final e in r.delDia(elegido)) (elegido, e)];
    final tituloLista = elegido == null
        ? 'Hoy y lo próximo'
        : (elegido == hoy ? 'Hoy, ${diaDe(elegido)} ${elegido.day}' : '${diaDe(elegido)} ${fechaLarga(elegido)}');

    return ListView(
      padding: EdgeInsets.fromLTRB(16, arriba + 20, 16, widget.abajo + 8),
      children: [
        Row(children: [
          IconoJb(calAct, tam: 40),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(_mayus(meses[mes.month - 1]), maxLines: 1, style: titulo)),
              const SizedBox(height: 2),
              Text('${mes.year} · Calendario JB', maxLines: 1, overflow: TextOverflow.ellipsis, style: p.texto(13, color: p.suave)),
            ]),
          ),
          pildora('Hoy', onTap: () {
            HapticFeedback.selectionClick();
            setState(() {
              _desfase = 0;
              _elegido = null;
            });
          }),
          const SizedBox(width: 8),
          pildora(MediaQuery.sizeOf(context).width < 380 ? '' : 'Evento', icono: Icons.add_rounded, lleno: true, onTap: () {
            if (lj.jb.instalada(serieJb)) {
              abrirEnSerie(lj.sistema, _elegido == null ? 'nuevo' : 'dia:${isoDe(_elegido!)}');
            } else {
              ventanaNoInstalada(context, calAct);
            }
          }),
        ]),
        const SizedBox(height: 16),
        Vidrio(
          padding: const EdgeInsets.fromLTRB(10, 6, 10, 10),
          child: Column(children: [
            Row(children: [
              _Flecha(Icons.chevron_left_rounded, 'Mes anterior', () => setState(() => _desfase--)),
              const Spacer(),
              if (_desfase != 0) Text('${_mayus(meses[mes.month - 1])} ${mes.year}', style: p.texto(12.5, peso: FontWeight.w600, color: p.tenue)),
              const Spacer(),
              _Flecha(Icons.chevron_right_rounded, 'Mes siguiente', () => setState(() => _desfase++)),
            ]),
            _Mes(
              mes: mes,
              hoy: hoy,
              elegido: _elegido,
              puntos: (d) => [for (final e in r.delDia(d)) if (e.tipo != 'e') e.tipo],
              alTocar: (d) => setState(() => _elegido = (_elegido == d ? null : d)),
            ),
          ]),
        ),
        const SizedBox(height: 10),
        Wrap(spacing: 14, runSpacing: 4, children: [
          for (final (t, n) in const [('t', 'Trabajos'), ('c', 'Cumpleaños'), ('r', 'Recordatorios'), ('f', 'Feriados')])
            Row(mainAxisSize: MainAxisSize.min, children: [
              Container(width: 7, height: 7, decoration: BoxDecoration(color: colorTipo(p, t), shape: BoxShape.circle)),
              const SizedBox(width: 6),
              Text(n, style: p.texto(12.5, color: p.suave)),
            ]),
        ]),
        TituloGrupo(tituloLista,
            derecha: elegido == null
                ? null
                : GestureDetector(onTap: () => setState(() => _elegido = null), child: Text('Ver lo próximo', style: p.texto(12.5, peso: FontWeight.w600, color: p.acento)))),
        if (!r.hayDatos)
          _Explicacion(estado: r.estado)
        else if (lista.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
            child: Text(elegido == null ? 'No tenés nada agendado en las próximas semanas.' : 'Nada agendado este día.', style: p.texto(14, color: p.suave)),
          )
        else
          for (final (d, e) in lista)
            _TarjetaEvento(
              dia: d,
              e: e,
              ahora: ahora,
              mostrarDia: elegido == null,
              onTap: () => abrirEnSerie(lj.sistema, 'dia:${isoDe(d)}'),
            ),
      ],
    );
  }

  static String _mayus(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}

class _Flecha extends StatelessWidget {
  const _Flecha(this.icono, this.nombre, this.onTap);
  final IconData icono;
  final String nombre;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final p = Lj.of(context).paleta;
    return IconButton(onPressed: onTap, tooltip: nombre, icon: Icon(icono, color: p.tenue, size: 22), visualDensity: VisualDensity.compact);
  }
}

class _Mes extends StatelessWidget {
  const _Mes({required this.mes, required this.hoy, required this.elegido, required this.puntos, required this.alTocar});
  final DateTime mes, hoy;
  final DateTime? elegido;
  final List<String> Function(DateTime) puntos;
  final ValueChanged<DateTime> alTocar;
  @override
  Widget build(BuildContext context) {
    final p = Lj.of(context).paleta;
    final primero = DateTime(mes.year, mes.month, 1);
    final dias = DateTime(mes.year, mes.month + 1, 0).day;
    final hueco = primero.weekday - 1; // la semana empieza el lunes
    final letra = p.circuito
        ? p.texto(12, peso: FontWeight.w600, color: p.tenue)
        : TextStyle(fontFamily: 'Cinzel', fontSize: 12, fontWeight: FontWeight.w600, color: p.tenue);
    final celdas = <Widget>[
      for (final l in const ['L', 'M', 'M', 'J', 'V', 'S', 'D']) Center(child: Text(l, style: letra)),
      for (var i = 0; i < hueco; i++) const SizedBox(),
      for (var n = 1; n <= dias; n++)
        Builder(builder: (c) {
          final d = DateTime(mes.year, mes.month, n);
          final esHoy = d == hoy, esElegido = d == elegido;
          final tipos = <String>[];
          for (final t in puntos(d)) {
            if (!tipos.contains(t)) tipos.add(t);
          }
          final radio = BorderRadius.circular(p.arcano ? 20 : (p.runico ? 6 : 12));
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              HapticFeedback.selectionClick();
              alTocar(d);
            },
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: esHoy
                    ? BoxDecoration(color: p.acento, borderRadius: radio, boxShadow: [if (p.brillo != null) BoxShadow(color: p.brillo!, blurRadius: 14)])
                    : esElegido
                        ? BoxDecoration(border: Border.all(color: p.acento, width: 1.6), borderRadius: radio)
                        : null,
                child: Text('$n',
                    style: p.arcano
                        ? TextStyle(fontFamily: 'Cormorant', fontWeight: FontWeight.w600, fontSize: 21, color: esHoy ? p.sobreAcento : p.fuerte)
                        : p.texto(17, peso: esHoy ? FontWeight.w700 : FontWeight.w500, color: esHoy ? p.sobreAcento : p.fuerte)),
              ),
              const SizedBox(height: 3),
              SizedBox(
                height: 6,
                child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  for (final t in tipos.take(3))
                    Container(
                      width: 5,
                      height: 5,
                      margin: const EdgeInsets.symmetric(horizontal: 1.5),
                      decoration: BoxDecoration(color: esHoy ? p.fuerte : colorTipo(p, t), shape: BoxShape.circle),
                    ),
                ]),
              ),
            ]),
          );
        }),
    ];
    return GridView.count(crossAxisCount: 7, shrinkWrap: true, padding: EdgeInsets.zero, physics: const NeverScrollableScrollPhysics(), childAspectRatio: .84, children: celdas);
  }
}

class _TarjetaEvento extends StatelessWidget {
  const _TarjetaEvento({required this.dia, required this.e, required this.ahora, required this.mostrarDia, required this.onTap});
  final DateTime dia, ahora;
  final EventoR e;
  final bool mostrarDia;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final p = Lj.of(context).paleta;
    final hoy = DateTime(ahora.year, ahora.month, ahora.day);
    final col = colorTipo(p, e.tipo);
    final paso = Resumen.yaPaso(e, dia, ahora);
    // A la derecha: la hora si es hoy; si no, el día («Vie 25»), o el día y la hora.
    final cuando = dia == hoy || !mostrarDia
        ? (e.todoElDia ? (dia == hoy ? 'Hoy' : 'Todo el día') : e.hora)
        : '${_diasCortos[dia.weekday - 1]} ${dia.day}${e.todoElDia ? '' : ' · ${e.hora}'}';
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GestureDetector(
        onTap: onTap,
        child: Vidrio(
          padding: const EdgeInsets.fromLTRB(12, 12, 16, 12),
          child: IntrinsicHeight(
            child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Container(width: 4, decoration: BoxDecoration(color: col, borderRadius: BorderRadius.circular(2))),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text(e.titulo,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: p.texto(16, peso: FontWeight.w700, color: paso ? p.tenue : p.fuerte).copyWith(decoration: paso ? TextDecoration.lineThrough : null)),
                  const SizedBox(height: 2),
                  Text(e.detalle, maxLines: 1, overflow: TextOverflow.ellipsis, style: p.texto(13.5, color: p.suave)),
                ]),
              ),
              const SizedBox(width: 10),
              Column(crossAxisAlignment: CrossAxisAlignment.end, mainAxisAlignment: MainAxisAlignment.center, children: [
                Text(cuando, style: p.texto(15, peso: FontWeight.w700)),
                const SizedBox(height: 3),
                Text(e.etiqueta.toUpperCase(), style: p.texto(11, peso: FontWeight.w700, color: col).copyWith(letterSpacing: 1.2)),
              ]),
            ]),
          ),
        ),
      ),
    );
  }
}

/// Sin datos de Serie JB: por qué, y qué hacer.
class _Explicacion extends StatelessWidget {
  const _Explicacion({required this.estado});
  final String estado;
  @override
  Widget build(BuildContext context) {
    final lj = Lj.of(context);
    final p = lj.paleta;
    final cal = appsJb.firstWhere((a) => a.id == 'calendario');
    String titulo, texto = '';
    String? boton;
    VoidCallback? accion;
    switch (estado) {
      case 'noInstalada':
        titulo = 'Tus trabajos agendados, acá';
        texto = 'Con Serie JB instalada, acá ves tus trabajos, cumpleaños, recordatorios y feriados.';
        boton = 'Descargar Serie JB';
        accion = () => ventanaNoInstalada(context, cal);
      case 'viejo':
        titulo = 'Actualizá Serie JB';
        texto = 'Esta versión de Serie JB todavía no comparte su agenda con el launcher.';
        boton = 'Bajar';
        accion = () => lj.sistema.abrirUrl(serieJb.descarga);
      case 'sinPermiso':
        titulo = 'Falta un paso';
        texto = 'Serie JB no le deja ver su agenda a esta copia del launcher. Desinstalá Launcher JB y volvé a instalarlo (la Serie JB nueva tiene que estar instalada antes).';
      case 'cargando':
        titulo = 'Leyendo tu agenda…';
      default:
        titulo = 'No se pudo leer la agenda';
        texto = 'Abrí Serie JB una vez y volvé.';
        boton = 'Abrir Serie JB';
        accion = () => abrirEnSerie(lj.sistema, 'calendario');
    }
    return Vidrio(
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        IconoJb(cal, tam: 40, apagado: estado == 'noInstalada'),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(titulo, style: p.texto(15, peso: FontWeight.w700)),
            if (texto.isNotEmpty) ...[const SizedBox(height: 4), Text(texto, style: p.texto(13, color: p.suave, alto: 1.4))],
            if (boton != null) ...[const SizedBox(height: 12), BotonAcento(boton, chico: true, onTap: accion)],
          ]),
        ),
      ]),
    );
  }
}

/// «Widget en una página»: el widget del Calendario JB de Serie JB, a pantalla completa.
class _PaginaWidget extends StatefulWidget {
  const _PaginaWidget({required this.abajo});
  final double abajo;
  @override
  State<_PaginaWidget> createState() => _PaginaWidgetState();
}

class _PaginaWidgetState extends State<_PaginaWidget> {
  int _widget = -1;
  bool _disponible = false, _revisado = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_revisado) {
      _revisado = true;
      _revisar();
    }
  }

  Future<void> _revisar() async {
    final s = Lj.of(context).sistema;
    final d = await s.widgetDisponible();
    final id = d ? await s.widgetId() : -1;
    if (mounted) {
      setState(() {
        _disponible = d;
        _widget = id;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final lj = Lj.of(context);
    final p = lj.paleta;
    final arriba = MediaQuery.viewPaddingOf(context).top;
    final cal = appsJb.firstWhere((a) => a.id == 'calendario');
    Widget cuerpo;
    if (_widget > 0) {
      cuerpo = ClipRRect(
        borderRadius: BorderRadius.circular(p.arcano ? 18 : 22),
        child: defaultTargetPlatform == TargetPlatform.android
            ? AndroidView(
                viewType: 'launcherjb/widget',
                creationParams: {'id': _widget},
                creationParamsCodec: const StandardMessageCodec(),
                // El widget recibe toques y deslizamientos verticales; los horizontales siguen
                // cambiando de pantalla.
                gestureRecognizers: {
                  Factory<VerticalDragGestureRecognizer>(() => VerticalDragGestureRecognizer()),
                  Factory<TapGestureRecognizer>(() => TapGestureRecognizer()),
                  Factory<LongPressGestureRecognizer>(() => LongPressGestureRecognizer()),
                },
                hitTestBehavior: PlatformViewHitTestBehavior.opaque,
              )
            : const SizedBox(),
      );
    } else {
      cuerpo = Center(
        child: Vidrio(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            IconoJb(cal, tam: 56, apagado: !_disponible),
            const SizedBox(height: 12),
            Text(_disponible ? 'El widget del Calendario JB, en toda esta pantalla' : 'Hace falta Serie JB actualizada', textAlign: TextAlign.center, style: p.texto(16, peso: FontWeight.w700)),
            const SizedBox(height: 6),
            Text(
                _disponible
                    ? 'Android te va a preguntar una sola vez si el launcher puede mostrar widgets.'
                    : 'El widget lo dibuja Serie JB. Si preferís, en Ajustes elegí el Calendario «Completo».',
                textAlign: TextAlign.center,
                style: p.texto(13, color: p.suave, alto: 1.4)),
            const SizedBox(height: 14),
            if (_disponible)
              BotonAcento('Mostrar el widget', icono: Icons.add_rounded, onTap: () async {
                final id = await lj.sistema.widgetPreparar();
                if (mounted) setState(() => _widget = id);
              })
            else
              BotonAcento('Ver Serie JB', onTap: () => ventanaNoInstalada(context, cal)),
          ]),
        ),
      );
    }
    return Padding(
      padding: EdgeInsets.fromLTRB(12, arriba + 12, 12, widget.abajo + 4),
      child: Column(children: [
        Expanded(child: cuerpo),
        if (_widget > 0)
          TextButton(
            onPressed: () async {
              await lj.sistema.widgetQuitar();
              _revisar();
            },
            child: Text('Sacar el widget', style: p.texto(12, color: p.tenue)),
          ),
      ]),
    );
  }
}
