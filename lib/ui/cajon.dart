// ═══════════════════════════════════════════════════════════════════════════════════════════
//  EL CAJÓN DE APPS (deslizar hacia arriba en cualquier pantalla)
// ═══════════════════════════════════════════════════════════════════════════════════════════
//  Todas las apps con ícono, por orden alfabético, en grilla de 4, sobre un vidrio que deja ver el
//  fondo del estilo. Arriba, un buscador que ignora tildes y mayúsculas («musica» encuentra
//  «Música JB»); con Enter abre la primera. Se cierra deslizando hacia abajo desde arriba de la
//  lista, con «atrás» o con el botón de inicio. El engranaje abre los Ajustes del launcher.
// ═══════════════════════════════════════════════════════════════════════════════════════════
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'comunes.dart';

/// La ruta del cajón: sube desde abajo, transparente (se ve el launcher detrás, desenfocado).
Route<void> rutaCajon(Lj lj, VoidCallback abrirAjustes) => PageRouteBuilder<void>(
      opaque: false,
      barrierColor: Colors.transparent,
      transitionDuration: const Duration(milliseconds: 280),
      reverseTransitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (c, a, b) => Lj(
        ajustes: lj.ajustes,
        lanzador: lj.lanzador,
        jb: lj.jb,
        clima: lj.clima,
        ahora: lj.ahora,
        paleta: lj.paleta,
        child: Cajon(abrirAjustes: abrirAjustes),
      ),
      transitionsBuilder: (c, a, b, hijo) {
        final curva = CurvedAnimation(parent: a, curve: Curves.easeOutCubic, reverseCurve: Curves.easeInCubic);
        return FadeTransition(opacity: curva, child: SlideTransition(position: Tween(begin: const Offset(0, .12), end: Offset.zero).animate(curva), child: hijo));
      },
    );

class Cajon extends StatefulWidget {
  const Cajon({super.key, required this.abrirAjustes});
  final VoidCallback abrirAjustes;
  @override
  State<Cajon> createState() => _CajonState();
}

class _CajonState extends State<Cajon> {
  final _texto = TextEditingController();
  final _scroll = ScrollController();
  double _tirar = 0;

  @override
  void dispose() {
    _texto.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _cerrar() {
    FocusScope.of(context).unfocus();
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final lj = Lj.of(context);
    final p = lj.paleta;
    final m = MediaQuery.of(context);
    return ListenableBuilder(
      listenable: Listenable.merge([lj.lanzador, lj.ajustes, lj.jb]),
      builder: (c, _) {
        final apps = lj.lanzador.buscar(_texto.text);
        return Material(
          type: MaterialType.transparency,
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: 26, sigmaY: 26),
            child: Container(
              color: p.bg.withValues(alpha: p.oscuro ? .72 : .7),
              padding: EdgeInsets.only(top: m.viewPadding.top + 10),
              child: Column(children: [
                // Arriba: tirar hacia abajo de acá también cierra.
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onVerticalDragUpdate: (d) => _tirar += d.delta.dy,
                  onVerticalDragEnd: (d) {
                    if (_tirar > 60 || (d.primaryVelocity ?? 0) > 500) _cerrar();
                    _tirar = 0;
                  },
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 6, 8, 10),
                    child: Row(children: [
                      Expanded(
                        child: Vidrio(
                          radio: p.arcano ? 12 : 24,
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          child: TextField(
                            controller: _texto,
                            onChanged: (_) => setState(() {}),
                            onSubmitted: (_) {
                              if (apps.isNotEmpty) {
                                lj.sistema.abrir(apps.first.paquete, actividad: apps.first.actividad);
                                _cerrar();
                              }
                            },
                            textInputAction: TextInputAction.go,
                            style: p.texto(15),
                            cursorColor: p.acento,
                            decoration: InputDecoration(
                              border: InputBorder.none,
                              icon: Icon(Icons.search_rounded, color: p.acento, size: 20),
                              hintText: 'Buscar entre ${lj.lanzador.apps.length} apps',
                              hintStyle: p.texto(15, color: p.tenue),
                              suffixIcon: _texto.text.isEmpty
                                  ? null
                                  : IconButton(
                                      tooltip: 'Borrar',
                                      icon: Icon(Icons.close_rounded, size: 18, color: p.tenue),
                                      onPressed: () => setState(_texto.clear),
                                    ),
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Ajustes del launcher',
                        onPressed: () {
                          _cerrar();
                          widget.abrirAjustes();
                        },
                        icon: Icon(Icons.tune_rounded, color: p.fuerte),
                      ),
                    ]),
                  ),
                ),
                Expanded(
                  child: NotificationListener<OverscrollNotification>(
                    // Ya arriba de todo y se sigue tirando hacia abajo: cerrar.
                    onNotification: (n) {
                      if (n.overscroll < -8 && n.dragDetails != null) _cerrar();
                      return false;
                    },
                    child: apps.isEmpty
                        ? Padding(
                            padding: const EdgeInsets.only(top: 40),
                            child: Text(lj.lanzador.cargado ? 'No hay ninguna app que se llame así' : 'Cargando apps…', textAlign: TextAlign.center, style: p.texto(14, color: p.tenue)),
                          )
                        : GridView.builder(
                            controller: _scroll,
                            physics: const AlwaysScrollableScrollPhysics(parent: ClampingScrollPhysics()),
                            padding: EdgeInsets.fromLTRB(10, 6, 10, m.viewPadding.bottom + 24),
                            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 4, mainAxisSpacing: 16, childAspectRatio: lj.ajustes.nombres ? .8 : 1.1),
                            itemCount: apps.length,
                            itemBuilder: (c, i) => Center(child: AppConNombre(apps[i], nombre: lj.ajustes.nombres, alAbrir: _cerrar)),
                          ),
                  ),
                ),
              ]),
            ),
          ),
        );
      },
    );
  }
}
