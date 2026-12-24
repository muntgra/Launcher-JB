// ═══════════════════════════════════════════════════════════════════════════════════════════
//  PANEL JB (la pantalla de la izquierda) — como en docs/pantallas.png y docs/panel-para-vos.png
// ═══════════════════════════════════════════════════════════════════════════════════════════
//  Arriba: «Panel JB», el saludo y las dos pestañas (Hoy · Para vos); la lupa abre el cajón.
//
//  HOY
//   · Tus apps JB: todas a mano (3 por fila). Las secciones de Serie JB abren directo su pantalla.
//     La que no está instalada se ve apagada, con «No instalada»: tocarla explica qué es y ofrece
//     «Descargar desde GitHub» (se prende sola al instalarse). Puntito ámbar: versión nueva.
//   · Ahora suena: lo que está sonando en Música JB o Música JB Nube, con sus botones (sin pedir
//     permisos: esas apps le avisan al launcher; ver ReceptorMusica.kt).
//   · Hoy en la agenda: lo que queda de hoy, del Calendario JB («2 de 5» = quedan 2 de 5).
//   · Lo último que tocaste: lo último editado en Trabajo, Presupuestos, Gastos y Calendario;
//     tocar abre Serie JB justo ahí.
//  PARA VOS (sin publicidad, solo tus apps): mañana tenés N trabajos, presupuestos sin respuesta,
//  cumpleaños de la semana, jornadas sin cobrar, gastos contra el mes pasado, y las versiones nuevas
//  y apps JB que faltan.
//  Los datos vienen del resumen de SOLO LECTURA de Serie JB (lib/datos/resumen.dart).
// ═══════════════════════════════════════════════════════════════════════════════════════════
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../datos/apps.dart';
import '../datos/jb.dart';
import '../datos/resumen.dart';
import 'comunes.dart';

class PantallaPanel extends StatelessWidget {
  const PantallaPanel({super.key, required this.abajo, required this.abrirCajon, required this.abrirAjustes});
  final double abajo;
  final VoidCallback abrirCajon, abrirAjustes;

  @override
  Widget build(BuildContext context) {
    final lj = Lj.of(context);
    final p = lj.paleta;
    final arriba = MediaQuery.viewPaddingOf(context).top;
    final ahora = lj.ahora.valor;
    final pestana = lj.ajustes.pestanaPanel;
    final sub = p.arcano
        ? TextStyle(fontFamily: 'Cormorant', fontStyle: FontStyle.italic, fontWeight: FontWeight.w500, fontSize: 18, color: p.suave)
        : p.texto(14, color: p.suave);
    // Las pestañas, como dos píldoras grandes y fáciles de tocar (antes eran texto chico en la
    // misma línea del saludo y en pantallas angostas se partían).
    Widget tab(String clave, String texto) {
      final activa = pestana == clave;
      return Expanded(
        child: GestureDetector(
          onTap: () {
            HapticFeedback.selectionClick();
            lj.ajustes.pestanaPanel = clave;
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            height: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: activa ? p.acento : p.card.withValues(alpha: .86),
              borderRadius: BorderRadius.circular(p.arcano ? 10 : 999),
              border: Border.all(color: activa ? p.acento : p.borde),
            ),
            child: Text(texto, style: p.texto(14, peso: FontWeight.w700, color: activa ? p.sobreAcento : p.suave)),
          ),
        ),
      );
    }

