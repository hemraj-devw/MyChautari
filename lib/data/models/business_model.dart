import 'frontend_listing_model.dart' show parseBool, nullableText;

// MyChautari: business directory models. Parsing is null-safe; numbers may arrive as strings.

int? _int(dynamic v) {
  if (v == null) return null;
  if (v is int) return v;
  if (v is num) return v.toInt();
  final s = v.toString().trim();
  return int.tryParse(s) ?? double.tryParse(s)?.toInt();
}

double? _double(dynamic v) {
  if (v == null) return null;
  if (v is num) return v.toDouble();
  return double.tryParse(v.toString().trim());
}

List<T> _list<T>(dynamic v, T Function(Map<String, dynamic>) build) {
  if (v is! List) return <T>[];
  return v
      .whereType<Map>()
      .map((e) => build(Map<String, dynamic>.from(e)))
      .toList();
}

class BusinessType {
  final int id;
  final String name;
  final String? nameNe;
  final String? icon;

  BusinessType({required this.id, required this.name, this.nameNe, this.icon});

  factory BusinessType.fromJson(Map<String, dynamic> json) => BusinessType(
        id: _int(json['id']) ?? 0,
        name: nullableText(json['name']) ?? '',
        nameNe: nullableText(json['name_ne']),
        icon: nullableText(json['icon']),
      );
}

class BusinessHours {
  static const List<String> dayNames = [
    'Sunday',
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
  ];

  /// 0 = Sunday ... 6 = Saturday.
  final int day;
  final String? open;
  final String? close;

  BusinessHours({required this.day, this.open, this.close});

  bool get isClosed => open == null || close == null;
  String get dayName => (day >= 0 && day < 7) ? dayNames[day] : '';

  factory BusinessHours.fromJson(Map<String, dynamic> json) => BusinessHours(
        day: _int(json['day']) ?? 0,
        open: nullableText(json['open']),
        close: nullableText(json['close']),
      );
}

class BusinessOffering {
  final String title;
  final double? price;
  final String? description;
  final String? image;

  BusinessOffering(
      {required this.title, this.price, this.description, this.image});

  factory BusinessOffering.fromJson(Map<String, dynamic> json) =>
      BusinessOffering(
        title: nullableText(json['title']) ?? '',
        price: _double(json['price']),
        description: nullableText(json['description']),
        image: nullableText(json['image']),
      );
}

class BusinessSocial {
  final String icon;
  final String url;

  BusinessSocial({required this.icon, required this.url});

  factory BusinessSocial.fromJson(Map<String, dynamic> json) => BusinessSocial(
        icon: nullableText(json['icon']) ?? '',
        url: nullableText(json['url']) ?? '',
      );
}

class BusinessReview {
  final String name;
  final String? image;
  final int rating;
  final String review;
  final String? createdAt;

  BusinessReview({
    required this.name,
    this.image,
    required this.rating,
    required this.review,
    this.createdAt,
  });

  factory BusinessReview.fromJson(Map<String, dynamic> json) => BusinessReview(
        name: nullableText(json['name']) ?? '',
        image: nullableText(json['image']),
        rating: _int(json['rating']) ?? 0,
        review: nullableText(json['review']) ?? '',
        createdAt: nullableText(json['created_at']),
      );
}

class BusinessListItem {
  final int id;
  final String slug;
  final String name;
  final String? tagline;
  final BusinessType? type;
  final String? suburb;
  final String? state;
  final String? thumbnail;
  final double averageRating;
  final int reviewCount;
  final bool openNow;

  /// False when the API sent open_now = null (no hours set): show no Open/Closed pill.
  final bool openNowKnown;
  final bool isClaimed;

  /// null = never claimed by this viewer (or guest); 0 pending, 1 approved, 2 rejected.
  final int? myClaimStatus;

  BusinessListItem({
    required this.id,
    required this.slug,
    required this.name,
    this.tagline,
    this.type,
    this.suburb,
    this.state,
    this.thumbnail,
    this.averageRating = 0,
    this.reviewCount = 0,
    this.openNow = false,
    this.openNowKnown = false,
    this.isClaimed = false,
    this.myClaimStatus,
  });

