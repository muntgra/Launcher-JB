// ═══════════════════════════════════════════════════════════════════════════════════════════
//  EL RESUMEN DE SERIE JB (solo lectura) Y «AHORA SUENA»
// ═══════════════════════════════════════════════════════════════════════════════════════════
//  Decisión del 24/12/2026 (Javier, después de ver la primera versión): el Panel y el Calendario
//  tienen que mostrar lo de las maquetas. Para eso Serie JB comparte un RESUMEN de solo lectura
//  (lib/serie/resumen_launcher.dart en el repo de Serie JB) que solo puede leer una app firmada con
//  su misma llave: este launcher. El launcher no cambia nada: para editar, abre Serie JB en el
//  lugar justo ([abrirEnSerie]).
//
//  [Resumen] lo lee al arrancar, cuando Serie JB avisa que cambió algo y al volver al launcher, y
//  arma con él: la agenda de cada día, «Hoy y lo próximo», el próximo evento (debajo del reloj),
//  «Lo último que tocaste» y los avisos de «Para vos».
//  [AhoraSuena] pregunta qué está sonando en Música JB o Música JB Nube. No pide permisos: el
//  launcher se conecta a su servicio de música (MainActivity.kt). El «Acceso a notificaciones» se
//  sacó el 24/12/2026 porque Play Protect bloquea instalar desde un APK las apps que lo declaran.
// ═══════════════════════════════════════════════════════════════════════════════════════════
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';

import 'apps.dart';
import 'jb.dart';
import 'sistema.dart';

/// Un evento (o feriado) de un día.
class EventoR {
  const EventoR({required this.tipo, required this.titulo, this.hora = '', this.fin = '', this.donde = '', this.con = '', this.cumple = 0, this.aviso = false});
  /// t trabajo · p personal · c cumpleaños · r recordatorio · a fecha para recordar · f feriado · e especial
  final String tipo, titulo, hora, fin, donde, con;
  final int cumple;
  final bool aviso;

  bool get todoElDia => hora.isEmpty;
  bool get esFeriado => tipo == 'f' || tipo == 'e';

  static EventoR deMapa(Map m) => EventoR(
        tipo: '${m['t'] ?? 'p'}',
        titulo: '${m['titulo'] ?? ''}',
        hora: '${m['hora'] ?? ''}',
        fin: '${m['fin'] ?? ''}',
        donde: '${m['donde'] ?? ''}',
        con: '${m['con'] ?? ''}',
        cumple: (m['cumple'] as num?)?.toInt() ?? 0,
        aviso: m['aviso'] == true,
      );

  /// El nombre del tipo, en la etiqueta de la derecha («TRABAJO», «AVISO»…).
  String get etiqueta => switch (tipo) {
        't' => 'Trabajo',
        'c' => 'Cumple',
        'r' => 'Aviso',
        'f' => 'Feriado',
        'e' => 'Fecha',
        'a' => 'Recordar',
        _ => 'Personal',
      };

  /// La segunda línea de la tarjeta.
  String get detalle {
    if (tipo == 'c') return cumple > 0 ? 'Cumple $cumple' : 'Cumpleaños';
    if (tipo == 'f') return 'Feriado nacional';
    if (tipo == 'e') return 'Fecha especial';
    if (tipo == 'r') return [if (donde.isNotEmpty) donde, if (con.isNotEmpty) con].join(' · ').ifEmpty('Recordatorio');
    return [if (donde.isNotEmpty) donde, if (con.isNotEmpty) con].join(' · ').ifEmpty(tipo == 't' ? 'Trabajo' : 'Personal');
  }

  /// Minutos desde la medianoche de la hora de inicio (o de fin); null si es todo el día.
  int? minutos([bool deFin = false]) {
    final h = deFin && fin.isNotEmpty ? fin : hora;
    final p = h.split(':');
    if (p.length != 2) return null;
    final a = int.tryParse(p[0]), b = int.tryParse(p[1]);
    return a == null || b == null ? null : a * 60 + b;
  }
}