    Widget boton(IconData i, String nombre, VoidCallback onTap) => Material(
          color: p.card.withValues(alpha: .86),
          shape: CircleBorder(side: BorderSide(color: p.borde)),
          child: IconButton(onPressed: onTap, tooltip: nombre, icon: Icon(i, color: p.fuerte, size: 21)),
        );
    final cabecera = Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 0, 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(p.circuito ? 'Panel JB' : 'PANEL JB',
                  maxLines: 1,
                  style: p.circuito
                      ? p.texto(28, peso: FontWeight.w700).copyWith(letterSpacing: -.6)
                      : TextStyle(fontFamily: 'Cinzel', fontWeight: FontWeight.w600, fontSize: 24, letterSpacing: 3, color: p.fuerte)),
              Text(pestana == 'hoy' ? '${_saludo(ahora.hour)} · ${diaDe(ahora)} ${ahora.day}' : 'Sin publicidad, solo tus apps', maxLines: 1, overflow: TextOverflow.ellipsis, style: sub),
            ]),
          ),
          boton(Icons.search_rounded, 'Buscar una app', abrirCajon),
          const SizedBox(width: 8),
          boton(Icons.tune_rounded, 'Ajustes del launcher', abrirAjustes),
        ]),
        const SizedBox(height: 14),
        Row(children: [tab('hoy', 'Hoy'), const SizedBox(width: 10), tab('paravos', 'Para vos')]),
      ]),
    );
    return ListView(
      padding: EdgeInsets.fromLTRB(16, arriba + 22, 16, abajo + 8),
      children: [
        cabecera,
        if (pestana == 'hoy') ...const [_TusApps(), _TarjetaMusica(), _HoyEnLaAgenda(), _LoUltimo()] else const _ParaVos(),
      ],
    );
  }

  static String _saludo(int h) => h < 6 ? 'Buenas noches' : h < 13 ? 'Buen día' : h < 20 ? 'Buenas tardes' : 'Buenas noches';
}

// ── TUS APPS JB ────────────────────────────────────────────────────────────────────────
class _TusApps extends StatelessWidget {
  const _TusApps();
  @override
  Widget build(BuildContext context) {
    final lj = Lj.of(context);
    final p = lj.paleta;
    final instaladas = appsJb.where((a) => lj.jb.instalada(a.producto)).length;
    return Tarjeta(
      titulo: 'Tus apps JB',
      derecha: Text('$instaladas', style: p.texto(14, peso: FontWeight.w700, color: p.acento)),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      child: Column(children: [
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 8,
          childAspectRatio: 1.12,
          children: [for (final a in appsJb) _TarjetaJb(a)],
        ),
        const SizedBox(height: 4),
        Text('Mantené apretada una para ponerla en el inicio', textAlign: TextAlign.center, style: p.texto(12.5, color: p.tenue)),
      ]),
    );
  }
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
        radius: 48,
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
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Stack(clipBehavior: Clip.none, children: [
            IconoJb(app, tam: esc(context, 46), apagado: !esta),
            if (nueva) Positioned(top: -3, right: -3, child: PuntoNovedad(p)),
          ]),
          const SizedBox(height: 7),
          Text(app.nombre == 'Música JB' ? 'Música' : app.nombre, maxLines: 1, overflow: TextOverflow.ellipsis, style: p.texto(13, peso: FontWeight.w600, color: esta ? p.fuerte : p.tenue)),
          if (!esta) Text('No instalada', style: p.texto(10.5, peso: FontWeight.w700, color: p.ambar)),
        ]),
      ),
    );
  }
}

// ── AHORA SUENA ────────────────────────────────────────────────────────────────────────
class _TarjetaMusica extends StatefulWidget {
  const _TarjetaMusica();
  @override
  State<_TarjetaMusica> createState() => _TarjetaMusicaState();
}

