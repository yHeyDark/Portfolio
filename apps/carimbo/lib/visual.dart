import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'dados.dart';

/// Cores da caderneta. Azul é ação ou feito; vermelho é só atraso.
class Cor {
  static const cartao = Color(0xFFF2C230);
  static const folha = Color(0xFFFBF3D6);
  static const clara = Color(0xFFFFFBEA);
  static const tinta = Color(0xFF1C1B19);
  static const tinta2 = Color(0xFF5A5344);
  static const carimbo = Color(0xFF3440B0);
  static const atraso = Color(0xFFC8312B);
  static const fundoAtraso = Color(0xFFFFF1EC);
  static const pauta = Color(0x331C1B19);
}

TextStyle titulo(double t,
        {FontWeight peso = FontWeight.w800, Color cor = Cor.tinta}) =>
    TextStyle(
        fontFamily: 'Barlow Condensed',
        fontSize: t,
        fontWeight: peso,
        color: cor,
        height: 1.05);

const rotulo = TextStyle(
    fontFamily: 'Barlow Condensed',
    fontSize: 17,
    fontWeight: FontWeight.w700,
    letterSpacing: .5,
    color: Cor.tinta);

const apoio = TextStyle(fontSize: 16, height: 1.35, color: Cor.tinta2);

ThemeData tema() {
  OutlineInputBorder borda(Color c, double w) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(6),
      borderSide: BorderSide(color: c, width: w));
  final forma = titulo(21, peso: FontWeight.w700).copyWith(letterSpacing: .6);
  return ThemeData(
    useMaterial3: true,
    fontFamily: 'Atkinson Hyperlegible',
    scaffoldBackgroundColor: Cor.folha,
    colorScheme: const ColorScheme.light(
      primary: Cor.carimbo,
      onPrimary: Cor.clara,
      secondary: Cor.cartao,
      onSecondary: Cor.tinta,
      surface: Cor.clara,
      onSurface: Cor.tinta,
      onSurfaceVariant: Cor.tinta2,
      outline: Cor.tinta,
      error: Cor.atraso,
    ),
    textTheme: const TextTheme(
      bodyMedium: TextStyle(fontSize: 17, height: 1.4, color: Cor.tinta),
      bodyLarge: TextStyle(fontSize: 18, height: 1.4, color: Cor.tinta),
    ),
    filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
            minimumSize: const Size(64, 56),
            shape: const StadiumBorder(),
            textStyle: forma)),
    outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
            minimumSize: const Size(64, 56),
            shape: const StadiumBorder(),
            foregroundColor: Cor.tinta,
            side: const BorderSide(color: Cor.tinta, width: 2),
            textStyle: forma)),
    textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
            minimumSize: const Size(56, 56),
            foregroundColor: Cor.carimbo,
            textStyle: const TextStyle(
                fontFamily: 'Atkinson Hyperlegible',
                fontSize: 17,
                fontWeight: FontWeight.w700))),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
      enabledBorder: borda(Cor.tinta, 1.5),
      focusedBorder: borda(Cor.carimbo, 3),
      errorBorder: borda(Cor.atraso, 2),
      focusedErrorBorder: borda(Cor.atraso, 3),
      hintStyle: const TextStyle(color: Cor.tinta2),
      errorStyle: const TextStyle(fontSize: 16, color: Cor.atraso),
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: Cor.tinta,
      contentTextStyle: TextStyle(
          fontFamily: 'Atkinson Hyperlegible',
          fontSize: 17,
          color: Cor.clara),
      actionTextColor: Cor.cartao,
      behavior: SnackBarBehavior.floating,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Cor.clara,
      indicatorColor: Cor.cartao,
      height: 76,
      labelTextStyle: WidgetStateProperty.resolveWith((s) => TextStyle(
          fontSize: 15,
          fontWeight:
              s.contains(WidgetState.selected) ? FontWeight.w700 : null,
          color: Cor.tinta)),
      iconTheme:
          const WidgetStatePropertyAll(IconThemeData(color: Cor.tinta)),
    ),
  );
}

IconData icone(Tipo t) => switch (t) {
      Tipo.remedio => Icons.medication_outlined,
      Tipo.treino => Icons.fitness_center,
      Tipo.consulta => Icons.medical_services_outlined,
      Tipo.refeicao => Icons.restaurant,
      Tipo.agua => Icons.water_drop_outlined,
    };