extension on String {
  String ifEmpty(String otro) => isEmpty ? otro : this;
}

/// Algo de «Lo último que tocaste».
class UltimoR {
  const UltimoR({required this.app, required this.titulo, required this.detalle, required this.cuando, required this.ir});
  final String app, titulo, detalle, ir;
  final DateTime cuando;
}

/// Un aviso de «Para vos».
class AvisoR {
  const AvisoR({required this.app, required this.cuando, required this.titulo, required this.texto, required this.boton, required this.accion, this.clave = ''});
  /// La app JB de la que viene (su ícono), p. ej. 'trabajo', 'presupuestos', 'calendario', 'gastos'.
  final String app;
  /// «Trabajo · mañana»
  final String cuando, titulo, texto, boton;
  final void Function(Sistema s) accion;
  final String clave;
}

String dosDigitos(int n) => n.toString().padLeft(2, '0');
String isoDe(DateTime d) => '${d.year}-${dosDigitos(d.month)}-${dosDigitos(d.day)}';
DateTime? diaIso(String s) {
  final p = s.split('-');
  if (p.length != 3) return null;
  final a = int.tryParse(p[0]), m = int.tryParse(p[1]), d = int.tryParse(p[2]);
  return a == null || m == null || d == null ? null : DateTime(a, m, d);
}

/// «hace 12 min», «1 h», «ayer», «3 días».
String haceCuanto(DateTime cuando, DateTime ahora) {
  final d = ahora.difference(cuando);
  if (d.inMinutes < 1) return 'recién';
  if (d.inMinutes < 60) return '${d.inMinutes} min';
  if (d.inHours < 24 && cuando.day == ahora.day) return '${d.inHours} h';
  final dias = DateTime(ahora.year, ahora.month, ahora.day).difference(DateTime(cuando.year, cuando.month, cuando.day)).inDays;
  if (dias <= 1) return 'ayer';
  if (dias < 7) return '$dias días';
  return '${cuando.day}/${cuando.month}';
}

/// «hoy», «mañana», «el lunes», «el 28/12».
String cuandoEs(DateTime dia, DateTime ahora) {
  final n = dia.difference(DateTime(ahora.year, ahora.month, ahora.day)).inDays;
  if (n == 0) return 'hoy';
  if (n == 1) return 'mañana';
  if (n > 1 && n < 7) return 'el ${diasSemana[dia.weekday - 1]}';
  return 'el ${dia.day}/${dia.month}';
}

/// Abre Serie JB en el lugar justo: «jornada:<id>», «presupuesto:<id>», «movimiento:<id>» o
/// «dia:AAAA-MM-DD»; o una sección: 'trabajo', 'gastos', 'presupuestos', 'calendario', 'nuevo'.
Future<bool> abrirEnSerie(Sistema s, String a) {
  String act(String id) => appsJb.firstWhere((x) => x.id == id).actividad!;
  final i = a.indexOf(':');
  final tipo = i < 0 ? a : a.substring(0, i), valor = i < 0 ? '' : a.substring(i + 1);
  return switch (tipo) {
    'jornada' => s.abrirCon(serieJb.paquete, act('trabajo'), {'ir': a}),
    'presupuesto' => s.abrirCon(serieJb.paquete, act('presupuestos'), {'ir': a}),
    'movimiento' => s.abrirCon(serieJb.paquete, act('gastos'), {'ir': a}),
    'dia' => s.abrirCon(serieJb.paquete, act('calendario'), {'dia': valor}),
    'nuevo' => s.abrirCon(serieJb.paquete, act('calendario'), {'nuevo': true}),
    'trabajo' || 'gastos' || 'presupuestos' || 'calendario' => s.abrir(serieJb.paquete, actividad: act(tipo)),
    _ => s.abrir(serieJb.paquete),
  };
}

class Resumen extends ChangeNotifier {
  Resumen(this.sistema);
  final Sistema sistema;

