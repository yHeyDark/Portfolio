import 'package:carimbo/avisos.dart';
import 'package:carimbo/dados.dart';
import 'package:carimbo/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  var agora = DateTime(2026, 12, 22, 9, 41);
  late Caderneta cad;

  Future<Caderneta> nova() async =>
      Caderneta(await SharedPreferences.getInstance(), relogio: () => agora);
  Lembrete achar(String id) => cad.lembretes.firstWhere((l) => l.id == id);

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    for (final (nome, arquivos) in const [
      ('Barlow Condensed', ['barlow-condensed-500', 'barlow-condensed-700', 'barlow-condensed-800']),
      ('Atkinson Hyperlegible', ['atkinson-hyperlegible-400', 'atkinson-hyperlegible-700']),
    ]) {
      final f = FontLoader(nome);
      for (final a in arquivos) {
        f.addFont(rootBundle.load('assets/fonts/$a.ttf'));
      }
      await f.load();
    }
  });

  setUp(() async {
    agora = DateTime(2026, 12, 22, 9, 41);
    SharedPreferences.setMockInitialValues({});
    cad = await nova();
    cad.carregarExemplo();
  });

  Future<void> abrir(WidgetTester t,
      {Size tam = const Size(360, 740), double escala = 1}) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = tam;
    addTearDown(t.view.reset);
    cad.definirEscala(escala);
    await t.pumpWidget(CarimboApp(cad));
    await t.pump(const Duration(milliseconds: 600));
  }

  test('a mesma dose não é carimbada duas vezes', () {
    final l = achar('ex-caminhada');
    expect(cad.carimbar(l, agora), isTrue);
    agora = agora.add(const Duration(minutes: 20));
    expect(cad.carimbar(l, agora), isFalse);
    expect(cad.registro(l, agora)!.hora, '09:41');
  });

  test('atraso começa depois de 30 minutos e adiar empurra o horário', () {
    final l = achar('ex-caminhada');
    agora = DateTime(2026, 12, 22, 11, 0);
    expect(cad.estado(l, agora), Estado.pendente);
    agora = DateTime(2026, 12, 22, 11, 1);
    expect(cad.estado(l, agora), Estado.atrasado);
    cad.adiar(l, agora, 15);
    expect(cad.estado(l, agora), Estado.adiado);
    expect(horaDe(cad.horarioEfetivo(l, agora)), '11:16');
  });

  test('os dados voltam depois de fechar o app', () async {
    final l = achar('ex-almoco');
    cad.pular(l, agora, 'Outro motivo');
    final outra = await nova();
    expect(outra.nome, 'Lurdes');
    expect(outra.lembretes.length, 5);
    expect(outra.registro(l, agora)!.motivo, 'Outro motivo');
  });

  test('dado ilegível não trava o app e fica guardado em cópia', () async {
    SharedPreferences.setMockInitialValues({'carimbo.v1': '{quebrado'});
    final p = await SharedPreferences.getInstance();
    expect(Caderneta(p).nome, '');
    expect(p.getString('carimbo.v1.copia'), '{quebrado');
  });

  test('avisos: só no futuro, sem os já carimbados, dentro do limite', () {
    final l = achar('ex-caminhada');
    bool tem(String c) => proximosAvisos(cad).any((a) => a.carga == c);
    final k = Caderneta.chave(l, agora);
    expect(tem(k), isTrue);
    cad.carimbar(l, agora);
    expect(tem(k), isFalse);
    expect(tem(Caderneta.chave(l, maisDias(agora, 1))), isTrue);
    expect(proximosAvisos(cad).every((a) => a.quando.isAfter(agora)), isTrue);
    for (var i = 0; i < 60; i++) {
      cad.guardar(Lembrete(id: 'x$i', tipo: Tipo.agua, nome: 'x', hora: '13:00', criado: '2026-12-22'));
    }
    expect(proximosAvisos(cad).length, lessThanOrEqualTo(400));
  });

  test('consulta distante também gera aviso', () {
    cad.guardar(Lembrete(id: 'c', tipo: Tipo.consulta, nome: 'Cardiologista', hora: '15:00', data: '2027-03-05', dias: {}, criado: '2026-12-22'));
    expect(proximosAvisos(cad).where((a) => a.carga == 'c|2027-03-05').length, 2);
  });

  testWidgets('T1 carimbar: um toque a partir de Hoje, e desfazer', (t) async {
    await abrir(t);
    expect(find.text('2 de 5 carimbados'), findsOneWidget);
    await t.tap(find.text('Treinei'));
    await t.pumpAndSettle();
    expect(find.text('3 de 5 carimbados'), findsOneWidget);
    await t.tap(find.text('Desfazer'));
    await t.pump(const Duration(milliseconds: 800));
    expect(find.text('2 de 5 carimbados'), findsOneWidget);
  });

  testWidgets('toque duplo não carimba o lembrete seguinte', (t) async {
    await abrir(t);
    await t.tap(find.text('Treinei'));
    await t.pumpAndSettle();
    await t.tap(find.text('Comi'));
    await t.pumpAndSettle();
    expect(find.text('Ainda não é a hora'), findsOneWidget);
    expect(cad.registro(achar('ex-almoco'), agora), isNull);
    await t.tap(find.text('Carimbar agora'));
    await t.pumpAndSettle();
    expect(cad.registro(achar('ex-almoco'), agora), isNotNull);
  });

  testWidgets('T2 adiar 15 minutos: dois toques', (t) async {
    await abrir(t);
    await t.tap(find.text('Adiar'));
    await t.pumpAndSettle();
    await t.tap(find.text('15 minutos (09:56)'));
    await t.pump(const Duration(milliseconds: 800));
    expect(horaDe(cad.horarioEfetivo(achar('ex-caminhada'), agora)), '09:56');
  });

  testWidgets('T3 conferir ontem à noite: dois toques', (t) async {
    await abrir(t);
    await t.tap(find.text('Caderneta'));
    await t.pumpAndSettle();
    await t.tap(find.text('21'));
    await t.pumpAndSettle();
    expect(find.text('Ontem, 21/12'), findsOneWidget);
    await t.scrollUntilVisible(find.text('Metformina 850 mg'), 200,
        scrollable: find.byType(Scrollable).first);
    expect(find.textContaining('Sim, carimbado às 20:'), findsOneWidget);
  });

  testWidgets('T4 cadastrar consulta na sexta às 15h', (t) async {
    await abrir(t);
    await t.scrollUntilVisible(find.text('Novo lembrete'), 200,
        scrollable: find.byType(Scrollable).first);
    await t.ensureVisible(find.text('Novo lembrete'));
    await t.pumpAndSettle();
    await t.tap(find.text('Novo lembrete'));
    await t.pumpAndSettle();
    await t.tap(find.text('Consulta'));
    await t.enterText(find.byKey(const Key('nome')), 'Cardiologista');
    await t.pumpAndSettle();
    await t.ensureVisible(find.text('Escolher o dia'));
    await t.tap(find.text('Escolher o dia'));
    await t.pumpAndSettle();
    await t.tap(find.text('25'));
    await t.tap(find.text('OK'));
    await t.pumpAndSettle();
    expect(find.text('sexta, 25 de dezembro'), findsOneWidget);
    await t.ensureVisible(find.text('Escolher a hora'));
    await t.tap(find.text('Escolher a hora'));
    await t.pumpAndSettle();
    final campos = find.descendant(
        of: find.byType(Dialog), matching: find.byType(TextField));
    await t.enterText(campos.first, '15');
    await t.enterText(campos.last, '00');
    await t.tap(find.text('OK'));
    await t.pumpAndSettle();
    await t.ensureVisible(find.text('Salvar lembrete'));
    await t.tap(find.text('Salvar lembrete'));
    await t.pump(const Duration(seconds: 1));
    final l = cad.lembretes.last;
    expect((l.nome, l.data, l.hora), ('Cardiologista', '2026-12-25', '15:00'));
  });

  testWidgets('T5 família aponta o atrasado', (t) async {
    agora = DateTime(2026, 12, 22, 20, 45);
    await abrir(t);
    await t.tap(find.text('Família'));
    await t.pumpAndSettle();
    await t.scrollUntilVisible(
        find.text('Metformina 850 mg, das 20:00, sem carimbo'), 100,
        scrollable: find.byType(Scrollable).first);
  });

  for (final (tam, escala) in const [
    (Size(320, 600), 1.0),
    (Size(360, 740), 1.4),
    (Size(320, 600), 1.4),
  ]) {
    testWidgets('sem estouro em ${tam.width.toInt()} px, texto x$escala',
        (t) async {
      await abrir(t, tam: tam, escala: escala);
      for (final aba in ['Caderneta', 'Família', 'Ajustes', 'Hoje']) {
        await t.tap(find.descendant(
            of: find.byType(NavigationBar), matching: find.text(aba)));
        await t.pumpAndSettle();
        await t.drag(find.byType(ListView), const Offset(0, -900));
        await t.pumpAndSettle();
        expect(t.takeException(), isNull, reason: aba);
      }
      await t.scrollUntilVisible(find.text('Novo lembrete'), 200,
          scrollable: find.byType(Scrollable).first);
      await t.ensureVisible(find.text('Novo lembrete'));
      await t.pumpAndSettle();
      await t.tap(find.text('Novo lembrete'));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      await t.tap(find.byType(BackButton));
      await t.pumpAndSettle();
      await t.scrollUntilVisible(find.text('Almoço'), -100,
          scrollable: find.byType(Scrollable).first);
      await t.ensureVisible(find.text('Almoço'));
      await t.pumpAndSettle();
      await t.tap(find.text('Almoço'));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('alvos de toque e contraste', (t) async {
    final s = t.ensureSemantics();
    await abrir(t);
    await expectLater(t, meetsGuideline(androidTapTargetGuideline));
    await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(t, meetsGuideline(textContrastGuideline));
    s.dispose();
  });
}
