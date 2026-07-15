import 'movie.dart';

class CastMember {
  final int id;
  final String name;
  final String character;
  final String? profilePath;

  CastMember({
    required this.id,
    required this.name,
    required this.character,
    this.profilePath,
  });

  factory CastMember.fromJson(Map<String, dynamic> json) {
    return CastMember(
      id: json['id'] as int,
      name: json['name'] as String,
      character: json['character'] as String? ?? '',
      profilePath: json['profile_path'] as String?,
    );
  }
}

class CrewMember {
  final int id;
  final String name;
  final String job;

  CrewMember({required this.id, required this.name, required this.job});

  factory CrewMember.fromJson(Map<String, dynamic> json) {
    return CrewMember(
      id: json['id'] as int,
      name: json['name'] as String,
      job: json['job'] as String? ?? '',
    );
  }
}

class MovieDetails {
  final int id;
  final String title;
  final String tagline;
  final String overview;
  final String? posterPath;
  final String? backdropPath;
  final int runtimeMinutes;
  final List<String> genres;
  final String originalLanguage;
  final double voteAverage;
  final int voteCount;
  final List<String> productionCountryCodes;
  final List<String> theatricalReleaseCountryCodes;
  final List<CastMember> cast;
  final CrewMember? director;
  final String? trailerYoutubeKey;
  final List<Movie> recommendations;

  MovieDetails({
    required this.id,
    required this.title,
    required this.tagline,
    required this.overview,
    this.posterPath,
    this.backdropPath,
    required this.runtimeMinutes,
    required this.genres,
    required this.originalLanguage,
    required this.voteAverage,
    required this.voteCount,
    required this.productionCountryCodes,
    required this.theatricalReleaseCountryCodes,
    required this.cast,
    this.director,
    this.trailerYoutubeKey,
    required this.recommendations,
  });

  factory MovieDetails.fromJson(Map<String, dynamic> json) {
    final productionCountries = (json['production_countries'] as List<dynamic>? ?? [])
        .map((c) => (c as Map<String, dynamic>)['iso_3166_1'] as String)
        .toList();

    final releaseDatesJson = json['release_dates'] as Map<String, dynamic>?;
    final releaseDatesResults = (releaseDatesJson?['results'] as List<dynamic>? ?? []);
    final theatricalCountries = releaseDatesResults
        .map((r) => (r as Map<String, dynamic>)['iso_3166_1'] as String)
        .toList();

    final creditsJson = json['credits'] as Map<String, dynamic>? ?? {};
    final cast = (creditsJson['cast'] as List<dynamic>? ?? [])
        .take(10)
        .map((c) => CastMember.fromJson(c as Map<String, dynamic>))
        .toList();
    final crew = (creditsJson['crew'] as List<dynamic>? ?? [])
        .map((c) => CrewMember.fromJson(c as Map<String, dynamic>))
        .toList();

    CrewMember? director;
    for (final member in crew) {
      if (member.job == 'Director') {
        director = member;
        break;
      }
    }

    final videosJson = json['videos'] as Map<String, dynamic>?;
    final videosResults = (videosJson?['results'] as List<dynamic>? ?? []);
    String? trailerKey;
    for (final video in videosResults) {
      final v = video as Map<String, dynamic>;
      if (v['site'] == 'YouTube' && v['type'] == 'Trailer') {
        trailerKey = v['key'] as String;
        break;
      }
    }

    final recommendationsJson = json['recommendations'] as Map<String, dynamic>?;
    final recommendationsResults = (recommendationsJson?['results'] as List<dynamic>? ?? []);
    final recommendations = recommendationsResults
        .map((m) => Movie.fromJson(m as Map<String, dynamic>))
        .toList();

    return MovieDetails(
      id: json['id'] as int,
      title: json['title'] as String,
      tagline: json['tagline'] as String? ?? '',
      overview: json['overview'] as String? ?? '',
      posterPath: json['poster_path'] as String?,
      backdropPath: json['backdrop_path'] as String?,
      runtimeMinutes: (json['runtime'] as num?)?.toInt() ?? 0,
      genres: (json['genres'] as List<dynamic>? ?? [])
          .map((g) => (g as Map<String, dynamic>)['name'] as String)
          .toList(),
      originalLanguage: json['original_language'] as String? ?? '',
      voteAverage: (json['vote_average'] as num?)?.toDouble() ?? 0.0,
      voteCount: (json['vote_count'] as num?)?.toInt() ?? 0,
      productionCountryCodes: productionCountries,
      theatricalReleaseCountryCodes: theatricalCountries,
      cast: cast,
      director: director,
      trailerYoutubeKey: trailerKey,
      recommendations: recommendations,
    );
  }
}
