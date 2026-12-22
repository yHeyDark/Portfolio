import 'package:atrio/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Palace sobrevive a ida e volta em JSON', () {
    final p = Palace(id: '1', name: 'Sala', category: 'Escola', stations: [
      Station(id: 'a', name: 'A porta', item: 'Leite', image: 'Vaca', hits: 2),
      Station(id: 'b', name: 'O sofá'),
    ]);
    final back = Palace.fromJson(p.toJson());
    expect(back.name, 'Sala');
    expect(back.category, 'Escola');
    expect(back.stations.length, 2);
    expect(back.stations.first.item, 'Leite');
    expect(back.playable.length, 1);
  });

  test('mastery é null sem revisões e calcula a taxa', () {
    final p = Palace(id: '1', name: 'X', stations: [
      Station(id: 'a', name: 'A', item: 'i', hits: 3, misses: 1),
    ]);
    expect(Palace(id: '2', name: 'Y').mastery, isNull);
    expect(p.mastery, 0.75);
  });
}
