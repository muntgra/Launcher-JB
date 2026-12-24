// ═══════════════════════════════════════════════════════════════════════════════════════════
//  LAUNCHER JB — la pantalla de inicio de Javier Boccanera para Android
// ═══════════════════════════════════════════════════════════════════════════════════════════
//  MAPA DEL CÓDIGO (para cualquier persona o IA que lo retome; la historia y las decisiones están
//  en CONCEPTO.md):
//
//   lib/main.dart            arranque: carga los ajustes y arma los servicios.
//   lib/datos/
//     sistema.dart           lo que se le pide a Android (canal con android/…/MainActivity.kt).
//     ajustes.dart           todos los ajustes y sus valores de fábrica.
//     apps.dart              apps instaladas, íconos, dock de fábrica, la hora y los textos de fecha.
//     jb.dart                las apps JB: cómo se reconocen, cuáles faltan, versiones de GitHub.
//     clima.dart             el clima (Open-Meteo, CABA de fábrica).
//     resumen.dart           el resumen de SOLO LECTURA de Serie JB (agenda, últimos, avisos) y
//                            «Ahora suena».
//   lib/estilo/
//     paletas.dart           los colores y letras de Circuito, Arcano y Rúnico (claro y oscuro).
//     fondos.dart            los fondos animados de cada estilo.
//   lib/ui/
//     raiz.dart              las tres pantallas, gestos, «atrás» y botón de inicio.
//     inicio.dart            reloj + apps puestas + franja de abajo (búsqueda, dock, puntitos).
//     reloj.dart             reloj digital / de agujas, clima y próxima alarma.
//     panel.dart             Panel JB: apps JB instaladas, versiones nuevas y las que faltan.
//     calendario.dart        el mes y el widget del Calendario JB de Serie JB.
//     cajon.dart             todas las apps, con buscador.
//     ajustes_ui.dart        la pantalla de Ajustes.
//     comunes.dart           piezas compartidas (íconos con marco del estilo, vidrio, menús).
//
//  REGLAS QUE NO SE ROMPEN: el launcher no trae adentro ni lee datos de las apps JB (solo las
//  reconoce y las abre); inicio libre de fábrica; la franja de abajo siempre entera; permisos
//  mínimos; nada que dependa de una marca de celular.
// ═══════════════════════════════════════════════════════════════════════════════════════════
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import 'datos/ajustes.dart';
import 'datos/apps.dart';
import 'datos/clima.dart';
import 'datos/jb.dart';
import 'datos/resumen.dart';
import 'datos/sistema.dart';
import 'estilo/paletas.dart';
import 'ui/comunes.dart';
import 'ui/raiz.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  final ajustes = await Ajustes.cargar();
  runApp(LauncherJb(ajustes: ajustes, sistema: CanalSistema()));
}

class LauncherJb extends StatefulWidget {
  const LauncherJb({super.key, required this.ajustes, required this.sistema, this.cliente, this.reloj, this.faseFija, this.paginaInicial});
  final Ajustes ajustes;
  final Sistema sistema;

  /// Para las pruebas: Internet inventado, hora fija, fondo quieto y pantalla de arranque.
  final http.Client? cliente;
  final DateTime Function()? reloj;
  final double? faseFija;
  final String? paginaInicial;

  @override
  State<LauncherJb> createState() => _LauncherJbState();
}

class _LauncherJbState extends State<LauncherJb> {
  late final Lanzador _lanzador = Lanzador(widget.sistema);
  late final EstadoJb _jb = EstadoJb(widget.sistema, widget.ajustes, cliente: widget.cliente);
  late final Clima _clima = Clima(widget.ajustes, cliente: widget.cliente);
  late final Ahora _ahora = Ahora(fuente: widget.reloj);
  late final Resumen _resumen = Resumen(widget.sistema);
  late final AhoraSuena _musica = AhoraSuena(widget.sistema);

  @override
  void initState() {
    super.initState();
    _lanzador.alCambiarApps = () {
      _jb.revisarInstaladas();
      _resumen.cargar();
    };
    _lanzador.iniciar();
    _resumen.iniciar(_lanzador.eventos);
    _musica.iniciar(_lanzador.eventos);
    _jb.iniciar();
    _clima.iniciar();
  }

  @override
  void dispose() {
    _lanzador.dispose();
    _jb.dispose();
    _clima.dispose();
    _ahora.dispose();
    _resumen.dispose();
    _musica.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.ajustes;
    return ListenableBuilder(
      listenable: Listenable.merge([a, _ahora, _lanzador, _jb, _clima, _resumen]),
      builder: (c, _) {
        final p = paletaDe(a.estilo, a.tema, _ahora.valor);
        return Lj(
          ajustes: a,
          lanzador: _lanzador,
          jb: _jb,
          clima: _clima,
          ahora: _ahora,
          resumen: _resumen,
          musica: _musica,
          paleta: p,
          child: MaterialApp(
            title: 'Launcher JB',
            debugShowCheckedModeBanner: false,
            theme: p.tema,
            color: Colors.transparent,
            // El diseño aguanta letra un poco más grande o más chica; más allá, se rompe (los
            // launchers suelen limitarlo igual).
            builder: (c, hijo) => MediaQuery.withClampedTextScaling(minScaleFactor: .9, maxScaleFactor: 1.1, child: hijo!),
            home: Raiz(faseFija: widget.faseFija, paginaInicial: widget.paginaInicial),
          ),
        );
      },
    );
  }
}
