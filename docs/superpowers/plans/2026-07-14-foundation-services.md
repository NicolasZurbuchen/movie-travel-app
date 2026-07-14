# Foundation & Core Services Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Scaffold the Flutter project and build the core, fully unit-tested service layer (TMDB movie data, Google Places theatre data, local favorites, and the "local pick" logic) with no UI yet — everything the later screens will depend on.

**Architecture:** A Flutter app with an internal service layer (`MovieService`, `TheatreService`, `FavoritesService`) that wraps external APIs and local storage behind plain Dart classes taking injected dependencies (an `http.Client`, a Hive `Box`), so every service is unit-testable without a device, network, or real API keys.

**Tech Stack:** Flutter/Dart, `http` (TMDB + Google Places REST calls), `hive` (local favorites storage), `mocktail` (test doubles for `http.Client`).

---

## Reference: This plan is Plan 1 of 4

1. **This plan** — Flutter scaffold + core service layer (`MovieService`, `TheatreService`, `FavoritesService`, local-pick logic). No UI.
2. Location handling + Movies tab UI (depends on this plan's services).
3. Map tab UI.
4. Movie detail screen + Favorites list screen.

See `docs/superpowers/specs/2026-07-14-travel-movie-discovery-design.md` for the full product spec.

---

### Task 1: Flutter project scaffold

**Files:**
- Create: entire Flutter project structure (via `flutter create`) at the repo root
- Modify: `.gitignore`
- Modify: `pubspec.yaml`

- [ ] **Step 1: Scaffold the Flutter project**

Run in the repo root (`C:\Users\stari\Projects\NewProject`):

```bash
flutter create --project-name movie_travel_app --org com.example .
```

This adds `lib/`, `test/`, `android/`, `ios/`, `pubspec.yaml`, etc. alongside the existing `docs/`, `.git/`, and `.gitignore` — it will not overwrite the existing `.gitignore`.

- [ ] **Step 2: Verify the default scaffold test passes**

Run: `flutter test`
Expected: PASS — 1 test (the default counter widget test in `test/widget_test.dart`).

- [ ] **Step 3: Add build-artifact ignores**

Append to `.gitignore`:

```
# Flutter/Dart
.dart_tool/
.packages
build/
.flutter-plugins
.flutter-plugins-dependencies
*.iml
*.ipr
*.iws
.idea/

# Android
android/.gradle
android/local.properties
android/**/GeneratedPluginRegistrant.java
android/key.properties

# iOS
ios/Flutter/flutter_export_environment.sh
ios/Pods/
ios/.symlinks/
*.pbxuser
**/xcuserdata/
```

- [ ] **Step 4: Add dependencies**

Open `pubspec.yaml`. Ensure the `dependencies:` and `dev_dependencies:` sections include the following (merge with whatever `flutter create` already scaffolded — keep `flutter:`, `cupertino_icons:`, `flutter_test:`, and `flutter_lints:` entries that are already there):

```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8
  http: ^1.2.0
  hive: ^2.2.3

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^4.0.0
  mocktail: ^1.0.4
```

- [ ] **Step 5: Fetch dependencies**

Run: `flutter pub get`
Expected: completes with no errors, `pubspec.lock` is created/updated.

- [ ] **Step 6: Commit**

```bash
git add -A
git commit -m "Scaffold Flutter project with http/hive/mocktail dependencies"
```

---

### Task 2: Movie model

**Files:**
- Create: `lib/models/movie.dart`
- Test: `test/models/movie_test.dart`

- [ ] **Step 1: Write the failing test**

```dart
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
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/models/movie_test.dart`
Expected: FAIL — `Target of URI doesn't exist: 'package:movie_travel_app/models/movie.dart'`

- [ ] **Step 3: Write minimal implementation**

```dart
// lib/models/movie.dart
class Movie {
  final int id;
  final String title;
  final String? posterPath;
  final String? backdropPath;
  final String overview;
  final String originalLanguage;
  final DateTime? releaseDate;
  final double voteAverage;
  final int voteCount;

  Movie({
    required this.id,
    required this.title,
    this.posterPath,
    this.backdropPath,
    required this.overview,
    required this.originalLanguage,
    this.releaseDate,
    required this.voteAverage,
    required this.voteCount,
  });

  factory Movie.fromJson(Map<String, dynamic> json) {
    final rawReleaseDate = json['release_date'] as String?;
    return Movie(
      id: json['id'] as int,
      title: json['title'] as String,
      posterPath: json['poster_path'] as String?,
      backdropPath: json['backdrop_path'] as String?,
      overview: json['overview'] as String? ?? '',
      originalLanguage: json['original_language'] as String? ?? '',
      releaseDate: (rawReleaseDate != null && rawReleaseDate.isNotEmpty)
          ? DateTime.tryParse(rawReleaseDate)
          : null,
      voteAverage: (json['vote_average'] as num?)?.toDouble() ?? 0.0,
      voteCount: (json['vote_count'] as num?)?.toInt() ?? 0,
    );
  }
}
```

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/models/movie_test.dart`
Expected: PASS — 2 tests passed.

- [ ] **Step 5: Commit**

```bash
git add lib/models/movie.dart test/models/movie_test.dart
git commit -m "Add Movie model with TMDB JSON parsing"
```

---

### Task 3: Theatre model

**Files:**
- Create: `lib/models/theatre.dart`
- Test: `test/models/theatre_test.dart`

- [ ] **Step 1: Write the failing test**

```dart
// test/models/theatre_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:movie_travel_app/models/theatre.dart';

void main() {
  test('Theatre.fromJson parses a Google Places nearby-search result', () {
    final json = {
      'place_id': 'ChIJ123',
      'name': 'Cinema City',
      'vicinity': '123 Main St, Lisbon',
      'geometry': {
        'location': {'lat': 38.7223, 'lng': -9.1393}
      },
    };

    final theatre = Theatre.fromJson(json);

    expect(theatre.placeId, 'ChIJ123');
    expect(theatre.name, 'Cinema City');
    expect(theatre.address, '123 Main St, Lisbon');
    expect(theatre.latitude, 38.7223);
    expect(theatre.longitude, -9.1393);
  });

  test('Theatre.fromJson defaults address to empty string when vicinity is missing', () {
    final json = {
      'place_id': 'ChIJ456',
      'name': 'No Address Cinema',
      'geometry': {
        'location': {'lat': 1.0, 'lng': 2.0}
      },
    };

    final theatre = Theatre.fromJson(json);

    expect(theatre.address, '');
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/models/theatre_test.dart`
Expected: FAIL — `Target of URI doesn't exist: 'package:movie_travel_app/models/theatre.dart'`

- [ ] **Step 3: Write minimal implementation**

```dart
// lib/models/theatre.dart
class Theatre {
  final String placeId;
  final String name;
  final String address;
  final double latitude;
  final double longitude;

  Theatre({
    required this.placeId,
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
  });

  factory Theatre.fromJson(Map<String, dynamic> json) {
    final geometry = json['geometry'] as Map<String, dynamic>;
    final location = geometry['location'] as Map<String, dynamic>;
    return Theatre(
      placeId: json['place_id'] as String,
      name: json['name'] as String,
      address: json['vicinity'] as String? ?? '',
      latitude: (location['lat'] as num).toDouble(),
      longitude: (location['lng'] as num).toDouble(),
    );
  }
}
```

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/models/theatre_test.dart`
Expected: PASS — 2 tests passed.

- [ ] **Step 5: Commit**

```bash
git add lib/models/theatre.dart test/models/theatre_test.dart
git commit -m "Add Theatre model with Google Places JSON parsing"
```

---

### Task 4: MovieDetails model (cast, crew, trailer, recommendations)

**Files:**
- Create: `lib/models/movie_details.dart`
- Test: `test/models/movie_details_test.dart`

- [ ] **Step 1: Write the failing test**

```dart
// test/models/movie_details_test.dart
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
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/models/movie_details_test.dart`
Expected: FAIL — `Target of URI doesn't exist: 'package:movie_travel_app/models/movie_details.dart'`

- [ ] **Step 3: Write minimal implementation**

```dart
// lib/models/movie_details.dart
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
```

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/models/movie_details_test.dart`
Expected: PASS — 2 tests passed.

- [ ] **Step 5: Commit**

```bash
git add lib/models/movie_details.dart test/models/movie_details_test.dart
git commit -m "Add MovieDetails model with cast, crew, trailer, and recommendations parsing"
```

---

### Task 5: Local-pick logic

**Files:**
- Create: `lib/logic/local_pick.dart`
- Test: `test/logic/local_pick_test.dart`

- [ ] **Step 1: Write the failing test**

```dart
// test/logic/local_pick_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:movie_travel_app/logic/local_pick.dart';
import 'package:movie_travel_app/models/movie_details.dart';

MovieDetails _detailsWith({
  required List<String> productionCountries,
  required List<String> theatricalCountries,
}) {
  return MovieDetails(
    id: 1,
    title: 'Test',
    tagline: '',
    overview: '',
    runtimeMinutes: 0,
    genres: const [],
    originalLanguage: 'en',
    voteAverage: 0,
    voteCount: 0,
    productionCountryCodes: productionCountries,
    theatricalReleaseCountryCodes: theatricalCountries,
    cast: const [],
    recommendations: const [],
  );
}

void main() {
  group('isLocalPick', () {
    test('true when produced locally and released in very few countries', () {
      final details = _detailsWith(
        productionCountries: ['PT'],
        theatricalCountries: ['PT'],
      );

      expect(isLocalPick(details, 'PT'), isTrue);
    });

    test('false when produced locally but widely released internationally', () {
      final details = _detailsWith(
        productionCountries: ['PT'],
        theatricalCountries: ['PT', 'ES', 'FR', 'US', 'BR'],
      );

      expect(isLocalPick(details, 'PT'), isFalse);
    });

    test('false when not produced in the current country', () {
      final details = _detailsWith(
        productionCountries: ['US'],
        theatricalCountries: ['US'],
      );

      expect(isLocalPick(details, 'PT'), isFalse);
    });

    test('true at the boundary of exactly 3 release countries', () {
      final details = _detailsWith(
        productionCountries: ['PT'],
        theatricalCountries: ['PT', 'ES', 'FR'],
      );

      expect(isLocalPick(details, 'PT'), isTrue);
    });

    test('false at 4 release countries, one more than the boundary', () {
      final details = _detailsWith(
        productionCountries: ['PT'],
        theatricalCountries: ['PT', 'ES', 'FR', 'US'],
      );

      expect(isLocalPick(details, 'PT'), isFalse);
    });
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/logic/local_pick_test.dart`
Expected: FAIL — `Target of URI doesn't exist: 'package:movie_travel_app/logic/local_pick.dart'`

- [ ] **Step 3: Write minimal implementation**

```dart
// lib/logic/local_pick.dart
import '../models/movie_details.dart';

const _maxLocalReleaseCountries = 3;

bool isLocalPick(MovieDetails details, String currentCountryCode) {
  final isProducedLocally = details.productionCountryCodes.contains(currentCountryCode);
  final hasLimitedInternationalRelease =
      details.theatricalReleaseCountryCodes.length <= _maxLocalReleaseCountries;
  return isProducedLocally && hasLimitedInternationalRelease;
}
```

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/logic/local_pick_test.dart`
Expected: PASS — 5 tests passed.

- [ ] **Step 5: Commit**

```bash
git add lib/logic/local_pick.dart test/logic/local_pick_test.dart
git commit -m "Add local-pick determination logic"
```

---

### Task 6: Favorites location-filter logic

**Files:**
- Create: `lib/logic/favorites_filter.dart`
- Test: `test/logic/favorites_filter_test.dart`

- [ ] **Step 1: Write the failing test**

```dart
// test/logic/favorites_filter_test.dart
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
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/logic/favorites_filter_test.dart`
Expected: FAIL — `Target of URI doesn't exist: 'package:movie_travel_app/logic/favorites_filter.dart'`

- [ ] **Step 3: Write minimal implementation**

```dart
// lib/logic/favorites_filter.dart
List<int> filterFavoritesPlayingNearby({
  required List<int> favoriteMovieIds,
  required List<int> nowPlayingMovieIds,
}) {
  final nowPlayingSet = nowPlayingMovieIds.toSet();
  return favoriteMovieIds.where(nowPlayingSet.contains).toList();
}
```

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/logic/favorites_filter_test.dart`
Expected: PASS — 3 tests passed.

- [ ] **Step 5: Commit**

```bash
git add lib/logic/favorites_filter.dart test/logic/favorites_filter_test.dart
git commit -m "Add favorites-playing-nearby filter logic"
```

---

### Task 7: MovieService (TMDB client)

**Files:**
- Create: `lib/services/movie_service.dart`
- Test: `test/services/movie_service_test.dart`

- [ ] **Step 1: Write the failing test**

```dart
// test/services/movie_service_test.dart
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
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/services/movie_service_test.dart`
Expected: FAIL — `Target of URI doesn't exist: 'package:movie_travel_app/services/movie_service.dart'`

- [ ] **Step 3: Write minimal implementation**

```dart
// lib/services/movie_service.dart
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
```

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/services/movie_service_test.dart`
Expected: PASS — 4 tests passed.

- [ ] **Step 5: Commit**

```bash
git add lib/services/movie_service.dart test/services/movie_service_test.dart
git commit -m "Add MovieService wrapping the TMDB now_playing and movie detail endpoints"
```

---

### Task 8: TheatreService (Google Places client)

**Files:**
- Create: `lib/services/theatre_service.dart`
- Test: `test/services/theatre_service_test.dart`

- [ ] **Step 1: Write the failing test**

```dart
// test/services/theatre_service_test.dart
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

    expect(
      () => service.getNearbyTheatres(latitude: 0, longitude: 0),
      throwsA(isA<TheatreServiceException>()),
    );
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
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/services/theatre_service_test.dart`
Expected: FAIL — `Target of URI doesn't exist: 'package:movie_travel_app/services/theatre_service.dart'`

- [ ] **Step 3: Write minimal implementation**

```dart
// lib/services/theatre_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/theatre.dart';

class TheatreServiceException implements Exception {
  final String message;
  TheatreServiceException(this.message);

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
          'Failed to load nearby theatres (status ${response.statusCode})');
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final status = body['status'] as String?;
    if (status != 'OK' && status != 'ZERO_RESULTS') {
      throw TheatreServiceException('Places API returned status $status');
    }

    final results = body['results'] as List<dynamic>? ?? [];
    return results.map((r) => Theatre.fromJson(r as Map<String, dynamic>)).toList();
  }
}
```

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/services/theatre_service_test.dart`
Expected: PASS — 4 tests passed.

- [ ] **Step 5: Commit**

```bash
git add lib/services/theatre_service.dart test/services/theatre_service_test.dart
git commit -m "Add TheatreService wrapping the Google Places nearby-search endpoint"
```

---

### Task 9: FavoritesService (local Hive storage)

**Files:**
- Create: `lib/services/favorites_service.dart`
- Test: `test/services/favorites_service_test.dart`

- [ ] **Step 1: Write the failing test**

```dart
// test/services/favorites_service_test.dart
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:movie_travel_app/services/favorites_service.dart';

void main() {
  late Directory tempDir;
  late FavoritesService service;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('favorites_test');
    Hive.init(tempDir.path);
    service = await FavoritesService.open();
  });

  tearDown(() async {
    await Hive.deleteFromDisk();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('a newly added favorite is reported as a favorite', () async {
    await service.addFavorite(42);

    expect(service.isFavorite(42), isTrue);
    expect(service.getAllFavoriteIds(), contains(42));
  });

  test('a movie that was never added is not a favorite', () {
    expect(service.isFavorite(999), isFalse);
  });

  test('removing a favorite clears it', () async {
    await service.addFavorite(42);
    await service.removeFavorite(42);

    expect(service.isFavorite(42), isFalse);
    expect(service.getAllFavoriteIds(), isEmpty);
  });

  test('getAllFavoriteIds returns every saved id', () async {
    await service.addFavorite(1);
    await service.addFavorite(2);
    await service.addFavorite(3);

    final ids = service.getAllFavoriteIds()..sort();
    expect(ids, [1, 2, 3]);
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/services/favorites_service_test.dart`
Expected: FAIL — `Target of URI doesn't exist: 'package:movie_travel_app/services/favorites_service.dart'`

- [ ] **Step 3: Write minimal implementation**

```dart
// lib/services/favorites_service.dart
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
```

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/services/favorites_service_test.dart`
Expected: PASS — 4 tests passed.

- [ ] **Step 5: Run the full test suite**

Run: `flutter test`
Expected: PASS — all tests across every file so far (models, logic, services) pass, plus the default scaffold test.

- [ ] **Step 6: Commit**

```bash
git add lib/services/favorites_service.dart test/services/favorites_service_test.dart
git commit -m "Add FavoritesService with Hive-backed local favorite storage"
```

---

## Done when

- `flutter test` passes with zero failures.
- `lib/models/` contains `movie.dart`, `theatre.dart`, `movie_details.dart`.
- `lib/logic/` contains `local_pick.dart`, `favorites_filter.dart`.
- `lib/services/` contains `movie_service.dart`, `theatre_service.dart`, `favorites_service.dart`.
- No UI code, no API keys committed, no live network calls in any test (`http.Client` and Hive are both fully faked/temp-dir-backed in tests).

Plan 2 (location handling + Movies tab UI) will wire these services into `main.dart`, at which point real TMDB/Google Places API keys will be threaded in via `--dart-define` (not committed to source).
