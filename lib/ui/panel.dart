// ═══════════════════════════════════════════════════════════════════════════════════════════
//  PANEL JB (la pantalla de la izquierda)
// ═══════════════════════════════════════════════════════════════════════════════════════════
//  Acá viven las apps JB (de fábrica no están en el inicio). Cada tarjeta:
//   · INSTALADA → tocar la abre (las secciones de Serie JB abren directo su sección);
//   · con VERSIÓN NUEVA en GitHub → puntito ámbar; mantener apretado ofrece descargarla;
//   · NO INSTALADA → se ve apagada con «No instalada»; tocarla explica qué es y ofrece
//     «Descargar desde GitHub». Apenas se instala, Android avisa y la tarjeta se prende sola.
//  «Para vos» junta solo lo que pide atención: versiones nuevas (también la del launcher) y
//  apps que faltan. Si no hay nada, una línea discreta: «Todo al día».
//  El launcher NO lee datos de estas apps (decisión del 24/12/2026): solo las reconoce y las abre.
// ═══════════════════════════════════════════════════════════════════════════════════════════
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../datos/apps.dart';
import '../datos/jb.dart';
import 'comunes.dart';

class PantallaPanel extends StatelessWidget {
  const PantallaPanel({super.key, required this.abajo});
  final double abajo;

  @override
  Widget build(BuildContext context) {
    final lj = Lj.of(context);
    final p = lj.paleta;
    final estado = lj.jb;
    final arriba = MediaQuery.viewPaddingOf(context).top;
    final ahora = lj.ahora.valor;
    final novedades = estado.conNovedades, faltan = estado.faltan;
    return ListView(
      padding: EdgeInsets.fromLTRB(16, arriba + 26, 16, abajo + 8),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(p.circuito ? 'Panel JB' : 'PANEL JB',
                style: p.circuito
                    ? p.texto(30, peso: FontWeight.w300).copyWith(letterSpacing: -1)
                    : TextStyle(fontFamily: 'Cinzel', fontWeight: FontWeight.w600, fontSize: 26, letterSpacing: 3, color: p.fuerte)),
            const SizedBox(height: 4),
            Text('${_saludo(ahora.hour)} · ${diaDe(ahora)} ${fechaLarga(ahora)}',
                style: p.arcano
                    ? TextStyle(fontFamily: 'Cormorant', fontStyle: FontStyle.italic, fontWeight: FontWeight.w500, fontSize: 18, color: p.suave)
                    : p.texto(14, color: p.suave)),
          ]),
        ),
        const TituloGrupo('Apps JB'),
        Vidrio(
          padding: const EdgeInsets.fromLTRB(8, 16, 8, 6),
          child: GridView.count(
            crossAxisCount: 4,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            mainAxisSpacing: 12,
            childAspectRatio: .8,
            children: [for (final a in appsJb) _TarjetaJb(a)],
          ),
        ),
        TituloGrupo('Para vos',
            derecha: estado.revisando
                ? SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 1.6, color: p.acento))
                : GestureDetector(
                    onTap: () => estado.revisarVersiones(forzar: true),
                    child: Text('Buscar novedades', style: p.texto(12, peso: FontWeight.w600, color: p.acento)),
                  )),
        if (novedades.isEmpty && faltan.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            child: Row(children: [
              Icon(Icons.check_circle_outline_rounded, size: 17, color: p.verde),
              const SizedBox(width: 8),
              Text('Todo al día', style: p.texto(13.5, color: p.suave)),
            ]),
          ),
        for (final prod in novedades) _AvisoVersion(prod),
        for (final prod in faltan) _AvisoFalta(prod),
      ],
    );
  }

  static String _saludo(int h) => h < 6 ? 'Buenas noches' : h < 13 ? 'Buen día' : h < 20 ? 'Buenas tardes' : 'Buenas noches';
}

class _TarjetaJb extends StatelessWidget {
  const _TarjetaJb(this.app);
  final AppJb app;
  @override
  Widget build(BuildContext context) {
    final lj = Lj.of(context);
    final p = lj.paleta;
    final esta = lj.jb.instalada(app.producto);
    final nueva = lj.jb.hayNueva(app.producto);
    return Semantics(
      button: true,
      label: esta ? app.nombre : '${app.nombre}, no instalada',
      excludeSemantics: true,
      child: InkResponse(
        radius: 44,
        onTap: () {
          HapticFeedback.selectionClick();
          if (esta) {
            lj.sistema.abrir(app.paquete, actividad: app.actividad);
          } else {
            ventanaNoInstalada(context, app);
          }
        },
        onLongPress: esta
            ? () {
                final info = lj.lanzador.apps.where((a) => a.paquete == app.paquete && (app.actividad == null || a.actividad == app.actividad)).firstOrNull;
                if (info != null) menuDeApp(context, info);
              }
            : null,
        child: Column(children: [
          Stack(clipBehavior: Clip.none, children: [
            IconoJb(app, tam: 54, apagado: !esta),
            if (nueva) Positioned(top: -3, right: -3, child: PuntoNovedad(p)),
          ]),
          const SizedBox(height: 7),
          Text(app.nombre, maxLines: 1, overflow: TextOverflow.ellipsis, style: p.texto(12, peso: FontWeight.w600, color: esta ? p.fuerte : p.tenue)),
          Text(esta ? app.detalle : 'No instalada',
              maxLines: 1, overflow: TextOverflow.ellipsis, style: p.texto(10.5, peso: esta ? FontWeight.w500 : FontWeight.w700, color: esta ? p.tenue : p.ambar)),
        ]),
      ),
    );
  }
}

