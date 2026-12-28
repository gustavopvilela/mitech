import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mitech/controllers/feed_controller.dart';
import 'package:mitech/models/news_item.dart';
import 'package:mitech/pages/feed/feed.dart';
import 'package:mitech/theme.dart';
import 'package:mitech/widgets/story.dart';

import 'helpers.dart';

void main() {
  late FakePlatform platform;
  setUp(() => platform = FakePlatform()..install());

  Future<http.Response> ok(http.Request r) async =>
      http.Response(rss(r.url.host), 200);

  testWidgets('sem internet, avisa e deixa tentar de novo', (tester) async {
    var offline = true;
    await withHttp(
      (r) async => offline ? throw http.ClientException('offline') : ok(r),
      () async {
        await tester.pumpWidget(MaterialApp(theme: buildTheme(), home: const Feed()));
        await settle(tester);
        expect(tester.takeException(), isNull);
        expect(find.textContaining('Não foi possível carregar'), findsOneWidget);

        offline = false;
        await tester.tap(find.text('Tentar novamente'));
        await settle(tester);
        expect(find.text(tip(tecnoblog)), findsOneWidget);
      },
    );
  });

  testWidgets('cada notícia aparece uma vez, mesmo após atualizar',
      (tester) async {
    var requests = 0;
    await withHttp(
      (r) {
        requests++;
        return ok(r);
      },
      () async {
        await tester.pumpWidget(MaterialApp(theme: buildTheme(), home: const Feed()));
        await settle(tester);
        expect(requests, FeedController.feeds.length + 1);
        expect(find.text(tip(tecnoblog)), findsOneWidget);
        expect(find.text(tip(boatos)), findsOneWidget);

        tester
            .state<RefreshIndicatorState>(find.byType(RefreshIndicator))
            .show();
        await settle(tester);
        expect(requests, FeedController.feeds.length * 2 + 1);
        expect(find.text(tip(tecnoblog)), findsOneWidget);
      },
    );
  });

  testWidgets('se atualizar falhar, mantém as notícias na tela',
      (tester) async {
    var offline = false;
    await withHttp(
      (r) async => offline ? throw http.ClientException('offline') : ok(r),
      () async {
        await tester.pumpWidget(MaterialApp(theme: buildTheme(), home: const Feed()));
        await settle(tester);
        offline = true;
        tester
            .state<RefreshIndicatorState>(find.byType(RefreshIndicator))
            .show();
        await settle(tester);
        expect(find.text(tip(tecnoblog)), findsOneWidget);
        expect(find.textContaining('Não foi possível atualizar'), findsOneWidget);
      },
    );
  });

  for (final down in [tecnoblog, boatos]) {
    testWidgets('$down fora do ar não impede o outro site', (tester) async {
      await withHttp(
        (r) async => r.url.host == down ? http.Response('fora', 503) : ok(r),
        () async {
          await tester.pumpWidget(MaterialApp(theme: buildTheme(), home: const Feed()));
          await settle(tester);
          final other = down == tecnoblog ? boatos : tecnoblog;
          expect(find.text(tip(other)), findsOneWidget);
          expect(find.textContaining('Não foi possível'), findsNothing);
        },
      );
    });
  }

  testWidgets('sair da tela antes de carregar não dá erro', (tester) async {
    final response = Completer<http.Response>();
    await withHttp((r) => response.future, () async {
      await tester.pumpWidget(MaterialApp(theme: buildTheme(), home: const Feed()));
      await tester.pumpWidget(const MaterialApp(home: Text('outra')));
      response.complete(http.Response(rss('x'), 200));
      await settle(tester);
      expect(tester.takeException(), isNull);
    });
  });

  for (final fail in [false, true]) {
    testWidgets('salvar ${fail ? 'com erro avisa do erro' : 'grava os dados'}',
        (tester) async {
      platform.failInsert = fail;
      await withHttp(ok, () async {
        await tester.pumpWidget(MaterialApp(theme: buildTheme(), home: const Feed()));
        await settle(tester);
        await tester.tap(saveButtonOf(tip(tecnoblog)));
        await settle(tester);
      });

      expect(tester.takeException(), isNull);
      expect(
        find.textContaining('Notícia salva.'),
        fail ? findsNothing : findsOneWidget,
      );
      expect(
        find.text('Não foi possível salvar a notícia.'),
        fail ? findsOneWidget : findsNothing,
      );
      final insert = platform.sql.firstWhere((c) => c.method == 'insert');
      final args = insert.arguments['arguments'] as List;
      expect(args, contains(tip(tecnoblog)));
      expect(args, contains('https://x/$tecnoblog-1'));
      expect(args, isNot(contains('null')));
      expect(args.join(), isNot(contains('[<')));
    });
  }

  testWidgets('salvar de novo retira, sem repetir a notícia', (tester) async {
    await withHttp(ok, () async {
      await tester.pumpWidget(
          MaterialApp(theme: buildTheme(), home: const Feed()));
      await settle(tester);
      await tester.tap(saveButtonOf(tip(tecnoblog)));
      await settle(tester);
      expect(platform.rows.length, 1);
      expect(find.text('Salva'), findsOneWidget);

      // O aviso cobre o pé da tela por 6 segundos
      await tester.pump(const Duration(seconds: 7));
      await settle(tester);
      await tester.tap(find.text('Salva'));
      await settle(tester);
      expect(platform.rows, isEmpty);
      expect(find.text('Salva'), findsNothing);
    });
  });

  testWidgets('abas separam os assuntos e o resto não aparece', (tester) async {
    const xml = '<rss><channel>'
        '<item><title>Guia dos golpes do Pix</title></item>'
        '<item><title>Como programar uma mensagem no WhatsApp</title></item>'
        '<item><title>Sinapse artificial memoriza sinais</title></item>'
        '</channel></rss>';

    await withHttp(
      (r) async => http.Response(r.url.host == tecnoblog ? xml : '', 200),
      () async {
        await tester.pumpWidget(
            MaterialApp(theme: buildTheme(), home: const Feed()));
        await settle(tester);
        expect(find.textContaining('Pix'), findsOneWidget);
        expect(find.textContaining('WhatsApp'), findsOneWidget);
        expect(find.textContaining('Sinapse'), findsNothing);

        await tester.tap(find.text('Golpes'));
        await settle(tester);
        expect(find.textContaining('Pix'), findsOneWidget);
        expect(find.textContaining('WhatsApp'), findsNothing);

        await tester.tap(find.text('Boatos'));
        await settle(tester);
        expect(find.textContaining('Nenhuma notícia sobre'), findsOneWidget);
      },
    );
  });

  testWidgets('mostra a dica do dia no alto', (tester) async {
    await withHttp(
      (r) async => r.url == FeedController.tipUri
          ? http.Response.bytes(utf8.encode(tipXml), 200)
          : await ok(r),
      () async {
        await tester.pumpWidget(
            MaterialApp(theme: buildTheme(), home: const Feed()));
        await settle(tester);
        // Interromper o download no meio só termina fora do relógio de teste
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
        await settle(tester);
        expect(find.text('Dica de hoje'), findsOneWidget);
        expect(find.text('Não digite senhas em sites sem conexão segura.'),
            findsOneWidget);
      },
    );
  });

  test('lê imagem da enclosure ou da descrição', () {
    final news = FeedController.parseRss('''
<rss><channel>
<item><title><![CDATA[Como usar o WhatsApp A]]></title>
<enclosure url="https://x/a.jpg" type="image/jpeg"/></item>
<item><title>Como usar o WhatsApp B</title><description><![CDATA[<img alt="b" src="https://x/b.jpg?a=1&amp;b=2">]]></description></item>
<item><title>Como usar o WhatsApp C</title><enclosure url="https://x/c.mp3" type="audio/mpeg"/></item>
</channel></rss>''', 'Site');

    expect(news.map((n) => n.title.split(' ').last), ['A', 'B', 'C']);
    expect(news.map((n) => n.source).toSet(), {'Site'});
    expect(news.map((n) => n.topic).toSet(), {Topic.dicas});
    expect(news.map((n) => n.imageUrl), [
      'https://x/a.jpg',
      'https://x/b.jpg?a=1&b=2',
      null,
    ]);
  });

  test('ordena da mais nova para a mais antiga e descarta as velhas', () async {
    String day(int ago) {
      const months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
      ];
      final d = DateTime.now().toUtc().subtract(Duration(days: ago));
      return 'Mon, ${d.day} ${months[d.month - 1]} ${d.year} 12:00:00 +0000';
    }

    final items = [
      for (final ago in [40, 400, 3])
        '<item><title>Como usar o Pix $ago</title><link>https://x/$ago</link>'
            '<pubDate>${day(ago)}</pubDate></item>',
    ].join();

    await withHttp(
      (r) async => http.Response('<rss><channel>$items</channel></rss>', 200),
      () async {
        final news = await FeedController().loadNews();
        expect(news.map((n) => n.title),
            ['Como usar o Pix 3', 'Como usar o Pix 40']);
      },
    );
  });

  test('entende o fuso das datas e escreve por extenso', () {
    expect(
      FeedController.parseDate('Mon, 28 Dec 2026 23:30:00 -0300')!.toUtc(),
      DateTime.utc(2026, 12, 29, 2, 30),
    );
    expect(
      FeedController.parseDate('Fri, 01 May 2026 08:00:00 GMT')!.toUtc(),
      DateTime.utc(2026, 5, 1, 8),
    );
    expect(FeedController.parseDate('ontem'), isNull);

    final now = DateTime(2026, 12, 28, 1);
    expect(describeDate(DateTime(2026, 12, 28), now), 'hoje');
    expect(describeDate(DateTime(2026, 12, 27, 23), now), 'ontem');
    expect(describeDate(DateTime(2026, 12, 1), now), '1º de dezembro');
    expect(describeDate(DateTime(2025, 3, 9), now), '9 de março de 2025');
  });

  test('respeita a codificação declarada no XML', () async {
    final xml = '<?xml version="1.0" encoding="ISO-8859-1" ?>${rss('Ciência')}';
    for (final (encoded, source) in [
      (latin1.encode(xml), 'latin1'),
      (utf8.encode(rss('Ciência')), 'utf8'),
    ]) {
      await withHttp(
        (r) async => http.Response.bytes(encoded, 200,
            headers: {'content-type': 'application/xml'}),
        () async {
          final news = await FeedController().loadNews();
          expect(news.first.title, tip('Ciência'), reason: source);
        },
      );
    }
  });
}

const tipXml = '''
<rss><channel><item><title>Dica do dia</title><description>
<![CDATA[ <p>
  Não digite senhas em <i>sites</i> sem conexão segura.
</p> <p><a href="#">Saiba mais</a></p> ]]>
</description></item></channel></rss>''';

Finder saveButtonOf(String title) => find.descendant(
      of: find.ancestor(of: find.text(title), matching: find.byType(Story)),
      matching: find.text('Salvar'),
    );