class _TarjetaMusicaState extends State<_TarjetaMusica> {
  Timer? _t;

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  void _reloj(bool sonando) {
    // La barrita avanza sola mientras suena (un toque por segundo; nada si está en pausa).
    if (sonando && _t == null) {
      _t = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() {});
      });
    } else if (!sonando && _t != null) {
      _t!.cancel();
      _t = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final lj = Lj.of(context);
    final p = lj.paleta;
    final icono = IconoJb(jbPorId('musica'), tam: 20);
    return ListenableBuilder(
      listenable: lj.musica,
      builder: (c, _) {
        final m = lj.musica;
        _reloj(m.sonando);
        if (!m.hay) {
          final musica = lj.lanzador.porPaquete(musicaJb.paquete);
          return Tarjeta(
            titulo: 'Ahora suena',
            icono: icono,
            child: Row(children: [
              Expanded(child: Text('No está sonando nada en Música JB.', style: p.texto(14, color: p.suave))),
              if (musica != null) BotonAcento('Abrir Música JB', chico: true, secundario: true, onTap: () => lj.sistema.abrir(musica.paquete, actividad: musica.actividad)),
            ]),
          );
        }
        final prog = m.duracion > 0 ? (m.posicion / m.duracion).clamp(0.0, 1.0) : 0.0;
        Widget boton(IconData i, String accion, String nombre, {bool grande = false}) => Semantics(
              button: true,
              label: nombre,
              child: InkResponse(
                radius: grande ? 30 : 24,
                onTap: () {
                  HapticFeedback.selectionClick();
                  m.accion(accion);
                },
                child: grande
                    ? Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(color: p.acento, shape: BoxShape.circle, boxShadow: [if (p.brillo != null) BoxShadow(color: p.brillo!, blurRadius: 16)]),
                        child: Icon(i, color: p.sobreAcento, size: 28),
                      )
                    : SizedBox(width: 44, height: 44, child: Icon(i, color: p.fuerte, size: 26)),
              ),
            );
        return Tarjeta(
          titulo: 'Ahora suena',
          icono: icono,
          derecha: m.app == null || m.paquete == musicaJb.paquete ? null : Text(m.app!, style: p.texto(12, color: p.tenue)),
          child: Column(children: [
            GestureDetector(
              onTap: () => m.accion('abrir'),
              child: Row(children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(p.arcano ? 32 : 12),
                  child: SizedBox(
                    width: 64,
                    height: 64,
                    child: m.arte != null
                        ? Image.memory(m.arte!, fit: BoxFit.cover, gaplessPlayback: true)
                        : DecoratedBox(
                            decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [p.acento, p.acento.withValues(alpha: .55)])),
                            child: Icon(Icons.music_note_rounded, color: p.sobreAcento.withValues(alpha: .9), size: 30),
                          ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(m.titulo ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: p.texto(17, peso: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text([m.artista, m.album].where((x) => (x ?? '').isNotEmpty).join(' · '), maxLines: 1, overflow: TextOverflow.ellipsis, style: p.texto(13.5, color: p.suave)),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(2),
                      child: LinearProgressIndicator(value: prog, minHeight: 3.5, color: p.acento, backgroundColor: p.tenue.withValues(alpha: .25)),
                    ),
                  ]),
                ),
              ]),
            ),
            const SizedBox(height: 8),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              boton(Icons.skip_previous_rounded, 'anterior', 'Anterior'),
              const SizedBox(width: 22),
              boton(m.sonando ? Icons.pause_rounded : Icons.play_arrow_rounded, m.sonando ? 'pausa' : 'play', m.sonando ? 'Pausa' : 'Reproducir', grande: true),
              const SizedBox(width: 22),
              boton(Icons.skip_next_rounded, 'siguiente', 'Siguiente'),
            ]),
          ]),
        );
      },
    );
  }
}

// ── HOY EN LA AGENDA ───────────────────────────────────────────────────────────────────
class _HoyEnLaAgenda extends StatelessWidget {
  const _HoyEnLaAgenda();
  @override
  Widget build(BuildContext context) {
    final lj = Lj.of(context);
    final p = lj.paleta;
    final r = lj.resumen;
    final ahora = lj.ahora.valor;
    final icono = IconoJb(jbPorId('calendario'), tam: 20);
    if (!r.hayDatos) return _SinDatos(estado: r.estado, icono: icono, titulo: 'Hoy en la agenda');
    final hoy = DateTime(ahora.year, ahora.month, ahora.day);
    final todo = r.delDia(hoy).where((e) => e.tipo != 'e').toList();
    final quedan = todo.where((e) => !Resumen.yaPaso(e, hoy, ahora)).toList();
    return Tarjeta(
      titulo: 'Hoy en la agenda',
      icono: icono,
      derecha: todo.isEmpty ? null : Text('${quedan.length} de ${todo.length}', style: p.texto(14, peso: FontWeight.w700, color: p.acento)),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => abrirEnSerie(lj.sistema, 'dia:${isoDe(hoy)}'),
        child: quedan.isEmpty
            ? Text(todo.isEmpty ? 'Hoy no tenés nada agendado.' : 'Ya pasó todo lo de hoy.', style: p.texto(14, color: p.suave))
            : Column(children: [
                for (final e in quedan.take(4))
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(children: [
                      SizedBox(
                        width: 62,
                        child: Text(e.todoElDia ? (e.esFeriado ? 'Feriado' : 'Todo el día') : e.hora,
                            style: p.texto(e.todoElDia ? 12.5 : 16, peso: FontWeight.w600, color: colorTipo(p, e.tipo))),
                      ),
                      Expanded(child: Text(e.titulo, maxLines: 1, overflow: TextOverflow.ellipsis, style: p.texto(16, peso: FontWeight.w600))),
                    ]),
                  ),
              ]),
      ),
    );
  }
}