  /// ok · sinPermiso · noInstalada · viejo (Serie JB sin resumen) · error · cargando
  String estado = 'cargando';
  Map<String, List<EventoR>> dias = {};
  List<UltimoR> ultimos = const [];
  int aCobrar = 0;
  List<Map<String, dynamic>> sinRespuesta = const [];
  Map<String, dynamic> gastos = const {};
  StreamSubscription<String>? _sub;

  bool get hayDatos => estado == 'ok';

  void iniciar(Stream<String> eventos) {
    _sub = eventos.listen((e) {
      if (e == 'resumen') unawaited(cargar());
    });
    unawaited(cargar());
  }

  Future<void> cargar() async {
    final (est, json) = await sistema.resumen();
    estado = est;
    if (est == 'ok' && json != null) {
      try {
        _leer(jsonDecode(json) as Map);
      } catch (_) {
        estado = 'error';
      }
    }
    notifyListeners();
  }

  void _leer(Map m) {
    final d = <String, List<EventoR>>{};
    final ds = m['dias'];
    if (ds is Map) {
      for (final e in ds.entries) {
        if (e.value is List) d['${e.key}'] = [for (final x in e.value as List) if (x is Map) EventoR.deMapa(x)];
      }
    }
    dias = d;
    ultimos = [
      for (final x in (m['ultimos'] as List? ?? const []))
        if (x is Map)
          UltimoR(
            app: '${x['app'] ?? 'serie'}',
            titulo: '${x['titulo'] ?? ''}',
            detalle: '${x['detalle'] ?? ''}',
            cuando: DateTime.fromMillisecondsSinceEpoch((x['cuando'] as num?)?.toInt() ?? 0),
            ir: '${x['ir'] ?? ''}',
          )
    ];
    aCobrar = (m['aCobrar'] as num?)?.toInt() ?? 0;
    sinRespuesta = [for (final x in (m['sinRespuesta'] as List? ?? const [])) if (x is Map) Map<String, dynamic>.from(x)];
    gastos = m['gastos'] is Map ? Map<String, dynamic>.from(m['gastos'] as Map) : const {};
  }

  List<EventoR> delDia(DateTime d) => dias[isoDe(d)] ?? const [];

  /// ¿Ya terminó? (solo lo de hoy con hora)
  static bool yaPaso(EventoR e, DateTime dia, DateTime ahora) {
    if (e.esFeriado || e.tipo == 'c' || e.tipo == 'a') return false;
    final hoy = DateTime(ahora.year, ahora.month, ahora.day);
    if (dia.isBefore(hoy)) return true;
    if (dia.isAfter(hoy)) return false;
    final m = e.minutos(true);
    return m != null && m + (e.fin.isEmpty ? 60 : 0) <= ahora.hour * 60 + ahora.minute;
  }

  /// «Hoy y lo próximo»: desde ahora, [dias] días (lo de hoy que ya pasó, no).
  List<(DateTime, EventoR)> proximos(DateTime ahora, {int dias = 21, int max = 12}) {
    final hoy = DateTime(ahora.year, ahora.month, ahora.day);
    final out = <(DateTime, EventoR)>[];
    for (var i = 0; i <= dias && out.length < max; i++) {
      final d = DateTime(hoy.year, hoy.month, hoy.day + i);
      for (final e in delDia(d)) {
        if (e.tipo == 'e') continue;
        if (i == 0 && yaPaso(e, d, ahora)) continue;
        out.add((d, e));
      }
    }
    return out.take(max).toList();
  }

  /// El próximo evento con hora de hoy (o el primero de mañana), para debajo del reloj.
  (DateTime, EventoR)? proximoEvento(DateTime ahora) {
    for (final (d, e) in proximos(ahora, dias: 1, max: 20)) {
      if (!e.esFeriado && e.tipo != 'c' && !e.todoElDia) return (d, e);
    }
    return null;
  }

