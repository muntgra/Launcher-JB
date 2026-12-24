// ═══════════════════════════════════════════════════════════════════════════════════════════
//  CLIMA (Open-Meteo: gratis, sin cuenta ni clave, y sin pedir la ubicación del celular)
// ═══════════════════════════════════════════════════════════════════════════════════════════
//  De fábrica, el clima es el de CABA. La ciudad se cambia en Ajustes buscándola por nombre
//  (buscador de ciudades de Open-Meteo). Se actualiza al abrir y cada 30 minutos; lo último que
//  llegó queda guardado para mostrarlo aunque no haya Internet.
// ═══════════════════════════════════════════════════════════════════════════════════════════
import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'ajustes.dart';

class DatoClima {
  const DatoClima({required this.temp, required this.max, required this.min, required this.codigo, required this.esDia, required this.cuando});
  final double temp, max, min;

  /// Código WMO del estado del cielo (0 despejado … 95 tormenta).
  final int codigo;
  final bool esDia;
  final DateTime cuando;

  Map<String, Object> aMapa() => {'temp': temp, 'max': max, 'min': min, 'codigo': codigo, 'dia': esDia, 'cuando': cuando.millisecondsSinceEpoch};
  static DatoClima? deMapa(Object? m) {
    if (m is! Map) return null;
    try {
      return DatoClima(
          temp: (m['temp'] as num).toDouble(),
          max: (m['max'] as num).toDouble(),
          min: (m['min'] as num).toDouble(),
          codigo: (m['codigo'] as num).toInt(),
          esDia: m['dia'] == true,
          cuando: DateTime.fromMillisecondsSinceEpoch((m['cuando'] as num).toInt()));
    } catch (_) {
      return null;
    }
  }

  String get descripcion => descripcionClima(codigo);
}

/// Texto del código WMO, en castellano.
String descripcionClima(int c) => switch (c) {
      0 => 'Despejado',
      1 => 'Mayormente despejado',
      2 => 'Parcialmente nublado',
      3 => 'Nublado',
      45 || 48 => 'Neblina',
      51 || 53 || 55 || 56 || 57 => 'Llovizna',
      61 || 63 || 66 => 'Lluvia',
      65 || 67 => 'Lluvia fuerte',
      71 || 73 || 75 || 77 => 'Nieve',
      80 || 81 => 'Chaparrones',
      82 => 'Chaparrones fuertes',
      85 || 86 => 'Nevadas',
      95 || 96 || 99 => 'Tormenta',
      _ => 'Clima',
    };

class Clima extends ChangeNotifier {
  Clima(this.ajustes, {http.Client? cliente}) : _cliente = cliente {
    try {
      dato = DatoClima.deMapa(jsonDecode(ajustes.climaGuardado ?? ''));
    } catch (_) {}
  }
  final Ajustes ajustes;
  final http.Client? _cliente;
  DatoClima? dato;
  Timer? _timer;
  String _ciudadPedida = '';

  void iniciar() {
    unawaited(actualizar());
    _timer = Timer.periodic(const Duration(minutes: 30), (_) => actualizar());
    ajustes.addListener(_siCambiaCiudad);
  }

  void _siCambiaCiudad() {
    final c = ajustes.ciudad;
    if (ajustes.clima && '${c.lat},${c.lon}' != _ciudadPedida) unawaited(actualizar());
  }

  Future<void> actualizar() async {
    if (!ajustes.clima) return;
    final c = ajustes.ciudad;
    _ciudadPedida = '${c.lat},${c.lon}';
    final cli = _cliente ?? http.Client();
    try {
      final u = Uri.https('api.open-meteo.com', '/v1/forecast', {
        'latitude': '${c.lat}',
        'longitude': '${c.lon}',
        'current': 'temperature_2m,weather_code,is_day',
        'daily': 'temperature_2m_max,temperature_2m_min',
        'timezone': 'auto',
        'forecast_days': '1',
      });
      final r = await cli.get(u).timeout(const Duration(seconds: 12));
      if (r.statusCode != 200) return;
      final j = jsonDecode(r.body) as Map;
      final cur = j['current'] as Map, d = j['daily'] as Map;
      dato = DatoClima(
          temp: (cur['temperature_2m'] as num).toDouble(),
          codigo: (cur['weather_code'] as num).toInt(),
          esDia: cur['is_day'] == 1,
          max: ((d['temperature_2m_max'] as List).first as num).toDouble(),
          min: ((d['temperature_2m_min'] as List).first as num).toDouble(),
          cuando: DateTime.now());
      ajustes.climaGuardado = jsonEncode(dato!.aMapa());
      notifyListeners();
    } catch (_) {
      // Sin Internet: queda lo último que llegó.
    } finally {
      if (_cliente == null) cli.close();
    }
  }

  /// Buscar ciudades por nombre (para Ajustes). Devuelve nombre visible y coordenadas.
  Future<List<({String nombre, String detalle, double lat, double lon})>> buscarCiudad(String texto) async {
    if (texto.trim().length < 2) return const [];
    final cli = _cliente ?? http.Client();
    try {
      final r = await cli
          .get(Uri.https('geocoding-api.open-meteo.com', '/v1/search', {'name': texto.trim(), 'count': '8', 'language': 'es', 'format': 'json'}))
          .timeout(const Duration(seconds: 12));
      if (r.statusCode != 200) return const [];
      final l = ((jsonDecode(r.body) as Map)['results'] as List?) ?? const [];
      return [
        for (final m in l.whereType<Map>())
          (
            nombre: '${m['name']}',
            detalle: [m['admin1'], m['country']].where((e) => e != null && '$e'.isNotEmpty).join(', '),
            lat: (m['latitude'] as num).toDouble(),
            lon: (m['longitude'] as num).toDouble(),
          )
      ];
    } catch (_) {
      return const [];
    } finally {
      if (_cliente == null) cli.close();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    ajustes.removeListener(_siCambiaCiudad);
    super.dispose();
  }
}
