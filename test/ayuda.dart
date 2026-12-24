// Ayudas de las pruebas: un Android INVENTADO (apps, versiones, alarma) e Internet inventado
// (GitHub y el clima). Ningún dato real de nadie.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:launcher_jb/datos/sistema.dart';

/// 23 de diciembre de 2026, 9:40 (miércoles), como en las maquetas.
DateTime horaFija() => DateTime(2026, 12, 23, 9, 40);

class SistemaFalso implements Sistema {
  SistemaFalso({this.conSerie = true, this.conWidget = false});
  final bool conSerie, conWidget;
  final abiertas = <String>[];
  final urls = <String>[];
  final eventosCtl = StreamController<String>.broadcast();
  int notificaciones = 0;

  List<AppInfo> get _apps => [
        const AppInfo(paquete: 'com.whatsapp', actividad: 'com.whatsapp.Main', nombre: 'WhatsApp'),
        const AppInfo(paquete: 'com.android.vending', actividad: 'com.android.vending.AssetBrowserActivity', nombre: 'Play Store'),
        const AppInfo(paquete: 'com.android.chrome', actividad: 'com.google.android.apps.chrome.Main', nombre: 'Chrome'),
        const AppInfo(paquete: 'com.mercadopago.wallet', actividad: 'com.mercadopago.wallet.Main', nombre: 'Mercado Pago'),
        const AppInfo(paquete: 'app.musica.reproductor', actividad: 'app.musica.reproductor.MainActivity', nombre: 'Música JB'),
        if (conSerie) ...const [
          AppInfo(paquete: 'com.boccanera.seriejb', actividad: 'com.boccanera.seriejb.Trabajo', nombre: 'Trabajo'),
          AppInfo(paquete: 'com.boccanera.seriejb', actividad: 'com.boccanera.seriejb.Gastos', nombre: 'Gastos'),
          AppInfo(paquete: 'com.boccanera.seriejb', actividad: 'com.boccanera.seriejb.Presupuestos', nombre: 'Presupuestos'),
          AppInfo(paquete: 'com.boccanera.seriejb', actividad: 'com.boccanera.seriejb.Calendario', nombre: 'Calendario'),
        ],
        const AppInfo(paquete: 'com.android.camera', actividad: 'com.android.camera.Camera', nombre: 'Cámara'),
        const AppInfo(paquete: 'com.android.dialer', actividad: 'com.android.dialer.Main', nombre: 'Teléfono'),
        const AppInfo(paquete: 'com.android.settings', actividad: 'com.android.settings.Settings', nombre: 'Ajustes'),
        const AppInfo(paquete: 'com.android.gallery', actividad: 'com.android.gallery.Main', nombre: 'Galería'),
        const AppInfo(paquete: 'com.android.mms', actividad: 'com.android.mms.Main', nombre: 'Mensajes'),
        const AppInfo(paquete: 'com.android.deskclock', actividad: 'com.android.deskclock.Main', nombre: 'Reloj'),
        const AppInfo(paquete: 'com.android.email', actividad: 'com.android.email.Main', nombre: 'Correo'),
        const AppInfo(paquete: 'com.ejemplo.mapas', actividad: 'com.ejemplo.mapas.Main', nombre: 'Mapas'),
        const AppInfo(paquete: 'com.ejemplo.notas', actividad: 'com.ejemplo.notas.Main', nombre: 'Notas'),
      ];

  @override
  Future<List<AppInfo>> apps() async => _apps;
  @override
  Future<Uint8List?> icono(String paquete, {String? actividad, int tam = 144}) async => null;
  @override
  Future<bool> abrir(String paquete, {String? actividad}) async {
    abiertas.add(actividad ?? paquete);
    return true;
  }

  @override
  Future<VersionApp?> version(String paquete) async => switch (paquete) {
        'com.boccanera.seriejb' when conSerie => const VersionApp(30, '1.0.30'),
        'app.musica.reproductor' => const VersionApp(12, '1.0.12'),
        'com.boccanera.launcherjb' => const VersionApp(1, '1.0.1'),
        _ => null,
      };
  @override
  Future<bool> info(String paquete) async => true;
  @override
  Future<bool> desinstalar(String paquete) async => true;
  @override
  Future<bool> abrirUrl(String url) async {
    urls.add(url);
    return true;
  }

