# Travel Movie & Theatre Discovery App — Design

## Overview

A mobile app for travelers that automatically shows, based on GPS location, which movies are currently playing nearby and where — with emphasis on surfacing **culturally local films** (movies that wouldn't be shown in other countries) alongside the usual international releases. Language/subtitle filtering and exact showtimes are explicitly deferred to a later phase (see Roadmap).

**Primary use case:** you land in a new city, open the app, and immediately see what's playing near you right now, with local productions highlighted so you can find cinema you wouldn't otherwise know about.

## Goals / Non-Goals (v1)

- **Goal:** GPS-driven discovery of currently-playing movies and nearby theatres, in any country, with no manual setup.
- **Goal:** Highlight movies that are local to the current country (limited international distribution).
- **Goal:** Rich movie detail screen using the full TMDB dataset (cast, crew, trailer, similar titles), not just a title/poster.
- **Non-goal (v1):** Exact per-theatre showtimes (no global data source exists — see Roadmap).
- **Non-goal (v1):** Language/subtitle filtering (depends on showtime/screening-format data we don't have yet).
- **Non-goal (v1):** User accounts or cloud sync (local-only favorites for now; architecture leaves room to add this later).

## Architecture

- **App**: Flutter (Dart) — single codebase for iOS + Android. Chosen over React Native (avoids JS runtime) and over Kotlin Multiplatform (more mature plugin ecosystem for maps/location, faster to build solo, single UI codebase instead of two).
- **Movie metadata**: [TMDB API](https://www.themoviedb.org/documentation/api) — title, poster, backdrop, synopsis, cast/crew, videos (trailers), recommendations/similar titles, `origin_country` / `production_countries`, original language, per-region theatrical release dates. Free tier with attribution; fine for personal use now and a modest public release later.
- **Theatre locations**: Google Places API (Nearby Search) via `google_maps_flutter` + `geolocator`/`geocoding` Flutter packages.
- **Local storage**: on-device only (`Hive`) for favorites — a simple saved-id list doesn't need relational queries, so a lightweight key-value store is a better fit than SQL. No backend, no login, in v1.
- **Internal API layer**: all external calls go through internal service classes — `MovieService`, `TheatreService`, `FavoritesService` — rather than being called directly from UI widgets. This keeps a future swap from local-only favorites to a real backend+auth contained to `FavoritesService`, instead of touching every screen that reads favorites.

## Screens & Navigation

Two bottom tabs: **Movies** and **Map**.

### Movies tab (default)

Top to bottom:
1. **Location header**: current city/country (📍), from GPS or manual override, with a search icon to change it.
2. **★ My Favorites** section — *always visible*, never hidden:
   - Shows favorited movies that are currently playing near the active location, filtered by matching favorited TMDB ids against what's currently showing nearby.
   - If none are relevant to the current location, shows a small empty state ("None of your favorites are playing near you right now") instead of disappearing — favorites are never lost from view.
   - A **"See all (N)"** link opens the full, unfiltered **Favorites list screen** (not a tab — reachable only via this link), showing every movie ever favorited regardless of location.
3. **★ Local Picks** — horizontal strip of movies flagged as local to the current country (see Data Model below).
4. **Now Playing Near You** — main vertical feed, one movie per row (poster, title, count of nearby theatres showing it).

### Map tab

Full-screen map centered on the current/searched location, with pins for nearby theatres. Tapping a pin opens a bottom sheet listing what's currently playing at that theatre.

### Movie detail screen

Opened from any movie card, in this order:
1. Backdrop image, with poster overlaid.
2. Title, "★ Local Pick" badge (if applicable), year/runtime/genres, TMDB rating + vote count, original language and origin country.
3. Overview/synopsis.
4. Trailer (from TMDB videos endpoint, embedded YouTube).
5. Top cast (photo + name) and director.
6. **Playing Near You** — nearby theatres currently showing this film.
7. **More Like This** — TMDB recommendations/similar titles.
8. Favorite toggle (★).

### Favorites list screen

Reachable via the "See all" link on the Movies tab. Shows every favorited movie, unfiltered by location, with the same card style as the main feed. Tapping opens the movie detail screen.

## Data Model

- **Movie**: TMDB id, title, poster/backdrop paths, synopsis, `origin_country` / `production_countries`, original language, regional release dates, cast/crew, video keys, similar/recommended movie ids.
- **Theatre**: Google Place id, name, address, lat/lng, distance from current location.
- **Favorite**: local record linking a TMDB movie id to a saved timestamp. Device-only, no sync in v1.

### "Local Pick" rule

A movie is flagged as a local pick when:
1. The active country (from GPS or manual override) appears in the movie's TMDB `production_countries`, **and**
2. The movie's TMDB `release_dates` data shows a theatrical release in only a small number of countries (heuristic: ≤3).

This favors genuinely local/regional productions over large international co-productions that merely include the local country as a minor partner.

## Location Handling

- On launch: request GPS permission → reverse-geocode to city/country → drives both tabs.
- Manual override: tapping the location header opens a city search (Google Places Autocomplete). Selecting a city pins the app to that location until changed back or GPS is re-enabled.
- If GPS permission is denied: the app falls back directly to manual city search as the primary input, rather than blocking usage.

## Error Handling & Empty States

- **No theatres found nearby** (small town, sparse data coverage): empty state suggesting a wider search radius or a nearby larger city.
- **No network**: show the last cached result set (if any) with an "offline — showing last known data" banner, since TMDB/Places calls will fail without connectivity.
- **TMDB/Places API failure** (rate limit, outage): friendly retry state rather than a raw error message.

## Testing Approach

- **Unit tests** for the service layer's pure logic: local-pick determination, favorites location-filtering, and data mapping from TMDB/Places responses into internal models.
- **Widget tests** for key screens (Movies tab sections, movie detail screen layout) using mocked service responses.
- **Manual verification** for GPS/location and live map integration, since these depend on real device sensors and live API responses that aren't practical to fully automate.

## Roadmap (explicitly out of scope for v1)

- **Phase 2 — Showtimes**: exact per-theatre showtimes via per-country scraping or partner APIs, starting with 1–2 pilot countries and expanding gradually. No unified global source exists today.
- **Phase 2 — Language/subtitle filtering**: once showtime/screening-format data exists, add filtering for dubbed vs. subtitled vs. original-language screenings.
- **Later — Accounts + cloud sync**: replace local-only favorites with a real backend and login, syncing across devices. The `FavoritesService` abstraction exists specifically to make this swap contained rather than a rewrite.
