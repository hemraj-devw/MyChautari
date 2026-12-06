/// Shared null-safe parsing helpers for listing models.
bool parseBool(dynamic v) {
  if (v == null) return false;
  if (v is bool) return v;
  if (v is num) return v != 0;
  final s = v.toString().toLowerCase().trim();
  return s == 'true' || s == '1' || s == 'yes';
}

String? nullableText(dynamic v) {
  if (v == null) return null;
  final s = v.toString().trim();
  if (s.isEmpty || s == 'null') return null;
  return s;
}

/// "categories" may be a plain string (old API) or a list of {id,name,icon}.
String? categoriesToText(dynamic v) {
  if (v == null) return null;
  if (v is List) {
    return v
        .map((e) => e is Map ? (e['name'] ?? '').toString() : e.toString())
        .where((e) => e.isNotEmpty)
        .join(', ');
  }
  return v.toString();
}


class FrontendListingModel {
    Data? data;

    FrontendListingModel({
        this.data,
    });

    factory FrontendListingModel.fromJson(Map<String, dynamic> json) => FrontendListingModel(
        data: json["data"] == null ? null : Data.fromJson(json["data"]),
    );


}

class Data {
    List<Datum>? data;

    Data({
        this.data,
    });

    factory Data.fromJson(Map<String, dynamic> json) => Data(
        data: json["data"] == null ? [] : List<Datum>.from(json["data"]!.map((x) => Datum.fromJson(x))),
    );

}

class Datum {
    dynamic id;
    dynamic userId;
    dynamic purchasePackageId;
    dynamic countryId;
    dynamic stateId;
    dynamic cityId;
    dynamic title;
    dynamic slug;
    dynamic categories;
    dynamic address;
    dynamic lat;
    dynamic long;
    dynamic thumbnail;
   dynamic status;
   dynamic isActive;
   dynamic favouriteCount;
   dynamic averageRating;
   dynamic createdAt;
    User? user;
    // MyChautari classifieds fields (null-safe: absent on older servers)
    String? postType;
    bool isWanted;
    String? price;
    String? excerpt;
    String? postedAgo;
    String? locationText;
    // MyChautari: Claim Business list only. null = not claimed, 0 = pending, 1 = approved, 2 = rejected
    int? myClaimStatus;

    Datum({
        this.id,
        this.userId,
        this.purchasePackageId,
        this.countryId,
        this.stateId,
        this.cityId,
        this.title,
        this.slug,
        this.categories,
        this.address,
        this.lat,
        this.long,
        this.thumbnail,
        this.status,
        this.isActive,
        this.favouriteCount,
        this.averageRating,
        this.createdAt,
        this.user,
        this.postType,
        this.isWanted = false,
        this.price,
        this.excerpt,
        this.postedAgo,
        this.locationText,
        this.myClaimStatus,
    });

    factory Datum.fromJson(Map<String, dynamic> json) => Datum(
        id: json["id"],
        userId: json["user_id"],
        purchasePackageId: json["purchase_package_id"],
        countryId: json["country_id"],
        stateId: json["state_id"],
        cityId: json["city_id"],
        title: json["title"],
        slug: json["slug"],
        categories: categoriesToText(json["categories"]),
        address: json["address"],
        lat: json["lat"],
        long: json["long"],
        thumbnail: json["thumbnail"],
        status: json["status"],
        isActive: json["is_active"],
        favouriteCount: json["favourite_count"],
        averageRating: json["average_rating"],
        createdAt: json["created_at"] == null ? null : DateTime.tryParse(json["created_at"].toString()),
        user: json["user"] is Map<String, dynamic> ? User.fromJson(json["user"]) : null,
        postType: nullableText(json["post_type"]),
        isWanted: parseBool(json["is_wanted"]) ||
            (nullableText(json["post_type"])?.toLowerCase() == 'wanted'),
        price: nullableText(json["price"] is Map ? json["price"]["value"] : json["price"]),
        excerpt: nullableText(json["excerpt"]),
        postedAgo: nullableText(json["posted_ago"]),
        locationText: nullableText(json["location_text"]),
        myClaimStatus: int.tryParse(json["my_claim_status"]?.toString() ?? ""),
    );


}

class User {
    dynamic firstname;
    dynamic lastname;
    dynamic username;

    User({
        this.firstname,
        this.lastname,
        this.username,
    });

    factory User.fromJson(Map<String, dynamic> json) => User(
        firstname: json["firstname"],
        lastname: json["lastname"],
        username: json["username"],
    );

  
}
