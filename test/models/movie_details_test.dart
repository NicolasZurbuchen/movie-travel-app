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
          {'id': 1, 'name': 'Cast 1', 'character': 'Role 1', 'profile_path': '/actor1.jpg'},
          {'id': 2, 'name': 'Cast 2', 'character': 'Role 2', 'profile_path': '/actor2.jpg'},
          {'id': 3, 'name': 'Cast 3', 'character': 'Role 3', 'profile_path': '/actor3.jpg'},
          {'id': 4, 'name': 'Cast 4', 'character': 'Role 4', 'profile_path': '/actor4.jpg'},
          {'id': 5, 'name': 'Cast 5', 'character': 'Role 5', 'profile_path': '/actor5.jpg'},
          {'id': 6, 'name': 'Cast 6', 'character': 'Role 6', 'profile_path': '/actor6.jpg'},
          {'id': 7, 'name': 'Cast 7', 'character': 'Role 7', 'profile_path': '/actor7.jpg'},
          {'id': 8, 'name': 'Cast 8', 'character': 'Role 8', 'profile_path': '/actor8.jpg'},
          {'id': 9, 'name': 'Cast 9', 'character': 'Role 9', 'profile_path': '/actor9.jpg'},
          {'id': 10, 'name': 'Cast 10', 'character': 'Role 10', 'profile_path': '/actor10.jpg'},
          {'id': 11, 'name': 'Cast 11', 'character': 'Role 11', 'profile_path': '/actor11.jpg'},
          {'id': 12, 'name': 'Cast 12', 'character': 'Role 12', 'profile_path': '/actor12.jpg'},
        ],
        'crew': [
          {'id': 3, 'name': 'Some Writer', 'job': 'Writer', 'profile_path': null},
          {'id': 2, 'name': 'Ana Realizadora', 'job': 'Director', 'profile_path': null},
        ],
      },
      'videos': {
        'results': [
          {'key': 'wrong', 'site': 'YouTube', 'type': 'Teaser'},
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
    expect(details.cast, hasLength(10));
    expect(details.cast.map((c) => c.name).toList(), [
      'Cast 1',
      'Cast 2',
      'Cast 3',
      'Cast 4',
      'Cast 5',
      'Cast 6',
      'Cast 7',
      'Cast 8',
      'Cast 9',
      'Cast 10',
    ]);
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
