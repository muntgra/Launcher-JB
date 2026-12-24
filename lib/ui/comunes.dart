// ═══════════════════════════════════════════════════════════════════════════════════════════
//  PIEZAS COMUNES DE LA INTERFAZ
// ═══════════════════════════════════════════════════════════════════════════════════════════
//  · [Lj]: acceso a todo lo del launcher desde cualquier pantalla (ajustes, apps, estado JB, clima,
//    hora y la paleta del estilo activo).
//  · [IconoApp]: el ícono de una app con el MARCO del estilo (vidrio redondeado en Circuito, sello
//    redondo con filete dorado en Arcano, piedra con escarcha en Rúnico). Las apps JB usan su
//    ícono propio, entonado con el estilo como en las maquetas (giro de matiz).
//  · [Vidrio]: tarjeta translúcida con desenfoque (el «card» de las maquetas).
//  · [menuDeApp]: el menú de mantener apretado (abrir, poner/sacar del inicio, información,
//    desinstalar).
// ═══════════════════════════════════════════════════════════════════════════════════════════
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../datos/ajustes.dart';
import '../datos/apps.dart';
import '../datos/clima.dart';
import '../datos/jb.dart';
import '../datos/resumen.dart';
import '../datos/sistema.dart';
import '../estilo/paletas.dart';

class Lj extends InheritedWidget {
  const Lj({super.key, required this.ajustes, required this.lanzador, required this.jb, required this.clima, required this.ahora, required this.resumen, required this.musica, required this.paleta, required super.child});

  /// El mismo acceso, con otra paleta u otro hijo (hojas, cajón, ajustes).
  Lj con({required Widget child, Paleta? paleta}) =>
      Lj(ajustes: ajustes, lanzador: lanzador, jb: jb, clima: clima, ahora: ahora, resumen: resumen, musica: musica, paleta: paleta ?? this.paleta, child: child);
  final Ajustes ajustes;
  final Lanzador lanzador;
  final EstadoJb jb;
  final Clima clima;
  final Ahora ahora;
  final Resumen resumen;
  final AhoraSuena musica;
  final Paleta paleta;

  Sistema get sistema => lanzador.sistema;

  static Lj of(BuildContext c) => c.dependOnInheritedWidgetOfExactType<Lj>()!;

  @override
  bool updateShouldNotify(Lj o) => true;
}

/// Matriz de color que gira el matiz [grados] y ajusta la saturación (el hue-rotate de CSS).
List<double> giroDeMatiz(double grados, [double sat = 1]) {
  final a = grados * math.pi / 180, co = math.cos(a), si = math.sin(a);
  // Matriz de hue-rotate de la especificación de filtros de CSS.
  final m = [
    .213 + co * .787 - si * .213, .715 - co * .715 - si * .715, .072 - co * .072 + si * .928,
    .213 - co * .213 + si * .143, .715 + co * .285 + si * .140, .072 - co * .072 - si * .283,
    .213 - co * .213 - si * .787, .715 - co * .715 + si * .715, .072 + co * .928 + si * .072,
  ];
  // Saturación alrededor del gris (luminancia).
  final s = [
    .213 + .787 * sat, .715 - .715 * sat, .072 - .072 * sat,
    .213 - .213 * sat, .715 + .285 * sat, .072 - .072 * sat,
    .213 - .213 * sat, .715 - .715 * sat, .072 + .928 * sat,
  ];
  List<double> mult(List<double> x, List<double> y) => [
        for (var f = 0; f < 3; f++)
          for (var k = 0; k < 3; k++) x[f * 3] * y[k] + x[f * 3 + 1] * y[3 + k] + x[f * 3 + 2] * y[6 + k]
      ];
  final r = mult(s, m);
  return [r[0], r[1], r[2], 0, 0, r[3], r[4], r[5], 0, 0, r[6], r[7], r[8], 0, 0, 0, 0, 0, 1, 0];
}

