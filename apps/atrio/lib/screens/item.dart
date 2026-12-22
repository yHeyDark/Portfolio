import 'package:flutter/material.dart';

import '../models.dart';
import '../theme.dart';
import '../widgets.dart';

/// Edita uma estação: o lugar, o item guardado e a imagem mental.
/// Faz `pop` com a própria estação (salvou) ou [ItemScreen.deleted].
class ItemScreen extends StatefulWidget {
  const ItemScreen({super.key, required this.station, required this.isNew});

  static const deleted = 'deleted';

  final Station station;
  final bool isNew;

  @override
  State<ItemScreen> createState() => _ItemScreenState();
}

class _ItemScreenState extends State<ItemScreen> {
  late final _place = TextEditingController(text: widget.station.name);
  late final _item = TextEditingController(text: widget.station.item);
  late final _image = TextEditingController(text: widget.station.image);

  @override
  void dispose() {
    _place.dispose();
    _item.dispose();
    _image.dispose();
    super.dispose();
  }

  void _save() {
    final s = widget.station;
    s.name = _place.text.trim().isEmpty ? s.name : _place.text.trim();
    s.item = _item.text.trim();
    s.image = _image.text.trim();
    Navigator.of(context).pop(s);
  }

  Widget _label(String t) => Text(t,
      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600));

  @override
  Widget build(BuildContext context) {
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
                        Text(widget.isNew ? 'Nova estação' : 'Estação',
                            style: heading(26)),
                      ],
                    ),
                    const SizedBox(height: 24),
                    _label('Onde fica (o lugar)'),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _place,
                      maxLength: 40,
                      textCapitalization: TextCapitalization.sentences,
                      style: const TextStyle(fontSize: 17),
                      decoration: const InputDecoration(
                          hintText: 'Ex.: A porta', counterText: ''),
                    ),
                    const SizedBox(height: 20),
                    _label('O que guardar'),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _item,
                      maxLength: 80,
                      style: const TextStyle(fontSize: 17),
                      decoration: const InputDecoration(
                          hintText: 'Ex.: Leite', counterText: ''),
                    ),
                    const SizedBox(height: 20),
                    _label('Sua imagem mental'),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _image,
                      minLines: 3,
                      maxLines: 5,
                      maxLength: 240,
                      textCapitalization: TextCapitalization.sentences,
                      style: const TextStyle(fontSize: 16, height: 1.4),
                      decoration: const InputDecoration(
                          hintText: 'Ex.: Uma vaca gigante abre a porta.',
                          counterText: ''),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Exagere: cenas absurdas, com movimento, ficam mais fáceis de lembrar.',
                      style: TextStyle(fontSize: 13, height: 1.4, color: AC.muted),
                    ),
                    if (!widget.isNew) ...[
                      const SizedBox(height: 20),
                      TextButton.icon(
                        onPressed: () =>
                            Navigator.of(context).pop(ItemScreen.deleted),
                        icon: const Icon(Icons.delete_outline),
                        label: const Text('Excluir estação'),
                      ),
                    ],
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
              child: FilledButton(
                onPressed: _save,
                child: Text(widget.isNew ? 'Adicionar estação' : 'Salvar'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
