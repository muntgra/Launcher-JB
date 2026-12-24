// ═══════════════════════════════════════════════════════════════════════════════════════════
//  CALENDARIO (la pantalla de la derecha)
// ═══════════════════════════════════════════════════════════════════════════════════════════
//  Arriba, el mes (con el día de hoy marcado y flechas para moverse). Abajo, la agenda:
//   · si Serie JB está instalada, se muestra ADENTRO su widget del Calendario JB (el mismo que se
//     pone en cualquier pantalla de Android). Android pide permiso una sola vez («¿Permitir que
//     Launcher JB cree widgets…?»). Así el launcher muestra los trabajos agendados SIN leer los
//     datos de Serie JB: los dibuja Serie JB misma;
//   · si no está instalada, una tarjeta para descargarla.
// ═══════════════════════════════════════════════════════════════════════════════════════════
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

import '../datos/apps.dart';
import '../datos/jb.dart';
import 'comunes.dart';
import 'panel.dart';

class PantallaCalendario extends StatefulWidget {
  const PantallaCalendario({super.key, required this.abajo});
  final double abajo;
  @override
  State<PantallaCalendario> createState() => _PantallaCalendarioState();
}

class _PantallaCalendarioState extends State<PantallaCalendario> {
  int _desfase = 0; // meses desde el actual
  int _widget = -1;
  bool _disponible = false, _revisado = false;
  bool? _serieVista;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_revisado) {
      _revisado = true;
      _revisarWidget();
    }
  }

  Future<void> _revisarWidget() async {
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
    final hoy = lj.ahora.valor;
    final mes = DateTime(hoy.year, hoy.month + _desfase);
    final arriba = MediaQuery.viewPaddingOf(context).top;
    final serie = lj.jb.instalada(serieJb);
    // Si Serie JB se instaló o se fue mientras el launcher estaba abierto, revisar de nuevo.
    if (_serieVista != null && serie != _serieVista) Future.microtask(_revisarWidget);
    _serieVista = serie;
    return ListView(
      padding: EdgeInsets.fromLTRB(16, arriba + 26, 16, widget.abajo + 8),
      children: [
        Vidrio(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
          child: Column(children: [
            Row(children: [
              Expanded(
                child: Text.rich(
                  TextSpan(children: [
                    TextSpan(text: _mayus(meses[mes.month - 1])),
                    TextSpan(text: '  ${mes.year}', style: TextStyle(color: p.tenue)),
                  ]),
                  style: p.circuito
                      ? p.texto(22, peso: FontWeight.w300)
                      : p.arcano
                          ? TextStyle(fontFamily: 'Cormorant', fontWeight: FontWeight.w600, fontSize: 26, color: p.fuerte)
                          : TextStyle(fontFamily: 'Cinzel', fontSize: 20, letterSpacing: 1.6, color: p.fuerte),
                ),
              ),
              _Flecha(Icons.chevron_left_rounded, 'Mes anterior', () => setState(() => _desfase--)),
              if (_desfase != 0) _Flecha(Icons.today_rounded, 'Volver a hoy', () => setState(() => _desfase = 0)),
              _Flecha(Icons.chevron_right_rounded, 'Mes siguiente', () => setState(() => _desfase++)),
            ]),
            const SizedBox(height: 10),
            _Mes(mes: mes, hoy: hoy),
          ]),
        ),
        TituloGrupo('Agenda',
            derecha: serie
                ? GestureDetector(
                    onTap: () => lj.sistema.abrir(serieJb.paquete, actividad: appsJb.firstWhere((a) => a.id == 'calendario').actividad),
                    child: Text('Abrir Calendario JB', style: p.texto(12, peso: FontWeight.w600, color: p.acento)),
                  )
                : null),
        if (!serie)
          _Tarjeta(
            icono: IconoJb(appsJb.firstWhere((a) => a.id == 'calendario'), tam: 40, apagado: true),
            titulo: 'Tus trabajos agendados, acá',
            texto: 'Con Serie JB instalada, esta pantalla muestra su Calendario JB: trabajos, cumpleaños y recordatorios.',
            boton: BotonAcento('Descargar Serie JB', chico: true, onTap: () => ventanaNoInstalada(context, appsJb.firstWhere((a) => a.id == 'calendario'))),
          )
        else if (_widget > 0)
          _WidgetAlojado(id: _widget, alQuitar: () async {
            await lj.sistema.widgetQuitar();
            _revisarWidget();
          })
        else if (_disponible)
          _Tarjeta(
            icono: IconoJb(appsJb.firstWhere((a) => a.id == 'calendario'), tam: 40),
            titulo: 'Mostrar el Calendario JB acá',
            texto: 'El widget de Serie JB, adentro de esta pantalla. Android te va a preguntar una sola vez si el launcher puede mostrar widgets.',
            boton: BotonAcento('Mostrar', chico: true, icono: Icons.add_rounded, onTap: () async {
              final id = await lj.sistema.widgetPreparar();
              if (mounted) setState(() => _widget = id);
            }),
          )
        else
          _Tarjeta(
            icono: IconoJb(appsJb.firstWhere((a) => a.id == 'calendario'), tam: 40),
            titulo: 'Actualizá Serie JB',
            texto: 'Esta versión de Serie JB todavía no trae el widget del Calendario JB.',
            boton: BotonAcento('Bajar', chico: true, onTap: () => lj.sistema.abrirUrl(serieJb.descarga)),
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
    return IconButton(onPressed: onTap, tooltip: nombre, icon: Icon(icono, color: p.suave), visualDensity: VisualDensity.compact);
  }
}

class _Mes extends StatelessWidget {
  const _Mes({required this.mes, required this.hoy});
  final DateTime mes, hoy;
  @override
  Widget build(BuildContext context) {
    final p = Lj.of(context).paleta;
    final primero = DateTime(mes.year, mes.month, 1);
    final dias = DateTime(mes.year, mes.month + 1, 0).day;
    final hueco = primero.weekday - 1; // la semana empieza el lunes
    final celdas = <Widget>[
      for (final l in const ['L', 'M', 'M', 'J', 'V', 'S', 'D'])
        Center(child: Text(l, style: p.circuito ? p.texto(11.5, peso: FontWeight.w700, color: p.tenue) : TextStyle(fontFamily: 'Cinzel', fontSize: 11.5, fontWeight: FontWeight.w600, color: p.tenue))),
      for (var i = 0; i < hueco; i++) const SizedBox(),
      for (var d = 1; d <= dias; d++)
        Builder(builder: (c) {
          final esHoy = hoy.year == mes.year && hoy.month == mes.month && hoy.day == d;
          final finde = DateTime(mes.year, mes.month, d).weekday >= 6;
          return Center(
            child: Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: esHoy
                  ? BoxDecoration(
                      color: p.acento,
                      shape: p.runico ? BoxShape.rectangle : BoxShape.circle,
                      borderRadius: p.runico ? BorderRadius.circular(6) : null,
                      boxShadow: [if (p.brillo != null) BoxShadow(color: p.brillo!, blurRadius: 14)],
                    )
                  : null,
              child: Text('$d',
                  style: p.arcano
                      ? TextStyle(fontFamily: 'Cormorant', fontWeight: FontWeight.w600, fontSize: 18, color: esHoy ? p.sobreAcento : (finde ? p.tenue : p.fuerte))
                      : p.texto(14, peso: esHoy ? FontWeight.w700 : FontWeight.w500, color: esHoy ? p.sobreAcento : (finde ? p.tenue : p.fuerte))),
            ),
          );
        }),
    ];
    return GridView.count(crossAxisCount: 7, shrinkWrap: true, padding: EdgeInsets.zero, physics: const NeverScrollableScrollPhysics(), childAspectRatio: 1.12, children: celdas);
  }
}

class _Tarjeta extends StatelessWidget {
  const _Tarjeta({required this.icono, required this.titulo, required this.texto, required this.boton});
  final Widget icono, boton;
  final String titulo, texto;
  @override
  Widget build(BuildContext context) {
    final p = Lj.of(context).paleta;
    return Vidrio(
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        icono,
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(titulo, style: p.texto(15, peso: FontWeight.w700)),
            const SizedBox(height: 4),
            Text(texto, style: p.texto(13, color: p.suave, alto: 1.4)),
            const SizedBox(height: 12),
            boton,
          ]),
        ),
      ]),
    );
  }
}

