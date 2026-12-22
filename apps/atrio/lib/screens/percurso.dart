import 'package:flutter/material.dart';

import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';

/// Percurso: passa por cada estação, o usuário tenta lembrar o item,
/// revela e marca "Errei" ou "Acertei". O resultado é salvo no aparelho.
class PercursoScreen extends StatefulWidget {
  const PercursoScreen({super.key, required this.palace});

  final Palace palace;

  @override
  State<PercursoScreen> createState() => _PercursoScreenState();
}

class _PercursoScreenState extends State<PercursoScreen> {
  late final List<Station> _stations = widget.palace.playable;
  final Map<String, bool> _results = {};
  int _idx = 0;
  bool _revealed = false;

  bool get _done => _idx >= _stations.length;

  void _answer(bool hit) {
    _results[_stations[_idx].id] = hit;
    if (_idx + 1 >= _stations.length) {
      AtrioScope.read(context).recordReview(widget.palace, _results);
      setState(() {
        _idx++;
        _revealed = false;
      });
    } else {
      setState(() {
        _idx++;
        _revealed = false;
      });
    }
  }

  void _restart() => setState(() {
        _idx = 0;
        _revealed = false;
        _results.clear();
      });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: _done ? _buildDone(context) : _buildStation(context),
      ),
    );
  }

  Widget _buildStation(BuildContext context) {
    final s = _stations[_idx];
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const RoundBackButton(icon: Icons.close),
              const SizedBox(width: 14),
              Expanded(
                child: Row(
                  children: [
                    for (var i = 0; i < _stations.length; i++)
                      Expanded(
                        child: Container(
                          height: 4,
                          margin: const EdgeInsets.symmetric(horizontal: 2),
                          decoration: BoxDecoration(
                            color: i <= _idx ? AC.ink : AC.line,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Text('${_idx + 1} de ${_stations.length}',
                  style: const TextStyle(fontSize: 13, color: AC.muted)),
            ],
          ),
          const SizedBox(height: 28),
          Text(widget.palace.name,
              style: const TextStyle(fontSize: 13, color: AC.muted)),
          const SizedBox(height: 14),
          AccentTag('Estação ${_idx + 1}'),
          const SizedBox(height: 10),
          Text(s.name, style: heading(40)),
          if (s.image.isNotEmpty) ...[
            const SizedBox(height: 22),
            PlainCard(
              radius: 24,
              padding: const EdgeInsets.all(18),
              child: SizedBox(
                width: double.infinity,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Sua imagem mental',
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AC.muted)),
                    const SizedBox(height: 6),
                    Text(s.image,
                        style: const TextStyle(fontSize: 18, height: 1.4)),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
          if (!_revealed)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AC.ink, width: 1.5),
              ),
              child: Column(
                children: [
                  const Text('O que você guardou aqui?',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 14),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(160, 48),
                      backgroundColor: AC.accent,
                      foregroundColor: AC.ink,
                    ),
                    onPressed: () => setState(() => _revealed = true),
                    child: const Text('Revelar'),
                  ),
                ],
              ),
            )
          else
            AccentCard(
              child: SizedBox(
                width: double.infinity,
                child: Column(
                  children: [
                    const Text('Você guardou',
                        style: TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    Text(s.item,
                        textAlign: TextAlign.center, style: heading(40)),
                  ],
                ),
              ),
            ),
          const Spacer(),
          if (_revealed)
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _answer(false),
                    child: const Text('Errei'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () => _answer(true),
                    child: const Text('Acertei'),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildDone(BuildContext context) {
    final hits = _results.values.where((v) => v).length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Column(
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 120,
                  height: 120,
                  decoration: const BoxDecoration(
                      color: AC.accent, shape: BoxShape.circle),
                  child: const Icon(Icons.check_rounded, size: 64, color: AC.ink),
                ),
                const SizedBox(height: 28),
                const TwoWeightTitle('Percurso', 'concluído', size: 34),
                const SizedBox(height: 12),
                Text('Você lembrou $hits de ${_stations.length} estações.',
                    style: const TextStyle(fontSize: 18, color: AC.muted)),
              ],
            ),
          ),
          OutlinedButton(
              onPressed: _restart, child: const Text('Refazer percurso')),
          const SizedBox(height: 10),
          FilledButton(
            onPressed: () => Navigator.of(context).maybePop(),
            child: const Text('Concluir'),
          ),
        ],
      ),
    );
  }
}
