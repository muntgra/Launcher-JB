// ═══════════════════════════════════════════════════════════════════════════════════════════
//  LAS APPS JB: cuáles son, si están instaladas y si hay versión nueva
// ═══════════════════════════════════════════════════════════════════════════════════════════
//  El launcher NO trae las apps JB adentro (decisión del 24/12/2026, CONCEPTO.md): son apps
//  aparte. Acá está la lista fija de cuáles son y cómo se reconocen:
//   · por su PAQUETE de Android (com.boccanera.seriejb, app.musica.reproductor…);
//   · Serie JB tiene un ícono por sección (Trabajo, Gastos, Presupuestos, Calendario): son
//     «alias» de la misma app (android:name=".Trabajo"…), y el launcher abre cada uno directo;
//   · cada app se publica en GitHub como «v1.0.N» y su número de compilación instalado es N:
//     si en GitHub hay un N mayor, hay versión nueva.
//
//  [EstadoJb] junta todo: qué está instalado (se revisa al abrir y cada vez que Android avisa que
//  se instaló o desinstaló algo) y la última versión de cada una en GitHub (al abrir y cada 6 h,
//  sin cuentas; lo último que se supo queda guardado). Las pantallas solo lo escuchan.
// ═══════════════════════════════════════════════════════════════════════════════════════════
import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'ajustes.dart';
import 'sistema.dart';

/// Un repositorio de GitHub con su APK (una «app» de Android, que puede tener varios íconos).
class ProductoJb {
  const ProductoJb({required this.id, required this.nombre, required this.paquete, required this.repo, required this.apk});
  final String id, nombre, paquete, repo, apk;

  /// El APK de la última versión (GitHub redirige solo al archivo).
  String get descarga => 'https://github.com/muntgra/$repo/releases/latest/download/$apk';
  String get pagina => 'https://github.com/muntgra/$repo/releases/latest';
}

const serieJb = ProductoJb(id: 'serie', nombre: 'Serie JB', paquete: 'com.boccanera.seriejb', repo: 'Serie-JB-trabajo-', apk: 'Serie-JB-Celular.apk');
const musicaJb = ProductoJb(id: 'musica', nombre: 'Música JB', paquete: 'app.musica.reproductor', repo: 'reproductor-musica', apk: 'Musica-Celular.apk');
const nubeJb = ProductoJb(id: 'nube', nombre: 'Música JB Nube', paquete: 'app.musica.nube', repo: 'reproductor-musica-nube-', apk: 'MusicaNube-Celular.apk');
const resenasJb = ProductoJb(id: 'resenas', nombre: 'Reseñas JB', paquete: 'com.boccanera.resenas', repo: 'Registro-de-rese-as-Steam-', apk: 'Registro-de-Resenas-Celular.apk');
const launcherJb = ProductoJb(id: 'launcher', nombre: 'Launcher JB', paquete: 'com.boccanera.launcherjb', repo: 'Launcher-JB', apk: 'Launcher-JB-Celular.apk');

const productosJb = [serieJb, musicaJb, nubeJb, resenasJb, launcherJb];

/// Una tarjeta del Panel JB (una app, o una sección de Serie JB con su propio ícono).
class AppJb {
  const AppJb({required this.id, required this.nombre, required this.detalle, required this.producto, this.actividad, required this.imagen, required this.color, required this.queHace});
  final String id, nombre, detalle;
  final ProductoJb producto;

  /// La pantalla que abre (los íconos de cada sección de Serie JB); null = la principal.
  final String? actividad;

  /// El ícono guardado en el launcher (para mostrarla aunque no esté instalada).
  final String imagen;
  final Color color;

  /// Una línea para la ventanita de «No instalada».
  final String queHace;

  String get paquete => producto.paquete;
}

