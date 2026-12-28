import 'package:flutter/material.dart';
import 'package:mitech/theme.dart';

class InfoPage extends StatelessWidget {
  const InfoPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ajuda')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: const [
          _Section(
            icon: Icons.newspaper,
            title: 'Ler as notícias',
            text: 'A primeira tela mostra notícias sobre golpes, boatos e o uso '
                'do celular. Toque em uma delas para ler inteira. Para ver as '
                'mais novas, puxe a lista para baixo.',
          ),
          _Section(
            icon: Icons.touch_app_outlined,
            title: 'Escolher o assunto',
            text: 'No alto da tela, toque em Golpes para saber das fraudes que '
                'estão circulando, em Boatos para conferir o que é mentira na '
                'internet, ou em Dicas para aprender a usar melhor o aparelho.',
          ),
          _Section(
            icon: Icons.bookmark_outline,
            title: 'Salvar para ler depois',
            text: 'Toque em Salvar, embaixo da notícia. Ela fica guardada na '
                'aba Salvos até você tocar em Remover. Se remover sem querer, '
                'toque em Desfazer, no aviso que aparece embaixo.',
          ),
          _Section(
            icon: Icons.share,
            title: 'Mandar para outra pessoa',
            text: 'Toque em Compartilhar e escolha por onde enviar, como o '
                'WhatsApp. Também dá para arrastar a notícia para a direita: os '
                'botões de salvar e compartilhar aparecem do lado.',
          ),
          Divider(),
          _Section(
            title: 'Sobre o aplicativo',
            text: 'M.I. Tech, versão 1.0.0. Feito como Trabalho de Conclusão de '
                'Curso do Curso Técnico em Informática do Instituto Federal de '
                'Minas Gerais, Campus Formiga, pelo aluno Gustavo Henrique '
                'Pereira Vilela.\n\n'
                'Contato: gustavohp.vilela@gmail.com',
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final IconData? icon;
  final String title;
  final String text;

  const _Section({this.icon, required this.title, required this.text});

  @override
  Widget build(BuildContext context) {
    final texts = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: 28, color: AppColors.darkGreen),
                const SizedBox(width: 10),
              ],
              Flexible(child: Text(title, style: texts.titleLarge)),
            ],
          ),
          const SizedBox(height: 6),
          Text(text, style: texts.bodyMedium),
        ],
      ),
    );
  }
}