/// El tono de los íconos JB en cada estilo (como el filtroJB de las maquetas).
ColorFilter? filtroJb(Paleta p) => p.arcano
    ? ColorFilter.matrix(giroDeMatiz(40, 1.1))
    : p.runico
        ? ColorFilter.matrix(giroDeMatiz(-28, .95))
        : null;

/// El ícono de una app JB (guardado en el launcher), aunque no esté instalada.
class IconoJb extends StatelessWidget {
  const IconoJb(this.app, {super.key, this.tam = 56, this.apagado = false});
  final AppJb app;
  final double tam;
  final bool apagado;

  @override
  Widget build(BuildContext context) {
    final p = Lj.of(context).paleta;
    // RENDIMIENTO: el tono de cada estilo ya viene pintado en el archivo (assets/apps/arcano/…,
    // assets/apps/runico/…; los genera docs/maquetas/iconos_estilo.py), y «apagado» se pinta con
    // el propio Image (gris + transparencia): ninguna capa extra por ícono.
    final ruta = p.circuito ? app.imagen : app.imagen.replaceFirst('assets/apps/', 'assets/apps/${p.estilo}/');
    final px = (tam * MediaQuery.devicePixelRatioOf(context)).round();
    return Container(
      width: tam,
      height: tam,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(tam * .27),
        boxShadow: [if (!apagado) BoxShadow(color: Colors.black.withValues(alpha: p.oscuro ? .3 : .14), blurRadius: 8, offset: const Offset(0, 3))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(tam * .27),
        child: Image.asset(
          ruta,
          width: tam,
          height: tam,
          cacheWidth: px,
          filterQuality: FilterQuality.medium,
          color: apagado ? const Color(0xFF808080) : null,
          colorBlendMode: apagado ? BlendMode.saturation : null,
          opacity: apagado ? const AlwaysStoppedAnimation(.5) : null,
        ),
      ),
    );
  }
}

/// El marco temático de un ícono (para las apps de otros).
BoxDecoration marcoIcono(Paleta p, double tam) => BoxDecoration(
      borderRadius: BorderRadius.circular(p.radioIcono(tam)),
      gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [p.ico1, p.ico2]),
      border: Border.all(color: p.icoBorde),
      boxShadow: [
        if (p.runico && p.brillo != null) BoxShadow(color: p.brillo!, blurRadius: 12),
        BoxShadow(color: Colors.black.withValues(alpha: p.oscuro ? .35 : (p.circuito ? .08 : .1)), blurRadius: 16, offset: const Offset(0, 6)),
      ],
    );

/// Glifo genérico (sin logos de nadie) para cuando Android no da el ícono o en las pruebas.
IconData glifoDe(AppInfo a) {
  final n = sinTildes('${a.nombre} ${a.paquete}');
  if (n.contains('whatsapp') || n.contains('mensaje') || n.contains('telegram')) return Icons.chat_bubble_outline_rounded;
  if (n.contains('vending') || n.contains('store') || n.contains('tienda')) return Icons.shopping_bag_outlined;
  if (n.contains('chrome') || n.contains('browser') || n.contains('naveg') || n.contains('firefox')) return Icons.public_rounded;
  if (n.contains('mercadopago') || n.contains('pago') || n.contains('banco')) return Icons.account_balance_wallet_outlined;
  if (n.contains('camara') || n.contains('camera')) return Icons.photo_camera_outlined;
  if (n.contains('telefono') || n.contains('dialer') || n.contains('phone')) return Icons.call_outlined;
  if (n.contains('ajustes') || n.contains('settings')) return Icons.settings_outlined;
  if (n.contains('mail') || n.contains('correo')) return Icons.mail_outline_rounded;
  if (n.contains('maps') || n.contains('mapa')) return Icons.map_outlined;
  if (n.contains('foto') || n.contains('galer') || n.contains('photo')) return Icons.photo_outlined;
  if (n.contains('musica') || n.contains('music') || n.contains('spotify')) return Icons.music_note_outlined;
  if (n.contains('reloj') || n.contains('clock') || n.contains('alarm')) return Icons.alarm_rounded;
  if (n.contains('calendar')) return Icons.calendar_month_outlined;
  return Icons.apps_rounded;
}