  /// Los avisos de «Para vos» (sin publicidad: solo cosas de tus apps).
  List<AvisoR> paraVos(DateTime ahora) {
    final hoy = DateTime(ahora.year, ahora.month, ahora.day);
    final out = <AvisoR>[];
    // ── Trabajos de mañana (o de hoy, si todavía no empezaron) ──
    final manana = DateTime(hoy.year, hoy.month, hoy.day + 1);
    final trabajos = delDia(manana).where((e) => e.tipo == 't').toList();
    if (trabajos.isNotEmpty) {
      String uno(EventoR e) => e.hora.isEmpty ? e.titulo : '${e.titulo} (${e.hora})';
      final lista = trabajos.length == 1 ? uno(trabajos.first) : '${trabajos.take(trabajos.length - 1).take(3).map(uno).join(', ')} y ${uno(trabajos.last)}';
      out.add(AvisoR(
        app: 'trabajo',
        cuando: 'Trabajo · mañana',
        titulo: trabajos.length == 1 ? 'Mañana tenés un trabajo' : 'Mañana tenés ${trabajos.length} trabajos',
        texto: '$lista. Revisá los materiales esta noche.',
        boton: 'Ver en el Calendario',
        accion: (s) => abrirEnSerie(s, 'dia:${isoDe(manana)}'),
        clave: 'manana',
      ));
    }
    // ── Presupuestos enviados sin respuesta ──
    for (final p in sinRespuesta.take(2)) {
      final env = DateTime.fromMillisecondsSinceEpoch((p['enviado'] as num?)?.toInt() ?? 0);
      final dias = hoy.difference(DateTime(env.year, env.month, env.day)).inDays;
      final t = '${p['titulo'] ?? ''}'.trim(), c = '${p['cliente'] ?? ''}'.trim();
      out.add(AvisoR(
        app: 'presupuestos',
        cuando: 'Presupuestos · hace $dias días',
        titulo: t.isEmpty ? 'Un presupuesto sigue sin respuesta' : '«$t» sigue sin respuesta',
        texto: 'Lo enviaste el ${env.day}/${env.month}${c.isEmpty ? '' : ' a $c'}. ¿Querés mandarle un recordatorio?',
        boton: 'Hacer seguimiento',
        accion: (s) => abrirEnSerie(s, 'presupuesto:${p['id']}'),
        clave: 'p:${p['id']}',
      ));
    }
    // ── Cumpleaños de la semana ──
    for (var i = 0; i < 7; i++) {
      final d = DateTime(hoy.year, hoy.month, hoy.day + i);
      for (final e in delDia(d).where((e) => e.tipo == 'c')) {
        final cuando = cuandoEs(d, ahora);
        out.add(AvisoR(
          app: 'calendario',
          cuando: 'Calendario · $cuando',
          titulo: 'Cumpleaños de ${e.titulo.replaceAll(RegExp(r'\s*\(cumple \d+\)$'), '')}',
          texto: '${e.cumple > 0 ? 'Cumple ${e.cumple} ' : 'Es '}${i == 0 ? 'hoy' : '$cuando ${d.day}'}.${e.aviso ? '' : ' Todavía no tiene recordatorio.'}',
          boton: e.aviso ? 'Ver' : 'Recordarme',
          accion: (s) => abrirEnSerie(s, 'dia:${isoDe(d)}'),
          clave: 'c:${isoDe(d)}:${e.titulo}',
        ));
      }
    }
    // ── Jornadas sin cobrar ──
    if (aCobrar > 0) {
      out.add(AvisoR(
        app: 'trabajo',
        cuando: 'Trabajo · a cobrar',
        titulo: aCobrar == 1 ? 'Tenés una jornada sin cobrar' : 'Tenés $aCobrar jornadas sin cobrar',
        texto: 'Están marcadas «a cobrar» en tu Registro de Trabajo.',
        boton: 'Ver en Trabajo',
        accion: (s) => abrirEnSerie(s, 'trabajo'),
        clave: 'cobrar',
      ));
    }
    // ── Gastos: este mes contra el anterior, hasta el mismo día ──
    final este = gastos['${hoy.year}-${dosDigitos(hoy.month)}'];
    final antes = DateTime(hoy.year, hoy.month - 1, 1);
    final anterior = gastos['${antes.year}-${dosDigitos(antes.month)}'];
    double hasta(Object? m) {
      if (m is! Map || m['porDia'] is! Map) return 0;
      var s = 0.0;
      for (final e in (m['porDia'] as Map).entries) {
        if ((int.tryParse('${e.key}') ?? 99) <= hoy.day) s += (e.value as num).toDouble();
      }
      return s;
    }

    final a = hasta(este), b = hasta(anterior);
    if (a > 0 && b > 0) {
      final pct = ((a - b) / b * 100).round();
      final mesAnt = meses[antes.month - 1];
      String? mayor;
      if (este is Map && este['porCat'] is Map) {
        final cats = (este['porCat'] as Map).entries.toList()..sort((x, y) => (y.value as num).compareTo(x.value as num));
        if (cats.isNotEmpty) mayor = '${cats.first.key}';
      }
      out.add(AvisoR(
        app: 'gastos',
        cuando: 'Gastos · ${meses[hoy.month - 1]}',
        titulo: pct == 0 ? 'Vas gastando lo mismo que en $mesAnt' : 'Gastaste ${pct.abs()} % ${pct < 0 ? 'menos' : 'más'} que en $mesAnt',
        texto: 'Contando hasta el día ${hoy.day} de cada mes.${mayor == null ? '' : ' Donde más gastaste este mes: «${_capital(mayor)}».'}',
        boton: 'Ver resumen',
        accion: (s) => abrirEnSerie(s, 'gastos'),
        clave: 'gastos',
      ));
    }
    return out;
  }

