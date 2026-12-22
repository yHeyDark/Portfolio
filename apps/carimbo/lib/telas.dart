import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'avisos.dart';
import 'dados.dart';
import 'visual.dart';

const motivos = ['Já resolvi de outro jeito', 'Orientação médica', 'Não estou bem', 'Outro motivo'];

void _aviso(BuildContext c, String texto, {VoidCallback? desfazer}) {
  ScaffoldMessenger.of(c)
    ..clearSnackBars()
    ..showSnackBar(SnackBar(
      content: Text(texto),
      duration: const Duration(seconds: 10),
      persist: false,
      action: desfazer == null
          ? null
          : SnackBarAction(label: 'Desfazer', onPressed: desfazer),
    ));
}

/// Carimba, ou avisa que a mesma dose já foi registrada.
///
/// Se falta mais de uma hora, pergunta antes: depois de um carimbo, o próximo
/// lembrete ocupa o mesmo lugar, e um toque duplo registraria a dose errada.
Future<bool> carimbar(
    BuildContext c, Caderneta cad, Lembrete l, DateTime dia) async {
  final cedo = cad.registro(l, dia) == null &&
      cad.horarioEfetivo(l, dia).difference(cad.agora()).inMinutes > 60;
  if (cedo) {
    final ok = await showDialog<bool>(
      context: c,
      builder: (d) => AlertDialog(
        title: Text('Ainda não é a hora', style: titulo(28)),
        content: Text(
            '${l.nome} está marcado para ${l.hora}. Quer carimbar agora mesmo assim?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(d, true),
              child: const Text('Carimbar agora')),
          TextButton(
              onPressed: () => Navigator.pop(d, false),
              child: const Text('Voltar')),
        ],
      ),
    );
    if (ok != true || !c.mounted) return false;
  }
  if (cad.carimbar(l, dia)) {
    HapticFeedback.mediumImpact();
    _aviso(c, '${l.nome}: ${l.tipo.verbo.toLowerCase()} às ${cad.registro(l, dia)!.hora}',
        desfazer: () => cad.desfazer(l, dia));
  } else {
    mostrarRegistro(c, cad, l, dia);
  }
  return true;
}

void mostrarRegistro(BuildContext c, Caderneta cad, Lembrete l, DateTime dia) {
  final r = cad.registro(l, dia);
  showDialog<void>(
    context: c,
    builder: (d) => AlertDialog(
      title: Text(l.nome, style: titulo(28)),
      content: Text(r == null
          ? cad.frase(l, dia)
          : r.pulado
              ? cad.frase(l, dia)
              : 'Você já carimbou às ${r.hora}. Não precisa registrar de novo.'),
      actions: [
        if (r != null)
          TextButton(
              onPressed: () {
                cad.desfazer(l, dia);
                Navigator.pop(d);
              },
              child: const Text('Apagar carimbo')),
        TextButton(
            onPressed: () => Navigator.pop(d), child: const Text('Entendi')),
      ],
    ),
  );
}

Future<void> adiar(BuildContext c, Caderneta cad, Lembrete l, DateTime dia,
    {VoidCallback? depois}) async {
  final m = await _escolher<int>(c, 'Adiar para daqui a quanto tempo?', {
    for (final m in [5, 15, 30])
      '$m minutos (${horaDe(cad.agora().add(Duration(minutes: m)))})': m,
  });
  if (m == null || !c.mounted) return;
  cad.adiar(l, dia, m);
  _aviso(c, '${l.nome}: aviso de novo às ${horaDe(cad.horarioEfetivo(l, dia))}');
  depois?.call();
}

Future<void> pular(BuildContext c, Caderneta cad, Lembrete l, DateTime dia,
    {VoidCallback? depois}) async {
  final m = await _escolher<String>(
      c, 'Por que vai pular?', {for (final m in motivos) m: m});
  if (m == null || !c.mounted) return;
  cad.pular(l, dia, m);
  _aviso(c, '${l.nome}: pulado', desfazer: () => cad.desfazer(l, dia));
  depois?.call();
}

Future<T?> _escolher<T>(BuildContext c, String pergunta, Map<String, T> op) =>
    showModalBottomSheet<T>(
      context: c,
      backgroundColor: Cor.clara,
      isScrollControlled: true,
      builder: (d) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(pergunta, style: titulo(28)),
            const SizedBox(height: 16),
            for (final e in op.entries)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: OutlinedButton(
                    onPressed: () => Navigator.pop(d, e.value),
                    child: Text(e.key, textAlign: TextAlign.center)),
              ),
            TextButton(
                onPressed: () => Navigator.pop(d),
                child: const Text('Voltar')),
          ]),
        ),
      ),
    );

// ───────────────────────────── Boas-vindas

