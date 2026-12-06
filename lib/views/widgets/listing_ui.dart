import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:url_launcher/url_launcher.dart';

import '../../config/app_colors.dart';
import '../../config/dimensions.dart';
import '../../controllers/frontend_listing_controller.dart';
import '../../controllers/wishlist_controller.dart';
import '../../data/models/frontend_listing_model.dart' as l;
import '../../routes/routes_name.dart';
import '../../themes/themes.dart';
import '../../utils/services/helpers.dart';
import '../../utils/services/localstorage/hive.dart';
import '../../utils/services/localstorage/keys.dart';
import 'spacing.dart';

/// Translate through the stored /api/languages map with an English fallback.
String tr(String key, [String? fallback]) {
  final map = HiveHelp.read(Keys.languageData);
  if (map is Map) {
    final v = map[key];
    if (v != null && v.toString().trim().isNotEmpty) return v.toString();
  }
  return fallback ?? key;
}

const String leafAsset = 'assets/images/mychautari_leaf.png';
const String logoAsset = 'assets/images/mychautari_logo.png';
const String logoLightAsset = 'assets/images/mychautari_logo_light.png';

/// Icon per MyChautari category (by name or bootstrap icon class).
IconData categoryIcon(String? name, {String? icon}) {
  final n = '${name ?? ''} ${icon ?? ''}'.toLowerCase();
  if (n.contains('room') ||
      n.contains('house') ||
      n.contains('rent') ||
      n.contains('accom') ||
      n.contains('bi-house')) {
    return Icons.home_outlined;
  }
  if (n.contains('job') || n.contains('work') || n.contains('briefcase')) {
    return Icons.work_outline;
  }
  if (n.contains('service') || n.contains('tool') || n.contains('wrench')) {
    return Icons.handyman_outlined;
  }
  if (n.contains('buy') ||
      n.contains('sell') ||
      n.contains('bag') ||
      n.contains('shop') ||
      n.contains('cart')) {
    return Icons.shopping_bag_outlined;
  }
  if (n.contains('event') || n.contains('calendar')) {
    return Icons.event_outlined;
  }
  return Icons.local_offer_outlined;
}

/// Alternates crimson/indigo per category for a bit of variety.
Color categoryColor(String? name) {
  final n = (name ?? '').toLowerCase();
  if (n.contains('job') || n.contains('event')) return AppColors.indigo;
  return AppColors.crimson;
}

/// Round category avatar (cream circle, crimson/indigo outline icon).
class CategoryAvatar extends StatelessWidget {
  final String? name;
  final String? icon;
  final double? size;
  const CategoryAvatar({super.key, this.name, this.icon, this.size});

  @override
  Widget build(BuildContext context) {
    final s = size ?? 56.h;
    return Container(
      width: s,
      height: s,
      decoration: BoxDecoration(
        color: Get.isDarkMode ? AppColors.darkCardColor : AppColors.cream,
        shape: BoxShape.circle,
      ),
      child: Icon(categoryIcon(name, icon: icon),
          size: s * .5,
          color: Get.isDarkMode ? AppColors.brass : categoryColor(name)),
    );
  }
}

/// Offer (crimson) / Wanted (brass) pill.
class OfferWantedBadge extends StatelessWidget {
  final bool isWanted;
  final bool small;
  const OfferWantedBadge(
      {super.key, required this.isWanted, this.small = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
          horizontal: small ? 8.w : 10.w, vertical: small ? 2.h : 4.h),
      decoration: BoxDecoration(
        color: isWanted ? AppColors.brass : AppColors.crimson,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Text(
        isWanted ? tr('Wanted') : tr('Offer'),
        style: TextStyle(
          fontSize: small ? 11.sp : 13.sp,
          fontWeight: FontWeight.w600,
          color: isWanted ? AppColors.onBrass : AppColors.onCrimson,
        ),
      ),
    );
  }
}

/// Pipal-leaf placeholder on a cream surface (no photo).
class LeafPlaceholder extends StatelessWidget {
  final double? height;
  final double? width;
  final BorderRadius? radius;
  const LeafPlaceholder({super.key, this.height, this.width, this.radius});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: width ?? double.infinity,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Get.isDarkMode ? AppColors.darkCardColorDeep : AppColors.cream,
        borderRadius: radius,
      ),
      child: FractionallySizedBox(
        heightFactor: .45,
        child: Opacity(
            opacity: .85,
            child: Image.asset(leafAsset, fit: BoxFit.contain)),
      ),
    );
  }
}

