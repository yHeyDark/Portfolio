import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'avisos.dart';
import 'dados.dart';
import 'telas.dart';
import 'visual.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(CarimboApp(Caderneta(await SharedPreferences.getInstance())));
}

class CarimboApp extends StatefulWidget {
  const CarimboApp(this.caderneta, {super.key});
  final Caderneta caderneta;
  @override
  State<CarimboApp> createState() => _CarimboAppState();
}

class _CarimboAppState extends State<CarimboApp> with WidgetsBindingObserver {
  final _nav = GlobalKey<NavigatorState>();
  late final Avisos _avisos = Avisos(widget.caderneta, _tocou);
  Timer? _relogio;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.caderneta.aoMudar = _avisos.refazer;
    _relogio = Timer.periodic(
        const Duration(seconds: 30), (_) => widget.caderneta.tique());
    WidgetsBinding.instance.addPostFrameCallback((_) => _avisos.iniciar());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s == AppLifecycleState.resumed) {
      widget.caderneta.tique();
      _avisos.refazer();
    }
  }

  void _tocou(String carga, String? acao) {
    final partes = carga.split('|');
    if (partes.length != 2) return;
    final cad = widget.caderneta;
    final l = cad.lembretes.where((e) => e.id == partes[0]).firstOrNull;
    final dia = DateTime.tryParse(partes[1]);
    if (l == null || dia == null) return;
    if (acao == 'carimbar') cad.carimbar(l, dia);
    if (acao == 'adiar' && cad.registro(l, dia) == null) {
      cad.adiar(l, dia, 15);
      return;
    }
    // Mostra o alerta, ou o carimbo que acabou de ser feito.
    _nav.currentState?.push(MaterialPageRoute<void>(
        fullscreenDialog: true, builder: (_) => Alerta(l, dia)));
  }

  @override
  void dispose() {
    _relogio?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Dados(
        caderneta: widget.caderneta,
        child: Builder(builder: (context) {
          final cad = Dados.de(context);
          return MaterialApp(
            title: 'Carimbo',
            debugShowCheckedModeBanner: false,
            navigatorKey: _nav,
            theme: tema(),
            locale: const Locale('pt', 'BR'),
            supportedLocales: const [Locale('pt', 'BR')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            builder: (c, filho) {
              final mq = MediaQuery.of(c);
              final fator =
                  (mq.textScaler.scale(16) / 16 * cad.escalaTexto).clamp(1, 2);
              return MediaQuery(
                data: mq.copyWith(
                    alwaysUse24HourFormat: true,
                    textScaler: TextScaler.linear(fator.toDouble())),
                child: filho!,
              );
            },
            home: cad.nome.isEmpty ? const BoasVindas() : Inicio(_avisos),
          );
        }),
      );
}

class Inicio extends StatefulWidget {
  const Inicio(this.avisos, {super.key});
  final Avisos avisos;
  @override
  State<Inicio> createState() => _InicioState();
}

class _InicioState extends State<Inicio> {
  int _aba = 0;

  @override
  void initState() {
    super.initState();
    // Pede a permissão depois das boas-vindas, quando já faz sentido.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!await widget.avisos.permitido()) await widget.avisos.pedirPermissao();
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: switch (_aba) {
          0 => const Hoje(),
          1 => const TelaCaderneta(),
          2 => const Familia(),
          _ => Ajustes(avisos: widget.avisos),
        },
        bottomNavigationBar: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.2,
          child: NavigationBar(
            selectedIndex: _aba,
            onDestinationSelected: (i) {
              ScaffoldMessenger.of(context).clearSnackBars();
              setState(() => _aba = i);
            },
            destinations: const [
              NavigationDestination(
                  icon: Icon(Icons.event_available_outlined), label: 'Hoje'),
              NavigationDestination(
                  icon: Icon(Icons.menu_book_outlined), label: 'Caderneta'),
              NavigationDestination(
                  icon: Icon(Icons.group_outlined), label: 'Família'),
              NavigationDestination(
                  icon: Icon(Icons.settings_outlined), label: 'Ajustes'),
            ],
          ),
        ),
      );
}