/// El widget real del Calendario JB (lo dibuja Serie JB; el launcher solo le da lugar).
class _WidgetAlojado extends StatelessWidget {
  const _WidgetAlojado({required this.id, required this.alQuitar});
  final int id;
  final VoidCallback alQuitar;
  @override
  Widget build(BuildContext context) {
    final p = Lj.of(context).paleta;
    return Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(p.arcano ? 18 : 22),
        child: SizedBox(
          height: 360,
          child: defaultTargetPlatform == TargetPlatform.android
              ? AndroidView(
                  viewType: 'launcherjb/widget',
                  creationParams: {'id': id},
                  creationParamsCodec: const StandardMessageCodec(),
                  // El widget recibe toques y deslizamientos verticales (su lista, abrir un evento);
                  // los horizontales siguen cambiando de pantalla.
                  gestureRecognizers: {
                    Factory<VerticalDragGestureRecognizer>(() => VerticalDragGestureRecognizer()),
                    Factory<TapGestureRecognizer>(() => TapGestureRecognizer()),
                    Factory<LongPressGestureRecognizer>(() => LongPressGestureRecognizer()),
                  },
                  hitTestBehavior: PlatformViewHitTestBehavior.opaque,
                )
              : const SizedBox(),
        ),
      ),
      TextButton(onPressed: alQuitar, child: Text('Sacar el widget', style: p.texto(12, color: p.tenue))),
    ]);
  }
}