  @override
  Future<DateTime?> proximaAlarma() async => DateTime(2026, 12, 23, 22, 0);
  @override
  Future<bool> abrirAlarmas() async => true;
  @override
  Future<AppInfo?> navegador() async => const AppInfo(paquete: 'com.android.chrome', actividad: 'com.google.android.apps.chrome.Main', nombre: 'Chrome');
  @override
  Future<bool> busqueda(String tipo) async => true;
  @override
  Future<bool> bajarNotificaciones() async {
    notificaciones++;
    return true;
  }

  @override
  Future<bool> ajustesInicio() async => true;
  @override
  Future<bool> esInicio() async => false;
  @override
  Future<bool> widgetDisponible() async => conSerie && conWidget;
  @override
  Future<int> widgetId() async => -1;
  @override
  Future<int> widgetPreparar() async => -1;
  @override
  Future<void> widgetQuitar() async {}
  @override
  Stream<String> get eventos => eventosCtl.stream;
}

/// GitHub: Serie JB tiene la 1.0.33 (hay versión nueva), Música JB la 1.0.12 (al día).
/// Clima: 27°, parcialmente nublado, máxima 31 y mínima 21.
http.Client internetFalso() => MockClient((r) async {
      final u = r.url.toString();
      if (u.contains('api.github.com')) {
        final tag = u.contains('Serie-JB') ? 'v1.0.33' : u.contains('reproductor-musica/') ? 'v1.0.12' : u.contains('Launcher-JB') ? 'v1.0.1' : 'v1.0.9';
        return http.Response(jsonEncode({'tag_name': tag}), 200);
      }
      if (u.contains('open-meteo')) {
        return http.Response(
            jsonEncode({
              'current': {'temperature_2m': 27.2, 'weather_code': 2, 'is_day': 1},
              'daily': {
                'temperature_2m_max': [31.0],
                'temperature_2m_min': [21.0]
              }
            }),
            200);
      }
      return http.Response('', 404);
    });

bool _fuentes = false;

/// Las tipografías de verdad (sin esto, las capturas muestran cuadraditos).
Future<void> cargarFuentes() async {
  if (_fuentes) return;
  _fuentes = true;
  Future<void> familia(String nombre, List<String> archivos) async {
    final l = FontLoader(nombre);
    for (final a in archivos) {
      l.addFont(rootBundle.load('assets/fuentes/$a'));
    }
    await l.load();
  }

  await familia('Inter', ['Inter-200.ttf', 'Inter-300.ttf', 'Inter-400.ttf', 'Inter-500.ttf', 'Inter-600.ttf', 'Inter-700.ttf']);
  await familia('Cinzel', ['Cinzel-400.ttf', 'Cinzel-600.ttf', 'Cinzel-700.ttf']);
  await familia('Cormorant', ['Cormorant-500.ttf', 'Cormorant-500i.ttf', 'Cormorant-600.ttf', 'Cormorant-600i.ttf']);
  await familia('Runic', ['NotoSansRunic-400.ttf']);
  // Los íconos de Material, desde el Flutter instalado.
  final raiz = Platform.environment['FLUTTER_ROOT'];
  if (raiz != null) {
    final f = File('$raiz/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
    if (f.existsSync()) {
      final l = FontLoader('MaterialIcons')..addFont(Future.value(ByteData.sublistView(f.readAsBytesSync())));
      await l.load();
    }
  }
}

/// Pantalla como la de un Redmi 14C (1080 × 2400). [botones]: navegación de tres botones.
void pantallaCelular(WidgetTester t, {bool botones = false}) {
  t.view.physicalSize = const Size(1080, 2400);
  t.view.devicePixelRatio = 2.625;
  t.view.padding = FakeViewPadding(top: 32 * 2.625, bottom: (botones ? 48 : 16) * 2.625);
  t.view.viewPadding = FakeViewPadding(top: 32 * 2.625, bottom: (botones ? 48 : 16) * 2.625);
  addTearDown(t.view.reset);
}
