// Arma el launcher entero con el Android e Internet inventados.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:launcher_jb/datos/ajustes.dart';
import 'package:launcher_jb/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'ayuda.dart';

Future<(Ajustes, SistemaFalso)> montar(WidgetTester t,
    {Map<String, Object> ajustes = const {}, SistemaFalso? sistema, String? pagina, bool botones = true, bool ancho = false, DateTime Function()? reloj}) async {
  await cargarFuentes();
  pantallaCelular(t, botones: botones, ancho: ancho);
  // (el cartelito de ayuda de los Ajustes, cerrado, salvo que la prueba diga otra cosa)
  SharedPreferences.setMockInitialValues({'ayuda.vista': true, ...ajustes});
  final a = await Ajustes.cargar();
  final s = sistema ?? SistemaFalso();
  await t.pumpWidget(LauncherJb(ajustes: a, sistema: s, cliente: internetFalso(), reloj: reloj ?? horaFija, faseFija: .15, paginaInicial: pagina));
  await asentar(t);
  return (a, s);
}

/// Deja terminar lo que tarda (apps, versiones, clima, imágenes) sin esperar animaciones eternas.
Future<void> asentar(WidgetTester t) async {
  for (var i = 0; i < 4; i++) {
    await t.runAsync(() async {
      for (final e in find.byType(Image).evaluate()) {
        final w = e.widget as Image;
        await precacheImage(w.image, e);
      }
      await Future<void>.delayed(const Duration(milliseconds: 30));
    });
    await t.pump(const Duration(milliseconds: 400));
  }
}
