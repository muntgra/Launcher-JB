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
  SistemaFalso({this.conSerie = true, this.conWidget = false, this.esElInicio = true, this.conMusica = true, this.conPermisoMusica = true});
  final bool conSerie, conWidget, esElInicio, conMusica, conPermisoMusica;
  int pedidosInicio = 0;
  final abiertasCon = <(String, Map<String, Object>)>[];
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
  Future<bool> esInicio() async => esElInicio;
  @override
  Future<bool> pedirInicio() async {
    pedidosInicio++;
    return esElInicio;
  }

  @override
  Future<String> intentInicial() async => 'inicio';
  @override
  Future<bool> abrirCon(String paquete, String actividad, Map<String, Object> extras) async {
    abiertasCon.add((actividad, extras));
    return true;
  }

  @override
  Future<(String, String?)> resumen() async => conSerie ? ('ok', jsonEncode(resumenInventado())) : ('noInstalada', null);
  @override
  Future<Map<Object?, Object?>> musica() async => !conPermisoMusica
      ? {'permiso': false}
      : conMusica
          ? {'permiso': true, 'paquete': 'app.musica.reproductor', 'app': 'Música JB', 'titulo': 'Tema Inventado', 'artista': 'Banda de Ejemplo', 'album': 'Álbum Demo', 'sonando': true, 'duracion': 200000, 'posicion': 72000}
          : {'permiso': true};
  @override
  Future<bool> musicaAccion(String accion) async => true;
  @override
  Future<bool> permisoMusica() async => true;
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

int _ms(DateTime d) => d.millisecondsSinceEpoch;

/// El resumen de Serie JB, INVENTADO (como el de las maquetas), para el 23/12/2026 a las 9:40.
Map<String, Object> resumenInventado() {
  final ahora = horaFija();
  Map<String, Object> ev(String t, String titulo, [String hora = '', String donde = '', String con = '', String fin = '']) =>
      {'t': t, 'titulo': titulo, if (hora.isNotEmpty) 'hora': hora, if (fin.isNotEmpty) 'fin': fin, if (donde.isNotEmpty) 'donde': donde, if (con.isNotEmpty) 'con': con, 'aviso': true};
  return {
    'v': 1,
    'generado': _ms(ahora),
    'dias': {
      '2026-12-02': [ev('t', 'Instalación inventada', '09:00')],
      '2026-12-04': [ev('t', 'Revisión inventada', '11:00')],
      '2026-12-08': [ev('f', 'Inmaculada Concepción de María')],
      '2026-12-09': [ev('c', 'Amiga Inventada')],
      '2026-12-10': [ev('t', 'Tablero de ejemplo', '10:00')],
      '2026-12-14': [ev('r', 'Pagar la luz')],
      '2026-12-19': [ev('t', 'Trabajo inventado', '08:30')],
      '2026-12-23': [
        ev('t', 'Revisar medidor', '08:00', 'Calle Inventada 45', '', '09:00'),
        ev('t', 'Cambio de tablero seccional', '10:00', 'Calle Falsa 123', 'Clienta Inventada'),
        ev('r', 'Comprar térmicas y disyuntor', '18:30'),
      ],
      '2026-12-24': [ev('t', 'Cambio de tablero', '10:00', 'Calle Falsa 200'), ev('t', 'Instalación de tira LED', '15:00', 'Avenida Inventada 9')],
      '2026-12-25': [ev('f', 'Navidad')],
      '2026-12-26': [ev('t', 'Presupuesto en obra', '09:00')],
      '2026-12-28': [
        {'t': 'c', 'titulo': 'Primo Inventado (cumple 30)', 'cumple': 30, 'aviso': false}
      ],
      '2026-12-30': [ev('t', 'Mantenimiento inventado', '14:00')],
    },
    'ultimos': [
      {'app': 'trabajo', 'titulo': 'Jornada del 22/12 · Trabajos Propios', 'detalle': 'Editada · \$61.000', 'cuando': _ms(ahora) - 12 * 60000, 'ir': 'jornada:j1'},
      {'app': 'presupuestos', 'titulo': 'Presupuesto «Tablero seccional»', 'detalle': 'Enviado · \$159.972', 'cuando': _ms(ahora) - 65 * 60000, 'ir': 'presupuesto:p1'},
      {'app': 'gastos', 'titulo': 'Materiales eléctricos', 'detalle': 'Gasto · \$18.500', 'cuando': _ms(DateTime(2026, 12, 22, 18)), 'ir': 'movimiento:g1'},
    ],
    'aCobrar': 2,
    'sinRespuesta': [
      {'id': 'p1', 'titulo': 'Tablero seccional', 'cliente': 'Clienta Inventada', 'total': 159972, 'enviado': _ms(DateTime(2026, 12, 16, 11))}
    ],
    'gastos': {
      '2026-12': {
        'total': 120000,
        'porCat': {'MATERIALES': 70000, 'COMIDA AFUERA': 50000},
        'porDia': {'5': 50000, '20': 70000}
      },
      '2026-11': {
        'total': 150000,
        'porCat': {'COMIDA AFUERA': 90000, 'MATERIALES': 60000},
        'porDia': {'3': 80000, '18': 56000, '28': 14000}
      },
    },
  };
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

/// Pantalla como la del Redmi 14C de Javier (720 × 1640, densidad 2: 360 × 820 de ancho útil).
/// [botones]: navegación de tres botones (la que pone HyperOS con cualquier launcher que no sea el
/// de Xiaomi). [ancho]: 412 para la medida de las maquetas.
void pantallaCelular(WidgetTester t, {bool botones = true, bool ancho = false}) {
  t.view.physicalSize = ancho ? const Size(1080, 2400) : const Size(720, 1640);
  final d = ancho ? 2.625 : 2.0;
  t.view.devicePixelRatio = d;
  t.view.padding = FakeViewPadding(top: 32 * d, bottom: (botones ? 48 : 16) * d);
  t.view.viewPadding = FakeViewPadding(top: 32 * d, bottom: (botones ? 48 : 16) * d);
  addTearDown(t.view.reset);
}
