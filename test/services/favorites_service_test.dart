import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:movie_travel_app/services/favorites_service.dart';

void main() {
  late Directory tempDir;
  late FavoritesService service;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('favorites_test');
    Hive.init(tempDir.path);
    service = await FavoritesService.open();
  });

  tearDown(() async {
    await Hive.deleteFromDisk();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('a newly added favorite is reported as a favorite', () async {
    await service.addFavorite(42);

    expect(service.isFavorite(42), isTrue);
    expect(service.getAllFavoriteIds(), contains(42));
  });

  test('a movie that was never added is not a favorite', () {
    expect(service.isFavorite(999), isFalse);
  });

  test('removing a favorite clears it', () async {
    await service.addFavorite(42);
    await service.removeFavorite(42);

    expect(service.isFavorite(42), isFalse);
    expect(service.getAllFavoriteIds(), isEmpty);
  });

  test('getAllFavoriteIds returns every saved id', () async {
    await service.addFavorite(1);
    await service.addFavorite(2);
    await service.addFavorite(3);

    final ids = service.getAllFavoriteIds()..sort();
    expect(ids, [1, 2, 3]);
  });
}
