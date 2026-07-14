import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/movie.dart';
import '../models/movie_details.dart';

class MovieServiceException implements Exception {
  final String message;
  MovieServiceException(this.message);

  @override
  String toString() => message;
}

class MovieService {
  final http.Client client;
  final String apiKey;
  static const _baseUrl = 'https://api.themoviedb.org/3';

  MovieService({required this.client, required this.apiKey});

  Future<List<Movie>> getNowPlaying(String countryCode) async {
    final uri = Uri.parse('$_baseUrl/movie/now_playing').replace(queryParameters: {
      'api_key': apiKey,
      'region': countryCode,
    });

    final response = await client.get(uri);

    if (response.statusCode != 200) {
      throw MovieServiceException(
          'Failed to load now playing movies (status ${response.statusCode})');
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final results = body['results'] as List<dynamic>? ?? [];
    return results.map((m) => Movie.fromJson(m as Map<String, dynamic>)).toList();
  }

  Future<MovieDetails> getMovieDetails(int movieId) async {
    final uri = Uri.parse('$_baseUrl/movie/$movieId').replace(queryParameters: {
      'api_key': apiKey,
      'append_to_response': 'credits,videos,recommendations,release_dates',
    });

    final response = await client.get(uri);

    if (response.statusCode != 200) {
      throw MovieServiceException(
          'Failed to load movie details for id $movieId (status ${response.statusCode})');
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    return MovieDetails.fromJson(body);
  }
}
