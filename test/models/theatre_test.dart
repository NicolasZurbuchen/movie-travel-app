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
