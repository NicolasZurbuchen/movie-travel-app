import 'package:flutter_test/flutter_test.dart';
import 'package:movie_travel_app/models/movie_details.dart';

void main() {
  test('MovieDetails.fromJson parses the full TMDB movie detail payload', () {
    final json = {
      'id': 42,
      'title': 'Detail Movie',
      'tagline': 'A tagline',
      'overview': 'overview text',
      'poster_path': '/p.jpg',
      'backdrop_path': '/b.jpg',
      'runtime': 118,
      'genres': [
        {'id': 18, 'name': 'Drama'},
        {'id': 35, 'name': 'Comedy'},
      ],
      'original_language': 'pt',
      'vote_average': 7.6,
      'vote_count': 1200,
      'production_countries': [
        {'iso_3166_1': 'PT', 'name': 'Portugal'}
      ],
      'release_dates': {
        'results': [
          {'iso_3166_1': 'PT', 'release_dates': []},
        ],
      },
      'credits': {
        'cast': [
          {'id': 1, 'name': 'Lead Actor', 'character': 'Hero', 'profile_path': '/actor.jpg'},
        ],
        'crew': [
          {'id': 2, 'name': 'Ana Realizadora', 'job': 'Director', 'profile_path': null},
          {'id': 3, 'name': 'Some Writer', 'job': 'Writer', 'profile_path': null},
        ],
      },
      'videos': {
        'results': [
          {'key': 'abc123', 'site': 'YouTube', 'type': 'Trailer'},
        ],
      },
      'recommendations': {
        'results': [
          {
            'id': 99,
            'title': 'Similar Movie',
            'overview': '',
            'original_language': 'pt',
          },
        ],
      },
    };

    final details = MovieDetails.fromJson(json);

    expect(details.id, 42);
    expect(details.title, 'Detail Movie');
    expect(details.tagline, 'A tagline');
    expect(details.runtimeMinutes, 118);
    expect(details.genres, ['Drama', 'Comedy']);
    expect(details.productionCountryCodes, ['PT']);
    expect(details.theatricalReleaseCountryCodes, ['PT']);
    expect(details.cast, hasLength(1));
    expect(details.cast.first.name, 'Lead Actor');
    expect(details.director?.name, 'Ana Realizadora');
    expect(details.trailerYoutubeKey, 'abc123');
    expect(details.recommendations, hasLength(1));
    expect(details.recommendations.first.title, 'Similar Movie');
  });

  test('MovieDetails.fromJson handles missing optional sections', () {
    final json = {
      'id': 1,
      'title': 'Bare Movie',
      'production_countries': [],
      'release_dates': {'results': []},
    };

    final details = MovieDetails.fromJson(json);

    expect(details.tagline, '');
    expect(details.runtimeMinutes, 0);
    expect(details.genres, isEmpty);
    expect(details.cast, isEmpty);
    expect(details.director, isNull);
    expect(details.trailerYoutubeKey, isNull);
    expect(details.recommendations, isEmpty);
  });
}
