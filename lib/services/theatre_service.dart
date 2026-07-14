import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/theatre.dart';

class TheatreServiceException implements Exception {
  final String message;
  final int? statusCode;
  final String? endpoint;

  TheatreServiceException(this.message, {this.statusCode, this.endpoint});

  @override
  String toString() => message;
}

class TheatreService {
  final http.Client client;
  final String apiKey;
  static const _baseUrl = 'https://maps.googleapis.com/maps/api/place/nearbysearch/json';

  TheatreService({required this.client, required this.apiKey});

  Future<List<Theatre>> getNearbyTheatres({
    required double latitude,
    required double longitude,
    int radiusMeters = 5000,
  }) async {
    final uri = Uri.parse(_baseUrl).replace(queryParameters: {
      'location': '$latitude,$longitude',
      'radius': '$radiusMeters',
      'type': 'movie_theater',
      'key': apiKey,
    });

    final response = await client.get(uri);

    if (response.statusCode != 200) {
      throw TheatreServiceException(
        'Failed to load nearby theatres (status ${response.statusCode})',
        statusCode: response.statusCode,
        endpoint: '/nearbysearch',
      );
    }

    try {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final status = body['status'] as String?;
      if (status != 'OK' && status != 'ZERO_RESULTS') {
        throw TheatreServiceException(
          'Places API returned status $status',
          statusCode: response.statusCode,
          endpoint: '/nearbysearch',
        );
      }

      final results = body['results'] as List<dynamic>? ?? [];
      return results.map((r) => Theatre.fromJson(r as Map<String, dynamic>)).toList();
    } on TheatreServiceException {
      // Avoid re-wrapping our own status-check exception as a generic parse failure.
      rethrow;
    } catch (e) {
      throw TheatreServiceException(
        'Failed to parse nearby theatres response: $e',
        endpoint: '/nearbysearch',
      );
    }
  }
}
