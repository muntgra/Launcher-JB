// ═══════════════════════════════════════════════════════════════════════════════════════════
//  LA PANTALLA DE INICIO (la del medio) Y LA FRANJA DE ABAJO
// ═══════════════════════════════════════════════════════════════════════════════════════════
//  INICIO LIBRE (pedido de Javier): de fábrica solo el reloj con el clima y, abajo, el dock.
//  Las apps que él ponga a mano (mantener apretada una app → «Poner en el inicio») aparecen en una
//  grilla de 4 justo encima de los puntitos.
//
//  LA FRANJA DE ABAJO es fija para las tres pantallas y NUNCA se rompe; de abajo hacia arriba:
//    barra de navegación de Android (gestos o tres botones: se respeta su alto real)
//    → barra de búsqueda (solo si está prendida)
//    → dock de cinco, SIN rectángulo detrás
//    → puntitos de las pantallas
//    → (en el inicio) las apps puestas a mano.
//  [alturaFranja] dice cuánto ocupa, para que ninguna pantalla quede tapada.
// ═══════════════════════════════════════════════════════════════════════════════════════════
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../datos/sistema.dart';
import 'comunes.dart';
import 'reloj.dart';

const _altoDock = 58.0, _altoBusqueda = 50.0, _altoPuntos = 22.0;

/// Alto total de la franja de abajo (sin contar la barra de Android).
double alturaFranja(bool dock, bool busqueda, bool puntos) =>
    12 + (busqueda ? _altoBusqueda + 12 : 0) + (dock ? _altoDock + 10 : 0) + (puntos ? _altoPuntos : 0);

class PantallaInicio extends StatelessWidget {
  const PantallaInicio({super.key, required this.abajo, required this.alarma, this.faseFija, this.noEsInicio = false, this.elegirInicio});

  /// Lo que ocupa la franja de abajo (más la barra de Android).
  final double abajo;
  final DateTime? alarma;
  final double? faseFija;

  /// Todavía no es la pantalla de inicio: un cartel arriba ofrece elegirlo.
  final bool noEsInicio;
  final VoidCallback? elegirInicio;

  @override
  Widget build(BuildContext context) {
    final lj = Lj.of(context);
    final a = lj.ajustes;
    final p = lj.paleta;
    final puestas = [for (final k in a.inicioApps) ?lj.lanzador.porClave(k)];
    final arriba = MediaQuery.viewPaddingOf(context).top;
    return Padding(
      padding: EdgeInsets.only(top: arriba, bottom: abajo),
      child: LayoutBuilder(builder: (c, caja) {
        return Column(children: [
          if (noEsInicio)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
              child: GestureDetector(
                onTap: elegirInicio,
                child: Vidrio(
                  radio: 18,
                  padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
                  child: Row(children: [
                    Icon(Icons.home_rounded, color: p.acento, size: 20),
                    const SizedBox(width: 10),
                    Expanded(child: Text('Todavía no es tu pantalla de inicio: el botón del medio te lleva al launcher de antes.', style: p.texto(12.5, peso: FontWeight.w600, alto: 1.3))),
                    const SizedBox(width: 8),
                    BotonAcento('Elegir', chico: true, onTap: elegirInicio),
                  ]),
                ),
              ),
            ),
          SizedBox(height: (caja.maxHeight * (noEsInicio ? .04 : .085)).clamp(16, 90)),
          if (a.reloj != 'apagado')
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: ListenableBuilder(
                listenable: Listenable.merge([lj.ahora, lj.resumen]),
                builder: (c, _) => RelojInicio(ahora: lj.ahora.valor, alarma: alarma, evento: a.alarma ? lj.resumen.proximoEvento(lj.ahora.valor) : null, faseFija: faseFija),
              ),
            ),
          const Spacer(),
          if (puestas.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
              child: GridView.count(
                crossAxisCount: 4,
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 14,
                childAspectRatio: a.nombres ? .82 : 1.1,
                children: [for (final app in puestas) Center(child: AppConNombre(app, nombre: a.nombres))],
              ),
            ),
        ]);
      }),
    );
  }
}

/// La franja fija de abajo: búsqueda (si está), dock y puntitos.
class FranjaAbajo extends StatelessWidget {
  const FranjaAbajo({super.key, required this.pagina, required this.paginas, required this.irA, required this.inicio});
  final double pagina;
  final int paginas;

