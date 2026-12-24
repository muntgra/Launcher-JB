// CAPTURAS: cada pantalla en cada estilo y tema, para mirarlas antes de publicar.
// Se generan con `flutter test --update-goldens test/capturas_test.dart` (lo hace GitHub Actions y
// las sube a la rama «capturas-pruebas»). Datos inventados.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ayuda.dart';
import 'montar.dart';

Future<void> foto(WidgetTester t, String nombre) => expectLater(find.byType(MaterialApp), matchesGoldenFile('capturas/$nombre.png'));

void main() {
  for (final estilo in ['circuito', 'arcano', 'runico']) {
    for (final tema in ['oscuro', 'claro']) {
      for (final pagina in ['inicio', 'panel', 'calendario']) {
        testWidgets('$estilo $tema $pagina', (t) async {
          await montar(t, ajustes: {'estilo': estilo, 'tema': tema}, pagina: pagina);
          await foto(t, '${estilo}_${tema}_$pagina');
        });
      }
      testWidgets('$estilo $tema agujas', (t) async {
        await montar(t, ajustes: {'estilo': estilo, 'tema': tema, 'reloj': 'agujas'});
        await foto(t, '${estilo}_${tema}_agujas');
      });
    }
  }

  // La franja de abajo con todo prendido y la navegación de tres botones (HyperOS con otro launcher).
  for (final estilo in ['circuito', 'arcano', 'runico']) {
    testWidgets('$estilo franja completa con tres botones', (t) async {
      await montar(t,
          botones: true,
          ajustes: {
            'estilo': estilo,
            'tema': 'oscuro',
            'busqueda': true,
            'hora24': false,
            'inicio.apps': ['com.android.camera/com.android.camera.Camera', 'com.boccanera.seriejb/com.boccanera.seriejb.Trabajo', 'com.ejemplo.notas/com.ejemplo.notas.Main', 'com.android.gallery/com.android.gallery.Main', 'com.android.dialer/com.android.dialer.Main'],
          });
      await foto(t, '${estilo}_franja_tres_botones');
    });
  }

  testWidgets('arcano dos círculos', (t) async {
    await montar(t, ajustes: {'estilo': 'arcano', 'tema': 'oscuro', 'var.arcano': 'dos'});
    await foto(t, 'arcano_oscuro_dos_circulos');
  });

  testWidgets('runico futhark', (t) async {
    await montar(t, ajustes: {'estilo': 'runico', 'tema': 'claro', 'var.runico': 'futhark'});
    await foto(t, 'runico_claro_futhark');
  });

  for (final estilo in ['circuito', 'arcano', 'runico']) {
    testWidgets('$estilo cajón', (t) async {
      await montar(t, ajustes: {'estilo': estilo, 'tema': 'oscuro'});
      await t.flingFrom(const Offset(206, 620), const Offset(0, -400), 1500);
      await t.pumpAndSettle();
      await asentar(t);
      await foto(t, '${estilo}_cajon');
    });

    testWidgets('$estilo ajustes', (t) async {
      await montar(t, ajustes: {'estilo': estilo, 'tema': 'claro'});
      await t.longPressAt(const Offset(206, 620));
      await t.pumpAndSettle();
      await asentar(t);
      await foto(t, '${estilo}_ajustes');
    });
  }

  testWidgets('ventana de app no instalada', (t) async {
    await montar(t, ajustes: {'estilo': 'arcano', 'tema': 'oscuro'}, pagina: 'panel');
    await t.tap(find.bySemanticsLabel('Música Nube, no instalada'));
    await t.pumpAndSettle();
    await asentar(t);
    await foto(t, 'arcano_no_instalada');
  });

  testWidgets('sin Serie JB', (t) async {
    await montar(t, ajustes: {'estilo': 'circuito', 'tema': 'claro'}, pagina: 'panel', sistema: SistemaFalso(conSerie: false));
    await foto(t, 'circuito_claro_panel_sin_serie');
  });

  for (final estilo in ['circuito', 'arcano', 'runico']) {
    testWidgets('$estilo panel para vos', (t) async {
      await montar(t, ajustes: {'estilo': estilo, 'tema': 'oscuro', 'panel.pestana': 'paravos'}, pagina: 'panel');
      await foto(t, '${estilo}_oscuro_paravos');
    });
  }

  testWidgets('todavía no es la pantalla de inicio', (t) async {
    await montar(t, ajustes: {'estilo': 'circuito', 'tema': 'oscuro', 'inicio.pedido': true}, sistema: SistemaFalso(esElInicio: false));
    await foto(t, 'circuito_no_es_inicio');
  });

  testWidgets('sin permiso de música y sin Serie JB en el calendario', (t) async {
    await montar(t, ajustes: {'estilo': 'runico', 'tema': 'claro'}, pagina: 'calendario', sistema: SistemaFalso(conSerie: false, conPermisoMusica: false));
    await foto(t, 'runico_claro_calendario_sin_serie');
  });

  testWidgets('cartelito de ayuda de los Ajustes', (t) async {
    await montar(t, ajustes: {'estilo': 'runico', 'tema': 'oscuro', 'ayuda.vista': false});
    await foto(t, 'runico_ayuda_ajustes');
  });

  testWidgets('panel en una pantalla de 412 (la de las maquetas), con gestos', (t) async {
    await montar(t, ajustes: {'estilo': 'circuito', 'tema': 'oscuro'}, pagina: 'panel', ancho: true, botones: false);
    await foto(t, 'circuito_oscuro_panel_412');
  });
}
