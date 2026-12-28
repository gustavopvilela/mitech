import 'package:mitech/models/news_item.dart';

/// Escolhe, pelo título, as notícias que ajudam o idoso a usar a tecnologia
/// com segurança e senso crítico. Na dúvida, a notícia fica de fora.
///
/// Para ajustar o que aparece no app, basta mexer nas listas abaixo. As
/// palavras são comparadas sem acento e em minúsculas; `*` no fim vale para
/// qualquer terminação (`golp*` = golpe, golpes, golpista).
class NewsFilter {
  /// Assuntos que nunca aparecem, mesmo que o título combine com os outros.
  static final RegExp _blocked = _words([
    // jogos e entretenimento
    'gta', r'ps\d', 'playstation', 'xbox', 'nintendo', 'psn', 'steam', 'jogo*',
    'game*', 'free fire', 'robux', 'roblox', 'hogwarts', 'harry potter',
    'filme*', 'serie', 'series', 'dorama*', 'bbb', 'trend', 'futebol',
    // política e assuntos internacionais
    'lula', 'bolsonaro', 'janja', 'milei', 'trump', 'stf', 'eleic*', 'eleitor*',
    'urna*', 'votar', 'voto*', 'turno', 'ministr*', 'congresso', 'senado',
    'eua', 'china', 'chinesa', 'russia', 'russa', 'coreia', 'cuba', 'ucrania',
    'holanda', 'italia', 'canada', 'reino unido', 'uniao europeia', 'fbi',
    // empresas, mercado e assuntos técnicos
    'nvidia', 'openai', 'deepseek', 'anthropic', 'spacex', 'tesla', 'ceo', r'bi', 'bilh*',
    'empresa', 'empresas a', 'funcionari*', 'cripto*', 'ransomware', 'malware', 'backdoor',
    'dia zero', 'open source', 'agente* de ia', 'bluetooth 6', 'idroid', 'webcam', 'mcp', 'hbm', 'iso', 'pc gamer',
    'desenvolvedor*', 'codiguin', 'prompt',
    // propaganda e lista de compras
    'cupom', 'off', 'melhor', 'melhores', 'custo-beneficio', 'modelos',
    // ensina a enganar os outros
    'conversa fake',
    // o próprio site de checagem falando de si
    'enviar sugestoes', 'checagens',
  ]);

  static final RegExp _scam = _words([
    'golp*', 'fraud*', 'phishing', 'clonad*', 'clonagem', 'hackead*',
    'invadid*', 'roubad*', 'roubam', 'roubar', 'roubo', 'furto', 'furtad*',
    'vazamento*', 'vazaram', 'site* falso*', 'app* falso*',
    'proteger seus dados', 'se proteger',
  ]);

  static final RegExp _denial = _words(['nao e verdade', 'e falso que']);

  static final RegExp _hoax = _words([
    'fake', 'falsa*', 'falso*', 'boato*', 'nao e verdade', 'nao procede', 'ao contrario do que', 'deepfake*', 'voz clonada',
  ]);

  static final RegExp _digital = _words([
    'whatsapp', 'mensage*', 'sms', 'pix', 'celular*', 'aplicativo*', 'app',
    'apps', 'link', 'site*', 'internet', 'ia', 'inteligencia artificial',
    'deepfake*', 'voz clonada', r'gov\.br', 'inss', 'cpf*', 'golp*',
    'vazamento*',
  ]);

  static final RegExp _howTo = _words([
    '^como', 'veja como', 'saiba', 'o que fazer', 'o que e', 'o que significa',
    'para que serve', 'passo a passo', 'cuidados', 'e preciso', 'pode deixar',
    'faz mal', 'entenda', 'dicas', 'segredo', 'sinais', 'descobrir', 'o que muda',
  ]);

  static final RegExp _everyday = _words([
    'whatsapp', 'celular*', 'smartphone*', 'iphone', 'android', 'instagram',
    'facebook', 'youtube', 'google', 'gmail', 'e-mail*', 'play store',
    'aplicativo*', 'app', 'apps', 'internet', 'wi-fi', 'bluetooth', 'pix',
    'senha*', 'bateria', 'carregador', 'armazenamento', 'chamada*', 'chip',
    'qr code', 'tv', 'uber', r'gov\.br', 'inss', 'foto*', 'cache', 'cep',
    'conta meta', 'chatgpt',
  ]);

  /// Assunto da notícia, ou `null` se ela não combina com o app.
  static Topic? topicOf(String title) {
    final text = normalize(title);

    if (_blocked.hasMatch(text)) return null;
    if (_scam.hasMatch(text) && !_denial.hasMatch(text)) return Topic.golpes;
    if (_hoax.hasMatch(text)) {
      return _digital.hasMatch(text) ? Topic.boatos : null;
    }
    if (_howTo.hasMatch(text) && _everyday.hasMatch(text)) return Topic.dicas;
    return null;
  }

  /// Minúsculas e sem acento, para comparar textos.
  static String normalize(String text) {
    const from = 'áàâãäéèêëíìîïóòôõöúùûüç';
    const to = 'aaaaaeeeeiiiiooooouuuuc';

    return text.toLowerCase().split('').map((letter) {
      final i = from.indexOf(letter);
      return i < 0 ? letter : to[i];
    }).join();
  }

  static RegExp _words(List<String> words) {
    final options = words.map((w) => w.replaceAll('*', r'\w*')).join('|');
    return RegExp('(?<!\\w)(?:$options)(?!\\w)');
  }
}
