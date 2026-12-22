import 'package:flutter/material.dart';

import 'theme.dart';

/// Cartão amarelo com degradê 160° e o arco da marca.
class AccentCard extends StatelessWidget {
  const AccentCard(
      {super.key, required this.child, this.padding = const EdgeInsets.all(22)});

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment(-0.34, -0.94),
            end: Alignment(0.34, 0.94),
            colors: [AC.accentLight, AC.accent, AC.accentDeep],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              right: -40,
              bottom: -80,
              child: IgnorePointer(
                child: Container(
                  width: 220,
                  height: 220,
                  decoration: BoxDecoration(
                    border: Border.all(
                        color: const Color.fromRGBO(20, 19, 15, 0.16),
                        width: 1.5),
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(110)),
                  ),
                ),
              ),
            ),
            Padding(padding: padding, child: child),
          ],
        ),
      ),
    );
  }
}

/// Cartão branco com borda fina.
class PlainCard extends StatelessWidget {
  const PlainCard(
      {super.key,
      required this.child,
      this.padding = const EdgeInsets.all(20),
      this.onTap,
      this.radius = 24});

  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
        side: const BorderSide(color: AC.line),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(radius),
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// Título em dois pesos: "Seus **palácios**" (600 + 300).
class TwoWeightTitle extends StatelessWidget {
  const TwoWeightTitle(this.strong, this.light, {super.key, this.size = 30});

  final String strong;
  final String light;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(children: [
        TextSpan(text: '$strong '),
        TextSpan(
          text: light,
          style: heading(size, weight: FontWeight.w300, color: AC.muted),
        ),
      ]),
      style: heading(size),
    );
  }
}

class PillChip extends StatelessWidget {
  const PillChip(
      {super.key,
      required this.label,
      required this.selected,
      required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AC.accent : Colors.white,
      shape: StadiumBorder(
        side: selected ? BorderSide.none : const BorderSide(color: AC.line),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 40),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Center(
              widthFactor: 1,
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Pílula amarela pequena ("Estação 3").
class AccentTag extends StatelessWidget {
  const AccentTag(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
          color: AC.accent, borderRadius: BorderRadius.circular(999)),
      child: Text(text,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
    );
  }
}

class RoundBackButton extends StatelessWidget {
  const RoundBackButton({super.key, this.icon = Icons.arrow_back_ios_new});
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(side: BorderSide(color: AC.line)),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () => Navigator.of(context).maybePop(),
        child: SizedBox(
          width: 44,
          height: 44,
          child: Icon(icon, size: 18, color: AC.ink),
        ),
      ),
    );
  }
}