/// Cabeçalho amarelo, comum às quatro abas.
class Capa extends StatelessWidget {
  const Capa({super.key, required this.titulo_, this.acima, this.abaixo});
  final String titulo_;
  final String? acima;
  final Widget? abaixo;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        color: Cor.cartao,
        padding: EdgeInsets.fromLTRB(
            20, MediaQuery.paddingOf(context).top + 20, 20, 20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (acima != null)
            Text(acima!, style: const TextStyle(fontSize: 17)),
          Semantics(header: true, child: Text(titulo_, style: titulo(38))),
          if (abaixo != null) ...[const SizedBox(height: 10), abaixo!],
        ]),
      );
}

/// O carimbo: verbo e hora real. Pousa em 500 ms quando [pousar].
class Carimbo extends StatelessWidget {
  const Carimbo(this.verbo, this.hora,
      {super.key,
      this.cor = Cor.carimbo,
      this.pousar = false,
      this.tamanho = 20});
  final String verbo;
  final String hora;
  final Color cor;
  final bool pousar;
  final double tamanho;

  @override
  Widget build(BuildContext context) {
    final marca = ExcludeSemantics(
      child: Transform.rotate(
        angle: -.1 + (verbo.length % 3) * .07,
        child: Container(
          padding: const EdgeInsets.all(2.5),
          decoration: BoxDecoration(
              border: Border.all(color: cor, width: 2),
              borderRadius: BorderRadius.circular(6)),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
                border: Border.all(color: cor, width: 1.5),
                borderRadius: BorderRadius.circular(4)),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(verbo.toUpperCase(), style: titulo(tamanho, cor: cor)),
              Text(hora,
                  style: titulo(tamanho * .82,
                      peso: FontWeight.w700, cor: cor)),
            ]),
          ),
        ),
      ),
    );
    if (!pousar || MediaQuery.disableAnimationsOf(context)) return marca;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutCubic,
      builder: (_, v, f) => Opacity(
          opacity: math.min(1, v * 2),
          child: Transform.scale(scale: 1.6 - .6 * v, child: f)),
      child: marca,
    );
  }
}

/// Marca de um dia na caderneta. Forma diferente para cada estado.
class Marca extends StatelessWidget {
  const Marca(this.estado, {super.key, this.tamanho = 26});
  final Estado? estado;
  final double tamanho;

  @override
  Widget build(BuildContext context) => SizedBox.square(
      dimension: tamanho, child: CustomPaint(painter: _Marca(estado)));
}

class _Marca extends CustomPainter {
  _Marca(this.estado);
  final Estado? estado;

  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2.2;
    final c = s.center(Offset.zero);
    final r = s.width / 2 - 2;
    switch (estado) {
      case null:
        canvas.drawLine(c - const Offset(4, 0), c + const Offset(4, 0),
            p..color = Cor.pauta);
      case Estado.feito:
        p.color = Cor.carimbo;
        canvas.drawRRect(
            RRect.fromRectAndRadius(Rect.fromCircle(center: c, radius: r),
                const Radius.circular(5)),
            p);
        canvas.drawPath(
            Path()
              ..moveTo(s.width * .3, s.height * .52)
              ..lineTo(s.width * .45, s.height * .66)
              ..lineTo(s.width * .71, s.height * .36),
            p);
      case Estado.esquecido || Estado.atrasado:
        p.color = Cor.atraso;
        final d = r * .62;
        canvas.drawLine(c + Offset(-d, -d), c + Offset(d, d), p);
        canvas.drawLine(c + Offset(d, -d), c + Offset(-d, d), p);
      case Estado.pulado:
        canvas.drawCircle(c, r * .85, p..color = Cor.tinta);
      case Estado.pendente || Estado.adiado:
        p.color = Cor.tinta2;
        for (var i = 0; i < 8; i++) {
          canvas.drawArc(Rect.fromCircle(center: c, radius: r * .85),
              i * math.pi / 4, math.pi / 7, false, p);
        }
    }
  }

  @override
  bool shouldRepaint(_Marca o) => o.estado != estado;
}

class Campo extends StatelessWidget {
  const Campo(this.nome, this.filho, {super.key});
  final String nome;
  final Widget filho;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(nome, style: rotulo),
          const SizedBox(height: 6),
          filho,
        ]),
      );
}
