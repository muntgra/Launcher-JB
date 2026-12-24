// ═══════════════════════════════════════════════════════════════════════════════════════════
//  AJUSTES DEL LAUNCHER (se guardan en el celular con SharedPreferences)
// ═══════════════════════════════════════════════════════════════════════════════════════════
//  Los valores DE FÁBRICA siguen lo que pidió Javier (CONCEPTO.md, sección 3):
//   · inicio LIBRE: reloj digital 24 h con clima de CABA y próxima alarma, y el dock de cinco
//     (WhatsApp · Música JB · Play Store · navegador · Mercado Pago) sin rectángulo detrás;
//   · ninguna app puesta en el inicio; la barra de búsqueda APAGADA;
//   · Panel JB a la izquierda y Calendario a la derecha, prendidos;
//   · estilo Circuito, tema automático (claro de 7 a 19 h), fondo animado del estilo.
//  Todo se cambia en Ajustes (lib/ui/ajustes_ui.dart). Cada cambio avisa (ChangeNotifier) y se
//  guarda al instante.
// ═══════════════════════════════════════════════════════════════════════════════════════════
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Las cinco del dock de fábrica. Son «claves especiales» que se resuelven con lo instalado
/// (lib/ui/inicio.dart → resolverDock): si una no está, su lugar queda libre.
const dockDeFabrica = ['whatsapp', 'musica', 'playstore', 'navegador', 'mercadopago'];

/// Ciudad del clima de fábrica: Ciudad Autónoma de Buenos Aires.
const ciudadDeFabrica = (nombre: 'CABA', lat: -34.6037, lon: -58.3816);

class Ajustes extends ChangeNotifier {
  Ajustes(this._p);
  final SharedPreferences _p;

  static Future<Ajustes> cargar() async => Ajustes(await SharedPreferences.getInstance());

  String _s(String k, String d) => _p.getString(k) ?? d;
  bool _b(String k, bool d) => _p.getBool(k) ?? d;
  void _ponS(String k, String v) {
    _p.setString(k, v);
    notifyListeners();
  }

  void _ponB(String k, bool v) {
    _p.setBool(k, v);
    notifyListeners();
  }

  // ── Apariencia ────────────────────────────────────────────────────────────────────────
  /// 'circuito' · 'arcano' · 'runico'
  String get estilo => _s('estilo', 'circuito');
  set estilo(String v) => _ponS('estilo', v);

  /// 'auto' (claro de 7:00 a 18:59) · 'claro' · 'oscuro'
  String get tema => _s('tema', 'auto');
  set tema(String v) => _ponS('tema', v);

  /// 'animado' (el del estilo, con movimiento) · 'fijo' (el del estilo, quieto) · 'sistema' (el
  /// fondo del celular: Wallpaper Engine o cualquier fondo de Android, que se ve detrás).
  String get fondo => _s('fondo', 'animado');
  set fondo(String v) => _ponS('fondo', v);

  /// 'suave' · 'vivo' (velocidad de la animación del fondo)
  String get movimiento => _s('movimiento', 'suave');
  set movimiento(String v) => _ponS('movimiento', v);

  /// Arcano: 'auto' (círculo mayor de noche, alquímico de día) · 'mayor' · 'alquimico' · 'dos'
  String get varianteArcano => _s('var.arcano', 'auto');
  set varianteArcano(String v) => _ponS('var.arcano', v);

  /// Rúnico: 'palabras' (día · sol / noche · luna en protogermánico) · 'futhark' (las 24 runas)
  String get varianteRunico => _s('var.runico', 'palabras');
  set varianteRunico(String v) => _ponS('var.runico', v);

  // ── Inicio y pantallas ───────────────────────────────────────────────────────────────
  bool get panel => _b('panel', true);
  set panel(bool v) => _ponB('panel', v);

  bool get calendario => _b('calendario', true);
  set calendario(bool v) => _ponB('calendario', v);

  /// Cómo es la pantalla del Calendario: 'completo' (el mes, con los puntos de cada día, y «Hoy y lo
  /// próximo», con los datos de Serie JB) o 'widget' (el widget del Calendario JB, en una página).
  String get calendarioModo => _s('calendario.modo', 'completo');
  set calendarioModo(String v) => _ponS('calendario.modo', v);

