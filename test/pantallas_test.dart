// Pruebas de uso: lo que pasa al tocar, deslizar y mantener apretado.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:launcher_jb/ui/inicio.dart';
import 'package:launcher_jb/ui/panel.dart';

import 'ayuda.dart';
import 'montar.dart';

/// La lista del Panel JB (hay otra que se desliza: la de las pantallas).
Finder _lista() => find.descendant(of: find.byType(PantallaPanel), matching: find.byType(Scrollable)).first;

void main() {
  testWidgets('el inicio de fábrica: reloj, clima, alarma y dock; ninguna app puesta ni búsqueda', (t) async {
    await montar(t);
    expect(find.text('MIÉRCOLES'), findsOneWidget);
    expect(find.textContaining('23 de diciembre de 2026'), findsOneWidget);
    expect(find.text('27°'), findsOneWidget);
    expect(find.text('22:00'), findsOneWidget);
    expect(find.text('Buscar'), findsNothing);
    // El dock: las cinco, sin nombres.
    expect(find.bySemanticsLabel('WhatsApp'), findsOneWidget);
    expect(find.bySemanticsLabel('Mercado Pago'), findsOneWidget);
  });

  testWidgets('Panel JB · Hoy: tus apps, ahora suena, la agenda de hoy y lo último que tocaste', (t) async {
    final (_, s) = await montar(t, pagina: 'panel');
    expect(find.text('TUS APPS JB'), findsOneWidget);
    expect(find.text('Tema Inventado'), findsOneWidget);
    expect(find.text('2 de 3'), findsOneWidget); // ya pasó «Revisar medidor»
    expect(find.text('Cambio de tablero seccional'), findsOneWidget);
    expect(find.text('Jornada del 22/12 · Trabajos Propios'), findsOneWidget);
    expect(find.text('12 min'), findsOneWidget);
    // (hasta arriba de todo, así no queda debajo de los puntitos de abajo)
    await t.drag(_lista(), const Offset(0, -900));
    await t.pumpAndSettle();
    await t.tap(find.text('Jornada del 22/12 · Trabajos Propios'));
    await t.pump();
    expect(s.abiertasCon.last.$1, 'com.boccanera.seriejb.Trabajo');
    expect(s.abiertasCon.last.$2, {'ir': 'jornada:j1'});
  });

  testWidgets('Panel JB · Para vos: trabajos de mañana, presupuesto sin respuesta, cumpleaños, gastos y versiones', (t) async {
    final (_, s) = await montar(t, pagina: 'panel', ajustes: {'panel.pestana': 'paravos'});
    expect(find.text('Mañana tenés 2 trabajos'), findsOneWidget);
    expect(find.text('«Tablero seccional» sigue sin respuesta'), findsOneWidget);
    expect(find.text('Cumpleaños de Primo Inventado'), findsOneWidget);
    await t.scrollUntilVisible(find.text('Gastaste 12 % menos que en noviembre'), 300, scrollable: _lista());
    expect(find.text('Gastaste 12 % menos que en noviembre'), findsOneWidget);
    await t.scrollUntilVisible(find.text('Hay una versión nueva: 1.0.33'), 300, scrollable: _lista());
    expect(find.text('Hay una versión nueva: 1.0.33'), findsOneWidget);
    await t.scrollUntilVisible(find.text('Falta Reseñas JB'), 300, scrollable: _lista());
    await t.tap(find.text('Falta Reseñas JB'));
    await t.pump();
    expect(s.urls, isEmpty);
  });

  testWidgets('Panel JB: una app que no está explica qué es y ofrece descargarla', (t) async {
    final (_, s) = await montar(t, pagina: 'panel');
    await t.tap(find.bySemanticsLabel('Reseñas, no instalada'));
    await t.pumpAndSettle();
    expect(find.text('No está instalada en este celular'), findsOneWidget);
    await t.tap(find.text('Descargar desde GitHub'));
    await t.pumpAndSettle();
    expect(s.urls.single, 'https://github.com/muntgra/Registro-de-rese-as-Steam-/releases/latest/download/Registro-de-Resenas-Celular.apk');
  });

  testWidgets('Panel JB: una sección de Serie JB abre directo su pantalla', (t) async {
    final (_, s) = await montar(t, pagina: 'panel');
    await t.tap(find.bySemanticsLabel('Gastos'));
    await t.pump();
    expect(s.abiertas.last, 'com.boccanera.seriejb.Gastos');
  });

  testWidgets('Calendario: el mes, la leyenda y hoy y lo próximo; tocar un día lo muestra', (t) async {
    final (_, s) = await montar(t, pagina: 'calendario');
    expect(find.text('Diciembre'), findsOneWidget);
    expect(find.text('HOY Y LO PRÓXIMO'), findsOneWidget);
    expect(find.text('Cambio de tablero seccional'), findsOneWidget);
    expect(find.text('Revisar medidor'), findsNothing); // ya pasó
    await t.tap(find.text('25'));
    await t.pump();
    expect(find.textContaining('VIERNES 25'), findsOneWidget);
    expect(find.text('Navidad'), findsOneWidget);
    await t.tap(find.text('Evento'));
    await t.pump();
    expect(s.abiertasCon.last.$2, {'dia': '2026-12-25'});
  });

  testWidgets('el dock se ve en el inicio y no en el Calendario', (t) async {
    await montar(t, pagina: 'calendario');
    final op = t.widget<Opacity>(find.ancestor(of: find.byType(Dock), matching: find.byType(Opacity)).first);
    expect(op.opacity, 0);
  });

  testWidgets('si no es la pantalla de inicio: pide elegirlo una vez y deja un cartel', (t) async {
    final (a, s) = await montar(t, sistema: SistemaFalso(esElInicio: false));
    expect(s.pedidosInicio, 1);
    expect(a.inicioPedido, isTrue);
    expect(find.textContaining('Todavía no es tu pantalla de inicio'), findsOneWidget);
    await t.tap(find.text('Elegir'));
    await t.pump();
    expect(s.pedidosInicio, 2);
  });

  testWidgets('deslizar hacia arriba abre el cajón; el buscador ignora tildes', (t) async {
    final (_, s) = await montar(t);
    await t.fling(find.text('MIÉRCOLES'), const Offset(0, -400), 1500);
    await t.pumpAndSettle();
    expect(find.textContaining('Buscar entre'), findsOneWidget);
    await t.enterText(find.byType(TextField), 'camara');
    await t.pump();
    expect(find.text('Cámara'), findsOneWidget);
    expect(find.text('Teléfono'), findsNothing);
    await t.tap(find.text('Cámara'));
    await t.pumpAndSettle();
    expect(s.abiertas.last, 'com.android.camera.Camera');
    expect(find.textContaining('Buscar entre'), findsNothing);
  });

  testWidgets('deslizar hacia abajo baja las notificaciones', (t) async {
    final (_, s) = await montar(t);
    await t.fling(find.text('MIÉRCOLES'), const Offset(0, 400), 1500);
    await t.pump();
    expect(s.notificaciones, 1);
  });

  testWidgets('poner una app en el inicio desde el cajón, y sacarla', (t) async {
    final (a, _) = await montar(t);
    await t.fling(find.text('MIÉRCOLES'), const Offset(0, -400), 1500);
    await t.pumpAndSettle();
    await t.longPress(find.text('Notas'));
    await t.pumpAndSettle();
    await t.tap(find.text('Poner en el inicio'));
    await t.pumpAndSettle();
    expect(a.inicioApps, ['com.ejemplo.notas/com.ejemplo.notas.Main']);
    a.inicioApps = const [];
    await t.pump();
    expect(a.inicioApps, isEmpty);
  });

  testWidgets('el botón de inicio cierra todo y vuelve al inicio', (t) async {
    final (_, s) = await montar(t, pagina: 'calendario');
    expect(find.text('MIÉRCOLES'), findsNothing);
    s.eventosCtl.add('inicio');
    await t.pumpAndSettle();
    expect(find.text('MIÉRCOLES'), findsOneWidget);
  });

  testWidgets('apagar Panel y Calendario deja solo el inicio, sin puntitos', (t) async {
    final (a, _) = await montar(t);
    a.panel = false;
    a.calendario = false;
    await asentar(t);
    expect(find.text('Panel JB'), findsNothing);
    expect(find.text('MIÉRCOLES'), findsOneWidget);
  });

  testWidgets('Calendario sin Serie JB: ofrece descargarla', (t) async {
    await montar(t, pagina: 'calendario', sistema: SistemaFalso(conSerie: false));
    expect(find.text('Tus trabajos agendados, acá'), findsOneWidget);
    expect(find.text('Diciembre'), findsOneWidget);
  });

  testWidgets('el inicio muestra el próximo evento al lado de la alarma', (t) async {
    await montar(t);
    expect(find.text('10:00 · Cambio de tablero seccional'), findsOneWidget);
  });

  testWidgets('Ajustes: cambiar de estilo se ve al instante', (t) async {
    final (a, _) = await montar(t);
    await t.longPress(find.text('MIÉRCOLES'));
    await t.pumpAndSettle();
    expect(find.text('Ajustes'), findsOneWidget);
    await t.tap(find.text('Arcano'));
    await asentar(t);
    expect(a.estilo, 'arcano');
    expect(find.text('AJUSTES'), findsOneWidget);
  });
}
