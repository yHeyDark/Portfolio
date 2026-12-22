import 'package:flutter/material.dart';

import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';
import 'item.dart';
import 'percurso.dart';

/// Edita um palácio: nome, categoria e estações (reordenáveis).
/// Tudo é salvo no aparelho a cada alteração.
class EditorScreen extends StatefulWidget {
  const EditorScreen({super.key, this.palace});

  /// null = criar um palácio novo.
  final Palace? palace;

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  late final Palace _p = widget.palace ?? Palace.create();
  late final TextEditingController _name = TextEditingController(text: _p.name);

  void _save() {
    AtrioScope.read(context).savePalace(_p);
    setState(() {});
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _editStation(Station s, {required bool isNew}) async {
    final result = await Navigator.of(context).push<Object>(
      MaterialPageRoute(builder: (_) => ItemScreen(station: s, isNew: isNew)),
    );
    if (result == null) return;
    if (result == ItemScreen.deleted) {
      _p.stations.removeWhere((e) => e.id == s.id);
    } else if (isNew) {
      _p.stations.add(s);
    }
    _save();
  }

  @override
  Widget build(BuildContext context) {
    final playable = _p.playable.isNotEmpty;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const RoundBackButton(),
                        const SizedBox(width: 14),
                        const TwoWeightTitle('Editar', 'palácio', size: 26),
                      ],
                    ),
                    const SizedBox(height: 22),
                    const Text('Nome do palácio',
                        style:
                            TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _name,
                      maxLength: 40,
                      textCapitalization: TextCapitalization.sentences,
                      style: const TextStyle(fontSize: 17),
                      decoration: const InputDecoration(counterText: ''),
                      onChanged: (v) {
                        if (v.trim().isEmpty) return;
                        _p.name = v.trim();
                        _save();
                      },
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final c in palaceCategories)
                          PillChip(
                            label: c,
                            selected: _p.category == c,
                            onTap: () {
                              _p.category = c;
                              _save();
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text('Estações', style: heading(20)),
                        const Text('Arraste para reordenar',
                            style: TextStyle(fontSize: 13, color: AC.muted)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ReorderableListView(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      buildDefaultDragHandles: false,
                      onReorder: (from, to) {
                        if (to > from) to -= 1;
                        _p.stations.insert(to, _p.stations.removeAt(from));
                        _save();
                      },
                      children: [
                        for (var i = 0; i < _p.stations.length; i++)
                          _StationRow(
                            key: ValueKey(_p.stations[i].id),
                            index: i,
                            station: _p.stations[i],
                            onTap: () =>
                                _editStation(_p.stations[i], isNew: false),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    OutlinedButton.icon(
                      onPressed: () => _editStation(
                        Station.create('Estação ${_p.stations.length + 1}'),
                        isNew: true,
                      ),
                      icon: const Icon(Icons.add),
                      label: const Text('Adicionar estação'),
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              decoration: const BoxDecoration(
                color: AC.bg,
                border: Border(top: BorderSide(color: AC.line)),
              ),
              child: FilledButton.icon(
                onPressed: playable
                    ? () => Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => PercursoScreen(palace: _p)))
                    : null,
                icon: const Icon(Icons.play_arrow_rounded, color: AC.accent),
                label: Text(playable
                    ? 'Iniciar percurso'
                    : 'Guarde um item para iniciar'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StationRow extends StatelessWidget {
  const _StationRow(
      {super.key,
      required this.index,
      required this.station,
      required this.onTap});

  final int index;
  final Station station;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: PlainCard(
        radius: 20,
        onTap: onTap,
        padding: const EdgeInsets.fromLTRB(4, 8, 14, 8),
        child: Row(
          children: [
            ReorderableDragStartListener(
              index: index,
              child: const Padding(
                padding: EdgeInsets.all(10),
                child: Icon(Icons.drag_indicator, color: AC.muted),
              ),
            ),
            Container(
              width: 28,
              height: 28,
              alignment: Alignment.center,
              decoration:
                  const BoxDecoration(color: AC.ink, shape: BoxShape.circle),
              child: Text('${index + 1}',
                  style: const TextStyle(
                      color: AC.accent,
                      fontSize: 14,
                      fontWeight: FontWeight.w600)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(station.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w600)),
                  Text(
                    station.playable ? station.item : 'Sem item ainda',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13, color: AC.muted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