  factory BusinessListItem.fromJson(Map<String, dynamic> json) =>
      BusinessListItem(
        id: _int(json['id']) ?? 0,
        slug: nullableText(json['slug']) ?? '',
        name: nullableText(json['name']) ?? '',
        tagline: nullableText(json['tagline']),
        type: json['type'] is Map
            ? BusinessType.fromJson(Map<String, dynamic>.from(json['type']))
            : null,
        suburb: nullableText(json['suburb']),
        state: nullableText(json['state']),
        thumbnail: nullableText(json['thumbnail']),
        averageRating: _double(json['average_rating']) ?? 0,
        reviewCount: _int(json['review_count']) ?? 0,
        openNow: parseBool(json['open_now']),
        openNowKnown: json['open_now'] != null,
        isClaimed: parseBool(json['is_claimed']),
        myClaimStatus: _int(json['my_claim_status']),
      );
}

class BusinessProfile extends BusinessListItem {
  final String? description;
  final String? address;
  final double? lat;
  final double? long;
  final String? phone;
  final String? email;
  final String? whatsapp;
  final String? website;
  final List<BusinessSocial> socials;
  final List<BusinessHours> hours;
  final List<BusinessOffering> offerings;
  final List<String> photos;
  final String? youtubeVideoId;
  final List<BusinessReview> reviews;
  final bool isBookmarked;

  BusinessProfile({
    required super.id,
    required super.slug,
    required super.name,
    super.tagline,
    super.type,
    super.suburb,
    super.state,
    super.thumbnail,
    super.averageRating,
    super.reviewCount,
    super.openNow,
    super.openNowKnown,
    super.isClaimed,
    super.myClaimStatus,
    this.description,
    this.address,
    this.lat,
    this.long,
    this.phone,
    this.email,
    this.whatsapp,
    this.website,
    this.socials = const [],
    this.hours = const [],
    this.offerings = const [],
    this.photos = const [],
    this.youtubeVideoId,
    this.reviews = const [],
    this.isBookmarked = false,
  });

  factory BusinessProfile.fromJson(Map<String, dynamic> json) {
    final base = BusinessListItem.fromJson(json);
    return BusinessProfile(
      id: base.id,
      slug: base.slug,
      name: base.name,
      tagline: base.tagline,
      type: base.type,
      suburb: base.suburb,
      state: base.state,
      thumbnail: base.thumbnail,
      averageRating: base.averageRating,
      reviewCount: base.reviewCount,
      openNow: base.openNow,
      openNowKnown: base.openNowKnown,
      isClaimed: base.isClaimed,
      myClaimStatus: base.myClaimStatus,
      description: nullableText(json['description']),
      address: nullableText(json['address']),
      lat: _double(json['lat']),
      long: _double(json['long']),
      phone: nullableText(json['phone']),
      email: nullableText(json['email']),
      whatsapp: nullableText(json['whatsapp']),
      website: nullableText(json['website']),
      socials: _list(json['socials'], BusinessSocial.fromJson),
      hours: _list(json['hours'], BusinessHours.fromJson),
      offerings: _list(json['offerings'], BusinessOffering.fromJson),
      photos: json['photos'] is List
          ? (json['photos'] as List)
              .map((e) => nullableText(e))
              .whereType<String>()
              .toList()
          : <String>[],
      youtubeVideoId: nullableText(json['youtube_video_id']),
      reviews: _list(json['reviews'], BusinessReview.fromJson),
      isBookmarked: parseBool(json['is_bookmarked']),
    );
  }
}

/// A user's request to have their business added (status 0 pending, 1 approved, 2 rejected).
class BusinessRequest {
  final int id;
  final String name;
  final String? suburb;
  final int status;
  final String? rejectedReason;
  final String? businessSlug;
  final String? createdAt;

  BusinessRequest({
    required this.id,
    required this.name,
    this.suburb,
    required this.status,
    this.rejectedReason,
    this.businessSlug,
    this.createdAt,
  });

  factory BusinessRequest.fromJson(Map<String, dynamic> json) =>
      BusinessRequest(
        id: _int(json['id']) ?? 0,
        name: nullableText(json['name']) ?? '',
        suburb: nullableText(json['suburb']),
        status: _int(json['status']) ?? 0,
        rejectedReason: nullableText(json['rejected_reason']),
        businessSlug: nullableText(json['business_slug']),
        createdAt: nullableText(json['created_at']),
      );
}
