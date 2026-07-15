import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';
import 'package:movie_travel_app/services/movie_service.dart';

class MockHttpClient extends Mock implements http.Client {}

void main() {
  late MockHttpClient client;
  late MovieService service;

  setUpAll(() {
    registerFallbackValue(Uri());
  });

  setUp(() {
    client = MockHttpClient();
    service = MovieService(client: client, apiKey: 'test-key');
  });

  group('getNowPlaying', () {
    test('parses results and sends the expected query parameters', () async {
      final responseBody = jsonEncode({
        'results': [
          {
            'id': 1,
            'title': 'Test Movie',
            'poster_path': '/p.jpg',
            'backdrop_path': '/b.jpg',
            'overview': 'overview text',
            'original_language': 'en',
            'release_date': '2026-01-01',
            'vote_average': 6.5,
            'vote_count': 10,
          }
        ],
      });

      when(() => client.get(any())).thenAnswer(
        (_) async => http.Response(responseBody, 200),
      );

      final movies = await service.getNowPlaying('US');

      expect(movies, hasLength(1));
      expect(movies.first.title, 'Test Movie');

      final requestedUri = verify(() => client.get(captureAny())).captured.single as Uri;
      expect(requestedUri.queryParameters['region'], 'US');
      expect(requestedUri.queryParameters['api_key'], 'test-key');
    });

    test('throws MovieServiceException on a non-200 response', () async {
      when(() => client.get(any())).thenAnswer(
        (_) async => http.Response('error', 500),
      );

      expect(() => service.getNowPlaying('US'), throwsA(isA<MovieServiceException>()));
    });

    test('throws MovieServiceException when the 200 response body is not valid JSON', () async {
      when(() => client.get(any())).thenAnswer(
        (_) async => http.Response('not valid json', 200),
      );

      expect(() => service.getNowPlaying('US'), throwsA(isA<MovieServiceException>()));
    });
  });

  group('getMovieDetails', () {
    test('parses full details and requests the correct movie id', () async {
      final responseBody = jsonEncode({
        'id': 42,
        'title': 'Detail Movie',
        'tagline': 'A tagline',
        'overview': 'overview',
        'runtime': 100,
        'genres': [
          {'id': 1, 'name': 'Drama'}
        ],
        'original_language': 'en',
        'vote_average': 7.0,
        'vote_count': 50,
        'production_countries': [
          {'iso_3166_1': 'US', 'name': 'United States'}
        ],
        'release_dates': {
          'results': [
            {'iso_3166_1': 'US', 'release_dates': []}
          ]
        },
        'credits': {
          'cast': [
            {'id': 1, 'name': 'Actor', 'character': 'Role', 'profile_path': null}
          ],
          'crew': [
            {'id': 2, 'name': 'Director Name', 'job': 'Director'}
          ],
        },
        'videos': {
          'results': [
            {'key': 'abc', 'site': 'YouTube', 'type': 'Trailer'}
          ]
        },
        'recommendations': {'results': []},
      });

      when(() => client.get(any())).thenAnswer(
        (_) async => http.Response(responseBody, 200),
      );

      final details = await service.getMovieDetails(42);

      expect(details.id, 42);
      expect(details.director?.name, 'Director Name');
      expect(details.trailerYoutubeKey, 'abc');

      final requestedUri = verify(() => client.get(captureAny())).captured.single as Uri;
      expect(requestedUri.path, '/3/movie/42');
      expect(requestedUri.queryParameters['append_to_response'],
          'credits,videos,recommendations,release_dates');
    });

    test('throws MovieServiceException on a non-200 response', () async {
      when(() => client.get(any())).thenAnswer(
        (_) async => http.Response('not found', 404),
      );

      expect(() => service.getMovieDetails(42), throwsA(isA<MovieServiceException>()));
    });

    test('throws MovieServiceException when the 200 response body is not valid JSON', () async {
      when(() => client.get(any())).thenAnswer(
        (_) async => http.Response('not valid json', 200),
      );

      expect(() => service.getMovieDetails(42), throwsA(isA<MovieServiceException>()));
    });
  });
}
