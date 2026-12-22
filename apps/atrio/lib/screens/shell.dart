import 'package:flutter/material.dart';

import 'palacios.dart';
import 'progresso.dart';
import 'revisar.dart';

/// Estrutura com a navegação inferior: Palácios · Revisar · Progresso.
class Shell extends StatefulWidget {
  const Shell({super.key});

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _tab,
        children: const [
          PalaciosScreen(),
          RevisarScreen(),
          ProgressoScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Palácios'),
          NavigationDestination(
              icon: Icon(Icons.schedule),
              selectedIcon: Icon(Icons.schedule),
              label: 'Revisar'),
          NavigationDestination(
              icon: Icon(Icons.bar_chart_outlined),
              selectedIcon: Icon(Icons.bar_chart),
              label: 'Progresso'),
        ],
      ),
    );
  }
}
