import '../models/movie_details.dart';

const _maxLocalReleaseCountries = 3;

bool isLocalPick(MovieDetails details, String currentCountryCode) {
  final isProducedLocally = details.productionCountryCodes.contains(currentCountryCode);
  final hasLimitedInternationalRelease =
      details.theatricalReleaseCountryCodes.length <= _maxLocalReleaseCountries;
  return isProducedLocally && hasLimitedInternationalRelease;
}
