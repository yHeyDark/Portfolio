import 'package:flutter/material.dart';

import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';
import 'editor.dart';

class PalaciosScreen extends StatefulWidget {
  const PalaciosScreen({super.key});

  @override
  State<PalaciosScreen> createState() => _PalaciosScreenState();
}

class _PalaciosScreenState extends State<PalaciosScreen> {
  String _filter = 'Todos';

  void _open(Palace? p) => Navigator.of(context)
      .push(MaterialPageRoute(builder: (_) => EditorScreen(palace: p)));

  Future<void> _confirmDelete(Palace p) async {
    final store = AtrioScope.read(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir palácio?'),
        content: Text('"${p.name}" e suas estações serão apagados deste aparelho.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Excluir')),
        ],
      ),
    );
    if (ok == true) store.deletePalace(p);
  }

  @override
  Widget build(BuildContext context) {
    final store = AtrioScope.of(context);
    final list = store.palaces
        .where((p) => _filter == 'Todos' || p.category == _filter)
        .toList();

    return SafeArea(
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
              children: [
                Text('Olá, ${store.userName}',
                    style: const TextStyle(fontSize: 15, color: AC.muted)),
                const SizedBox(height: 4),
                const TwoWeightTitle('Seus', 'palácios'),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final c in ['Todos', ...palaceCategories])
                      PillChip(
                        label: c,
                        selected: _filter == c,
                        onTap: () => setState(() => _filter = c),
                      ),
                  ],
                ),
                const SizedBox(height: 18),
                if (store.palaces.isEmpty)
                  AccentCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Crie seu primeiro palácio', style: heading(24)),
                        const SizedBox(height: 8),
                        const Text(
                          'Escolha um lugar que você conhece bem (sua casa, o caminho do trabalho), '
                          'marque estações nele e guarde um item em cada uma.',
                          style: TextStyle(fontSize: 15, height: 1.4),
                        ),
                      ],
                    ),
                  )
                else if (list.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Text('Nenhum palácio nesta categoria.',
                        style: TextStyle(color: AC.muted)),
                  )
                else
                  for (final p in list)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _PalaceTile(
                        palace: p,
                        onTap: () => _open(p),
                        onDelete: () => _confirmDelete(p),
                      ),
                    ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: FilledButton.icon(
              onPressed: () => _open(null),
              icon: const Icon(Icons.add, color: AC.accent),
              label: const Text('Novo palácio'),
            ),
          ),
        ],
      ),
    );
  }
}

class _PalaceTile extends StatelessWidget {
  const _PalaceTile(
      {required this.palace, required this.onTap, required this.onDelete});

  final Palace palace;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final mastery = palace.mastery;
    final n = palace.stations.length;
    return PlainCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(16, 14, 4, 14),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
                color: AC.accentSoft, borderRadius: BorderRadius.circular(16)),
            child: const Icon(Icons.account_balance_outlined, color: AC.ink),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(palace.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 17, fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text('$n ${n == 1 ? 'estação' : 'estações'} · ${palace.category}',
                    style: const TextStyle(fontSize: 14, color: AC.muted)),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: LinearProgressIndicator(
                    value: mastery ?? 0,
                    minHeight: 6,
                    backgroundColor: AC.line,
                    color: AC.ink,
                  ),
                ),
                if (mastery == null)
                  const Padding(
                    padding: EdgeInsets.only(top: 4),
                    child: Text('Ainda não revisado',
                        style: TextStyle(fontSize: 12, color: AC.muted)),
                  ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            tooltip: 'Mais opções',
            onSelected: (v) {
              if (v == 'delete') onDelete();
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'delete', child: Text('Excluir')),
            ],
          ),
        ],
      ),
    );
  }
}
