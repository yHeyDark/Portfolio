import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';

/// Armazenamento 100% local (SharedPreferences), tudo em um único JSON.
///
/// O bloco `user` já está separado para, no futuro, receber email e senha
/// (e trocar este armazenamento local por uma API) sem mexer nas telas.
class AtrioStore extends ChangeNotifier {
  AtrioStore._(this._prefs);

  static const _key = 'atrio.data.v1';
  final SharedPreferences _prefs;

  String? userName;
  final List<Palace> palaces = [];
  final List<ReviewLog> logs = [];

  static Future<AtrioStore> load() async {
    final store = AtrioStore._(await SharedPreferences.getInstance());
    store._read();
    return store;
  }

  bool get hasUser => userName != null && userName!.trim().isNotEmpty;

  void _read() {
    final raw = _prefs.getString(_key);
    if (raw == null) return;
    try {
      final data = Map<String, dynamic>.from(jsonDecode(raw) as Map);
      final user = data['user'];
      if (user is Map) userName = user['name'] as String?;
      palaces
        ..clear()
        ..addAll(((data['palaces'] as List?) ?? []).map(
            (e) => Palace.fromJson(Map<String, dynamic>.from(e as Map))));
      logs
        ..clear()
        ..addAll(((data['logs'] as List?) ?? []).map(
            (e) => ReviewLog.fromJson(Map<String, dynamic>.from(e as Map))));
    } catch (_) {
      // Dado corrompido: começa vazio em vez de travar o app.
    }
  }

  Future<void> _persist() async {
    final data = {
      'v': 1,
      'user': {'name': userName},
      'palaces': palaces.map((p) => p.toJson()).toList(),
      'logs': logs.map((l) => l.toJson()).toList(),
    };
    await _prefs.setString(_key, jsonEncode(data));
  }

  void _commit() {
    notifyListeners();
    _persist();
  }

  void setName(String name) {
    userName = name.trim();
    _commit();
  }

  void savePalace(Palace p) {
    final i = palaces.indexWhere((e) => e.id == p.id);
    if (i == -1) {
      palaces.insert(0, p);
    } else {
      palaces[i] = p;
    }
    _commit();
  }

  void deletePalace(Palace p) {
    palaces.removeWhere((e) => e.id == p.id);
    logs.removeWhere((l) => l.palaceId == p.id);
    _commit();
  }

  /// Registra o resultado de um percurso: id da estação -> acertou?
  void recordReview(Palace p, Map<String, bool> results) {
    var hits = 0;
    for (final s in p.stations) {
      final r = results[s.id];
      if (r == null) continue;
      if (r) {
        s.hits++;
        hits++;
      } else {
        s.misses++;
      }
    }
    logs.add(ReviewLog(
      day: dayKey(DateTime.now()),
      palaceId: p.id,
      hits: hits,
      total: results.length,
    ));
    if (logs.length > 400) logs.removeRange(0, logs.length - 400);
    _commit();
  }

  /// Dias seguidos com pelo menos um percurso concluído.
  int get streak {
    final days = logs.map((l) => l.day).toSet();
    var d = DateTime.now();
    if (!days.contains(dayKey(d))) d = d.subtract(const Duration(days: 1));
    var n = 0;
    while (days.contains(dayKey(d))) {
      n++;
      d = d.subtract(const Duration(days: 1));
    }
    return n;
  }

  /// Taxa de acerto (0..1) de um dia, ou null se não houve revisão.
  double? rateOn(DateTime day) {
    final k = dayKey(day);
    var h = 0, t = 0;
    for (final l in logs) {
      if (l.day == k) {
        h += l.hits;
        t += l.total;
      }
    }
    return t == 0 ? null : h / t;
  }

  /// Taxa de acerto dos últimos 7 dias, ou null.
  double? get weekRate {
    final now = DateTime.now();
    final keys = List.generate(
        7, (i) => dayKey(now.subtract(Duration(days: i)))).toSet();
    var h = 0, t = 0;
    for (final l in logs) {
      if (keys.contains(l.day)) {
        h += l.hits;
        t += l.total;
      }
    }
    return t == 0 ? null : h / t;
  }
}

/// Entrega o [AtrioStore] para toda a árvore de widgets.
class AtrioScope extends InheritedNotifier<AtrioStore> {
  const AtrioScope({
    super.key,
    required AtrioStore store,
    required super.child,
  }) : super(notifier: store);

  /// Use dentro de `build` (reconstrói quando os dados mudam).
  static AtrioStore of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AtrioScope>()!.notifier!;

  /// Use em callbacks (não escuta mudanças).
  static AtrioStore read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AtrioScope>()!.notifier!;
}