/// Qué es la app que falta y cómo bajarla.
Future<void> ventanaNoInstalada(BuildContext context, AppJb app) {
  final lj = Lj.of(context);
  return hoja(context, (c) {
    final p = lj.paleta;
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        IconoJb(app, tam: 50, apagado: true),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(app.producto == serieJb ? '${app.nombre} · Serie JB' : app.producto.nombre, style: p.texto(17, peso: FontWeight.w700)),
            Text('No está instalada en este celular', style: p.texto(12.5, peso: FontWeight.w600, color: p.ambar)),
          ]),
        ),
      ]),
      const SizedBox(height: 14),
      Text(app.queHace, style: p.texto(14.5, color: p.suave, alto: 1.4)),
      if (app.producto == serieJb)
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text('Viene adentro de Serie JB, junto con Trabajo, Gastos, Presupuestos y Calendario.', style: p.texto(13, color: p.tenue, alto: 1.4)),
        ),
      const SizedBox(height: 10),
      Text('Se descarga el APK de la última versión. Android te va a pedir permiso para instalarlo; cuando termine, la tarjeta se prende sola.',
          style: p.texto(12.5, color: p.tenue, alto: 1.4)),
      const SizedBox(height: 16),
      Wrap(spacing: 10, runSpacing: 10, children: [
        BotonAcento('Descargar desde GitHub', icono: Icons.download_rounded, onTap: () {
          Navigator.pop(c);
          lj.sistema.abrirUrl(app.producto.descarga);
        }),
        BotonAcento('Ver en GitHub', secundario: true, onTap: () {
          Navigator.pop(c);
          lj.sistema.abrirUrl(app.producto.pagina);
        }),
      ]),
    ]);
  });
}

class _AvisoVersion extends StatelessWidget {
  const _AvisoVersion(this.prod);
  final ProductoJb prod;
  @override
  Widget build(BuildContext context) {
    final lj = Lj.of(context);
    final p = lj.paleta;
    final v = lj.jb.versionInstalada(prod), u = lj.jb.ultima(prod);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Vidrio(
        padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
        child: Row(children: [
          Container(width: 10, height: 10, decoration: const BoxDecoration(color: Color(0xFFF59E0B), shape: BoxShape.circle)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${prod.nombre}: versión nueva', style: p.texto(14.5, peso: FontWeight.w700)),
              const SizedBox(height: 2),
              Text('Tenés la ${v?.nombre.isNotEmpty == true ? v!.nombre : v?.codigo}; hay la 1.0.$u. Se instala encima, sin perder nada.', style: p.texto(12.5, color: p.suave, alto: 1.35)),
            ]),
          ),
          const SizedBox(width: 8),
          BotonAcento('Bajar', chico: true, icono: Icons.download_rounded, onTap: () => lj.sistema.abrirUrl(prod.descarga)),
        ]),
      ),
    );
  }
}

class _AvisoFalta extends StatelessWidget {
  const _AvisoFalta(this.prod);
  final ProductoJb prod;
  @override
  Widget build(BuildContext context) {
    final lj = Lj.of(context);
    final p = lj.paleta;
    final app = appsJb.firstWhere((a) => a.producto == prod);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Vidrio(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        child: Row(children: [
          IconoJb(prod == serieJb ? appsJb.first : app, tam: 36, apagado: true),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Falta ${prod.nombre}', style: p.texto(14, peso: FontWeight.w700)),
              Text(prod == serieJb ? 'Trabajo, Gastos, Presupuestos y Calendario' : app.queHace, maxLines: 1, overflow: TextOverflow.ellipsis, style: p.texto(12, color: p.tenue)),
            ]),
          ),
          const SizedBox(width: 8),
          BotonAcento('Descargar', chico: true, secundario: true, onTap: () => ventanaNoInstalada(context, app)),
        ]),
      ),
    );
  }
}
