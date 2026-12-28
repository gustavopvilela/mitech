import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mitech/controllers/bookmarked_posts_controller.dart';
import 'package:mitech/pages/bookmarks/bookmarks.dart';
import 'package:mitech/theme.dart';

import 'helpers.dart';

void main() {
  late FakePlatform platform;
  setUp(() => platform = FakePlatform()..install());

  Future<void> open(WidgetTester tester) async {
    await tester.pumpWidget(MaterialApp(theme: buildTheme(), home: const Bookmarks()));
    await settle(tester);
  }

  Future<void> tapAction(WidgetTester tester, String label) async {
    await tester.tap(find.text(label).first);
    await settle(tester);
  }

  testWidgets('lista vazia mostra a mensagem, sem carregamento eterno',
      (tester) async {
    await open(tester);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.textContaining('ainda não salvou'), findsOneWidget);
  });

  testWidgets('compartilhar envia o link uma vez ',
      (tester) async {
    platform.rows = [
      [1, 'T1', 'S1', null, 'https://x/1'],
    ];
    await open(tester);
    await tapAction(tester, 'Compartilhar');
    expect(tester.takeException(), isNull);
    expect(platform.shares.length, 1);
    expect(platform.shares.single.arguments['text'], 'https://x/1');
  });

  testWidgets('arrastar para a direita abre as mesmas ações', (tester) async {
    platform.rows = [
      [1, 'T1', 'S1', null, 'https://x/1'],
    ];
    await open(tester);
    expect(find.text('Compartilhar'), findsOneWidget);
    await tester.drag(find.text('T1'), const Offset(500, 0));
    await settle(tester);
    expect(find.text('Compartilhar'), findsNWidgets(2));
    await tester.tap(
      find.descendant(
        of: find.byType(SlidableAction),
        matching: find.text('Compartilhar'),
      ),
    );
    await settle(tester);
    expect(platform.shares.length, 1);
    expect(find.text('Compartilhar'), findsOneWidget);
  });

  testWidgets('remover tira a notícia da tela e dá para desfazer', (tester) async {
    platform.rows = [
      [1, 'T1', 'S1', null, 'https://x/1'],
      [2, 'T2', 'S2', null, 'https://x/2'],
    ];
    await open(tester);
    await tapAction(tester, 'Remover');
    expect(find.text('Notícia removida.'), findsOneWidget);
    expect(find.text('T1'), findsNothing);
    expect(find.text('T2'), findsOneWidget);

    await tester.tap(find.text('Desfazer'));
    await settle(tester);
    expect(platform.rows, [
      [1, 'T1', 'S1', null, 'https://x/1'],
      [2, 'T2', 'S2', null, 'https://x/2'],
    ]);
    expect(find.text('T1'), findsOneWidget);
  });

  testWidgets('erro ao remover é avisado', (tester) async {
    platform
      ..failDelete = true
      ..rows = [
        [1, 'T1', 'S1', null, 'https://x/1'],
      ];
    await open(tester);
    await tapAction(tester, 'Remover');
    expect(tester.takeException(), isNull);
    expect(find.text('Notícia removida.'), findsNothing);
    expect(find.textContaining('Não foi possível remover'), findsOneWidget);
    expect(find.text('T1'), findsOneWidget);
  });

  testWidgets('lê notícias salvas por versões antigas do app', (tester) async {
    platform.rows = [
      [1, "[<'O 'novo' app'>]", "[<'S1'>]", "[<'null'>]", "[<'https://x/1'>]"],
    ];
    final saved = (await BookmarkedPostsController().getAllList()).single;
    expect(saved.title, "O 'novo' app");
    expect(saved.subtitle, 'S1');
    expect(saved.imageUrl, isNull);
    expect(saved.link, 'https://x/1');
  });
}
