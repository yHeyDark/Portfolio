import 'package:flutter/material.dart';

import '../store.dart';
import '../theme.dart';
import '../widgets.dart';
import 'percurso.dart';

/// Escolha de qual palácio percorrer agora.
class RevisarScreen extends StatelessWidget {
  const RevisarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AtrioScope.of(context);
    final ready = store.palaces.where((p) => p.playable.isNotEmpty).toList();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
        children: [
          const TwoWeightTitle('Hora de', 'revisar'),
          const SizedBox(height: 6),
          const Text('Percorra um palácio e tente lembrar o que guardou.',
              style: TextStyle(fontSize: 15, color: AC.muted)),
          const SizedBox(height: 20),
          if (ready.isEmpty)
            const PlainCard(
              child: Text(
                'Quando um palácio tiver pelo menos uma estação com item guardado, ele aparece aqui.',
                style: TextStyle(fontSize: 15, height: 1.4),
              ),
            )
          else
            for (final p in ready)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: PlainCard(
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => PercursoScreen(palace: p))),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(p.name,
                                style: const TextStyle(
                                    fontSize: 17, fontWeight: FontWeight.w600)),
                            const SizedBox(height: 2),
                            Text('${p.playable.length} para lembrar',
                                style: const TextStyle(
                                    fontSize: 14, color: AC.muted)),
                          ],
                        ),
                      ),
                      Container(
                        width: 40,
                        height: 40,
                        decoration: const BoxDecoration(
                            color: AC.accent, shape: BoxShape.circle),
                        child: const Icon(Icons.play_arrow_rounded,
                            color: AC.ink),
                      ),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }
}