class BoasVindas extends StatefulWidget {
  const BoasVindas({super.key});
  @override
  State<BoasVindas> createState() => _BoasVindasState();
}

class _BoasVindasState extends State<BoasVindas> {
  final _nome = TextEditingController();

  @override
  void dispose() {
    _nome.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cad = Dados.de(context);
    return Scaffold(
      backgroundColor: Cor.cartao,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Carimbo', style: titulo(84)),
            const SizedBox(height: 12),
            const Text(
                'Cumpriu, carimbou. Assim você lembra na hora e tem certeza depois.',
                style: TextStyle(fontSize: 21, height: 1.35)),
            const SizedBox(height: 24),
            const Carimbo('Tomei', '08:02', tamanho: 34),
            const SizedBox(height: 32),
            Campo(
                'Como podemos chamar você?',
                TextField(
                  controller: _nome,
                  textCapitalization: TextCapitalization.words,
                  style: const TextStyle(fontSize: 19),
                  decoration: const InputDecoration(hintText: 'Seu nome'),
                  onChanged: (_) => setState(() {}),
                  onSubmitted: (v) {
                    if (v.trim().isNotEmpty) cad.definirNome(v);
                  },
                )),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                  onPressed: _nome.text.trim().isEmpty
                      ? null
                      : () => cad.definirNome(_nome.text),
                  style: FilledButton.styleFrom(
                      disabledBackgroundColor: const Color(0xFFE0B22A),
                      disabledForegroundColor: Cor.tinta2),
                  child: const Text('Começar minha caderneta')),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                  onPressed: cad.carregarExemplo,
                  child: const Text('Ver com dados de exemplo')),
            ),
            const SizedBox(height: 20),
            const Text(
                'Protótipo de portfólio. Seus dados ficam só neste aparelho. Não use como único controle dos seus remédios.',
                style: TextStyle(fontSize: 16, height: 1.4)),
          ]),
        ),
      ),
    );
  }
}

// ───────────────────────────── Hoje

class Hoje extends StatelessWidget {
  const Hoje({super.key});

  @override
  Widget build(BuildContext context) {
    final cad = Dados.de(context);
    final hoje = cad.agora();
    final itens = cad.doDia(hoje);
    final prox = cad.proximo;
    final feitos = cad.feitosEm(hoje);
    final saudacao = hoje.hour < 5 || hoje.hour >= 18
        ? 'Boa noite'
        : hoje.hour < 12
            ? 'Bom dia'
            : 'Boa tarde';
    final dia = semanaLonga[hoje.weekday - 1];
    return Column(children: [
      Capa(
        acima:
            '${dia[0].toUpperCase()}${dia.substring(1)}, ${hoje.day} de ${meses[hoje.month - 1]}',
        titulo_: '$saudacao, ${cad.nome}',
        abaixo: itens.isEmpty
            ? null
            : Semantics(
                label: '$feitos de ${itens.length} carimbados',
                excludeSemantics: true,
                child: Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      for (var i = 0; i < itens.length; i++)
                        Container(
                          width: 15,
                          height: 15,
                          decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: i < feitos ? Cor.tinta : null,
                              border: Border.all(color: Cor.tinta, width: 2)),
                        ),
                      const SizedBox(width: 4),
                      Text('$feitos de ${itens.length} carimbados'),
                    ]),
              ),
      ),
      Expanded(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 96),
          children: [
            if (itens.isEmpty) ...[
              Text('Nenhum lembrete para hoje', style: titulo(30)),
              const SizedBox(height: 8),
              const Text(
                  'Cadastre o primeiro: um remédio, um treino, uma consulta ou o que você não quer esquecer.'),
              const SizedBox(height: 20),
            ] else if (prox != null) ...[
              CartaoProximo(prox),
              const SizedBox(height: 24),
            ] else ...[
              Text('Dia completo', style: titulo(30, cor: Cor.carimbo)),
              const Text('Não falta nenhum carimbo hoje.'),
              const SizedBox(height: 20),
            ],
            if (itens.isNotEmpty) Text('Hoje', style: titulo(28)),
            for (final l in itens)
              if (l != prox) Linha(l, key: ValueKey(l.id)),
            const SizedBox(height: 20),
            OutlinedButton.icon(
                onPressed: () => abrirFormulario(context),
                icon: const Icon(Icons.add),
                label: const Text('Novo lembrete')),
          ],
        ),
      ),
    ]);
  }
}

class CartaoProximo extends StatelessWidget {
  const CartaoProximo(this.l, {super.key});
  final Lembrete l;