class IconoApp extends StatelessWidget {
  const IconoApp(this.app, {super.key, this.tam = 56});
  final AppInfo app;
  final double tam;

  @override
  Widget build(BuildContext context) {
    final lj = Lj.of(context);
    final jb = lj.lanzador.jbDe(app);
    if (jb != null) return IconoJb(jb, tam: tam);
    final p = lj.paleta;
    return FutureBuilder<Uint8List?>(
      future: lj.lanzador.icono(app),
      builder: (c, s) {
        final b = s.data;
        final r = p.radioIcono(tam);
        if (b == null) {
          return Container(
            width: tam,
            height: tam,
            decoration: marcoIcono(p, tam),
            child: Icon(glifoDe(app), size: tam * .46, color: p.glifo),
          );
        }
        // El ícono real de la app, recortado con la forma del estilo y con su filete.
        return Container(
          width: tam,
          height: tam,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(r),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: p.oscuro ? .32 : .1), blurRadius: 14, offset: const Offset(0, 5))],
          ),
          foregroundDecoration: BoxDecoration(borderRadius: BorderRadius.circular(r), border: Border.all(color: p.arcano ? p.icoBorde : p.icoBorde.withValues(alpha: p.icoBorde.a * .7), width: p.arcano ? 1.6 : 1)),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(r),
            child: Image.memory(b, width: tam, height: tam, cacheWidth: (tam * MediaQuery.devicePixelRatioOf(c)).round(), fit: BoxFit.cover, gaplessPlayback: true, filterQuality: FilterQuality.medium),
          ),
        );
      },
    );
  }
}

/// Un ícono con su nombre debajo (cajón, inicio). Tocar abre; mantener abre el menú.
class AppConNombre extends StatelessWidget {
  const AppConNombre(this.app, {super.key, this.tam = 56, this.nombre = true, this.alAbrir, this.punto = false});
  final AppInfo app;
  final double tam;
  final bool nombre, punto;
  final VoidCallback? alAbrir;

  @override
  Widget build(BuildContext context) {
    final lj = Lj.of(context);
    final p = lj.paleta;
    final jb = lj.lanzador.jbDe(app);
    return Semantics(
      button: true,
      label: app.nombre,
      excludeSemantics: true,
      child: InkResponse(
        radius: tam * .8,
        onTap: () {
          HapticFeedback.selectionClick();
          lj.sistema.abrir(app.paquete, actividad: app.actividad);
          alAbrir?.call();
        },
        onLongPress: () {
          HapticFeedback.mediumImpact();
          menuDeApp(context, app);
        },
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Stack(clipBehavior: Clip.none, children: [
            IconoApp(app, tam: tam),
            if (punto || (jb != null && lj.jb.hayNueva(jb.producto))) Positioned(top: -3, right: -3, child: PuntoNovedad(p)),
          ]),
          if (nombre) ...[
            const SizedBox(height: 7),
            SizedBox(
              width: tam + 22,
              child: Text(app.nombre,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: p.texto(12, peso: FontWeight.w600, color: p.fuerte).copyWith(shadows: [if (p.oscuro) const Shadow(color: Color(0x99000000), blurRadius: 6)])),
            ),
          ],
        ]),
      ),
    );
  }
}

/// El puntito ámbar de «hay versión nueva».
class PuntoNovedad extends StatelessWidget {
  const PuntoNovedad(this.p, {super.key, this.tam = 14});
  final Paleta p;
  final double tam;
  @override
  Widget build(BuildContext context) => Container(
        width: tam,
        height: tam,
        decoration: BoxDecoration(color: const Color(0xFFF59E0B), shape: BoxShape.circle, border: Border.all(color: p.bg, width: 2)),
      );
}

