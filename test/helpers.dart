import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sqflite/sqflite.dart';

const tecnoblog = 'tecnoblog.net';
const boatos = 'www.boatos.org';

/// Feed com uma dica do site `name` e uma notícia fora do tema do app.
String rss(String name) => '<rss version="2.0"><channel><title>$name</title>'
    '<item><title>${tip(name)}</title><link>https://x/$name-1</link></item>'
    '<item><title>Lasers em escala menor</title></item>'
    '</channel></rss>';

String tip(String name) => 'Como usar o celular $name';

/// Banco de dados e compartilhamento falsos, no lugar dos plugins nativos.
class FakePlatform {
  List<List<Object?>> rows = [];
  bool failInsert = false;
  bool failDelete = false;
  final List<MethodCall> sql = [];
  final List<MethodCall> shares = [];

  int _insert(MethodCall call) {
    final sql = call.arguments['sql'] as String;
    final names = RegExp(r'\((.*?)\)').allMatches(sql).toList();
    final columns = names[0][1]!.split(', ');
    final values = names[1][1]!.split(', ');
    final args = List.of(call.arguments['arguments'] as List? ?? const []);
    final row = {
      for (var i = 0; i < columns.length; i++)
        columns[i]: values[i] == 'NULL' ? null : args.removeAt(0),
    };
    final id = row['id'] as int? ??
        rows.fold<int>(0, (max, r) => (r[0] as int) > max ? r[0] as int : max) +
            1;
    rows = [
      ...rows,
      [id, row['title'], row['subtitle'], row['imageUrl'], row['link']],
    ]..sort((a, b) => (a[0] as int).compareTo(b[0] as int));
    return id;
  }

  void install() {
    databaseFactory = databaseFactorySqflitePlugin;

    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

    messenger.setMockMethodCallHandler(
      const MethodChannel('com.tekartik.sqflite'),
      (call) async {
        sql.add(call);
        switch (call.method) {
          case 'getDatabasesPath':
            return 'db';
          case 'openDatabase':
            return {'id': 1};
          case 'insert':
            if (failInsert) throw PlatformException(code: 'sqlite_error');
            return _insert(call);
          case 'update':
            if (failDelete) throw PlatformException(code: 'sqlite_error');
            rows = rows.where((r) => r[0] != call.arguments['arguments'][0]).toList();
            return 1;
          case 'query':
            if (call.arguments['sql'].toString().contains('user_version')) {
              return {
                'columns': ['user_version'],
                'rows': [
                  [1],
                ],
              };
            }
            return {
              'columns': ['id', 'title', 'subtitle', 'imageUrl', 'link'],
              'rows': rows,
            };
        }
        return null;
      },
    );
    messenger.setMockMethodCallHandler(
      const MethodChannel('dev.fluttercommunity.plus/share'),
      (call) async {
        shares.add(call);
        return 'ok';
      },
    );
  }
}

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 20; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> withHttp(
  Future<http.Response> Function(http.Request) handler,
  Future<void> Function() body,
) {
  return http.runWithClient(body, () => MockClient(handler));
}