  @override
  Widget build(BuildContext context) {
    final cad = Dados.de(context);
    final hoje = cad.agora();
    final e = cad.estado(l, hoje);
    final atraso = e == Estado.atrasado;
    final quando = cad.horarioEfetivo(l, hoje);
    final falta = quando.difference(hoje).inMinutes;
    String dur(int m) => m < 60 ? '$m min' : '${m ~/ 60} h ${dois(m % 60)}';
    final legenda = atraso
        ? 'Atrasado há ${dur(-falta)}'
        : falta > 0
            ? '${e == Estado.adiado ? 'Adiado' : 'Próximo'}, em ${dur(falta)}'
            : 'Agora';
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(legenda,
          style: rotulo.copyWith(color: atraso ? Cor.atraso : Cor.tinta2)),
      const SizedBox(height: 6),
      Material(
        color: atraso ? Cor.fundoAtraso : Cor.clara,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(3),
            side: BorderSide(
                color: atraso ? Cor.atraso : Cor.tinta, width: 2)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            InkWell(
              onTap: () => abrirAlerta(context, l, hoje),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(children: [
                  Text(horaDe(quando), style: titulo(40)),
                  const SizedBox(width: 14),
                  Icon(icone(l.tipo), size: 26),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l.nome,
                              style: const TextStyle(
                                  fontSize: 20,
                                  height: 1.2,
                                  fontWeight: FontWeight.w700)),
                          if (l.detalhe.isNotEmpty)
                            Text(l.detalhe, style: apoio),
                        ]),
                  ),
                  const Icon(Icons.chevron_right, color: Cor.tinta2),
                ]),
              ),
            ),
            FilledButton.icon(
              style: atraso
                  ? FilledButton.styleFrom(backgroundColor: Cor.atraso)
                  : null,
              onPressed: () => carimbar(context, cad, l, hoje),
              icon: const Icon(Icons.approval),
              label: Text(l.tipo.verbo),
            ),
            const SizedBox(height: 10),
            Wrap(spacing: 10, runSpacing: 10, children: [
              OutlinedButton(
                  onPressed: () => adiar(context, cad, l, hoje),
                  child: const Text('Adiar')),
              OutlinedButton(
                  onPressed: () => pular(context, cad, l, hoje),
                  child: const Text('Pular')),
            ]),
          ]),
        ),
      ),
    ]);
  }
}

class Linha extends StatelessWidget {
  const Linha(this.l, {super.key});
  final Lembrete l;

  @override
  Widget build(BuildContext context) {
    final cad = Dados.de(context);
    final hoje = cad.agora();
    final r = cad.registro(l, hoje);
    final e = cad.estado(l, hoje);
    final sub = switch (e) {
      Estado.atrasado => 'Atrasado, sem carimbo',
      Estado.adiado => 'Adiado para ${horaDe(cad.horarioEfetivo(l, hoje))}',
      Estado.pulado => r!.motivo,
      _ => l.detalhe,
    };
    return Semantics(
      button: true,
      label: '${l.nome}, ${l.hora}. ${cad.frase(l, hoje)}',
      excludeSemantics: true,
      child: Material(
        color: e == Estado.atrasado ? Cor.fundoAtraso : Cor.folha,
        child: InkWell(
          onTap: () => r == null
              ? abrirAlerta(context, l, hoje)
              : mostrarRegistro(context, cad, l, hoje),
          child: Container(
            constraints: const BoxConstraints(minHeight: 72),
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
            decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: Cor.pauta))),
            child: Row(children: [
              Text(l.hora, style: titulo(24, peso: FontWeight.w700)),
              const SizedBox(width: 12),
              Icon(icone(l.tipo), size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.nome,
                          style: TextStyle(
                              fontSize: 18,
                              height: 1.25,
                              fontWeight: FontWeight.w700,
                              decoration: e == Estado.pulado
                                  ? TextDecoration.lineThrough
                                  : null)),
                      if (sub.isNotEmpty)
                        Text(sub,
                            style: apoio.copyWith(
                                color: e == Estado.atrasado
                                    ? Cor.atraso
                                    : null)),
                    ]),
              ),
              const SizedBox(width: 8),
              if (r == null)
                Marca(e == Estado.atrasado ? Estado.pendente : e)
              else
                Carimbo(r.pulado ? 'Pulei' : l.tipo.verbo, r.hora,
                    cor: r.pulado ? Cor.tinta : Cor.carimbo,
                    pousar: !r.pulado,
                    tamanho: 17),
            ]),
          ),
        ),
      ),
    );
  }
}

// ───────────────────────────── Alerta

void abrirAlerta(BuildContext c, Lembrete l, DateTime dia) =>
    Navigator.of(c).push(MaterialPageRoute<void>(
        fullscreenDialog: true, builder: (_) => Alerta(l, soDia(dia))));

