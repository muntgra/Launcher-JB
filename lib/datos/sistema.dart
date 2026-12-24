// ═══════════════════════════════════════════════════════════════════════════════════════════
//  SISTEMA — lo que el launcher le pide a Android (android/.../MainActivity.kt)
// ═══════════════════════════════════════════════════════════════════════════════════════════
//  [Sistema] es una interfaz: en el celular la cumple [CanalSistema] (canales «launcherjb/…») y en
//  las pruebas una versión inventada (test/ayuda.dart), así todas las pantallas se prueban sin
//  Android. Todo se pide por nombre de paquete; el launcher NO lee datos de ninguna app.
// ═══════════════════════════════════════════════════════════════════════════════════════════
import 'dart:async';

import 'package:flutter/services.dart';

/// Una app que aparece en el cajón: su paquete, la pantalla que abre y su nombre.
class AppInfo {
  const AppInfo({required this.paquete, required this.actividad, required this.nombre});
  final String paquete, actividad, nombre;

  /// Identifica la app en los ajustes (dock, apps puestas en el inicio).
  String get clave => '$paquete/$actividad';

  static AppInfo? deMapa(Object? m) {
    if (m is! Map) return null;
    final p = '${m['paquete'] ?? ''}', a = '${m['actividad'] ?? ''}';
    if (p.isEmpty || a.isEmpty) return null;
    return AppInfo(paquete: p, actividad: a, nombre: '${m['nombre'] ?? p}');
  }
}

/// La versión instalada de una app: el número de compilación (el que usa GitHub en las versiones
/// de las apps JB: «v1.0.33» ↔ código 33) y el nombre visible.
class VersionApp {
  const VersionApp(this.codigo, this.nombre);
  final int codigo;
  final String nombre;
}

abstract class Sistema {
  Future<List<AppInfo>> apps();
  Future<Uint8List?> icono(String paquete, {String? actividad, int tam = 144});
  Future<bool> abrir(String paquete, {String? actividad});
  Future<VersionApp?> version(String paquete);
  Future<bool> info(String paquete);
  Future<bool> desinstalar(String paquete);
  Future<bool> abrirUrl(String url);
  Future<DateTime?> proximaAlarma();
  Future<bool> abrirAlarmas();
  Future<AppInfo?> navegador();
  Future<bool> busqueda(String tipo);
  Future<bool> bajarNotificaciones();
  Future<bool> ajustesInicio();
  Future<bool> esInicio();

  /// La ventanita del sistema «¿Usar Launcher JB como app de inicio?» (o sus ajustes). true si quedó.
  Future<bool> pedirInicio();

  /// Con qué se abrió el launcher: 'ajustes' (su ícono del cajón) o 'inicio'.
  Future<String> intentInicial();

  /// Abre una pantalla de otra app con datos extra (Serie JB: «ir», «dia», «nuevo»).
  Future<bool> abrirCon(String paquete, String actividad, Map<String, Object> extras);

  /// El resumen de Serie JB: (estado, json). Estados: ok · sinPermiso · noInstalada · viejo · error.
  Future<(String, String?)> resumen();

  /// «Ahora suena» (mapa de MainActivity.musica) y sus botones: play · pausa · siguiente · anterior · abrir.
  Future<Map<Object?, Object?>> musica();
  Future<bool> musicaAccion(String accion);
  Future<bool> permisoMusica();

  /// El widget del Calendario JB (de Serie JB): ¿está disponible?, su número si ya está
  /// autorizado (-1 si no), pedir el permiso una vez, y sacarlo.
  Future<bool> widgetDisponible();
  Future<int> widgetId();
  Future<int> widgetPreparar();
  Future<void> widgetQuitar();

  /// «apps» cuando se instala/actualiza/desinstala algo; «inicio» con el botón de inicio;
  /// «ajustes» con el ícono del cajón; «resumen» cuando Serie JB cambió algo; «musica».
  Stream<String> get eventos;
}