  static String _capital(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1).toLowerCase();

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}

/// Lo que está sonando ahora (Música JB o cualquier reproductor).
class AhoraSuena extends ChangeNotifier {
  AhoraSuena(this.sistema);
  final Sistema sistema;
  StreamSubscription<String>? _sub;

  bool permiso = false;
  String? titulo, artista, album, app, paquete;
  bool sonando = false;
  Uint8List? arte;
  int duracion = 0;
  int _posicion = 0;
  DateTime _cuando = DateTime.now();
  double _velocidad = 1;

  bool get hay => (titulo ?? '').isNotEmpty;

  /// La posición estimada ahora (para la barrita), en milisegundos.
  int get posicion => sonando ? (_posicion + DateTime.now().difference(_cuando).inMilliseconds * _velocidad).round().clamp(0, duracion > 0 ? duracion : 1 << 31) : _posicion;

  void iniciar(Stream<String> eventos) {
    _sub = eventos.listen((e) {
      if (e == 'musica') unawaited(actualizar());
    });
    unawaited(actualizar());
  }

  Future<void> actualizar() async {
    final m = await sistema.musica();
    permiso = m['permiso'] == true;
    titulo = m['titulo'] as String?;
    artista = m['artista'] as String?;
    album = m['album'] as String?;
    app = m['app'] as String?;
    paquete = m['paquete'] as String?;
    sonando = m['sonando'] == true;
    arte = m['arte'] as Uint8List?;
    duracion = (m['duracion'] as num?)?.toInt() ?? 0;
    final pos = (m['posicion'] as num?)?.toInt() ?? 0;
    final reloj = (m['reloj'] as num?)?.toInt(), act = (m['actualizado'] as num?)?.toInt();
    _velocidad = (m['velocidad'] as num?)?.toDouble() ?? 1;
    // (posición informada + lo que corrió desde que el reproductor la informó)
    _posicion = sonando && reloj != null && act != null && act > 0 ? pos + ((reloj - act) * _velocidad).round() : pos;
    _cuando = DateTime.now();
    notifyListeners();
  }

  Future<void> accion(String a) async {
    await sistema.musicaAccion(a);
    await Future<void>.delayed(const Duration(milliseconds: 250));
    await actualizar();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