// ── LO ÚLTIMO QUE TOCASTE ──────────────────────────────────────────────────────────────
class _LoUltimo extends StatelessWidget {
  const _LoUltimo();
  @override
  Widget build(BuildContext context) {
    final lj = Lj.of(context);
    final p = lj.paleta;
    final r = lj.resumen;
    if (!r.hayDatos || r.ultimos.isEmpty) return const SizedBox.shrink();
    final ahora = lj.ahora.valor;
    return Tarjeta(
      titulo: 'Lo último que tocaste',
      child: Column(children: [
        for (final u in r.ultimos.take(3))
          InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () => abrirEnSerie(lj.sistema, u.ir),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 7),
              child: Row(children: [
                IconoJb(jbPorId(u.app), tam: 34),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(u.titulo, maxLines: 1, overflow: TextOverflow.ellipsis, style: p.texto(15, peso: FontWeight.w600)),
                    Text(u.detalle, maxLines: 1, overflow: TextOverflow.ellipsis, style: p.texto(13, color: p.suave)),
                  ]),
                ),
                const SizedBox(width: 8),
                Text(haceCuanto(u.cuando, ahora), style: p.texto(12.5, color: p.tenue)),
              ]),
            ),
          ),
      ]),
    );
  }
}

/// Cuando no hay datos de Serie JB: por qué, y qué hacer.
class _SinDatos extends StatelessWidget {
  const _SinDatos({required this.estado, required this.icono, required this.titulo});
  final String estado, titulo;
  final Widget icono;
  @override
  Widget build(BuildContext context) {
    final lj = Lj.of(context);
    final p = lj.paleta;
    String texto;
    String? boton;
    VoidCallback? accion;
    switch (estado) {
      case 'noInstalada':
        texto = 'Instalá Serie JB y acá vas a ver tu agenda del día y lo último que tocaste.';
        boton = 'Descargar';
        accion = () => ventanaNoInstalada(context, jbPorId('calendario'));
      case 'viejo':
        texto = 'Actualizá Serie JB para ver acá tu agenda del día.';
        boton = 'Bajar';
        accion = () => lj.sistema.abrirUrl(serieJb.descarga);
      case 'sinPermiso':
        texto = 'Serie JB no le deja ver su agenda a esta copia del launcher. Pasa si el launcher se instaló antes que la Serie JB nueva: desinstalá Launcher JB y volvé a instalarlo.';
        boton = 'Ver cómo';
        accion = () => lj.sistema.abrirUrl(launcherJb.pagina);
      case 'cargando':
        texto = 'Leyendo tu agenda…';
      default:
        texto = 'No se pudo leer la agenda de Serie JB. Abrí Serie JB una vez y volvé.';
        boton = 'Abrir Serie JB';
        accion = () => abrirEnSerie(lj.sistema, 'calendario');
    }
    return Tarjeta(
      titulo: titulo,
      icono: icono,
      child: Row(children: [
        Expanded(child: Text(texto, style: p.texto(13.5, color: p.suave, alto: 1.4))),
        if (boton != null) ...[const SizedBox(width: 10), BotonAcento(boton, chico: true, secundario: true, onTap: accion)],
      ]),
    );
  }
}

