import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mitech/app_widget.dart';

import 'helpers.dart';

void main() {
  for (final scale in [1.0, 2.0]) {
    testWidgets('percorre as telas em um celular pequeno, letra ${scale}x',
        (tester) async {
      tester.view
        ..physicalSize = const Size(360, 640)
        ..devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);

      final platform = FakePlatform()..install();
      await withHttp((r) async => http.Response(rss(r.url.host), 200), () async {
        await tester.pumpWidget(const AppWidget());
        expect(find.byType(NavigationBar), findsNothing);
        await settle(tester);
        await settle(tester);
        expect(find.textContaining('Como usar o celular'), findsWidgets);

        await tester.ensureVisible(find.text('Salvar').first);
        await settle(tester);
        await tester.tap(find.text('Salvar').first);
        await settle(tester);
        expect(platform.rows.length, 1);

        // O aviso cobre o pé da tela por 6 segundos
        await tester.pump(const Duration(seconds: 7));
        await settle(tester);

        await tester.tap(find.text('Salvos'));
        await settle(tester);
        expect(find.text('Notícias salvas'), findsOneWidget);
        expect(find.text('Remover'), findsOneWidget);

        await tester.tap(find.text('Ajuda'));
        await settle(tester);
        await tester.scrollUntilVisible(
          find.text('Sobre o aplicativo'),
          300,
          scrollable: find.byType(Scrollable).last,
        );
        await settle(tester);
        expect(find.text('Sobre o aplicativo'), findsOneWidget);

        // Falha se algum texto não couber na tela
        expect(tester.takeException(), isNull);
      });
    });
  }
}
