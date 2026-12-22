import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Tipo do lembrete. O verbo é o que aparece no carimbo.
enum Tipo {
  remedio('Remédio', 'Tomei'),
  treino('Treino', 'Treinei'),
  consulta('Consulta', 'Fui'),
  refeicao('Refeição', 'Comi'),
  agua('Água', 'Bebi');

  const Tipo(this.rotulo, this.verbo);
  final String rotulo;
  final String verbo;
}

enum Estado { pendente, atrasado, adiado, feito, pulado, esquecido }

const semanaCurta = ['seg', 'ter', 'qua', 'qui', 'sex', 'sáb', 'dom'];
const semanaLonga = [
  'segunda', 'terça', 'quarta', 'quinta', 'sexta', 'sábado', 'domingo', //
];
const meses = [
  'janeiro', 'fevereiro', 'março', 'abril', 'maio', 'junho', 'julho', //
  'agosto', 'setembro', 'outubro', 'novembro', 'dezembro',
];

String dois(int n) => n.toString().padLeft(2, '0');
String chaveDia(DateTime d) => '${d.year}-${dois(d.month)}-${dois(d.day)}';
String horaDe(DateTime d) => '${dois(d.hour)}:${dois(d.minute)}';
DateTime soDia(DateTime d) => DateTime(d.year, d.month, d.day);
DateTime maisDias(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);
String dataCurta(DateTime d) => '${dois(d.day)}/${dois(d.month)}';

class Lembrete {
  Lembrete({
    required this.id,
    required this.tipo,
    required this.nome,
    this.detalhe = '',
    this.local = '',
    required this.hora,
    this.dias = const {1, 2, 3, 4, 5, 6, 7},
    this.data,
    required this.criado,
  });

  factory Lembrete.deJson(Map<String, dynamic> j) => Lembrete(
        id: j['id'] as String,
        tipo: Tipo.values.byName(j['tipo'] as String),
        nome: j['nome'] as String,
        detalhe: (j['detalhe'] as String?) ?? '',
        local: (j['local'] as String?) ?? '',
        hora: j['hora'] as String,
        dias: ((j['dias'] as List?) ?? const []).cast<int>().toSet(),
        data: j['data'] as String?,
        criado: j['criado'] as String,
      );

  final String id;
  final Tipo tipo;
  final String nome;
  final String detalhe;

  /// Onde está guardado, ou o endereço da consulta.
  final String local;
  final String hora;

  /// Dias da semana (1 = segunda). Ignorado quando há [data].
  final Set<int> dias;

  /// Data única (aaaa-mm-dd), para consultas.
  final String? data;
  final String criado;

  bool valeEm(DateTime d) {
    final k = chaveDia(d);
    if (k.compareTo(criado) < 0) return false;
    return data != null ? data == k : dias.contains(d.weekday);
  }

  DateTime quando(DateTime dia) => DateTime(
        dia.year, dia.month, dia.day, //
        int.parse(hora.substring(0, 2)), int.parse(hora.substring(3)),
      );

  Map<String, dynamic> paraJson() => {
        'id': id,
        'tipo': tipo.name,
        'nome': nome,
        'detalhe': detalhe,
        'local': local,
        'hora': hora,
        'dias': dias.toList(),
        'data': data,
        'criado': criado,
      };
}

class Registro {
  Registro({required this.pulado, required this.hora, this.motivo = ''});
  factory Registro.deJson(Map<String, dynamic> j) => Registro(
        pulado: j['pulado'] as bool,
        hora: j['hora'] as String,
        motivo: (j['motivo'] as String?) ?? '',
      );

  final bool pulado;
  final String hora;
  final String motivo;

  Map<String, dynamic> paraJson() =>
      {'pulado': pulado, 'hora': hora, 'motivo': motivo};
}

/// Tudo fica no aparelho, em um único JSON. Nada é enviado.
class Caderneta extends ChangeNotifier {
  Caderneta(this._prefs, {DateTime Function()? relogio})
      : agora = relogio ?? DateTime.now {
    _ler();
  }

  static const _chave = 'carimbo.v1';
  static const tolerancia = Duration(minutes: 30);

  final SharedPreferences _prefs;
  final DateTime Function() agora;

  /// Chamado depois de cada mudança, para refazer as notificações.
  VoidCallback? aoMudar;

  String nome = '';
  double escalaTexto = 1;
  final List<Lembrete> lembretes = [];
  final Map<String, Registro> registros = {};
  final Map<String, DateTime> adiados = {};

