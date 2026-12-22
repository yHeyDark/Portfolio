import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdados;
import 'package:timezone/timezone.dart' as tz;

import 'dados.dart';

/// Um aviso a agendar.
typedef Aviso = ({DateTime quando, String titulo, String corpo, String carga});

/// Lista os próximos avisos. O Android limita os alarmes por app (500),
/// então são agendadas até duas semanas e a lista é refeita a cada uso.
List<Aviso> proximosAvisos(Caderneta c, {int teto = 400}) {
  final agora = c.agora();
  final porDia = c.lembretes.isEmpty ? 1 : c.lembretes.length * 2;
  final dias = (teto ~/ porDia).clamp(1, 14);
  final saida = <Aviso>[];
  void junta(Lembrete l, DateTime d) {
    if (c.registro(l, d) != null) return;
    final base = c.horarioEfetivo(l, d);
    final carga = Caderneta.chave(l, d);
    final corpo = [l.detalhe, l.local].where((s) => s.isNotEmpty).join('. ');
    if (base.isAfter(agora)) {
      saida.add((
        quando: base,
        titulo: '${l.hora} ${l.nome}',
        corpo: corpo,
        carga: carga
      ));
    }
    final reforco = base.add(const Duration(minutes: 10));
    if (reforco.isAfter(agora)) {
      saida.add((
        quando: reforco,
        titulo: 'Ainda sem carimbo: ${l.nome}',
        corpo: corpo,
        carga: carga
      ));
    }
  }

  for (var i = 0; i < dias; i++) {
    final d = maisDias(agora, i);
    for (final l in c.doDia(d)) {
      junta(l, d);
    }
  }
  // Consultas marcadas para depois da janela também entram.
  for (final l in c.lembretes.where((l) => l.data != null)) {
    final d = DateTime.parse(l.data!);
    if (d.isAfter(maisDias(agora, dias - 1))) junta(l, d);
  }
  saida.sort((a, b) => a.quando.compareTo(b.quando));
  return saida.take(teto).toList();
}

class Avisos {
  Avisos(this.caderneta, this.aoTocar);

  final Caderneta caderneta;

  /// Recebe a carga (lembrete|dia) e a ação ('carimbar', 'adiar' ou nula).
  final void Function(String carga, String? acao) aoTocar;

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _pronto = false;
  bool _ocupado = false;
  bool _denovo = false;

  static bool get suportado =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

  Future<void> iniciar() async {
    if (!suportado) return;
    try {
      tzdados.initializeTimeZones();
      final zona = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zona.identifier));
      await _plugin.initialize(
        settings: const InitializationSettings(
            android: AndroidInitializationSettings('ic_stat_carimbo')),
        onDidReceiveNotificationResponse: (r) {
          if (r.payload != null) aoTocar(r.payload!, r.actionId);
        },
      );
      _pronto = true;
      final inicio = await _plugin.getNotificationAppLaunchDetails();
      final r = inicio?.notificationResponse;
      if ((inicio?.didNotificationLaunchApp ?? false) && r?.payload != null) {
        aoTocar(r!.payload!, r.actionId);
      }
      await refazer();
    } catch (e) {
      debugPrint('Avisos indisponíveis: $e');
    }
  }

  Future<bool> permitido() async =>
      _pronto && (await _android?.areNotificationsEnabled() ?? false);

  Future<bool> pedirPermissao() async {
    if (!_pronto) return false;
    final ok = await _android?.requestNotificationsPermission() ?? false;
    await refazer();
    return ok;
  }

  Future<void> refazer() async {
    if (!_pronto) return;
    if (_ocupado) {
      _denovo = true;
      return;
    }
    _ocupado = true;
    try {
      do {
        _denovo = false;
        await _plugin.cancelAll();
        final exato =
            await _android?.canScheduleExactNotifications() ?? false;
        for (final (i, a) in proximosAvisos(caderneta).indexed) {
          if (_denovo) break;
          await _plugin.zonedSchedule(
            id: i,
            title: a.titulo,
            body: a.corpo.isEmpty ? null : a.corpo,
            payload: a.carga,
            scheduledDate: tz.TZDateTime.from(a.quando, tz.local),
            androidScheduleMode: exato
                ? AndroidScheduleMode.exactAllowWhileIdle
                : AndroidScheduleMode.inexactAllowWhileIdle,
            notificationDetails: const NotificationDetails(
              android: AndroidNotificationDetails(
                'lembretes',
                'Lembretes',
                channelDescription: 'Avisos na hora de cada lembrete',
                importance: Importance.max,
                priority: Priority.high,
                category: AndroidNotificationCategory.reminder,
                actions: [
                  AndroidNotificationAction('carimbar', 'Carimbar',
                      showsUserInterface: true),
                  AndroidNotificationAction('adiar', 'Adiar 15 min',
                      showsUserInterface: true),
                ],
              ),
            ),
          );
        }
      } while (_denovo);
    } catch (e) {
      debugPrint('Falha ao agendar: $e');
    } finally {
      _ocupado = false;
    }
  }
}
