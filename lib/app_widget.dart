import 'package:flutter/material.dart';
import 'package:mitech/pages/login/login_with_email.dart';
import 'package:mitech/pages/navigation_bar.dart';
import 'package:mitech/splash.dart';
import 'package:mitech/theme.dart';
import 'package:mitech/widget_tree.dart';

class AppWidget extends StatelessWidget {
  const AppWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'M.I. Tech',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      initialRoute: '/',
      routes: {
        '/': (context) => const Splash(),
        '/widgetTree': (context) => const WidgetTree(),
        '/loginEmail': (context) => const LoginEmailPage(),
        '/barraNavegacao': (context) => const BarraNavegacao(),
      },
    );
  }
}