/// A tela inteira fala de um lembrete só.
class Alerta extends StatelessWidget {
  const Alerta(this.l, this.dia, {super.key});
  final Lembrete l;
  final DateTime dia;

  @override
  Widget build(BuildContext context) {
    final cad = Dados.de(context);
    final r = cad.registro(l, dia);
    void sair() => Navigator.of(context).pop();
    return Scaffold(
      backgroundColor: Cor.cartao,
      appBar: AppBar(
        backgroundColor: Cor.cartao,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
            tooltip: 'Fechar', onPressed: sair, icon: const Icon(Icons.close)),
        actions: [
          TextButton.icon(
              style: TextButton.styleFrom(foregroundColor: Cor.tinta),
              onPressed: () {
                sair();
                abrirFormulario(context, l);
              },
              icon: const Icon(Icons.edit_outlined),
              label: const Text('Editar')),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Column(children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
              child: SizedBox(
                width: double.infinity,
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.hora, style: titulo(100)),
                      const SizedBox(height: 8),
                      Text(l.nome,
                          style: const TextStyle(
                              fontSize: 30,
                              height: 1.15,
                              fontWeight: FontWeight.w700)),
                      if (l.detalhe.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(l.detalhe,
                              style: const TextStyle(fontSize: 21)),
                        ),
                      if (l.local.isNotEmpty) ...[
                        const SizedBox(height: 20),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                              color: Cor.clara,
                              border:
                                  Border.all(color: Cor.tinta, width: 1.5),
                              borderRadius: BorderRadius.circular(3)),
                          child: Row(children: [
                            const Icon(Icons.place_outlined, size: 28),
                            const SizedBox(width: 12),
                            Expanded(
                                child: Text(l.local,
                                    style: const TextStyle(fontSize: 19))),
                          ]),
                        ),
                      ],
                      if (r != null) ...[
                        const SizedBox(height: 28),
                        Carimbo(r.pulado ? 'Pulei' : l.tipo.verbo, r.hora,
                            cor: r.pulado ? Cor.tinta : Cor.carimbo,
                            tamanho: 40),
                        const SizedBox(height: 16),
                        Text(cad.frase(l, dia),
                            style: const TextStyle(fontSize: 19)),
                      ],
                    ]),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (r == null) ...[
                    FilledButton.icon(
                        style: FilledButton.styleFrom(
                            minimumSize: const Size(64, 68)),
                        onPressed: () async {
                          final ok = await carimbar(context, cad, l, dia);
                          if (ok && context.mounted) sair();
                        },
                        icon: const Icon(Icons.approval),
                        label: Text('Carimbar: ${l.tipo.verbo.toLowerCase()}')),
                    const SizedBox(height: 10),
                    Row(children: [
                      Expanded(
                          child: OutlinedButton(
                              onPressed: () =>
                                  adiar(context, cad, l, dia, depois: sair),
                              child: const Text('Adiar'))),
                      const SizedBox(width: 10),
                      Expanded(
                          child: OutlinedButton(
                              onPressed: () =>
                                  pular(context, cad, l, dia, depois: sair),
                              child: const Text('Pular'))),
                    ]),
                  ] else ...[
                    FilledButton(onPressed: sair, child: const Text('Voltar')),
                    TextButton(
                        style:
                            TextButton.styleFrom(foregroundColor: Cor.tinta),
                        onPressed: () => cad.desfazer(l, dia),
                        child: const Text('Apagar este registro')),
                  ],
                ]),
          ),
        ]),
      ),
    );
  }
}

// ───────────────────────────── Caderneta

class TelaCaderneta extends StatefulWidget {
  const TelaCaderneta({super.key});
  @override
  State<TelaCaderneta> createState() => _TelaCadernetaState();
}

class _TelaCadernetaState extends State<TelaCaderneta> {
  int _atras = 0;