/// Network image with leaf placeholder for empty/failed URLs.
class ListingImage extends StatelessWidget {
  final String? url;
  final double? height;
  final double? width;
  final BorderRadius? radius;
  const ListingImage(
      {super.key, this.url, this.height, this.width, this.radius});

  @override
  Widget build(BuildContext context) {
    final u = (url ?? '').trim();
    if (u.isEmpty || u == 'null') {
      return LeafPlaceholder(height: height, width: width, radius: radius);
    }
    return ClipRRect(
      borderRadius: radius ?? BorderRadius.zero,
      child: CachedNetworkImage(
        imageUrl: u,
        height: height,
        width: width ?? double.infinity,
        fit: BoxFit.cover,
        placeholder: (_, __) =>
            LeafPlaceholder(height: height, width: width),
        errorWidget: (_, __, ___) =>
            LeafPlaceholder(height: height, width: width),
      ),
    );
  }
}

String postedAgoFor(String? serverText, DateTime? createdAt) {
  if (serverText != null && serverText.isNotEmpty) return serverText;
  if (createdAt == null) return '';
  try {
    return timeago.format(createdAt);
  } catch (_) {
    return '';
  }
}

/// Opens a listing's details screen.
void openListingDetails(dynamic slug) {
  final s = slug?.toString() ?? '';
  if (s.isEmpty) return;
  FrontendListingController.to.getFrontendListingDetailsList(slug: s);
  Get.toNamed(RoutesName.listingDetailsScreen);
}

Future<void> launchExternal(String url) async {
  try {
    final uri = Uri.parse(url);
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok) Helpers.showSnackBar(msg: tr('Could not open', 'Could not open'));
  } catch (_) {
    Helpers.showSnackBar(msg: tr('Could not open', 'Could not open'));
  }
}

/// 44dp save (heart) button used on cards.
class SaveButton extends StatelessWidget {
  final dynamic listingId;
  final bool onImage;
  const SaveButton({super.key, required this.listingId, this.onImage = true});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<WishlistController>(builder: (w) {
      final saved = w.wishListItem.contains(listingId);
      return Semantics(
        button: true,
        label: saved ? tr('Saved') : tr('Save'),
        child: InkResponse(
          radius: 24,
          onTap: () async {
            await WishlistController.to.addToWishlist(
                fields: {"listing_id": listingId.toString()},
                listingId: listingId);
          },
          child: SizedBox(
            width: 44,
            height: 44,
            child: Center(
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .92),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  saved ? Icons.favorite : Icons.favorite_border,
                  size: 18,
                  color: AppColors.crimson,
                ),
              ),
            ),
          ),
        ),
      );
    });
  }
}

/// Grid card for a classified post.
class ListingCard extends StatelessWidget {
  final String? image;
  final String title;
  final String? category;
  final String? location;
  final String? price;
  final bool isWanted;
  final String? postedAgo;
  final dynamic listingId;
  final VoidCallback? onTap;
  final bool showSave;
  const ListingCard({
    super.key,
    this.image,
    required this.title,
    this.category,
    this.location,
    this.price,
    this.isWanted = false,
    this.postedAgo,
    this.listingId,
    this.onTap,
    this.showSave = true,
  });

