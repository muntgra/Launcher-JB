// ═══════════════════════════════════════════════════════════════════════════════════════════
//  LAS APPS INSTALADAS (cajón, dock e inicio)
// ═══════════════════════════════════════════════════════════════════════════════════════════
//  [Lanzador] guarda la lista que da Android (cualquier app con ícono) ordenada por nombre, y sus
//  íconos ya convertidos (se piden a medida que aparecen en pantalla). Se vuelve a pedir cuando
//  Android avisa que se instaló, actualizó o desinstaló algo: una app que se va desaparece del
//  cajón, del dock y del inicio sin romper nada (su lugar queda libre).
//  También sabe resolver las «claves especiales» del dock de fábrica (lib/datos/ajustes.dart).
// ═══════════════════════════════════════════════════════════════════════════════════════════
import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';

import 'jb.dart';
import 'sistema.dart';

/// Paquetes de las claves especiales del dock (si la app no está, el lugar queda libre).
const paquetesDock = {
  'whatsapp': ['com.whatsapp', 'com.whatsapp.w4b'],
  'musica': ['app.musica.reproductor'],
  'playstore': ['com.android.vending'],
  'mercadopago': ['com.mercadopago.wallet'],
};

/// Para buscar sin tildes ni mayúsculas («musica» encuentra «Música JB»).
String sinTildes(String s) {
  const de = 'áàäâãéèëêíìïîóòöôõúùüûñçÁÀÄÂÃÉÈËÊÍÌÏÎÓÒÖÔÕÚÙÜÛÑÇ';
  const a = 'aaaaaeeeeiiiiooooouuuuncAAAAAEEEEIIIIOOOOOUUUUNC';
  final b = StringBuffer();
  for (final ch in s.split('')) {
    final i = de.indexOf(ch);
    b.write(i >= 0 ? a[i] : ch);
  }
  return b.toString().toLowerCase();
}

class Lanzador extends ChangeNotifier {
  Lanzador(this.sistema);
  final Sistema sistema;

  List<AppInfo> apps = const [];
  AppInfo? navegador;
  bool cargado = false;
  final Map<String, Future<Uint8List?>> _iconos = {};
  StreamSubscription<String>? _sub;

  /// Lo que no es «apps» (el botón de inicio) se reenvía a quien lo escuche.
  final _otros = StreamController<String>.broadcast();
  Stream<String> get eventos => _otros.stream;

  /// Además se llama cuando cambian las apps (para revisar las versiones JB).
  VoidCallback? alCambiarApps;

  Future<void> iniciar() async {
    _sub = sistema.eventos.listen((e) async {
      if (e == 'apps') {
        await recargar();
        alCambiarApps?.call();
      } else {
        _otros.add(e);
      }
    });
    await recargar();
  }

  Future<void> recargar() async {
    final l = await sistema.apps();
    l.sort((a, b) => sinTildes(a.nombre).compareTo(sinTildes(b.nombre)));
    apps = l;
    navegador = await sistema.navegador();
    // Los íconos de apps actualizadas pueden cambiar: se vuelven a pedir.
    _iconos.clear();
    cargado = true;
    notifyListeners();
  }

  AppInfo? porClave(String clave) {
    for (final a in apps) {
      if (a.clave == clave) return a;
    }
    // Si la app cambió su pantalla principal (pasa al actualizar), se busca por paquete.
    final paq = clave.split('/').first;
    for (final a in apps) {
      if (a.paquete == paq) return a;
    }
    return null;
  }

  AppInfo? porPaquete(String paquete) {
    for (final a in apps) {
      if (a.paquete == paquete) return a;
    }
    return null;
  }

  /// Una posición del dock: clave especial de fábrica o «paquete/actividad». null = lugar libre.
  AppInfo? resolverDock(String clave) {
    if (clave.isEmpty) return null;
    if (clave == 'navegador') return navegador == null ? null : (porPaquete(navegador!.paquete) ?? navegador);
    final paqs = paquetesDock[clave];
    if (paqs != null) {
      for (final p in paqs) {
        final a = porPaquete(p);
        if (a != null) return a;
      }
      return null;
    }
    return porClave(clave);
  }

  /// ¿Es una app JB? (para mostrar su ícono propio con el tono del estilo).
  AppJb? jbDe(AppInfo a) {
    for (final j in appsJb) {
      if (j.paquete == a.paquete && (j.actividad == null || j.actividad == a.actividad)) return j;
    }
    return null;
  }

  Future<Uint8List?> icono(AppInfo a) => _iconos[a.clave] ??= sistema.icono(a.paquete, actividad: a.actividad);

  List<AppInfo> buscar(String texto) {
    final q = sinTildes(texto.trim());
    if (q.isEmpty) return apps;
    return [for (final a in apps) if (sinTildes(a.nombre).contains(q)) a];
  }

  @override
  void dispose() {
    _sub?.cancel();
    _otros.close();
    super.dispose();
  }
}

/// La hora que usa toda la app (en las pruebas, una hora fija). Avisa cada minuto.
class Ahora extends ChangeNotifier {
  Ahora({DateTime Function()? fuente}) : _fuente = fuente ?? DateTime.now {
    _programar();
  }
  final DateTime Function() _fuente;
  Timer? _t;

  DateTime get valor => _fuente();

  void _programar() {
    final n = _fuente();
    _t = Timer(Duration(seconds: 60 - n.second, milliseconds: -n.millisecond + 5), () {
      notifyListeners();
      _programar();
    });
  }

  /// Al volver al launcher (la hora pudo haber cambiado mientras no se veía).
  void refrescar() {
    _t?.cancel();
    notifyListeners();
    _programar();
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }
}

const diasSemana = ['lunes', 'martes', 'miércoles', 'jueves', 'viernes', 'sábado', 'domingo'];
const meses = ['enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio', 'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre'];

String diaDe(DateTime d) => diasSemana[d.weekday - 1];
String fechaLarga(DateTime d) => '${d.day} de ${meses[d.month - 1]}';

/// La hora en el formato elegido: (hora, minutos, «a. m.»/«p. m.» o '').
(String, String, String) textoHora(DateTime d, bool h24) {
  final m = d.minute.toString().padLeft(2, '0');
  if (h24) return ('${d.hour}', m, '');
  return ('${(d.hour + 11) % 12 + 1}', m, d.hour < 12 ? 'a. m.' : 'p. m.');
}
