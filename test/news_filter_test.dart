import 'package:flutter_test/flutter_test.dart';
import 'package:mitech/controllers/news_filter.dart';
import 'package:mitech/models/news_item.dart';

// Títulos publicados pelos sites em 2026
const expected = {
  Topic.golpes: [
    'Guia dos Golpes do Pix 2026: os truques mais usados e como não cair',
    'Golpes digitais: como proteger o público 60+ nesta Black Friday?',
    'Celular roubado: o que fazer para proteger apps e recuperar dados',
    'Instagram hackeado: o que fazer para recuperar a conta invadida',
    'É #FAKE mensagem de WhatsApp cobrando taxa de embarque da Gol; trata-se de golpe',
    'Oferta do Robô do Pix que promete multiplicar depósitos e dinheiro é golpe',
  ],
  Topic.boatos: [
    'É #FAKE vídeo de bebê rindo após beijar estátua humana; cena foi fabricada com inteligência artificial',
    'É falso que o código *#0080#*1011# desbloqueie o padrão de celulares',
    'Não é verdade que Mercado Livre tenha tido vazamento massivo de dados de usuários',
    'É #FAKE que INSS vai bloquear pagamentos de benefícios a quem não cadastrar biometria até novembro de 2026',
  ],
  Topic.dicas: [
    'Celular caiu na água: saiba o que fazer para salvar o aparelho',
    'Como bloquear chamadas desconhecidas e indesejadas no celular (iPhone ou Android)',
    'É preciso guardar comprovantes do Pix? Saiba quando descartar',
    'Conheça o \'segredo\' que ajuda o seu celular a durar muito mais',
  ],
  null: [
    'Lasers chegam à escala atômica',
    'Exoluas com atmosferas e planetas que piscam impressionam astrônomos',
    'Caso Nvidia: Singapura acusa 5 pessoas e 7 empresas por transferência ilegal de chips',
    'Como conseguir robux de graça? Saiba ganhar créditos para gastar no jogo',
    'Como salvar a Nicole em GTA 6? Veja o que fazer no Capítulo 3',
    'Como criar uma conversa fake de WhatsApp pelo celular ou PC',
    'Melhor celular até R\$ 1.000 para presentear no Natal',
    'É #FAKE foto de Javier Milei rindo de Lula durante Mercosul; imagem foi feita com IA',
    'Hackers da Coreia do Norte usaram ChatGPT e Gemini em golpes com criptomoedas',
    'Ransomware com IA acelera ataques, mas ainda depende de ação humana',
  ],
};

void main() {
  expected.forEach((topic, titles) {
    for (final title in titles) {
      test('${topic?.name ?? 'fora do app'}: $title', () {
        expect(NewsFilter.topicOf(title), topic);
      });
    }
  });
}
