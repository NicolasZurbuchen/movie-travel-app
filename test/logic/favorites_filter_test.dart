import 'package:flutter_test/flutter_test.dart';
import 'package:movie_travel_app/logic/favorites_filter.dart';

void main() {
  group('filterFavoritesPlayingNearby', () {
    test('returns only favorites that are also currently playing nearby', () {
      final result = filterFavoritesPlayingNearby(
        favoriteMovieIds: [1, 2, 3],
        nowPlayingMovieIds: [2, 3, 4],
      );

      expect(result, [2, 3]);
    });

    test('returns an empty list when no favorites are playing nearby', () {
      final result = filterFavoritesPlayingNearby(
        favoriteMovieIds: [1, 2],
        nowPlayingMovieIds: [10, 11],
      );

      expect(result, isEmpty);
    });

    test('returns an empty list when there are no favorites', () {
      final result = filterFavoritesPlayingNearby(
        favoriteMovieIds: [],
        nowPlayingMovieIds: [1, 2],
      );

      expect(result, isEmpty);
    });
  });
}
