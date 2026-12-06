import 'frontend_listing_model.dart' show parseBool, nullableText, categoriesToText;

class FrontendListingDetailsModel {
  Data? data;

  FrontendListingDetailsModel({
    this.data,
  });

  factory FrontendListingDetailsModel.fromJson(Map<String, dynamic> json) =>
      FrontendListingDetailsModel(
        data: json["data"] == null ? null : Data.fromJson(json["data"]),
      );
}

class Data {
  dynamic id;
  dynamic userId;
  dynamic current_url;
  dynamic categories;
  dynamic purchasePackageId;
  dynamic countryId;
  dynamic stateId;
  dynamic cityId;
  dynamic title;
  dynamic slug;
  dynamic email;
  dynamic phone;
  dynamic description;
  dynamic address;
  dynamic lat;
  dynamic long;
  dynamic youtubeVideoId;
  dynamic thumbnail;
  dynamic status;
  dynamic totalListingViews;
  dynamic reviewDone;
  dynamic isActive;
  dynamic whatsappNumber;
  dynamic repliesText;
  dynamic bodyText;
  dynamic createdAt;
  dynamic averageRating;
  List<ListingImage>? listingImages;
  List<ListingAmenity>? listingAmenities;
  List<GetProduct>? getProducts;
  List<GetBusinessHour>? getBusinessHour;
  List<GetSocialInfo>? getSocialInfo;
  List<GetReview>? getReviews;
  Package? package;
  User? user;

  // MyChautari classifieds fields (null-safe: absent on older servers)
  String? postType;
  bool isWanted;
  List<Fact> facts;
  Fact? price;
  String? body;
  Contact? contact;
  List<CategoryRef> categoryList;
  Poster? poster;
  List<RelatedPost> relatedPosts;
  String? postedAgo;
  String? locationText;