  @override
  Widget build(BuildContext context) {
    final cad = Dados.de(context);
    final hoje = soDia(cad.agora());
    final dias = [for (var i = 6; i >= 0; i--) maisDias(hoje, -i)];
    final sel = maisDias(hoje, -_atras);
    final linhas = cad.lembretes.where((l) => dias.any(l.valeEm)).toList()
      ..sort((a, b) => a.hora.compareTo(b.hora));
    final doSel = cad.doDia(sel);
    final nomeSel = switch (_atras) {
      0 => 'Hoje',
      1 => 'Ontem',
      _ =>
        semanaLonga[sel.weekday - 1][0].toUpperCase() +
            semanaLonga[sel.weekday - 1].substring(1),
    };
    return Column(children: [
      Capa(
          acima:
              '${dias.first.day} de ${meses[dias.first.month - 1]} a ${hoje.day} de ${meses[hoje.month - 1]}',
          titulo_: 'Caderneta'),
      Expanded(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 96),
          children: [
            if (linhas.isEmpty)
              const Text(
                  'Seus carimbos aparecem aqui assim que você tiver um lembrete.')
            else ...[
              const Text('Toque em um dia para ver a resposta.'),
              const SizedBox(height: 12),
              Container(
                decoration: BoxDecoration(
                    color: Cor.clara,
                    border: Border.all(color: Cor.tinta, width: 1.5),
                    borderRadius: BorderRadius.circular(3)),
                child: MediaQuery.withClampedTextScaling(
                  maxScaleFactor: 1.15,
                  child: Row(children: [
                    for (final (i, d) in dias.indexed)
                      Expanded(
                        child: Semantics(
                          button: true,
                          selected: d == sel,
                          label:
                              '${semanaLonga[d.weekday - 1]}, dia ${d.day}, ${cad.feitosEm(d)} de ${cad.doDia(d).length} carimbados',
                          excludeSemantics: true,
                          child: InkWell(
                            onTap: () => setState(() => _atras = 6 - i),
                            child: Container(
                              color: d == sel ? Cor.cartao : null,
                              padding:
                                  const EdgeInsets.symmetric(vertical: 10),
                              child: Column(children: [
                                Text(semanaCurta[d.weekday - 1],
                                    style: rotulo),
                                Text('${d.day}', style: titulo(24)),
                                for (final l in linhas)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 8),
                                    child: Marca(l.valeEm(d)
                                        ? cad.estado(l, d)
                                        : null),
                                  ),
                              ]),
                            ),
                          ),
                        ),
                      ),
                  ]),
                ),
              ),
              const SizedBox(height: 14),
              const Wrap(spacing: 18, runSpacing: 8, children: [
                _Legenda(Estado.feito, 'feito'),
                _Legenda(Estado.esquecido, 'sem carimbo'),
                _Legenda(Estado.pulado, 'pulado'),
                _Legenda(Estado.pendente, 'a fazer'),
              ]),
              const SizedBox(height: 26),
              Semantics(
                  liveRegion: true,
                  child: Text('$nomeSel, ${dataCurta(sel)}',
                      style: titulo(30))),
              if (doSel.isEmpty) const Text('Nenhum lembrete neste dia.'),
              for (final l in doSel)
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: const BoxDecoration(
                      border: Border(bottom: BorderSide(color: Cor.pauta))),
                  child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Marca(cad.estado(l, sel)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(l.nome,
                                    style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w700)),
                                Text(cad.frase(l, sel)),
                              ]),
                        ),
                      ]),
                ),
              const SizedBox(height: 24),
              OutlinedButton.icon(
                  onPressed: () async {
                    await Clipboard.setData(
                        ClipboardData(text: cad.resumoDaSemana()));
                    if (context.mounted) {
                      _aviso(context,
                          'Resumo copiado. Cole no WhatsApp ou em um e-mail.');
                    }
                  },
                  icon: const Icon(Icons.copy),
                  label: const Text('Copiar resumo para a consulta')),
            ],
          ],
        ),
      ),
    ]);
  }
}

class _Legenda extends StatelessWidget {
  const _Legenda(this.e, this.t);
  final Estado e;
  final String t;
  @override
  Widget build(BuildContext context) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [Marca(e, tamanho: 22), const SizedBox(width: 6), Text(t)]);
}

// ───────────────────────────── Família

class Familia extends StatelessWidget {
  const Familia({super.key});

  @override
  Widget build(BuildContext context) {
    final cad = Dados.de(context);
    final hoje = cad.agora();
    final itens = cad.doDia(hoje);
    final atrasados =
        itens.where((l) => cad.estado(l, hoje) == Estado.atrasado).toList();
    return Column(children: [
      const Capa(titulo_: 'Família'),
      Expanded(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 96),
          children: [
            const Text(
                'Prévia do que um familiar veria. Nesta versão nada é enviado: seus dados não saem do aparelho.'),
            const SizedBox(height: 20),
            Text(cad.nome, style: titulo(32)),
            Text('Hoje: ${cad.feitosEm(hoje)} de ${itens.length} carimbados'),
            const SizedBox(height: 16),
            for (final l in atrasados)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                    color: Cor.fundoAtraso,
                    border: Border.all(color: Cor.atraso, width: 1.5),
                    borderRadius: BorderRadius.circular(3)),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${l.nome}, das ${l.hora}, sem carimbo',
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w700)),
                      const Text(
                          'Pode ser só esquecimento de carimbar. Uma ligação resolve.'),
                    ]),
              ),
            for (final l in itens.where((l) => !atrasados.contains(l)))
              Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: const BoxDecoration(
                    border: Border(bottom: BorderSide(color: Cor.pauta))),
                child: Row(children: [
                  Marca(cad.estado(l, hoje)),
                  const SizedBox(width: 12),
                  Expanded(
                      child: Text('${l.hora}  ${l.nome}',
                          style: const TextStyle(fontSize: 18))),
                ]),
              ),
            const SizedBox(height: 20),
            const Text(
                'O familiar vê os carimbos, mas não pode carimbar no seu lugar.',
                style: apoio),
          ],
        ),
      ),
    ]);
  }
}

