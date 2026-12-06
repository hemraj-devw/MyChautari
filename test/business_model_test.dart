import 'package:flutter_test/flutter_test.dart';
import 'package:listplace/data/models/business_model.dart';

void main() {
  test('parses list item with all fields', () {
    final b = BusinessListItem.fromJson({
      'id': 5,
      'slug': 'joes-cafe',
      'name': "Joe's Cafe",
      'tagline': 'Best momo',
      'type': {'id': 2, 'name': 'Restaurant'},
      'suburb': 'Parramatta',
      'state': 'NSW',
      'thumbnail': 'https://x.test/t.jpg',
      'average_rating': 4.5,
      'review_count': 12,
      'open_now': true,
      'is_claimed': false,
      'my_claim_status': 2,
    });
    expect(b.id, 5);
    expect(b.slug, 'joes-cafe');
    expect(b.name, "Joe's Cafe");
    expect(b.type?.id, 2);
    expect(b.type?.name, 'Restaurant');
    expect(b.suburb, 'Parramatta');
    expect(b.averageRating, 4.5);
    expect(b.reviewCount, 12);
    expect(b.openNow, true);
    expect(b.isClaimed, false);
    expect(b.myClaimStatus, 2);
  });

  test('parses profile with empty arrays when keys missing', () {
    final p = BusinessProfile.fromJson({'id': 1, 'slug': 's', 'name': 'N'});
    expect(p.hours, isEmpty);
    expect(p.offerings, isEmpty);
    expect(p.socials, isEmpty);
    expect(p.photos, isEmpty);
    expect(p.reviews, isEmpty);
    expect(p.lat, isNull);
    expect(p.isBookmarked, false);
    expect(p.myClaimStatus, isNull);
  });

  test('parses numeric strings for rating and ids', () {
    final p = BusinessProfile.fromJson({
      'id': '7',
      'slug': 's',
      'name': 'N',
      'average_rating': '3.5',
      'review_count': '4',
      'lat': '-33.8',
      'long': '151.2',
      'type': {'id': '3', 'name': 'Shop'},
      'my_claim_status': '0',
      'offerings': [
        {'title': 'Tea', 'price': '4.5'}
      ],
      'reviews': [
        {'name': 'A B', 'rating': '5', 'review': 'Great'}
      ],
    });
    expect(p.id, 7);
    expect(p.averageRating, 3.5);
    expect(p.reviewCount, 4);
    expect(p.lat, -33.8);
    expect(p.long, 151.2);
    expect(p.type?.id, 3);
    expect(p.myClaimStatus, 0);
    expect(p.offerings.first.price, 4.5);
    expect(p.reviews.first.rating, 5);
  });

  test('hours day 0 is Sunday', () {
    final p = BusinessProfile.fromJson({
      'id': 1,
      'slug': 's',
      'name': 'N',
      'hours': [
        {'day': 0, 'open': '09:00', 'close': '17:00'},
        {'day': '1', 'open': null, 'close': null},
      ],
    });
    expect(p.hours.first.day, 0);
    expect(p.hours.first.dayName, 'Sunday');
    expect(p.hours.first.open, '09:00');
    expect(p.hours[1].day, 1);
    expect(p.hours[1].open, isNull);
    expect(p.hours[1].isClosed, true);
  });
}
