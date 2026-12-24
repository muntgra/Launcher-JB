// Pruebas de la lógica: valores de fábrica, versiones, dock, búsqueda y textos.
import 'package:flutter_test/flutter_test.dart';
import 'package:launcher_jb/datos/ajustes.dart';
import 'package:launcher_jb/datos/apps.dart';
import 'package:launcher_jb/datos/jb.dart';
import 'package:launcher_jb/estilo/paletas.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'ayuda.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('de fábrica: inicio libre, dock de cinco, búsqueda apagada, Circuito automático', () async {
    final a = await Ajustes.cargar();
    expect(a.inicioApps, isEmpty);
    expect(a.dockApps, ['whatsapp', 'musica', 'playstore', 'navegador', 'mercadopago']);
    expect(a.busqueda, isFalse);
    expect(a.dock, isTrue);
    expect(a.reloj, 'digital');
    expect(a.hora24, isTrue);
    expect(a.panel && a.calendario && a.clima, isTrue);
    expect(a.estilo, 'circuito');
    expect(a.tema, 'auto');
    expect(a.ciudad.nombre, 'CABA');
  });

  test('poner y sacar apps del inicio', () async {
    final a = await Ajustes.cargar();
    a.alternarEnInicio('x/y');
    expect(a.estaEnInicio('x/y'), isTrue);
    a.alternarEnInicio('x/y');
    expect(a.inicioApps, isEmpty);
  });

  test('número de versión de GitHub', () {
    expect(numeroDeVersion('v1.0.33'), 33);
    expect(numeroDeVersion('v1.0.7 '), 7);
    expect(numeroDeVersion('sin número'), isNull);
  });

  test('versiones nuevas y apps que faltan', () async {
    final a = await Ajustes.cargar();
    final e = EstadoJb(SistemaFalso(), a, cliente: internetFalso());
    await e.revisarInstaladas();
    await e.revisarVersiones(forzar: true);
    expect(e.hayNueva(serieJb), isTrue); // 30 instalada, 33 en GitHub
    expect(e.hayNueva(musicaJb), isFalse); // 12 y 12
    expect(e.faltan.map((p) => p.id), containsAll(['nube', 'resenas']));
    expect(e.faltan.any((p) => p.id == 'launcher'), isFalse);
    a.avisarVersiones = false;
    expect(e.hayNueva(serieJb), isFalse);
    e.dispose();
  });

  test('dock: claves de fábrica y lugares libres', () async {
    final l = Lanzador(SistemaFalso());
    await l.recargar();
    expect(l.resolverDock('whatsapp')?.nombre, 'WhatsApp');
    expect(l.resolverDock('musica')?.nombre, 'Música JB');
    expect(l.resolverDock('navegador')?.nombre, 'Chrome');
    expect(l.resolverDock(''), isNull);
    expect(l.resolverDock('com.no.esta/Main'), isNull);
    l.dispose();
  });

  test('buscar ignora tildes y mayúsculas', () async {
    final l = Lanzador(SistemaFalso());
    await l.recargar();
    expect(l.buscar('musica').map((a) => a.nombre), ['Música JB']);
    expect(l.buscar('CAMARA').single.nombre, 'Cámara');
    // Orden alfabético sin importar las tildes.
    final nombres = l.apps.map((a) => sinTildes(a.nombre)).toList();
    expect(nombres, [...nombres]..sort());
    l.dispose();
  });

  test('las secciones de Serie JB se reconocen como apps JB', () async {
    final l = Lanzador(SistemaFalso());
    await l.recargar();
    final trabajo = l.apps.firstWhere((a) => a.nombre == 'Trabajo');
    expect(l.jbDe(trabajo)?.id, 'trabajo');
    expect(l.jbDe(l.apps.firstWhere((a) => a.nombre == 'Cámara')), isNull);
    l.dispose();
  });

  test('hora en 24 y 12 horas, días y meses en castellano', () {
    final d = horaFija();
    expect(textoHora(d, true), ('9', '40', ''));
    expect(textoHora(DateTime(2026, 1, 1, 21, 5), false), ('9', '05', 'p. m.'));
    expect(textoHora(DateTime(2026, 1, 1, 0, 5), false), ('12', '05', 'a. m.'));
    expect(diaDe(d), 'miércoles');
    expect(fechaLarga(d), '23 de diciembre');
  });

  test('tema automático: claro de 7 a 19 h', () {
    expect(esOscuro('auto', DateTime(2026, 1, 1, 6, 59)), isTrue);
    expect(esOscuro('auto', DateTime(2026, 1, 1, 7)), isFalse);
    expect(esOscuro('auto', DateTime(2026, 1, 1, 19)), isTrue);
    expect(esOscuro('claro', DateTime(2026, 1, 1, 23)), isFalse);
  });

  test('las runas escriben las palabras acordadas', () {
    expect(runasDia, 'ᛞᚨᚷᚨᛉ᛫ᛊᛟᚹᛁᛚᛟ');
    expect(runasNoche, 'ᚾᚨᚺᛏᛊ᛫ᛗᛖᚾᛟ');
    expect(futhark.runes.length, 24);
  });

  test('los enlaces de descarga apuntan a la última versión de cada repo', () {
    expect(serieJb.descarga, 'https://github.com/muntgra/Serie-JB-trabajo-/releases/latest/download/Serie-JB-Celular.apk');
    expect(launcherJb.descarga, endsWith('/Launcher-JB/releases/latest/download/Launcher-JB-Celular.apk'));
  });
}