  Data({
    this.id,
    this.userId,
    this.current_url,
    this.categories,
    this.purchasePackageId,
    this.countryId,
    this.stateId,
    this.cityId,
    this.title,
    this.slug,
    this.email,
    this.phone,
    this.description,
    this.address,
    this.lat,
    this.long,
    this.youtubeVideoId,
    this.thumbnail,
    this.status,
    this.totalListingViews,
    this.reviewDone,
    this.isActive,
    this.whatsappNumber,
    this.repliesText,
    this.bodyText,
    this.createdAt,
    this.averageRating,
    this.listingImages,
    this.listingAmenities,
    this.getProducts,
    this.getBusinessHour,
    this.getSocialInfo,
    this.getReviews,
    this.package,
    this.user,
    this.postType,
    this.isWanted = false,
    this.facts = const [],
    this.price,
    this.body,
    this.contact,
    this.categoryList = const [],
    this.poster,
    this.relatedPosts = const [],
    this.postedAgo,
    this.locationText,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        id: json["id"],
        userId: json["user_id"],
        current_url: json["current_url"],
        categories: categoriesToText(json["categories"]),
        purchasePackageId: json["purchase_package_id"],
        countryId: json["country_id"],
        stateId: json["state_id"],
        cityId: json["city_id"],
        title: json["title"],
        slug: json["slug"],
        email: json["email"],
        phone: json["phone"],
        description: json["description"],
        address: json["address"],
        lat: json["lat"],
        long: json["long"],
        youtubeVideoId: json["youtube_video_id"],
        thumbnail: json["thumbnail"],
        status: json["status"],
        totalListingViews: json["total_listing_views"],
        reviewDone: json["reviewDone"],
        isActive: json["is_active"],
        whatsappNumber: json["whatsapp_number"],
        repliesText: json["replies_text"],
        bodyText: json["body_text"],
        createdAt: json["created_at"] == null
            ? null
            : DateTime.tryParse(json["created_at"].toString()),
        averageRating: json["average_rating"] ?? 0,
        listingImages: json["listing_images"] == null
            ? []
            : List<ListingImage>.from(
                json["listing_images"]!.map((x) => ListingImage.fromJson(x))),
        listingAmenities: json["listing_amenities"] == null
            ? []
            : List<ListingAmenity>.from(json["listing_amenities"]!
                .map((x) => ListingAmenity.fromJson(x))),
        getProducts: json["get_products"] == null
            ? []
            : List<GetProduct>.from(
                json["get_products"]!.map((x) => GetProduct.fromJson(x))),
        getBusinessHour: json["get_business_hour"] == null
            ? []
            : List<GetBusinessHour>.from(json["get_business_hour"]!
                .map((x) => GetBusinessHour.fromJson(x))),
        getSocialInfo: json["get_social_info"] == null
            ? []
            : List<GetSocialInfo>.from(
                json["get_social_info"]!.map((x) => GetSocialInfo.fromJson(x))),
        getReviews: json["get_reviews"] == null
            ? []
            : List<GetReview>.from(
                json["get_reviews"]!.map((x) => GetReview.fromJson(x))),
        package:
            json["package"] == null ? null : Package.fromJson(json["package"]),
        user: json["user"] is Map<String, dynamic>
            ? User.fromJson(json["user"])
            : null,
        postType: nullableText(json["post_type"]),
        isWanted: parseBool(json["is_wanted"]) ||
            nullableText(json["post_type"])?.toLowerCase() == 'wanted',
        facts: _list(json["facts"], (m) => Fact.fromJson(m))
            .where((f) => f.label.isNotEmpty && f.value.isNotEmpty)
            .toList(),
        price: json["price"] is Map<String, dynamic>
            ? Fact.fromJson(json["price"])
            : (nullableText(json["price"]) != null
                ? Fact(label: 'Price', value: nullableText(json["price"])!)
                : null),
        body: nullableText(json["body"]),
        contact: json["contact"] is Map<String, dynamic>
            ? Contact.fromJson(json["contact"])
            : null,
        categoryList: _list(json["categories"], (m) => CategoryRef.fromJson(m)),
        poster: json["poster"] is Map<String, dynamic>
            ? Poster.fromJson(json["poster"])
            : null,
        relatedPosts:
            _list(json["related_posts"], (m) => RelatedPost.fromJson(m)),
        postedAgo: nullableText(json["posted_ago"]),
        locationText: nullableText(json["location_text"]),
      );

  // ---------- Fallbacks for older servers ----------
  ParsedDescription? _parsed;
  ParsedDescription get parsedDescription =>
      _parsed ??= ParsedDescription.parse(description?.toString());

  /// Key details: server "facts" or parsed from the description.
  List<Fact> get effectiveFacts => (facts.isNotEmpty
          ? facts
          : parsedDescription.facts)
      .where((f) => !_postTypeLabels.contains(f.label.toLowerCase()))
      .toList();

  static const _postTypeLabels = ['post type', 'type'];

  /// Wanted flag: server value or the "Post type" fact in the description.
  bool get effectiveIsWanted {
    if (isWanted) return true;
    if (postType != null) return postType!.toLowerCase().contains('want');
    for (final f in [...facts, ...parsedDescription.facts]) {
      if (_postTypeLabels.contains(f.label.toLowerCase())) {
        return f.value.toLowerCase().contains('want');
      }
    }
    return false;
  }

  /// Plain-text body without the facts block.
  String get effectiveBody {
    if (body != null && body!.trim().isNotEmpty) return body!.trim();
    return parsedDescription.body;
  }

  static const priceLabels = [
    'price',
    'rent per week',
    'rent',
    'pay',
    'price/rate',
    'rate',
    'entry',
  ];

  /// Price headline: server "price" or the first price-like fact.
  Fact? get effectivePrice {
    if (price != null && price!.value.isNotEmpty) return price;
    for (final label in priceLabels) {
      for (final f in effectiveFacts) {
        if (f.label.toLowerCase() == label) return f;
      }
    }
    return null;
  }

  String? get effectiveLocation =>
      locationText ?? nullableText(address);
}

List<T> _list<T>(dynamic v, T Function(Map<String, dynamic>) f) {
  if (v is! List) return <T>[];
  return v.whereType<Map<String, dynamic>>().map(f).toList();
}

class Fact {
  final String label;
  final String value;
  Fact({required this.label, required this.value});
  factory Fact.fromJson(Map<String, dynamic> json) => Fact(
        label: nullableText(json["label"]) ?? '',
        value: nullableText(json["value"]) ?? '',
      );
}

class Contact {
  String? phoneDisplay;
  String? phoneTel;
  String? whatsappLink;
  String? email;
  bool canMessage;
  Contact(
      {this.phoneDisplay,
      this.phoneTel,
      this.whatsappLink,
      this.email,
      this.canMessage = false});
  factory Contact.fromJson(Map<String, dynamic> json) => Contact(
        phoneDisplay: nullableText(json["phone_display"]),
        phoneTel: nullableText(json["phone_tel"]),
        whatsappLink: nullableText(json["whatsapp_link"]),
        email: nullableText(json["email"]),
        canMessage: parseBool(json["can_message"]),
      );
}

class CategoryRef {
  dynamic id;
  String? name;
  String? icon;
  CategoryRef({this.id, this.name, this.icon});
  factory CategoryRef.fromJson(Map<String, dynamic> json) => CategoryRef(
        id: json["id"],
        name: nullableText(json["name"]),
        icon: nullableText(json["icon"]),
      );
}

class Poster {
  String? username;
  String? name;
  String? image;
  String? memberSince;
  int? totalActiveListings;
  Poster(
      {this.username,
      this.name,
      this.image,
      this.memberSince,
      this.totalActiveListings});
  factory Poster.fromJson(Map<String, dynamic> json) => Poster(
        username: nullableText(json["username"]),
        name: nullableText(json["name"]),
        image: nullableText(json["image"]),
        memberSince: nullableText(json["member_since"]),
        totalActiveListings:
            int.tryParse(json["total_active_listings"]?.toString() ?? ''),
      );
}

class RelatedPost {
  dynamic id;
  String? slug;
  String? title;
  String? thumbnail;
  String? city;
  String? price;
  String? postType;
  String? postedAgo;
  RelatedPost(
      {this.id,
      this.slug,
      this.title,
      this.thumbnail,
      this.city,
      this.price,
      this.postType,
      this.postedAgo});
  bool get isWanted => postType?.toLowerCase() == 'wanted';
  factory RelatedPost.fromJson(Map<String, dynamic> json) => RelatedPost(
        id: json["id"],
        slug: nullableText(json["slug"]),
        title: nullableText(json["title"]),
        thumbnail: nullableText(json["thumbnail"]),
        city: nullableText(json["city"]),
        price: nullableText(
            json["price"] is Map ? json["price"]["value"] : json["price"]),
        postType: nullableText(json["post_type"]),
        postedAgo: nullableText(json["posted_ago"]),
      );
}

/// Splits a description into the leading "Label: value" facts block and
/// the remaining body text. Handles both plain text and the
/// `<ul><li><strong>Label:</strong> value</li></ul>` HTML block.
class ParsedDescription {
  final List<Fact> facts;
  final String body;
  ParsedDescription(this.facts, this.body);

