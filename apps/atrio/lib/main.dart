import 'package:flutter/material.dart';

import 'screens/onboarding.dart';
import 'screens/shell.dart';
import 'store.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = await AtrioStore.load();
  runApp(AtrioApp(store: store));
}

class AtrioApp extends StatelessWidget {
  const AtrioApp({super.key, required this.store});

  final AtrioStore store;

  @override
  Widget build(BuildContext context) {
    return AtrioScope(
      store: store,
      child: MaterialApp(
        title: 'Átrio',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        // Sem nome salvo -> onboarding; com nome -> app.
        home: ListenableBuilder(
          listenable: store,
          builder: (context, _) =>
              store.hasUser ? const Shell() : const OnboardingScreen(),
        ),
      ),
    );
  }
}
