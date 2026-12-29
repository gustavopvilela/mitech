# M.I. Tech

Aplicativo de apoio à informação digital para idosos. É o projeto de trabalho de conclusão de curso de Gustavo Henrique Pereira Vilela no curso técnico em Informática do Instituto Federal de Educação, Ciência e Tecnologia de Minas Gerais, Campus Formiga, com orientação da Prof.ª Ma. Denise Ferreira Garcia Rezende.

A proposta é dar dicas e orientar idosos, alfabetizados e já com alguma noção sobre tecnologia, sobre formas eficientes e práticas de usar a tecnologia que está na palma de suas mãos. M.I. Tech quer dizer "Melhor Idade Tecnológica". O símbolo é um corvo, ave associada à sapiência e conhecida por aprender rápido, com base na lógica.

<p>
  <img src="docs/imagens/noticias.png" width="24%" alt="Tela de notícias, com a dica do dia no alto">
  <img src="docs/imagens/golpes.png" width="24%" alt="Notícias sobre golpes">
  <img src="docs/imagens/salvos.png" width="24%" alt="Notícias salvas">
  <img src="docs/imagens/ajuda.png" width="24%" alt="Tela de ajuda">
</p>

## O que o aplicativo faz

- Mostra notícias em três assuntos: golpes, boatos e dicas de uso do celular e da internet.
- Traz uma dica de segurança no alto da tela, tirada da [Cartilha de Segurança para Internet](https://cartilha.cert.br/), do CERT.br.
- Guarda notícias no aparelho para ler depois.
- Compartilha notícias por outros aplicativos, como o WhatsApp.
- Explica o próprio uso na aba Ajuda.

As telas usam letras grandes, contraste alto e poucos menus. A fonte é a Atkinson Hyperlegible, criada pelo Braille Institute para pessoas com baixa visão.

## De onde vêm as notícias

As notícias chegam por RSS destes sites: Fato ou Fake e Tecnologia (g1), Boatos.org, Tecnoblog, TechTudo, Canaltech e Olhar Digital.

Como eles também publicam sobre outros assuntos, o aplicativo lê o título de cada notícia e só mostra as que tratam de golpes, boatos ou dicas. As palavras usadas nessa escolha estão em [`lib/controllers/news_filter.dart`](lib/controllers/news_filter.dart), e a lista de sites, em [`lib/controllers/feed_controller.dart`](lib/controllers/feed_controller.dart).

## Como rodar

O projeto foi compilado com Flutter 3.50.4 e Java 21, e testado em um celular com Android 12. A versão mínima é o Android 7.

Com o celular conectado e a depuração USB ligada:

```bash
flutter pub get
flutter run --release
```

Para gerar o instalador (APK):

```bash
flutter build apk --release
```

Para rodar os testes:

```bash
flutter test
```

## Tecnologias

- Flutter e Dart
- RSS, para as notícias
- SQLite, para as notícias salvas
- Firebase

## Artigo

O trabalho está descrito em [Protótipo de aplicativo de apoio à informação digital para idosos (M.I. Tech)](Artigo%20-%20Gustavo%20Henrique%20Pereira%20Vilela.pdf). O artigo mostra a primeira versão do aplicativo, então as telas e parte das funções são diferentes das atuais.