  static String chave(Lembrete l, DateTime dia) => '${l.id}|${chaveDia(dia)}';

  void _ler() {
    final bruto = _prefs.getString(_chave);
    if (bruto == null) return;
    try {
      final j = jsonDecode(bruto) as Map<String, dynamic>;
      nome = (j['nome'] as String?) ?? '';
      escalaTexto = ((j['escala'] as num?) ?? 1).toDouble();
      for (final e in j['lembretes'] as List) {
        lembretes.add(Lembrete.deJson(e as Map<String, dynamic>));
      }
      (j['registros'] as Map<String, dynamic>).forEach((k, v) =>
          registros[k] = Registro.deJson(v as Map<String, dynamic>));
      (j['adiados'] as Map<String, dynamic>)
          .forEach((k, v) => adiados[k] = DateTime.parse(v as String));
    } catch (_) {
      // Dado ilegível: guarda uma cópia e segue, em vez de travar o app.
      _prefs.setString('$_chave.copia', bruto);
    }
  }

  void _salvar() {
    _prefs.setString(
      _chave,
      jsonEncode({
        'nome': nome,
        'escala': escalaTexto,
        'lembretes': [for (final l in lembretes) l.paraJson()],
        'registros': registros.map((k, v) => MapEntry(k, v.paraJson())),
        'adiados': adiados.map((k, v) => MapEntry(k, v.toIso8601String())),
      }),
    );
    notifyListeners();
    aoMudar?.call();
  }

  /// Redesenha quando o tempo passa (atraso, virada do dia).
  void tique() => notifyListeners();

  void definirNome(String n) {
    nome = n.trim();
    _salvar();
  }

  void definirEscala(double e) {
    escalaTexto = e;
    _salvar();
  }

  void guardar(Lembrete l) {
    final i = lembretes.indexWhere((e) => e.id == l.id);
    i < 0 ? lembretes.add(l) : lembretes[i] = l;
    _salvar();
  }

  void apagar(Lembrete l) {
    lembretes.removeWhere((e) => e.id == l.id);
    registros.removeWhere((k, _) => k.startsWith('${l.id}|'));
    adiados.removeWhere((k, _) => k.startsWith('${l.id}|'));
    _salvar();
  }

  void apagarTudo() {
    nome = '';
    escalaTexto = 1;
    lembretes.clear();
    registros.clear();
    adiados.clear();
    _salvar();
  }

  List<Lembrete> doDia(DateTime dia) =>
      lembretes.where((l) => l.valeEm(dia)).toList()
        ..sort((a, b) => a.hora.compareTo(b.hora));

  Registro? registro(Lembrete l, DateTime dia) => registros[chave(l, dia)];

  /// Devolve false se já havia registro: a mesma dose não é carimbada 2 vezes.
  bool carimbar(Lembrete l, DateTime dia) =>
      _registrar(l, dia, Registro(pulado: false, hora: horaDe(agora())));

  bool pular(Lembrete l, DateTime dia, String motivo) => _registrar(
      l, dia, Registro(pulado: true, hora: horaDe(agora()), motivo: motivo));

  bool _registrar(Lembrete l, DateTime dia, Registro r) {
    final k = chave(l, dia);
    if (registros.containsKey(k)) return false;
    registros[k] = r;
    adiados.remove(k);
    _salvar();
    return true;
  }

  void desfazer(Lembrete l, DateTime dia) {
    registros.remove(chave(l, dia));
    _salvar();
  }

  void adiar(Lembrete l, DateTime dia, int minutos) {
    adiados[chave(l, dia)] = agora().add(Duration(minutes: minutos));
    _salvar();
  }

  DateTime horarioEfetivo(Lembrete l, DateTime dia) =>
      adiados[chave(l, dia)] ?? l.quando(dia);

  Estado estado(Lembrete l, DateTime dia) {
    final r = registro(l, dia);
    if (r != null) return r.pulado ? Estado.pulado : Estado.feito;
    final n = agora();
    if (soDia(dia).isBefore(soDia(n))) return Estado.esquecido;
    final limite = horarioEfetivo(l, dia).add(tolerancia);
    if (n.isAfter(limite)) return Estado.atrasado;
    final a = adiados[chave(l, dia)];
    return a != null && a.isAfter(n) ? Estado.adiado : Estado.pendente;
  }