/// Achica las medidas en celulares angostos: todo se diseñó sobre 412 de ancho, y por ejemplo el
/// Redmi 14C mide 360 (sin esto, íconos y reloj se ven grandes).
double esc(BuildContext c, double v) => v * (MediaQuery.sizeOf(c).width / 412).clamp(.8, 1.0);

/// La tarjeta translúcida de los estilos (vidrio esmerilado en Circuito y Rúnico, terciopelo con
/// filete dorado en Arcano).
class Vidrio extends StatelessWidget {
  const Vidrio({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.radio, this.solido = false});
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double? radio;

  /// Sin desenfoque (para listas largas: más liviano).
  final bool solido;

  @override
  Widget build(BuildContext context) {
    final p = Lj.of(context).paleta;
    final r = BorderRadius.circular(radio ?? (p.arcano ? 18 : p.runico ? 14 : 22));
    final caja = Container(
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: r,
        // «Sólido» (hojas de abajo, listas largas): casi opaco, para que no se mezcle con lo de atrás.
        // RENDIMIENTO: sin desenfoque (en un celular común, desenfocar cada tarjeta encima de un fondo
        // que se mueve es lo que más traba). En su lugar, la tarjeta es un poco más opaca.
        color: solido ? p.cardS.withValues(alpha: .98) : p.card.withValues(alpha: p.card.a < .86 ? .86 : p.card.a),
        border: Border.all(color: p.borde),
        gradient: p.arcano && p.oscuro && !solido
            ? LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [p.card.withValues(alpha: .88), const Color(0xDB120A22)])
            : null,
      ),
      child: child,
    );
    return caja;
  }
}

class TituloGrupo extends StatelessWidget {
  const TituloGrupo(this.texto, {super.key, this.derecha});
  final String texto;
  final Widget? derecha;
  @override
  Widget build(BuildContext context) {
    final p = Lj.of(context).paleta;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 18, 4, 10),
      child: Row(children: [
        if (p.arcano) Text('✦  ', style: TextStyle(color: p.acento, fontSize: 10)),
        // (Rúnico: un separador «᛫», que es puntuación, no una runa suelta; ver CONCEPTO.md.)
        if (p.runico) Text('᛫  ', style: TextStyle(fontFamily: 'Runic', color: p.acento, fontSize: 14)),
        Expanded(child: Text(texto.toUpperCase(), style: p.tituloGrupo)),
        ?derecha,
      ]),
    );
  }
}

/// Botón con el acento del estilo.
class BotonAcento extends StatelessWidget {
  const BotonAcento(this.texto, {super.key, required this.onTap, this.icono, this.chico = false, this.secundario = false});
  final String texto;
  final VoidCallback? onTap;
  final IconData? icono;
  final bool chico, secundario;
  @override
  Widget build(BuildContext context) {
    final p = Lj.of(context).paleta;
    final fondo = secundario ? p.acentoF : p.acento, frente = secundario ? p.acento : p.sobreAcento;
    return Material(
      color: fondo,
      borderRadius: BorderRadius.circular(p.arcano ? 10 : 999),
      child: InkWell(
        borderRadius: BorderRadius.circular(p.arcano ? 10 : 999),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: chico ? 12 : 16, vertical: chico ? 7 : 10),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            if (icono != null) ...[Icon(icono, size: chico ? 15 : 17, color: frente), const SizedBox(width: 6)],
            Text(texto,
                style: p.arcano
                    ? TextStyle(fontFamily: 'Cinzel', fontWeight: FontWeight.w700, fontSize: chico ? 11 : 12.5, letterSpacing: 1, color: frente)
                    : p.texto(chico ? 12.5 : 13.5, peso: FontWeight.w700, color: frente)),
          ]),
        ),
      ),
    );
  }
}

