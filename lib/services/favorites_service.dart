import 'package:hive/hive.dart';

class FavoritesService {
  static const boxName = 'favorites';

  final Box<DateTime> _box;

  FavoritesService(this._box);

  static Future<FavoritesService> open() async {
    final box = await Hive.openBox<DateTime>(boxName);
    return FavoritesService(box);
  }

  Future<void> addFavorite(int movieId) async {
    await _box.put(movieId, DateTime.now());
  }

  Future<void> removeFavorite(int movieId) async {
    await _box.delete(movieId);
  }

  bool isFavorite(int movieId) {
    return _box.containsKey(movieId);
  }

  List<int> getAllFavoriteIds() {
    return _box.keys.cast<int>().toList();
  }
}