  static String _decode(String s) => s
      .replaceAll('&amp;', '&')
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&quot;', '"')
      .replaceAll('&#39;', "'")
      .replaceAll('&#039;', "'")
      .replaceAll('&nbsp;', ' ');

  static final _factLine = RegExp(r'^\s*([^:\n]{1,40}?)\s*:\s*(.+?)\s*$');

  static ParsedDescription parse(String? raw) {
    if (raw == null || raw.trim().isEmpty || raw.trim() == 'null') {
      return ParsedDescription([], '');
    }
    var text = raw.replaceAll('\r\n', '\n');
    // Turn common HTML into line breaks, then strip remaining tags.
    text = text
        .replaceAll(RegExp(r'<\s*br\s*/?>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'</\s*(li|p|div|h\d)\s*>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'</\s*ul\s*>', caseSensitive: false), '\n\n')
        .replaceAll(RegExp(r'<[^>]+>'), '');
    text = _decode(text);
    final lines = text.split('\n');
    final facts = <Fact>[];
    int i = 0;
    // skip leading blank lines
    while (i < lines.length && lines[i].trim().isEmpty) {
      i++;
    }
    while (i < lines.length && lines[i].trim().isNotEmpty) {
      final m = _factLine.firstMatch(lines[i]);
      if (m == null || m.group(1)!.contains('http')) break;
      facts.add(Fact(label: m.group(1)!.trim(), value: m.group(2)!.trim()));
      i++;
    }
    final rest = (facts.isEmpty ? lines : lines.sublist(i))
        .join('\n')
        .replaceAll(RegExp(r'\n{3,}'), '\n\n')
        .trim();
    return ParsedDescription(facts, rest);
  }
}

class GetBusinessHour {
  dynamic id;
  dynamic workingDay;
  dynamic startTime;
  dynamic endTime;

  GetBusinessHour({
    this.id,
    this.workingDay,
    this.startTime,
    this.endTime,
  });

  factory GetBusinessHour.fromJson(Map<String, dynamic> json) =>
      GetBusinessHour(
        id: json["id"],
        workingDay: json["working_day"],
        startTime: json["start_time"],
        endTime: json["end_time"],
      );
}

class GetProduct {
  dynamic id;
  dynamic productTitle;
  dynamic productPrice;
  dynamic productDescription;
  dynamic productThumbnail;
  List<ProductImage>? productImage;

  GetProduct({
    this.id,
    this.productTitle,
    this.productPrice,
    this.productDescription,
    this.productThumbnail,
    this.productImage,
  });

  factory GetProduct.fromJson(Map<String, dynamic> json) => GetProduct(
        id: json["id"],
        productTitle: json["product_title"],
        productPrice: json["product_price"],
        productDescription: json["product_description"],
        productThumbnail: json["product_thumbnail"],
        productImage: json["product_image"] == null
            ? []
            : List<ProductImage>.from(
                json["product_image"]!.map((x) => ProductImage.fromJson(x))),
      );
}

class ProductImage {
  dynamic id;
  dynamic productImage;