/// Hoja de abajo con el estilo del launcher.
Future<T?> hoja<T>(BuildContext context, Widget Function(BuildContext) contenido) {
  final lj = Lj.of(context);
  final p = lj.paleta;
  return showModalBottomSheet<T>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    barrierColor: Colors.black.withValues(alpha: p.oscuro ? .45 : .25),
    builder: (c) => lj.con(
      child: Theme(
        data: p.tema,
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
            child: Vidrio(
              solido: true,
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 14),
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Center(child: Container(width: 38, height: 4, margin: const EdgeInsets.only(bottom: 12), decoration: BoxDecoration(color: p.tenue.withValues(alpha: .5), borderRadius: BorderRadius.circular(2)))),
                Builder(builder: contenido),
              ]),
            ),
          ),
        ),
      ),
    ),
  );
}

class OpcionHoja extends StatelessWidget {
  const OpcionHoja(this.icono, this.texto, this.onTap, {super.key, this.detalle, this.peligro = false});
  final IconData icono;
  final String texto;
  final String? detalle;
  final VoidCallback onTap;
  final bool peligro;
  @override
  Widget build(BuildContext context) {
    final p = Lj.of(context).paleta;
    final col = peligro ? p.rojo : p.fuerte;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        child: Row(children: [
          Icon(icono, size: 21, color: peligro ? p.rojo : p.acento),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(texto, style: p.texto(15, peso: FontWeight.w600, color: col)),
              if (detalle != null) Padding(padding: const EdgeInsets.only(top: 2), child: Text(detalle!, style: p.texto(12.5, color: p.tenue))),
            ]),
          ),
        ]),
      ),
    );
  }
}

/// Mantener apretada una app: abrir, poner/sacar del inicio, información y desinstalar.
Future<void> menuDeApp(BuildContext context, AppInfo app) {
  final lj = Lj.of(context);
  final jb = lj.lanzador.jbDe(app);
  return hoja(context, (c) {
    final p = lj.paleta;
    final enInicio = lj.ajustes.estaEnInicio(app.clave);
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        IconoApp(app, tam: 46),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(app.nombre, style: p.texto(17, peso: FontWeight.w700)),
            Text(jb != null ? '${jb.producto.nombre} · v${lj.jb.versionInstalada(jb.producto)?.nombre ?? '—'}' : app.paquete, style: p.texto(12, color: p.tenue)),
          ]),
        ),
      ]),
      const SizedBox(height: 8),
      OpcionHoja(Icons.open_in_new_rounded, 'Abrir', () {
        Navigator.pop(c);
        lj.sistema.abrir(app.paquete, actividad: app.actividad);
      }),
      if (jb != null && lj.jb.hayNueva(jb.producto))
        OpcionHoja(Icons.system_update_alt_rounded, 'Descargar la versión nueva', () {
          Navigator.pop(c);
          lj.sistema.abrirUrl(jb.producto.descarga);
        }, detalle: 'v1.0.${lj.jb.ultima(jb.producto)} · se instala encima, sin perder nada'),
      OpcionHoja(enInicio ? Icons.remove_circle_outline_rounded : Icons.add_circle_outline_rounded, enInicio ? 'Sacar del inicio' : 'Poner en el inicio', () {
        Navigator.pop(c);
        lj.ajustes.alternarEnInicio(app.clave);
      }),
      OpcionHoja(Icons.info_outline_rounded, 'Información de la app', () {
        Navigator.pop(c);
        lj.sistema.info(app.paquete);
      }),
      OpcionHoja(Icons.delete_outline_rounded, 'Desinstalar', () {
        Navigator.pop(c);
        lj.sistema.desinstalar(app.paquete);
      }, peligro: true, detalle: 'Android te pide confirmarlo'),
    ]);
  });
}