  /// O primeiro sem carimbo de hoje, pela hora que vale agora.
  Lembrete? get proximo {
    final hoje = agora();
    final abertos = doDia(hoje).where((l) => registro(l, hoje) == null).toList()
      ..sort((a, b) =>
          horarioEfetivo(a, hoje).compareTo(horarioEfetivo(b, hoje)));
    return abertos.isEmpty ? null : abertos.first;
  }

  int feitosEm(DateTime dia) =>
      doDia(dia).where((l) => registro(l, dia)?.pulado == false).length;

  /// Resposta em palavras para "será que eu já tomei?".
  String frase(Lembrete l, DateTime dia) {
    final r = registro(l, dia);
    return switch (estado(l, dia)) {
      Estado.feito => 'Sim, carimbado às ${r!.hora}.',
      Estado.pulado =>
        'Pulado às ${r!.hora}${r.motivo.isEmpty ? '' : ': ${r.motivo.toLowerCase()}'}.',
      Estado.esquecido => 'Sem carimbo. Previsto para ${l.hora}.',
      Estado.atrasado => 'Ainda não. Estava previsto para ${l.hora}.',
      Estado.adiado =>
        'Ainda não. Adiado para ${horaDe(horarioEfetivo(l, dia))}.',
      Estado.pendente => 'Ainda não. Previsto para ${l.hora}.',
    };
  }

  String resumoDaSemana() {
    final hoje = agora();
    final b = StringBuffer(
        'Caderneta de ${nome.isEmpty ? 'lembretes' : nome}, ${dataCurta(maisDias(hoje, -6))} a ${dataCurta(hoje)}\n');
    for (var i = 6; i >= 0; i--) {
      final d = maisDias(hoje, -i);
      final itens = doDia(d);
      if (itens.isEmpty) continue;
      b.writeln('\n${semanaLonga[d.weekday - 1]}, ${dataCurta(d)}');
      for (final l in itens) {
        b.writeln('- ${l.hora} ${l.nome}: ${frase(l, d)}');
      }
    }
    return b.toString();
  }

  /// Semana fictícia da Dona Lurdes, a persona do estudo de caso.
  void carregarExemplo() {
    final hoje = soDia(agora());
    final inicio = chaveDia(maisDias(hoje, -6));
    Lembrete n(String id, Tipo t, String nome, String det, String loc,
            String hora) =>
        Lembrete(
            id: id, tipo: t, nome: nome, detalhe: det, local: loc, //
            hora: hora, criado: inicio);
    nome = 'Lurdes';
    lembretes
      ..clear()
      ..addAll([
        n('ex-agua', Tipo.agua, 'Água ao acordar', '1 copo', '', '07:00'),
        n('ex-losartana', Tipo.remedio, 'Losartana 50 mg',
            '1 comprimido branco e redondo', 'Caixa azul, na gaveta da cozinha',
            '08:00'),
        n('ex-caminhada', Tipo.treino, 'Caminhada leve', '20 minutos', 'Praça',
            '10:30'),
        n('ex-almoco', Tipo.refeicao, 'Almoço', 'Sem sal extra', '', '12:00'),
        n('ex-metformina', Tipo.remedio, 'Metformina 850 mg',
            '1 comprimido, com o jantar', 'Caixa azul, na gaveta da cozinha',
            '20:00'),
      ]);
    registros.clear();
    adiados.clear();
    for (var i = 6; i >= 1; i--) {
      final d = maisDias(hoje, -i);
      for (final (j, l) in lembretes.indexed) {
        if (i == 5 && l.id == 'ex-metformina') continue;
        final k = chave(l, d);
        registros[k] = i == 4 && l.id == 'ex-caminhada'
            ? Registro(pulado: true, hora: '10:41', motivo: 'Chuva')
            : Registro(
                pulado: false,
                hora: horaDe(l
                    .quando(d)
                    .add(Duration(minutes: (i * 3 + j * 5) % 13))));
      }
    }
    for (final l in lembretes.take(2)) {
      if (l.quando(hoje).isBefore(agora())) {
        registros[chave(l, hoje)] = Registro(
            pulado: false,
            hora: horaDe(l.quando(hoje).add(const Duration(minutes: 2))));
      }
    }
    _salvar();
  }
}

class Dados extends InheritedNotifier<Caderneta> {
  const Dados({super.key, required Caderneta caderneta, required super.child})
      : super(notifier: caderneta);

  static Caderneta de(BuildContext c) =>
      c.dependOnInheritedWidgetOfExactType<Dados>()!.notifier!;
}
