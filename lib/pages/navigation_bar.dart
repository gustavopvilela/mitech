import 'package:flutter/material.dart';
import 'package:mitech/pages/bookmarks/bookmarks.dart';
import 'package:mitech/pages/feed/feed.dart';
import 'package:mitech/pages/info/info_page.dart';
import 'package:mitech/theme.dart';

class BarraNavegacao extends StatefulWidget {
  const BarraNavegacao({super.key});

  @override
  State<BarraNavegacao> createState() => _BarraNavegacaoState();
}

class _BarraNavegacaoState extends State<BarraNavegacao> {
  static const List<Widget> pages = [
    Feed(),
    Bookmarks(),
    InfoPage(),
  ];

  int _currentIndex = 0;

  // Cada tela é criada na primeira visita e depois mantida, para não baixar
  // tudo de novo nem perder o ponto da leitura ao trocar de aba
  final Set<int> _visited = {0};

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          for (var i = 0; i < pages.length; i++)
            _visited.contains(i) ? pages[i] : const SizedBox.shrink(),
        ],
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.line)),
        ),
        child: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: (int newIndex) {
            setState(() {
              _currentIndex = newIndex;
              _visited.add(newIndex);
            });
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.newspaper),
              label: 'Notícias',
            ),
            NavigationDestination(
              icon: Icon(Icons.bookmark_outline),
              label: 'Salvos',
            ),
            NavigationDestination(
              icon: Icon(Icons.info_outline),
              label: 'Ajuda',
            ),
          ],
        ),
      ),
    );
  }
}