// ───────────────────────────── Ajustes

class Ajustes extends StatefulWidget {
  const Ajustes({super.key, this.avisos});
  final Avisos? avisos;
  @override
  State<Ajustes> createState() => _AjustesState();
}

class _AjustesState extends State<Ajustes> {
  bool? _permitido;

  @override
  void initState() {
    super.initState();
    widget.avisos?.permitido().then((v) {
      if (mounted) setState(() => _permitido = v);
    });
  }

  Future<bool> _confirma(String t, String corpo, String acao) async =>
      await showDialog<bool>(
        context: context,
        builder: (d) => AlertDialog(
          title: Text(t, style: titulo(28)),
          content: Text(corpo),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(d, false),
                child: const Text('Cancelar')),
            TextButton(
                style: TextButton.styleFrom(foregroundColor: Cor.atraso),
                onPressed: () => Navigator.pop(d, true),
                child: Text(acao)),
          ],
        ),
      ) ??
      false;

  @override
  Widget build(BuildContext context) {
    final cad = Dados.de(context);
    return Column(children: [
      const Capa(titulo_: 'Ajustes'),
      Expanded(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 96),
          children: [
            Text('Tamanho do texto', style: titulo(26)),
            const SizedBox(height: 10),
            Wrap(spacing: 10, runSpacing: 10, children: [
              for (final (n, v) in const [
                ('Normal', 1.0),
                ('Grande', 1.2),
                ('Maior', 1.4)
              ])
                Opcao(n,
                    marcada: cad.escalaTexto == v,
                    aoTocar: () => cad.definirEscala(v)),
            ]),
            const SizedBox(height: 32),
            Text('Avisos na hora', style: titulo(26)),
            const SizedBox(height: 6),
            Text(!Avisos.suportado
                ? 'Os avisos funcionam no app para Android.'
                : _permitido ?? false
                    ? 'Ligados. O app avisa na hora e mais uma vez 10 minutos depois.'
                    : 'Desligados. Sem eles, o app não consegue avisar na hora.'),
            if (Avisos.suportado && !(_permitido ?? true)) ...[
              const SizedBox(height: 10),
              FilledButton(
                  onPressed: () async {
                    final ok =
                        await widget.avisos?.pedirPermissao() ?? false;
                    if (!context.mounted) return;
                    setState(() => _permitido = ok);
                    if (!ok) {
                      _aviso(context,
                          'Para ligar, abra as configurações do Android, em Apps, Carimbo, Notificações.');
                    }
                  },
                  child: const Text('Ligar avisos')),
            ],
            const SizedBox(height: 32),
            Text('Seus dados', style: titulo(26)),
            const SizedBox(height: 6),
            const Text('Tudo fica só neste aparelho.'),
            const SizedBox(height: 10),
            OutlinedButton(
                onPressed: () async {
                  if (await _confirma(
                      'Trocar pelos dados de exemplo?',
                      'Seus lembretes e carimbos atuais serão apagados.',
                      'Trocar')) {
                    cad.carregarExemplo();
                  }
                },
                child: const Text('Carregar dados de exemplo')),
            const SizedBox(height: 10),
            OutlinedButton(
                style: OutlinedButton.styleFrom(
                    foregroundColor: Cor.atraso,
                    side: const BorderSide(color: Cor.atraso, width: 2)),
                onPressed: () async {
                  if (await _confirma(
                      'Apagar tudo?',
                      'Lembretes e carimbos serão apagados. Não dá para desfazer.',
                      'Apagar')) {
                    cad.apagarTudo();
                  }
                },
                child: const Text('Apagar tudo')),
            const SizedBox(height: 32),
            const Text(
                'Carimbo 1.0. Protótipo de portfólio de Derik. Não substitui orientação médica nem deve ser o único controle dos seus remédios.',
                style: apoio),
          ],
        ),
      ),
    ]);
  }
}

class Opcao extends StatelessWidget {
  const Opcao(this.texto,
      {super.key, required this.marcada, required this.aoTocar});
  final String texto;
  final bool marcada;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        selected: marcada,
        child: Material(
          color: marcada ? Cor.tinta : Cor.clara,
          shape: const StadiumBorder(
              side: BorderSide(color: Cor.tinta, width: 1.5)),
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: aoTocar,
            child: Container(
              constraints: const BoxConstraints(minHeight: 56, minWidth: 56),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: Text(texto,
                    style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: marcada ? Cor.cartao : Cor.tinta)),
              ),
            ),
          ),
        ),
      );
}