// ── PARA VOS ───────────────────────────────────────────────────────────────────────────
class _ParaVos extends StatelessWidget {
  const _ParaVos();
  @override
  Widget build(BuildContext context) {
    final lj = Lj.of(context);
    final p = lj.paleta;
    final r = lj.resumen;
    final ahora = lj.ahora.valor;
    final avisos = r.hayDatos ? r.paraVos(ahora) : const <AvisoR>[];
    final novedades = lj.jb.conNovedades, faltan = lj.jb.faltan;
    AppJb deProducto(ProductoJb prod) => prod == serieJb ? appsJb.first : appsJb.firstWhere((x) => x.producto == prod);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (!r.hayDatos && r.estado != 'noInstalada') _SinDatos(estado: r.estado, icono: IconoJb(jbPorId('trabajo'), tam: 20), titulo: 'Tus avisos'),
      for (final a in avisos)
        _Aviso(
          icono: IconoJb(jbPorId(a.app), tam: 22),
          cuando: a.cuando,
          titulo: a.titulo,
          texto: a.texto,
          boton: a.boton,
          onTap: () => a.accion(lj.sistema),
        ),
      for (final prod in novedades)
        _Aviso(
          icono: prod == launcherJb
              ? ClipRRect(borderRadius: BorderRadius.circular(6), child: Image.asset('assets/apps/launcher.png', width: 22, height: 22))
              : IconoJb(deProducto(prod), tam: 22),
          cuando: '${prod.nombre} · versión nueva',
          titulo: 'Hay una versión nueva: 1.0.${lj.jb.ultima(prod)}',
          texto: 'Tenés la ${lj.jb.versionInstalada(prod)?.nombre}. Se instala encima, sin perder nada.',
          boton: 'Bajar',
          onTap: () => lj.sistema.abrirUrl(prod.descarga),
        ),
      for (final prod in faltan)
        _Aviso(
          icono: IconoJb(deProducto(prod), tam: 22, apagado: true),
          cuando: '${prod.nombre} · no instalada',
          titulo: 'Falta ${prod.nombre}',
          texto: prod == serieJb ? 'Trabajo, Gastos, Presupuestos y Calendario, en una sola app.' : deProducto(prod).queHace,
          boton: 'Descargar',
          onTap: () => ventanaNoInstalada(context, deProducto(prod)),
        ),
      if (avisos.isEmpty && novedades.isEmpty && faltan.isEmpty && r.hayDatos)
        Padding(
          padding: const EdgeInsets.all(8),
          child: Row(children: [
            Icon(Icons.check_circle_outline_rounded, size: 18, color: p.verde),
            const SizedBox(width: 8),
            Text('Nada pendiente. Todo al día.', style: p.texto(14, color: p.suave)),
          ]),
        ),
      Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Center(
          child: lj.jb.revisando
              ? Text('Buscando versiones nuevas…', style: p.texto(12, color: p.tenue))
              : GestureDetector(
                  onTap: () => lj.jb.revisarVersiones(forzar: true),
                  child: Text('Buscar versiones nuevas', style: p.texto(12.5, peso: FontWeight.w600, color: p.acento)),
                ),
        ),
      ),
    ]);
  }
}

class _Aviso extends StatelessWidget {
  const _Aviso({required this.icono, required this.cuando, required this.titulo, required this.texto, required this.boton, required this.onTap});
  final Widget icono;
  final String cuando, titulo, texto, boton;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final p = Lj.of(context).paleta;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Vidrio(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [icono, const SizedBox(width: 10), Expanded(child: Text(cuando, style: p.texto(13, color: p.suave)))]),
          const SizedBox(height: 10),
          Text(titulo, style: p.arcano ? TextStyle(fontFamily: 'Cormorant', fontWeight: FontWeight.w600, fontSize: 21, color: p.fuerte, height: 1.15) : p.texto(17, peso: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(texto, style: p.texto(14, color: p.suave, alto: 1.4)),
          const SizedBox(height: 10),
          Align(alignment: Alignment.centerRight, child: BotonAcento(boton, chico: true, secundario: true, onTap: onTap)),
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