const appsJb = <AppJb>[
  AppJb(id: 'trabajo', nombre: 'Trabajo', detalle: 'Serie JB', producto: serieJb, actividad: 'com.boccanera.seriejb.Trabajo', imagen: 'assets/apps/trabajo.png', color: Color(0xFF3B82F6), queHace: 'Tus jornadas de trabajo, cobros y PDF.'),
  AppJb(id: 'gastos', nombre: 'Gastos', detalle: 'Serie JB', producto: serieJb, actividad: 'com.boccanera.seriejb.Gastos', imagen: 'assets/apps/gastos.png', color: Color(0xFF10B981), queHace: 'Tus gastos e ingresos del mes.'),
  AppJb(id: 'presupuestos', nombre: 'Presupuestos', detalle: 'Serie JB', producto: serieJb, actividad: 'com.boccanera.seriejb.Presupuestos', imagen: 'assets/apps/presupuestos.png', color: Color(0xFF8B5CF6), queHace: 'Tus presupuestos, clientes y PDF.'),
  AppJb(id: 'calendario', nombre: 'Calendario', detalle: 'Serie JB', producto: serieJb, actividad: 'com.boccanera.seriejb.Calendario', imagen: 'assets/apps/calendario.png', color: Color(0xFFF59E0B), queHace: 'Tus trabajos agendados, cumpleaños y recordatorios.'),
  AppJb(id: 'musica', nombre: 'Música JB', detalle: 'Reproductor', producto: musicaJb, imagen: 'assets/apps/musica.png', color: Color(0xFF3B82F6), queHace: 'La música guardada en este celular.'),
  AppJb(id: 'nube', nombre: 'Música Nube', detalle: 'Desde la PC', producto: nubeJb, imagen: 'assets/apps/nube.png', color: Color(0xFF38BDF8), queHace: 'La música de tu PC, en el celular, por el Wi-Fi de tu casa.'),
  AppJb(id: 'resenas', nombre: 'Reseñas', detalle: 'Steam', producto: resenasJb, imagen: 'assets/apps/resenas.png', color: Color(0xFFEF4444), queHace: 'Tus reseñas de juegos de Steam.'),
];

/// El número de una versión de GitHub: «v1.0.33» → 33 (el número de compilación). null si no se entiende.
int? numeroDeVersion(String tag) {
  final m = RegExp(r'(\d+)\s*$').firstMatch(tag.trim());
  return m == null ? null : int.tryParse(m.group(1)!);
}

class EstadoJb extends ChangeNotifier {
  EstadoJb(this.sistema, this.ajustes, {http.Client? cliente}) : _cliente = cliente;
  final Sistema sistema;
  final Ajustes ajustes;
  final http.Client? _cliente;

  /// Versión instalada de cada paquete (null = no está).
  final Map<String, VersionApp?> _instaladas = {};

  /// Última versión publicada de cada repo (de GitHub o de lo guardado).
  Map<String, int> _ultimas = {};
  bool _revisando = false;
  Timer? _cada6h;

  bool get revisando => _revisando;

  bool instalada(ProductoJb p) => _instaladas[p.paquete] != null;
  VersionApp? versionInstalada(ProductoJb p) => _instaladas[p.paquete];
  int? ultima(ProductoJb p) => _ultimas[p.repo];

  /// ¿Hay en GitHub una versión más nueva que la instalada?
  bool hayNueva(ProductoJb p) {
    final v = _instaladas[p.paquete], u = _ultimas[p.repo];
    return ajustes.avisarVersiones && v != null && u != null && v.codigo > 0 && u > v.codigo;
  }

  /// Las apps JB (sin contar el launcher) que tienen versión nueva.
  List<ProductoJb> get conNovedades => [for (final p in productosJb) if (hayNueva(p)) p];
  List<ProductoJb> get faltan => [for (final p in productosJb) if (p != launcherJb && !instalada(p)) p];

  Future<void> iniciar() async {
    _ultimas = ajustes.ultimasVersiones;
    await revisarInstaladas();
    unawaited(revisarVersiones());
    _cada6h = Timer.periodic(const Duration(hours: 6), (_) => revisarVersiones());
  }

  Future<void> revisarInstaladas() async {
    for (final p in productosJb) {
      _instaladas[p.paquete] = await sistema.version(p.paquete);
    }
    notifyListeners();
  }

  /// Pregunta a GitHub la última versión de cada app (si pasaron 6 h, o siempre con [forzar]).
  Future<void> revisarVersiones({bool forzar = false}) async {
    if (_revisando) return;
    final ahora = DateTime.now().millisecondsSinceEpoch;
    if (!forzar && ahora - ajustes.versionesRevisadasEn < const Duration(hours: 6).inMilliseconds && _ultimas.isNotEmpty) return;
    _revisando = true;
    notifyListeners();
    final c = _cliente ?? http.Client();
    final nuevas = {..._ultimas};
    var alguna = false;
    try {
      for (final p in productosJb) {
        try {
          final r = await c
              .get(Uri.parse('https://api.github.com/repos/muntgra/${p.repo}/releases/latest'), headers: {'Accept': 'application/vnd.github+json', 'User-Agent': 'Launcher-JB'})
              .timeout(const Duration(seconds: 12));
          if (r.statusCode != 200) continue;
          final n = numeroDeVersion('${(jsonDecode(r.body) as Map)['tag_name'] ?? ''}');
          if (n != null) {
            nuevas[p.repo] = n;
            alguna = true;
          }
        } catch (_) {}
      }
    } finally {
      if (_cliente == null) c.close();
    }
    _ultimas = nuevas;
    if (alguna) ajustes.guardarVersiones(nuevas, ahora);
    _revisando = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _cada6h?.cancel();
    super.dispose();
  }
}
