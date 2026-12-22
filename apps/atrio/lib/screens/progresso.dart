import 'package:flutter/material.dart';

import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';

class ProgressoScreen extends StatelessWidget {
  const ProgressoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AtrioScope.of(context);
    final streak = store.streak;
    final week = store.weekRate;
    final now = DateTime.now();
    final days = List.generate(7, (i) => now.subtract(Duration(days: 6 - i)));
    const letters = ['S', 'T', 'Q', 'Q', 'S', 'S', 'D'];

    // Itens com mais erros, em todos os palácios.
    final hard = <({Station s, Palace p})>[];
    for (final p in store.palaces) {
      for (final s in p.stations) {
        if (s.misses > 0) hard.add((s: s, p: p));
      }
    }
    hard.sort((a, b) => b.s.misses.compareTo(a.s.misses));

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
        children: [
          const TwoWeightTitle('Seu', 'progresso'),
          const SizedBox(height: 16),
          AccentCard(
            child: SizedBox(
              width: double.infinity,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Sequência',
                      style:
                          TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text.rich(
                    TextSpan(children: [
                      TextSpan(text: '$streak '),
                      TextSpan(
                          text: streak == 1 ? 'dia' : 'dias',
                          style: heading(28, weight: FontWeight.w300)),
                    ]),
                    style: heading(52),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    streak == 0
                        ? 'Conclua um percurso hoje para começar.'
                        : 'Meta de hoje: 1 percurso',
                    style: const TextStyle(fontSize: 14),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          PlainCard(
            radius: 28,
            padding: const EdgeInsets.all(22),
            child: SizedBox(
              width: double.infinity,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Itens lembrados, últimos 7 dias',
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AC.muted)),
                  const SizedBox(height: 4),
                  Text(week == null ? '—' : '${(week * 100).round()}%',
                      style: heading(40)),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 96,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        for (final d in days)
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              child: _Bar(rate: store.rateOn(d)),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      for (final d in days)
                        Expanded(
                          child: Text(letters[d.weekday - 1],
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  fontSize: 12, color: AC.muted)),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          PlainCard(
            radius: 28,
            padding: const EdgeInsets.fromLTRB(22, 20, 22, 12),
            child: SizedBox(
              width: double.infinity,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Mais difíceis de lembrar',
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AC.muted)),
                  const SizedBox(height: 8),
                  if (hard.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Text('Nenhum erro registrado ainda.',
                          style: TextStyle(fontSize: 15)),
                    )
                  else
                    for (final h in hard.take(3))
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(h.s.item,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600)),
                            ),
                            Flexible(
                              child: Text('${h.s.name} · ${h.p.name}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      fontSize: 13, color: AC.muted)),
                            ),
                          ],
                        ),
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

class _Bar extends StatelessWidget {
  const _Bar({required this.rate});

  final double? rate;

  @override
  Widget build(BuildContext context) {
    // Dia sem revisão: barra mínima, só contorno.
    if (rate == null) {
      return Align(
        alignment: Alignment.bottomCenter,
        child: Container(
          height: 6,
          decoration: BoxDecoration(
            color: AC.line,
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      );
    }
    return Align(
      alignment: Alignment.bottomCenter,
      child: FractionallySizedBox(
        heightFactor: rate!.clamp(0.06, 1.0),
        child: Container(
          decoration: BoxDecoration(
            color: AC.ink,
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
    );
  }
}