  ProductImage({
    this.id,
    this.productImage,
  });

  factory ProductImage.fromJson(Map<String, dynamic> json) => ProductImage(
        id: json["id"],
        productImage: json["product_image"],
      );
}

class GetSocialInfo {
  dynamic id;
  dynamic socialIcon;
  dynamic socialUrl;
  dynamic userId;

  GetSocialInfo({
    this.id,
    this.socialIcon,
    this.socialUrl,
    this.userId,
  });

  factory GetSocialInfo.fromJson(Map<String, dynamic> json) => GetSocialInfo(
        id: json["id"],
        socialIcon: json["social_icon"],
        socialUrl: json["social_url"],
        userId: json["user_id"],
      );
}

class ListingAmenity {
  dynamic id;
  dynamic amenityId;
  dynamic title;
  dynamic icon;
  dynamic status;

  ListingAmenity({
    this.id,
    this.amenityId,
    this.title,
    this.icon,
    this.status,
  });

  factory ListingAmenity.fromJson(Map<String, dynamic> json) => ListingAmenity(
        id: json["id"],
        amenityId: json["amenity_id"],
        title: json["title"],
        icon: json["icon"],
        status: json["status"],
      );
}

class ListingImage {
  dynamic id;
  dynamic listingImage;

  ListingImage({
    this.id,
    this.listingImage,
  });

  factory ListingImage.fromJson(Map<String, dynamic> json) => ListingImage(
        id: json["id"],
        listingImage: json["listing_image"],
      );
}

class Package {
  dynamic id;
  dynamic packageId;
  dynamic isVideo;
  dynamic isProduct;
  dynamic isWhatsapp;
  dynamic isMessenger;

  Package({
    this.id,
    this.packageId,
    this.isVideo,
    this.isProduct,
    this.isWhatsapp,
    this.isMessenger,
  });

  factory Package.fromJson(Map<String, dynamic> json) => Package(
        id: json["id"],
        packageId: json["package_id"],
        isVideo: json["is_video"],
        isProduct: json["is_product"],
        isWhatsapp: json["is_whatsapp"],
        isMessenger: json["is_messenger"],
      );
}

class User {
  dynamic id;
  dynamic firstname;
  dynamic lastname;
  dynamic username;
  dynamic website;
  dynamic languageId;
  dynamic email;
  dynamic countryCode;
  dynamic country;
  dynamic phoneCode;
  dynamic phone;
  dynamic coverImage;
  dynamic image;
  dynamic addressOne;
  dynamic addressTwo;
  dynamic bio;
  dynamic followerCount;
  dynamic totalListingsAnUser;
  List<GetSocialInfo>? socialLinks;
  dynamic created_at;

  User({
    this.id,
    this.firstname,
    this.lastname,
    this.username,
    this.website,
    this.languageId,
    this.email,
    this.countryCode,
    this.country,
    this.phoneCode,
    this.phone,
    this.coverImage,
    this.image,
    this.addressOne,
    this.addressTwo,
    this.bio,
    this.followerCount,
    this.totalListingsAnUser,
    this.socialLinks,
    this.created_at,
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
        id: json["id"],
        firstname: json["firstname"],
        lastname: json["lastname"],
        username: json["username"],
        website: json["website"],
        languageId: json["language_id"],
        email: json["email"],
        countryCode: json["country_code"],
        country: json["country"],
        phoneCode: json["phone_code"],
        phone: json["phone"],
        coverImage: json["cover_image"],
        image: json["image"],
        addressOne: json["address_one"],
        addressTwo: json["address_two"],
        bio: json["bio"],
        followerCount: json["follower_count"],
        totalListingsAnUser: json["total_listings_an_user"],
        created_at: json["created_at"],
        socialLinks: json["social_links"] == null
            ? []
            : List<GetSocialInfo>.from(
                json["social_links"]!.map((x) => GetSocialInfo.fromJson(x))),
      );
}

class GetReview {
  dynamic id;
  dynamic userId;
  dynamic rating;
  dynamic review;
  dynamic username;
  dynamic image;
  dynamic createdAt;

  GetReview({
    this.id,
    this.userId,
    this.rating,
    this.review,
    this.username,
    this.image,
    this.createdAt,
  });

  factory GetReview.fromJson(Map<String, dynamic> json) => GetReview(
        id: json["id"],
        userId: json["user_id"],
        rating: json["rating"],
        review: json["review"],
        username: json["username"],
        image: json["image"],
        createdAt: json["created_at"] == null
            ? null
            : DateTime.tryParse(json["created_at"].toString()),
      );
}
