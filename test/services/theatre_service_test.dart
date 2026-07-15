import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';
import 'package:movie_travel_app/services/theatre_service.dart';

class MockHttpClient extends Mock implements http.Client {}

void main() {
  late MockHttpClient client;
  late TheatreService service;

  setUpAll(() {
    registerFallbackValue(Uri());
  });

  setUp(() {
    client = MockHttpClient();
    service = TheatreService(client: client, apiKey: 'test-key');
  });

  test('parses nearby theatres and sends the expected query parameters', () async {
    final responseBody = jsonEncode({
      'status': 'OK',
      'results': [
        {
          'place_id': 'ChIJ123',
          'name': 'Cinema City',
          'vicinity': '123 Main St',
          'geometry': {
            'location': {'lat': 38.7, 'lng': -9.1}
          },
        }
      ],
    });

    when(() => client.get(any())).thenAnswer(
      (_) async => http.Response(responseBody, 200),
    );

    final theatres = await service.getNearbyTheatres(latitude: 38.7, longitude: -9.1);

    expect(theatres, hasLength(1));
    expect(theatres.first.name, 'Cinema City');

    final requestedUri = verify(() => client.get(captureAny())).captured.single as Uri;
    expect(requestedUri.queryParameters['location'], '38.7,-9.1');
    expect(requestedUri.queryParameters['type'], 'movie_theater');
    expect(requestedUri.queryParameters['key'], 'test-key');
  });

  test('returns an empty list on ZERO_RESULTS', () async {
    final responseBody = jsonEncode({'status': 'ZERO_RESULTS', 'results': []});

    when(() => client.get(any())).thenAnswer(
      (_) async => http.Response(responseBody, 200),
    );

    final theatres = await service.getNearbyTheatres(latitude: 0, longitude: 0);

    expect(theatres, isEmpty);
  });

  test('throws TheatreServiceException on a non-OK status', () async {
    final responseBody = jsonEncode({'status': 'REQUEST_DENIED', 'results': []});

    when(() => client.get(any())).thenAnswer(
      (_) async => http.Response(responseBody, 200),
    );

    try {
      await service.getNearbyTheatres(latitude: 0, longitude: 0);
      fail('Expected TheatreServiceException');
    } on TheatreServiceException catch (e) {
      // Assert the exact original status-check message, not just a substring: the
      // generic parse-failure catch wraps exceptions as 'Failed to parse ...: $e',
      // and since $e stringifies to the original message, a substring check like
      // contains('REQUEST_DENIED') would still pass even if re-wrapped. Pinning the
      // full message (and rejecting the "Failed to parse" wrapper text) ensures this
      // test fails if the rethrow guard is ever removed.
      expect(e.message, 'Places API returned status REQUEST_DENIED');
      expect(e.message, isNot(contains('Failed to parse')));
    }
  });

  test('throws TheatreServiceException on a non-200 HTTP response', () async {
    when(() => client.get(any())).thenAnswer(
      (_) async => http.Response('error', 500),
    );

    expect(
      () => service.getNearbyTheatres(latitude: 0, longitude: 0),
      throwsA(isA<TheatreServiceException>()),
    );
  });

  test('throws TheatreServiceException on a malformed 200 response body', () async {
    when(() => client.get(any())).thenAnswer(
      (_) async => http.Response('not valid json', 200),
    );

    expect(
      () => service.getNearbyTheatres(latitude: 0, longitude: 0),
      throwsA(isA<TheatreServiceException>()),
    );
  });
}