  factory ListingCard.fromDatum(l.Datum d, {bool showSave = true}) =>
      ListingCard(
        image: d.thumbnail?.toString(),
        title: (d.title ?? '').toString(),
        category: d.categories?.toString(),
        location: d.locationText ?? d.address?.toString(),
        price: d.price,
        isWanted: d.isWanted,
        postedAgo: postedAgoFor(d.postedAgo,
            d.createdAt is DateTime ? d.createdAt as DateTime : null),
        listingId: d.id,
        onTap: () => openListingDetails(d.slug),
        showSave: showSave,
      );

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final grey = AppThemes.getGreyColor();
    return Material(
      color: Get.isDarkMode ? AppColors.darkCardColor : AppColors.whiteColor,
      borderRadius: Dimensions.kBorderRadius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: Dimensions.kBorderRadius,
            border: Border.all(
                color: Get.isDarkMode
                    ? AppColors.darkCardColorDeep
                    : AppColors.black10),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 5,
                child: Stack(
                  children: [
                    Positioned.fill(child: ListingImage(url: image)),
                    Positioned(
                        left: 8.w,
                        top: 8.h,
                        child: OfferWantedBadge(isWanted: isWanted, small: true)),
                    if (showSave && listingId != null)
                      Positioned(
                          right: 0,
                          top: 0,
                          child: SaveButton(listingId: listingId)),
                  ],
                ),
              ),
              Expanded(
                flex: 6,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(10.w, 8.h, 10.w, 8.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (price != null && price!.isNotEmpty)
                        Text(price!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: t.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: Get.isDarkMode
                                    ? AppColors.brass
                                    : AppColors.crimson)),
                      Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: t.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600, height: 1.25),
                      ),
                      const Spacer(),
                      if (location != null && location!.isNotEmpty)
                        Row(
                          children: [
                            Icon(Icons.place_outlined, size: 14.h, color: grey),
                            HSpace(3.w),
                            Expanded(
                              child: Text(location!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: t.bodySmall?.copyWith(
                                      fontSize: 12.sp, color: grey)),
                            ),
                          ],
                        ),
                      if (postedAgo != null && postedAgo!.isNotEmpty)
                        Text(postedAgo!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: t.bodySmall
                                ?.copyWith(fontSize: 11.sp, color: grey)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Horizontal list-row card for a classified post.
class ListingRowCard extends StatelessWidget {
  final l.Datum data;
  const ListingRowCard({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final grey = AppThemes.getGreyColor();
    final loc = data.locationText ?? data.address?.toString();
    final ago = postedAgoFor(data.postedAgo,
        data.createdAt is DateTime ? data.createdAt as DateTime : null);
    return Material(
      color: Get.isDarkMode ? AppColors.darkCardColor : AppColors.whiteColor,
      borderRadius: Dimensions.kBorderRadius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => openListingDetails(data.slug),
        child: Container(
          padding: EdgeInsets.all(10.h),
          decoration: BoxDecoration(
            borderRadius: Dimensions.kBorderRadius,
            border: Border.all(
                color: Get.isDarkMode
                    ? AppColors.darkCardColorDeep
                    : AppColors.black10),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 104.w,
                height: 92.h,
                child: Stack(children: [
                  Positioned.fill(
                      child: ListingImage(
                          url: data.thumbnail?.toString(),
                          radius: BorderRadius.circular(8.r))),
                  Positioned(
                      left: 4.w,
                      top: 4.h,
                      child: OfferWantedBadge(
                          isWanted: data.isWanted, small: true)),
                ]),
              ),
              HSpace(12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (data.price != null)
                      Text(data.price!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: t.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: Get.isDarkMode
                                  ? AppColors.brass
                                  : AppColors.crimson)),
                    Text((data.title ?? '').toString(),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: t.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600, height: 1.25)),
                    VSpace(4.h),
                    if (loc != null && loc.isNotEmpty)
                      Row(children: [
                        Icon(Icons.place_outlined, size: 14.h, color: grey),
                        HSpace(3.w),
                        Expanded(
                            child: Text(loc,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: t.bodySmall?.copyWith(
                                    fontSize: 12.sp, color: grey))),
                      ]),
                    if (ago.isNotEmpty)
                      Text(ago,
                          style: t.bodySmall
                              ?.copyWith(fontSize: 11.sp, color: grey)),
                  ],
                ),
              ),
              SaveButton(listingId: data.id),
            ],
          ),
        ),
      ),
    );
  }
}

/// Branded empty/error state with an optional retry action.
class EmptyState extends StatelessWidget {
  final String title;
  final String? message;
  final String? actionText;
  final VoidCallback? onAction;
  final IconData icon;
  const EmptyState(
      {super.key,
      required this.title,
      this.message,
      this.actionText,
      this.onAction,
      this.icon = Icons.search_off_outlined});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 40.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 84.h,
              height: 84.h,
              decoration: BoxDecoration(
                  color: Get.isDarkMode
                      ? AppColors.darkCardColor
                      : AppColors.cream,
                  shape: BoxShape.circle),
              child: Icon(icon, size: 40.h, color: AppColors.crimson),
            ),
            VSpace(16.h),
            Text(title,
                textAlign: TextAlign.center,
                style: t.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
            if (message != null) ...[
              VSpace(6.h),
              Text(message!,
                  textAlign: TextAlign.center,
                  style: t.bodySmall?.copyWith(color: AppThemes.getGreyColor())),
            ],
            if (actionText != null && onAction != null) ...[
              VSpace(18.h),
              SizedBox(
                height: 48,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                      backgroundColor: AppColors.crimson,
                      foregroundColor: Colors.white),
                  onPressed: onAction,
                  child: Text(actionText!),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