// ───────────────────────────── Novo lembrete

void abrirFormulario(BuildContext c, [Lembrete? l]) {
  ScaffoldMessenger.of(c).clearSnackBars();
  Navigator.of(c).push(
      MaterialPageRoute<void>(builder: (_) => Formulario(original: l)));
}

class Formulario extends StatefulWidget {
  const Formulario({super.key, this.original});
  final Lembrete? original;
  @override
  State<Formulario> createState() => _FormularioState();
}

class _FormularioState extends State<Formulario> {
  late final o = widget.original;
  late Tipo _tipo = o?.tipo ?? Tipo.remedio;
  late final _nome = TextEditingController(text: o?.nome);
  late final _detalhe = TextEditingController(text: o?.detalhe);
  late final _local = TextEditingController(text: o?.local);
  late String? _hora = o?.hora;
  late Set<int> _dias = {...o?.dias ?? const {1, 2, 3, 4, 5, 6, 7}};
  late DateTime? _data = o?.data == null ? null : DateTime.parse(o!.data!);
  bool _tentou = false;

  bool get _unica => _tipo == Tipo.consulta;

  @override
  void dispose() {
    _nome.dispose();
    _detalhe.dispose();
    _local.dispose();
    super.dispose();
  }

  void _salvar(Caderneta cad) {
    setState(() => _tentou = true);
    if (_nome.text.trim().isEmpty ||
        _hora == null ||
        (_unica ? _data == null : _dias.isEmpty)) {
      return;
    }
    final hoje = chaveDia(cad.agora());
    final data = _unica ? chaveDia(_data!) : null;
    final l = Lembrete(
      id: o?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      tipo: _tipo,
      nome: _nome.text.trim(),
      detalhe: _detalhe.text.trim(),
      local: _local.text.trim(),
      hora: _hora!,
      dias: _unica ? const {} : _dias,
      data: data,
      criado: o?.criado ?? hoje,
    );
    cad.guardar(l);
    Navigator.of(context).pop();
    _aviso(
        context,
        _unica
            ? '${l.nome}: ${semanaLonga[_data!.weekday - 1]}, ${dataCurta(_data!)}, às ${l.hora}'
            : '${l.nome}: ${_dias.length == 7 ? 'todo dia' : _nomesDias()}, às ${l.hora}');
  }

  String _nomesDias() =>
      (_dias.toList()..sort()).map((d) => semanaCurta[d - 1]).join(', ');

