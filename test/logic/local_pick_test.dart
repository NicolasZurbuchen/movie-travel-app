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