class CanalSistema implements Sistema {
  static const _c = MethodChannel('launcherjb/sistema');
  static const _e = EventChannel('launcherjb/eventos');
  Stream<String>? _ev;

  Future<T?> _l<T>(String m, [Map<String, Object?>? a]) async {
    try {
      return await _c.invokeMethod<T>(m, a);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<List<AppInfo>> apps() async {
    final l = await _l<List<Object?>>('apps') ?? const [];
    return [for (final m in l) ?AppInfo.deMapa(m)];
  }

  @override
  Future<Uint8List?> icono(String paquete, {String? actividad, int tam = 144}) => _l<Uint8List>('icono', {'paquete': paquete, 'actividad': actividad, 'tam': tam});

  @override
  Future<bool> abrir(String paquete, {String? actividad}) async => await _l<bool>('abrir', {'paquete': paquete, 'actividad': actividad}) ?? false;

  @override
  Future<VersionApp?> version(String paquete) async {
    final m = await _l<Map<Object?, Object?>>('version', {'paquete': paquete});
    if (m == null) return null;
    return VersionApp((m['codigo'] as num?)?.toInt() ?? 0, '${m['nombre'] ?? ''}');
  }

  @override
  Future<bool> info(String paquete) async => await _l<bool>('info', {'paquete': paquete}) ?? false;
  @override
  Future<bool> desinstalar(String paquete) async => await _l<bool>('desinstalar', {'paquete': paquete}) ?? false;
  @override
  Future<bool> abrirUrl(String url) async => await _l<bool>('url', {'url': url}) ?? false;

  @override
  Future<DateTime?> proximaAlarma() async {
    final ms = await _l<int>('proximaAlarma');
    return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
  }

  @override
  Future<bool> abrirAlarmas() async => await _l<bool>('abrirAlarmas') ?? false;
  @override
  Future<AppInfo?> navegador() async => AppInfo.deMapa(await _l<Map<Object?, Object?>>('navegador'));
  @override
  Future<bool> busqueda(String tipo) async => await _l<bool>('busqueda', {'tipo': tipo}) ?? false;
  @override
  Future<bool> bajarNotificaciones() async => await _l<bool>('notificaciones') ?? false;
  @override
  Future<bool> ajustesInicio() async => await _l<bool>('ajustesInicio') ?? false;
  @override
  Future<bool> esInicio() async => await _l<bool>('esInicio') ?? false;
  @override
  Future<bool> pedirInicio() async => await _l<bool>('pedirInicio') ?? false;
  @override
  Future<String> intentInicial() async => await _l<String>('intentInicial') ?? 'inicio';
  @override
  Future<bool> abrirCon(String paquete, String actividad, Map<String, Object> extras) async =>
      await _l<bool>('abrirCon', {'paquete': paquete, 'actividad': actividad, 'extras': extras}) ?? false;
  @override
  Future<(String, String?)> resumen() async {
    final m = await _l<Map<Object?, Object?>>('resumen');
    return ('${m?['estado'] ?? 'error'}', m?['json'] as String?);
  }

  @override
  Future<Map<Object?, Object?>> musica() async => await _l<Map<Object?, Object?>>('musica') ?? const {};
  @override
  Future<bool> musicaAccion(String accion) async => await _l<bool>('musicaAccion', {'accion': accion}) ?? false;
  @override
  Future<bool> permisoMusica() async => await _l<bool>('permisoMusica') ?? false;

  @override
  Future<bool> widgetDisponible() async => await _l<bool>('widgetDisponible') ?? false;
  @override
  Future<int> widgetId() async => await _l<int>('widgetId') ?? -1;
  @override
  Future<int> widgetPreparar() async => await _l<int>('widgetPreparar') ?? -1;
  @override
  Future<void> widgetQuitar() async => _l<bool>('widgetQuitar');

  @override
  Stream<String> get eventos => _ev ??= _e.receiveBroadcastStream().map((e) => '$e').handleError((_) {}).asBroadcastStream();
}