/// Un interruptor con el estilo (Ajustes).
class Interruptor extends StatelessWidget {
  const Interruptor(this.texto, this.valor, this.cambiar, {super.key, this.detalle});
  final String texto;
  final String? detalle;
  final bool valor;
  final ValueChanged<bool> cambiar;
  @override
  Widget build(BuildContext context) {
    final p = Lj.of(context).paleta;
    return InkWell(
      onTap: () => cambiar(!valor),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(texto, style: p.texto(15, peso: FontWeight.w600)),
              if (detalle != null) Padding(padding: const EdgeInsets.only(top: 2), child: Text(detalle!, style: p.texto(12.5, color: p.tenue, alto: 1.3))),
            ]),
          ),
          const SizedBox(width: 10),
          Switch(value: valor, onChanged: cambiar, activeThumbColor: p.sobreAcento, activeTrackColor: p.acento),
        ]),
      ),
    );
  }
}

/// Elegir una entre varias opciones (chips con el estilo).
class Opciones<T> extends StatelessWidget {
  const Opciones(this.opciones, this.valor, this.cambiar, {super.key});
  final Map<T, String> opciones;
  final T valor;
  final ValueChanged<T> cambiar;
  @override
  Widget build(BuildContext context) {
    final p = Lj.of(context).paleta;
    return Wrap(spacing: 8, runSpacing: 8, children: [
      for (final e in opciones.entries)
        GestureDetector(
          onTap: () => cambiar(e.key),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: e.key == valor ? p.acento : p.acentoF.withValues(alpha: p.oscuro ? .6 : 1),
              borderRadius: BorderRadius.circular(p.arcano ? 8 : 999),
              border: Border.all(color: e.key == valor ? p.acento : p.borde),
            ),
            child: Text(e.value, style: p.texto(13, peso: FontWeight.w600, color: e.key == valor ? p.sobreAcento : p.suave)),
          ),
        ),
    ]);
  }
}

/// Una tarjeta de las maquetas: vidrio con su encabezado ADENTRO (ícono chico, título en
/// mayúsculas y algo a la derecha, como «2 de 5»).
class Tarjeta extends StatelessWidget {
  const Tarjeta({super.key, required this.titulo, required this.child, this.icono, this.derecha, this.padding = const EdgeInsets.fromLTRB(16, 14, 16, 16)});
  final String titulo;
  final Widget child;
  final Widget? icono, derecha;
  final EdgeInsets padding;
  @override
  Widget build(BuildContext context) {
    final p = Lj.of(context).paleta;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Vidrio(
        padding: padding,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            if (icono != null) ...[SizedBox(width: 20, height: 20, child: icono), const SizedBox(width: 10)],
            if (icono == null && p.arcano) Text('✦  ', style: TextStyle(color: p.acento, fontSize: 10)),
            if (icono == null && p.runico) Text('᛫  ', style: TextStyle(fontFamily: 'Runic', color: p.acento, fontSize: 14)),
            Expanded(child: Text(titulo.toUpperCase(), style: p.tituloGrupo.copyWith(color: p.suave))),
            ?derecha,
          ]),
          const SizedBox(height: 12),
          child,
        ]),
      ),
    );
  }
}

/// El color de cada tipo de la agenda (los puntos del mes, la barrita de las tarjetas y la leyenda).
Color colorTipo(Paleta p, String tipo) => switch (tipo) {
      't' => p.circuito ? const Color(0xFF3B82F6) : p.acento,
      'c' => const Color(0xFFEC4899),
      'r' => const Color(0xFFF59E0B),
      'f' => const Color(0xFF10B981),
      'a' => const Color(0xFFF59E0B),
      'e' => p.tenue,
      _ => const Color(0xFF8B5CF6),
    };

/// El ícono de la app JB de la que viene algo (resumen de Serie JB).
AppJb jbPorId(String id) => appsJb.firstWhere((a) => a.id == id, orElse: () => appsJb.first);
