// test/models/movie_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:movie_travel_app/models/movie.dart';

void main() {
  group('Movie.fromJson', () {
    test('parses a full TMDB now_playing result', () {
      final json = {
        'id': 12345,
        'title': 'A Cidade',
        'poster_path': '/xyz.jpg',
        'backdrop_path': '/abc.jpg',
        'overview': 'A story about a city.',
        'original_language': 'pt',
        'release_date': '2026-06-01',
        'vote_average': 7.6,
        'vote_count': 120,
      };

      final movie = Movie.fromJson(json);

      expect(movie.id, 12345);
      expect(movie.title, 'A Cidade');
      expect(movie.posterPath, '/xyz.jpg');
      expect(movie.backdropPath, '/abc.jpg');
      expect(movie.overview, 'A story about a city.');
      expect(movie.originalLanguage, 'pt');
      expect(movie.releaseDate, DateTime(2026, 6, 1));
      expect(movie.voteAverage, 7.6);
      expect(movie.voteCount, 120);
    });

    test('handles missing optional fields gracefully', () {
      final json = {
        'id': 1,
        'title': 'Untitled',
        'poster_path': null,
        'backdrop_path': null,
        'release_date': '',
      };

      final movie = Movie.fromJson(json);

      expect(movie.posterPath, isNull);
      expect(movie.backdropPath, isNull);
      expect(movie.overview, '');
      expect(movie.releaseDate, isNull);
      expect(movie.voteAverage, 0.0);
      expect(movie.voteCount, 0);
    });
  });
}
