List<int> filterFavoritesPlayingNearby({
  required List<int> favoriteMovieIds,
  required List<int> nowPlayingMovieIds,
}) {
  final nowPlayingSet = nowPlayingMovieIds.toSet();
  return favoriteMovieIds.where(nowPlayingSet.contains).toList();
}