  Widget _botao(String texto, IconData i, VoidCallback t, {String? erro}) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            backgroundColor: Colors.white,
            alignment: Alignment.centerLeft,
            minimumSize: const Size.fromHeight(60),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
            side: BorderSide(
                color: erro == null ? Cor.tinta : Cor.atraso, width: 1.5),
            textStyle: const TextStyle(
                fontFamily: 'Atkinson Hyperlegible', fontSize: 18),
          ),
          onPressed: t,
          icon: Icon(i),
          label: Text(texto),
        ),
        if (erro != null)
          Padding(
            padding: const EdgeInsets.only(top: 6, left: 16),
            child: Text(erro,
                style: const TextStyle(fontSize: 16, color: Cor.atraso)),
          ),
      ]);

  @override
  Widget build(BuildContext context) {
    final cad = Dados.de(context);
    final (rNome, eNome, rDet, eDet, rLoc) = switch (_tipo) {
      Tipo.remedio => ('Nome do remédio', 'Ex.: Losartana 50 mg', 'Quanto tomar', 'Ex.: 1 comprimido branco', 'Onde fica guardado'),
      Tipo.treino => ('Qual treino', 'Ex.: Caminhada leve', 'Quanto tempo', 'Ex.: 20 minutos', 'Onde'),
      Tipo.consulta => ('Com quem é a consulta', 'Ex.: Cardiologista', 'O que levar', 'Ex.: Exames de sangue', 'Endereço'),
      Tipo.refeicao => ('Qual refeição', 'Ex.: Almoço', 'Observação', 'Ex.: Sem sal extra', 'Onde'),
      Tipo.agua => ('Nome do lembrete', 'Ex.: Água ao acordar', 'Quanto beber', 'Ex.: 1 copo', 'Onde'),
    };
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Cor.cartao,
        surfaceTintColor: Colors.transparent,
        toolbarHeight: 72,
        title: Text(o == null ? 'Novo lembrete' : 'Editar lembrete',
            style: titulo(32)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Campo(
                'Tipo',
                Wrap(spacing: 10, runSpacing: 10, children: [
                  for (final t in Tipo.values)
                    Opcao(t.rotulo,
                        marcada: _tipo == t,
                        aoTocar: () => setState(() => _tipo = t)),
                ])),
            Campo(
                rNome,
                TextField(
                    key: const Key('nome'),
                    controller: _nome,
                    textCapitalization: TextCapitalization.sentences,
                    style: const TextStyle(fontSize: 19),
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                        hintText: eNome,
                        errorText: _tentou && _nome.text.trim().isEmpty
                            ? 'Escreva um nome'
                            : null))),
            Campo(
                '$rDet (opcional)',
                TextField(
                    controller: _detalhe,
                    textCapitalization: TextCapitalization.sentences,
                    style: const TextStyle(fontSize: 19),
                    decoration: InputDecoration(hintText: eDet))),
            if (_unica)
              Campo(
                  'Data',
                  _botao(
                      _data == null
                          ? 'Escolher o dia'
                          : '${semanaLonga[_data!.weekday - 1]}, ${_data!.day} de ${meses[_data!.month - 1]}',
                      Icons.calendar_today_outlined, () async {
                    final hoje = soDia(cad.agora());
                    final d = await showDatePicker(
                        context: context,
                        initialDate: _data != null && !_data!.isBefore(hoje)
                            ? _data!
                            : hoje,
                        firstDate: hoje,
                        lastDate: maisDias(hoje, 730));
                    if (d != null && mounted) setState(() => _data = d);
                  },
                      erro: _tentou && _data == null
                          ? 'Escolha o dia da consulta'
                          : null))
            else
              Campo(
                  'Dias',
                  Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(spacing: 8, runSpacing: 8, children: [
                          Opcao('Todo dia',
                              marcada: _dias.length == 7,
                              aoTocar: () => setState(() =>
                                  _dias = _dias.length == 7
                                      ? {}
                                      : {1, 2, 3, 4, 5, 6, 7})),
                          for (var d = 1; d <= 7; d++)
                            Opcao(semanaCurta[d - 1],
                                marcada: _dias.length < 7 && _dias.contains(d),
                                aoTocar: () => setState(() {
                                      if (_dias.length == 7) {
                                        _dias = {d};
                                      } else if (!_dias.remove(d)) {
                                        _dias.add(d);
                                      }
                                    })),
                        ]),
                        if (_tentou && _dias.isEmpty)
                          const Padding(
                            padding: EdgeInsets.only(top: 6),
                            child: Text('Escolha pelo menos um dia',
                                style: TextStyle(
                                    fontSize: 16, color: Cor.atraso)),
                          ),
                      ])),
            Campo(
                'Horário',
                _botao(_hora ?? 'Escolher a hora', Icons.schedule, () async {
                  final base = _hora == null
                      ? const TimeOfDay(hour: 8, minute: 0)
                      : TimeOfDay(
                          hour: int.parse(_hora!.substring(0, 2)),
                          minute: int.parse(_hora!.substring(3)));
                  final h = await showTimePicker(
                      context: context,
                      initialTime: base,
                      initialEntryMode: TimePickerEntryMode.input);
                  if (h != null && mounted) {
                    setState(
                        () => _hora = '${dois(h.hour)}:${dois(h.minute)}');
                  }
                }, erro: _tentou && _hora == null ? 'Escolha a hora' : null)),
            Campo(
                '$rLoc (opcional)',
                TextField(
                    controller: _local,
                    textCapitalization: TextCapitalization.sentences,
                    style: const TextStyle(fontSize: 19))),
            FilledButton(
                onPressed: () => _salvar(cad),
                child: const Text('Salvar lembrete')),
            if (o != null) ...[
              const SizedBox(height: 10),
              TextButton(
                  style: TextButton.styleFrom(foregroundColor: Cor.atraso),
                  onPressed: () async {
                    final ok = await showDialog<bool>(
                      context: context,
                      builder: (d) => AlertDialog(
                        title: Text('Excluir ${o!.nome}?', style: titulo(28)),
                        content: const Text(
                            'O lembrete e os carimbos dele serão apagados.'),
                        actions: [
                          TextButton(
                              onPressed: () => Navigator.pop(d, false),
                              child: const Text('Cancelar')),
                          TextButton(
                              style: TextButton.styleFrom(
                                  foregroundColor: Cor.atraso),
                              onPressed: () => Navigator.pop(d, true),
                              child: const Text('Excluir')),
                        ],
                      ),
                    );
                    if (ok == true && context.mounted) {
                      cad.apagar(o!);
                      Navigator.of(context).pop();
                    }
                  },
                  child: const Text('Excluir lembrete')),
            ],
          ]),
        ),
      ),
    );
  }
}