  /// Qué número de pantalla es el inicio: el dock y la búsqueda solo se ven ahí (en el Panel y el
  /// Calendario se desvanecen y los puntitos bajan a su lugar, como en las maquetas).
  final int inicio;
  final ValueChanged<int> irA;

  @override
  Widget build(BuildContext context) {
    final lj = Lj.of(context);
    final a = lj.ajustes;
    final nav = MediaQuery.viewPaddingOf(context).bottom;
    final cerca = (1 - (pagina - inicio).abs()).clamp(0.0, 1.0);
    final resto = (a.dock ? _altoDock + 10 : 0) + (a.busqueda ? _altoBusqueda + 12 : 0);
    return Padding(
      padding: EdgeInsets.only(bottom: nav + 12),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        if (paginas > 1)
          Transform.translate(
            offset: Offset(0, resto * (1 - cerca)),
            child: SizedBox(height: _altoPuntos, child: _Puntos(pagina: pagina, n: paginas, irA: irA)),
          ),
        IgnorePointer(
          ignoring: cerca < .5,
          child: Opacity(
            opacity: Curves.easeIn.transform(cerca),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              if (a.dock) ...[const SizedBox(height: 10), const SizedBox(height: _altoDock, child: Dock())],
              if (a.busqueda) ...[const SizedBox(height: 12), const SizedBox(height: _altoBusqueda, child: BarraBusqueda())],
            ]),
          ),
        ),
      ]),
    );
  }
}

class _Puntos extends StatelessWidget {
  const _Puntos({required this.pagina, required this.n, required this.irA});
  final double pagina;
  final int n;
  final ValueChanged<int> irA;
  @override
  Widget build(BuildContext context) {
    final p = Lj.of(context).paleta;
    return Row(mainAxisAlignment: MainAxisAlignment.center, children: [
      for (var i = 0; i < n; i++)
        GestureDetector(
          onTap: () => irA(i),
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 8),
            child: Builder(builder: (c) {
              final cerca = (1 - (pagina - i).abs()).clamp(0.0, 1.0);
              return Container(
                width: 6 + 12 * cerca,
                height: 6,
                decoration: BoxDecoration(
                  color: Color.lerp(p.tenue.withValues(alpha: .5), p.fuerte, cerca),
                  borderRadius: BorderRadius.circular(p.runico ? 1 : 3),
                ),
              );
            }),
          ),
        ),
    ]);
  }
}

/// Las cinco de fácil acceso. Sin rectángulo detrás: los íconos flotan sobre el fondo.
class Dock extends StatelessWidget {
  const Dock({super.key});
  @override
  Widget build(BuildContext context) {
    final lj = Lj.of(context);
    final apps = [for (final k in lj.ajustes.dockApps) lj.lanzador.resolverDock(k)];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
        for (final AppInfo? app in apps) SizedBox(width: 58, height: 58, child: app == null ? null : Center(child: AppConNombre(app, tam: 54, nombre: false))),
      ]),
    );
  }
}

/// La barra de búsqueda propia (apagada de fábrica): abre la búsqueda de Google, el dictado o Lens.
class BarraBusqueda extends StatelessWidget {
  const BarraBusqueda({super.key});
  @override
  Widget build(BuildContext context) {
    final lj = Lj.of(context);
    final p = lj.paleta;
    Widget boton(IconData i, String tipo, String nombre) => Semantics(
          button: true,
          label: nombre,
          child: InkResponse(
            radius: 22,
            onTap: () {
              HapticFeedback.selectionClick();
              lj.sistema.busqueda(tipo);
            },
            child: SizedBox(width: 40, height: 40, child: Icon(i, size: 20, color: p.fuerte)),
          ),
        );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GestureDetector(
        onTap: () => lj.sistema.busqueda('texto'),
        child: Vidrio(
          radio: p.arcano ? 14 : 25,
          padding: const EdgeInsets.only(left: 18, right: 6),
          child: Row(children: [
            Icon(Icons.search_rounded, size: 20, color: p.acento),
            const SizedBox(width: 12),
            Expanded(child: Text('Buscar', style: p.texto(14.5, color: p.tenue))),
            boton(Icons.mic_none_rounded, 'voz', 'Buscar con la voz'),
            boton(Icons.center_focus_weak_rounded, 'lens', 'Buscar con la cámara'),
          ]),
        ),
      ),
    );
  }
}