  /// Ya se mostró una vez, solo, la ventanita de «¿Usar Launcher JB como app de inicio?».
  bool get inicioPedido => _b('inicio.pedido', false);
  set inicioPedido(bool v) => _ponB('inicio.pedido', v);

  /// Ya se cerró el cartelito que explica dónde están los Ajustes.
  bool get ayudaVista => _b('ayuda.vista', false);
  set ayudaVista(bool v) => _ponB('ayuda.vista', v);

  /// El Panel JB abre en «Hoy» ('hoy') o en «Para vos» ('paravos').
  String get pestanaPanel => _s('panel.pestana', 'hoy');
  set pestanaPanel(String v) => _ponS('panel.pestana', v);

  /// 'digital' · 'agujas' · 'apagado'
  String get reloj => _s('reloj', 'digital');
  set reloj(String v) => _ponS('reloj', v);

  bool get hora24 => _b('hora24', true);
  set hora24(bool v) => _ponB('hora24', v);

  bool get clima => _b('clima', true);
  set clima(bool v) => _ponB('clima', v);

  ({String nombre, double lat, double lon}) get ciudad {
    try {
      final m = jsonDecode(_p.getString('ciudad') ?? '');
      return (nombre: '${m['nombre']}', lat: (m['lat'] as num).toDouble(), lon: (m['lon'] as num).toDouble());
    } catch (_) {
      return ciudadDeFabrica;
    }
  }

  void ponerCiudad(String nombre, double lat, double lon) => _ponS('ciudad', jsonEncode({'nombre': nombre, 'lat': lat, 'lon': lon}));

  bool get alarma => _b('alarma', true);
  set alarma(bool v) => _ponB('alarma', v);

  bool get dock => _b('dock', true);
  set dock(bool v) => _ponB('dock', v);

  /// Las cinco del dock, en orden (claves especiales de fábrica o «paquete/actividad»; '' = libre).
  List<String> get dockApps {
    final l = _p.getStringList('dock.apps');
    if (l == null || l.length != 5) return [...dockDeFabrica];
    return l;
  }

  set dockApps(List<String> v) {
    _p.setStringList('dock.apps', [...v.take(5), for (var i = v.length; i < 5; i++) '']);
    notifyListeners();
  }

  bool get busqueda => _b('busqueda', false);
  set busqueda(bool v) => _ponB('busqueda', v);

  bool get nombres => _b('nombres', true);
  set nombres(bool v) => _ponB('nombres', v);

  /// Apps puestas a mano en el inicio («paquete/actividad»), en orden. De fábrica, ninguna.
  List<String> get inicioApps => _p.getStringList('inicio.apps') ?? const [];
  set inicioApps(List<String> v) {
    _p.setStringList('inicio.apps', v);
    notifyListeners();
  }

  bool estaEnInicio(String clave) => inicioApps.contains(clave);
  void alternarEnInicio(String clave) {
    final l = [...inicioApps];
    l.contains(clave) ? l.remove(clave) : l.add(clave);
    inicioApps = l;
  }

  // ── Apps JB ──────────────────────────────────────────────────────────────────────────
  bool get avisarVersiones => _b('versiones', true);
  set avisarVersiones(bool v) => _ponB('versiones', v);

  /// Lo último que se supo de GitHub (repo → versión), para no preguntar a cada rato.
  Map<String, int> get ultimasVersiones {
    try {
      final m = jsonDecode(_p.getString('versiones.cache') ?? '{}') as Map;
      return {for (final e in m.entries) '${e.key}': (e.value as num).toInt()};
    } catch (_) {
      return {};
    }
  }

  int get versionesRevisadasEn => _p.getInt('versiones.cuando') ?? 0;
  void guardarVersiones(Map<String, int> v, int cuando) {
    _p.setString('versiones.cache', jsonEncode(v));
    _p.setInt('versiones.cuando', cuando);
  }

  // ── Clima (lo último que llegó, para mostrar sin Internet) ───────────────────────────
  String? get climaGuardado => _p.getString('clima.cache');
  set climaGuardado(String? v) => v == null ? _p.remove('clima.cache') : _p.setString('clima.cache', v);
}
