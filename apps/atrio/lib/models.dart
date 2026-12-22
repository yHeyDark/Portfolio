String newId() => DateTime.now().microsecondsSinceEpoch.toString();

String dayKey(DateTime d) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${d.year}-${two(d.month)}-${two(d.day)}';
}

/// Uma estação do palácio (o "lugar") com o item guardado nela.
class Station {
  Station({
    required this.id,
    required this.name,
    this.item = '',
    this.image = '',
    this.hits = 0,
    this.misses = 0,
  });

  factory Station.create(String name) => Station(id: newId(), name: name);

  factory Station.fromJson(Map<String, dynamic> j) => Station(
        id: j['id'] as String,
        name: (j['name'] as String?) ?? '',
        item: (j['item'] as String?) ?? '',
        image: (j['image'] as String?) ?? '',
        hits: (j['hits'] as int?) ?? 0,
        misses: (j['misses'] as int?) ?? 0,
      );

  final String id;
  String name;
  String item;
  String image;
  int hits;
  int misses;

  bool get playable => item.trim().isNotEmpty;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'item': item,
        'image': image,
        'hits': hits,
        'misses': misses,
      };
}

const palaceCategories = ['Concurso', 'Escola', 'Geral'];

class Palace {
  Palace({
    required this.id,
    required this.name,
    this.category = 'Geral',
    List<Station>? stations,
  }) : stations = stations ?? [];

  factory Palace.create() => Palace(id: newId(), name: 'Meu palácio');

  factory Palace.fromJson(Map<String, dynamic> j) => Palace(
        id: j['id'] as String,
        name: (j['name'] as String?) ?? 'Palácio',
        category: (j['category'] as String?) ?? 'Geral',
        stations: ((j['stations'] as List?) ?? [])
            .map((e) => Station.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
      );

  final String id;
  String name;
  String category;
  final List<Station> stations;

  List<Station> get playable => stations.where((s) => s.playable).toList();

  /// Fração de acertos nas revisões, ou null se ainda não foi revisado.
  double? get mastery {
    var h = 0, m = 0;
    for (final s in stations) {
      h += s.hits;
      m += s.misses;
    }
    return h + m == 0 ? null : h / (h + m);
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'category': category,
        'stations': stations.map((s) => s.toJson()).toList(),
      };
}

/// Registro de um percurso concluído (alimenta sequência e gráfico).
class ReviewLog {
  ReviewLog({
    required this.day,
    required this.palaceId,
    required this.hits,
    required this.total,
  });

  factory ReviewLog.fromJson(Map<String, dynamic> j) => ReviewLog(
        day: j['day'] as String,
        palaceId: (j['palaceId'] as String?) ?? '',
        hits: (j['hits'] as int?) ?? 0,
        total: (j['total'] as int?) ?? 0,
      );

  final String day;
  final String palaceId;
  final int hits;
  final int total;

  Map<String, dynamic> toJson() =>
      {'day': day, 'palaceId': palaceId, 'hits': hits, 'total': total};
}
