import 'package:carousel_slider/carousel_slider.dart' as c;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:photo_view/photo_view.dart';
import 'package:readmore/readmore.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../config/app_colors.dart';
import '../../../../config/dimensions.dart';
import '../../../../controllers/frontend_listing_controller.dart';
import '../../../../controllers/moderation_controller.dart';
import '../../../../controllers/wishlist_controller.dart';
import '../../../../data/models/frontend_listing_details_model.dart' as fl;
import '../../../../data/models/frontend_listing_model.dart' show nullableText;
import '../../../../routes/routes_name.dart';
import '../../../../themes/themes.dart';
import '../../../../utils/services/helpers.dart';
import '../../../../utils/services/localstorage/hive.dart';
import '../../../../utils/services/localstorage/keys.dart';
import '../../../widgets/custom_appbar.dart';
import '../../../widgets/listing_ui.dart';
import '../../../widgets/moderation_ui.dart';
import '../../../widgets/spacing.dart';
import '../../../widgets/view_photos.dart';

/// Post details, mirroring the website's redesigned post page.
class ListingDetailsScreen extends StatelessWidget {
  ListingDetailsScreen({super.key});

  final ScrollController _scroll = ScrollController();

  @override
  Widget build(BuildContext context) {
    return GetBuilder<FrontendListingController>(builder: (ctrl) {
      if (ctrl.isLoading) {
        return Scaffold(
          appBar: CustomAppBar(title: tr('Listing Details', 'Ad details')),
          body: Helpers.appLoader(),
        );
      }
      if (ctrl.listingDetailsList.isEmpty) {
        return Scaffold(
          appBar: CustomAppBar(title: tr('Listing Details', 'Ad details')),
          body: EmptyState(
            icon: Icons.error_outline,
            title: tr('Ad not available', 'This ad is not available'),
            message: tr('It may have been removed or expired.',
                'It may have been removed or expired.'),
            actionText: tr('Go back', 'Go back'),
            onAction: () => Get.back(),
          ),
        );
      }
      final d = ctrl.listingDetailsList[0];
      return Scaffold(
        backgroundColor: AppThemes.getDarkBgColor(),
        body: CustomScrollView(
          controller: _scroll,
          slivers: [
            SliverToBoxAdapter(child: _Gallery(d: d, ctrl: ctrl)),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 24.h),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _Header(d: d),
                  _KeyDetails(d: d),
                  _Description(d: d),
                  _Features(d: d),
                  _Location(d: d),
                  _PostedBy(d: d, ctrl: ctrl),
                  _SafetyTips(d: d),
                  _Related(d: d, ctrl: ctrl, scroll: _scroll),
                ]),
              ),
            ),
          ],
        ),
        bottomNavigationBar: _ContactBar(d: d, ctrl: ctrl),
      );
    });
  }
}

// ---------------------------------------------------------------------------
// Section helpers
// ---------------------------------------------------------------------------

Widget _sectionTitle(BuildContext context, String text) => Padding(
      padding: EdgeInsets.only(top: 24.h, bottom: 10.h),
      child: Text(text,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w600,
              color: Get.isDarkMode ? AppColors.whiteColor : AppColors.indigo)),
    );

BoxDecoration _cardDeco() => BoxDecoration(
      color: Get.isDarkMode ? AppColors.darkCardColor : AppColors.whiteColor,
      borderRadius: Dimensions.kBorderRadius,
      border: Border.all(
          color: Get.isDarkMode ? AppColors.darkCardColorDeep : AppColors.black10),
    );

// ---------------------------------------------------------------------------
// Gallery + overlay buttons
// ---------------------------------------------------------------------------

class _Gallery extends StatelessWidget {
  final fl.Data d;
  final FrontendListingController ctrl;
  const _Gallery({required this.d, required this.ctrl});

  @override
  Widget build(BuildContext context) {
    final height = Dimensions.screenHeight * .36;
    final images = (d.listingImages ?? [])
        .where((e) => (e.listingImage ?? '').toString().trim().isNotEmpty)
        .toList();
    final thumb = (d.thumbnail ?? '').toString().trim();
    final hasThumb = thumb.isNotEmpty && thumb != 'null';
    final count = images.isNotEmpty ? images.length : (hasThumb ? 1 : 0);

    Widget gallery;
    if (count == 0) {
      gallery = LeafPlaceholder(height: height);
    } else {
      gallery = c.CarouselSlider.builder(
        itemCount: count,
        itemBuilder: (_, i, __) {
          final url =
              images.isNotEmpty ? images[i].listingImage.toString() : thumb;
          return GestureDetector(
            onTap: () {
              if (images.isNotEmpty) {
                Get.to(() => ViewPhotos(imageIndex: i, imageList: images));
              } else {
                Get.to(() => Scaffold(
                    appBar: CustomAppBar(title: tr('Photos', 'Photos')),
                    body: PhotoView(imageProvider: NetworkImage(url))));
              }
            },
            child: ListingImage(url: url, height: height),
          );
        },
        options: c.CarouselOptions(
          height: height,
          viewportFraction: 1,
          enableInfiniteScroll: count > 1,
          onPageChanged: (i, _) {
            ctrl.carouselIndex = i;
            ctrl.update();
          },
        ),
      );
    }

    return SizedBox(
      height: height,
      child: Stack(
        children: [
          Positioned.fill(child: gallery),
          // dark scrim behind the overlay buttons
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: 110.h,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: .55),
                      Colors.transparent
                    ],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
              child: Row(
                children: [
                  _OverlayButton(
                      icon: Icons.arrow_back,
                      label: tr('Back', 'Back'),
                      onTap: () => Get.back()),
                  const Spacer(),
                  GetBuilder<WishlistController>(builder: (w) {
                    final s = w.wishListItem.contains(d.id);
                    return _OverlayButton(
                        icon: s ? Icons.favorite : Icons.favorite_border,
                        label: s ? tr('Saved', 'Saved') : tr('Save', 'Save'),
                        onTap: () async {
                          await WishlistController.to.addToWishlist(
                              fields: {"listing_id": d.id.toString()},
                              listingId: d.id);
                        });
                  }),
                  SizedBox(width: 8.w),
                  _OverlayButton(
                      icon: Icons.share_outlined,
                      label: tr('Share', 'Share'),
                      onTap: () {
                        final url = (d.current_url ?? '').toString();
                        if (url.isEmpty) return;
                        Share.share('${d.title ?? ''}\n$url');
                      }),
                  if (!_isMyAd(d)) ...[
                    SizedBox(width: 8.w),
                    _OverlayButton(
                        icon: Icons.more_vert,
                        label: tr('More options', 'More options'),
                        onTap: () => _openAdActions(context, d)),
                  ],
                ],
              ),
            ),
          ),
          if (count > 1)
            Positioned(
              right: 12.w,
              bottom: 12.h,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: .6),
                    borderRadius: BorderRadius.circular(20.r)),
                child: Text('${ctrl.carouselIndex + 1} / $count',
                    style: TextStyle(color: Colors.white, fontSize: 12.sp)),
              ),
            ),
        ],
      ),
    );
  }
}

class _OverlayButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _OverlayButton(
      {required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: Colors.black.withValues(alpha: .45),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 46,
            height: 46,
            child: Icon(icon, color: Colors.white, size: 22),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Report / block (Apple 1.2 / Google Play UGC)
// ---------------------------------------------------------------------------

bool _isMyAd(fl.Data d) => ModerationController.isMe(d.userId);

int? _adId(fl.Data d) => int.tryParse('${d.id}');

int? _posterId(fl.Data d) => int.tryParse('${d.userId ?? d.user?.id ?? ''}');

String _posterName(fl.Data d) {
  final p = d.poster;
  final u = d.user;
  String name = p?.name ?? '';
  if (name.isEmpty && u != null) {
    name = [u.firstname, u.lastname]
        .where((e) => e != null && e.toString() != 'null')
        .join(' ')
        .trim();
  }
  if (name.isEmpty) name = p?.username ?? u?.username?.toString() ?? '';
  return name;
}

/// Overflow menu on someone else's ad: report the ad, block the poster.
void _openAdActions(BuildContext context, fl.Data d) {
  final posterId = _posterId(d);
  showModalBottomSheet(
    context: context,
    useSafeArea: true,
    backgroundColor: AppThemes.getDarkBgColor(),
    shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r))),
    builder: (sheetCtx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          VSpace(8.h),
          if (_adId(d) != null)
            ListTile(
              leading:
                  const Icon(Icons.flag_outlined, color: AppColors.crimson),
              title: Text(tr('Report this ad', 'Report this ad')),
              onTap: () {
                Navigator.of(sheetCtx).pop();
                showReportSheet(context, listingId: _adId(d));
              },
            ),
          if (posterId != null)
            ListTile(
              leading: const Icon(Icons.block, color: AppColors.crimson),
              title: Text(tr('Block this user', 'Block this user')),
              subtitle: Text(_posterName(d)),
              onTap: () {
                Navigator.of(sheetCtx).pop();
                confirmAndBlockUser(context,
                    userId: posterId, name: _posterName(d));
              },
            ),
          VSpace(8.h),
        ],
      ),
    ),
  );
}

// ---------------------------------------------------------------------------
// Header: badges, title, price, meta
// ---------------------------------------------------------------------------

class _Header extends StatelessWidget {
  final fl.Data d;
  const _Header({required this.d});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final grey = AppThemes.getGreyColor();
    final cats = d.categoryList.isNotEmpty
        ? d.categoryList
        : (d.categories ?? '')
            .toString()
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty && e != 'null')
            .map((e) => fl.CategoryRef(name: e))
            .toList();
    final price = d.effectivePrice;
    final created =
        d.createdAt is DateTime ? d.createdAt as DateTime : null;
    final ago = postedAgoFor(d.postedAgo, created);
    final loc = d.effectiveLocation;
    final views = (d.totalListingViews ?? '').toString();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8.w,
          runSpacing: 6.h,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            OfferWantedBadge(isWanted: d.effectiveIsWanted),
            ...cats.map((cat) => Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: Get.isDarkMode
                        ? AppColors.darkCardColor
                        : AppColors.cream,
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(categoryIcon(cat.name, icon: cat.icon),
                        size: 14.h,
                        color: Get.isDarkMode
                            ? AppColors.brass
                            : categoryColor(cat.name)),
                    HSpace(4.w),
                    Text(cat.name ?? '',
                        style: t.bodySmall?.copyWith(
                            fontSize: 13.sp,
                            color: Get.isDarkMode
                                ? AppColors.whiteColor
                                : AppColors.indigo)),
                  ]),
                )),
          ],
        ),
        VSpace(10.h),
        Text(
          (d.title ?? '').toString(),
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: t.bodyLarge?.copyWith(
              fontSize: 21.sp, fontWeight: FontWeight.w600, height: 1.25),
        ),
        if (price != null) ...[
          VSpace(8.h),
          Text.rich(TextSpan(children: [
            TextSpan(
                text: price.value,
                style: TextStyle(
                    fontSize: 24.sp,
                    fontWeight: FontWeight.w700,
                    color: Get.isDarkMode
                        ? AppColors.brass
                        : AppColors.crimson)),
            if (price.label.isNotEmpty &&
                price.label.toLowerCase() != 'price')
              TextSpan(
                  text: '  ${tr(price.label, price.label)}',
                  style: TextStyle(fontSize: 13.sp, color: grey)),
          ])),
        ],
        VSpace(8.h),
        Wrap(
          spacing: 12.w,
          runSpacing: 4.h,
          children: [
            if (loc != null)
              _meta(t, Icons.place_outlined, loc, grey),
            if (ago.isNotEmpty) _meta(t, Icons.schedule, ago, grey),
            if (views.isNotEmpty && views != 'null')
              _meta(t, Icons.visibility_outlined,
                  '$views ${tr('views', 'views')}', grey),
          ],
        ),
      ],
    );
  }

  Widget _meta(TextTheme t, IconData i, String s, Color grey) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(i, size: 15.h, color: grey),
          HSpace(3.w),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 220.w),
            child: Text(s,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: t.bodySmall?.copyWith(color: grey, fontSize: 13.sp)),
          ),
        ],
      );
}

// ---------------------------------------------------------------------------
// Key details grid
// ---------------------------------------------------------------------------

class _KeyDetails extends StatelessWidget {
  final fl.Data d;
  const _KeyDetails({required this.d});

  @override
  Widget build(BuildContext context) {
    final facts = d.effectiveFacts;
    if (facts.isEmpty) return const SizedBox.shrink();
    final t = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(context, tr('Key details', 'Key details')),
        Container(
          decoration: _cardDeco(),
          padding: EdgeInsets.all(12.h),
          child: LayoutBuilder(builder: (context, box) {
            final w = (box.maxWidth - 12.w) / 2;
            return Wrap(
              spacing: 12.w,
              runSpacing: 12.h,
              children: facts
                  .map((f) => SizedBox(
                        width: w,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(tr(f.label, f.label),
                                style: t.bodySmall?.copyWith(
                                    fontSize: 12.sp,
                                    color: AppThemes.getGreyColor())),
                            VSpace(2.h),
                            Text(f.value,
                                style: t.bodyMedium
                                    ?.copyWith(fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ))
                  .toList(),
            );
          }),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Description
// ---------------------------------------------------------------------------

class _Description extends StatelessWidget {
  final fl.Data d;
  const _Description({required this.d});

  @override
  Widget build(BuildContext context) {
    final body = d.effectiveBody;
    if (body.isEmpty) return const SizedBox.shrink();
    final t = Theme.of(context).textTheme;
    final link = TextStyle(
        color: Get.isDarkMode ? AppColors.brass : AppColors.crimson,
        fontWeight: FontWeight.w600);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(context, tr('Description', 'Description')),
        ReadMoreText(
          body,
          trimMode: TrimMode.Line,
          trimLines: 6,
          trimCollapsedText: ' ${tr('Read more', 'Read more')}',
          trimExpandedText: ' ${tr('Show less', 'Show less')}',
          colorClickableText:
              Get.isDarkMode ? AppColors.brass : AppColors.crimson,
          moreStyle: link,
          lessStyle: link,
          style: t.bodyMedium?.copyWith(
              fontWeight: FontWeight.w400,
              height: 1.5,
              color: Get.isDarkMode ? AppColors.black20 : AppColors.black80),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Features (amenities)
// ---------------------------------------------------------------------------

class _Features extends StatelessWidget {
  final fl.Data d;
  const _Features({required this.d});

  @override
  Widget build(BuildContext context) {
    final items = (d.listingAmenities ?? [])
        .map((e) => (e.title ?? '').toString())
        .where((e) => e.isNotEmpty && e != 'null')
        .toList();
    if (items.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(context, tr('Features', 'Features')),
        Wrap(
          spacing: 8.w,
          runSpacing: 8.h,
          children: items
              .map((s) => Chip(
                    avatar: Icon(Icons.check,
                        size: 16,
                        color: Get.isDarkMode
                            ? AppColors.brass
                            : AppColors.crimson),
                    label: Text(s),
                    backgroundColor: Get.isDarkMode
                        ? AppColors.darkCardColor
                        : AppColors.cream,
                    side: BorderSide.none,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20.r)),
                  ))
              .toList(),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Location (text + Open in Maps)
// ---------------------------------------------------------------------------

class _Location extends StatelessWidget {
  final fl.Data d;
  const _Location({required this.d});

  @override
  Widget build(BuildContext context) {
    final loc = d.effectiveLocation;
    final lat = double.tryParse(d.lat?.toString() ?? '');
    final lng = double.tryParse(d.long?.toString() ?? '');
    final hasLatLng =
        lat != null && lng != null && !(lat == 0 && lng == 0);
    if (loc == null && !hasLatLng) return const SizedBox.shrink();
    final t = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(context, tr('Location', 'Location')),
        Container(
          decoration: _cardDeco(),
          padding: EdgeInsets.all(12.h),
          child: Row(
            children: [
              Icon(Icons.place_outlined,
                  color: Get.isDarkMode ? AppColors.brass : AppColors.indigo),
              HSpace(8.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(loc ?? tr('Approximate location', 'Approximate location'),
                        style: t.bodyMedium),
                    Text(
                        tr('Approximate area only',
                            'Approximate area only, exact address on request'),
                        style: t.bodySmall?.copyWith(
                            fontSize: 12.sp, color: AppThemes.getGreyColor())),
                  ],
                ),
              ),
              TextButton.icon(
                style: TextButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    foregroundColor:
                        Get.isDarkMode ? AppColors.brass : AppColors.crimson),
                onPressed: () {
                  final q = hasLatLng
                      ? '$lat,$lng'
                      : Uri.encodeComponent('${loc ?? ''}, Australia');
                  launchExternal(
                      'https://www.google.com/maps/search/?api=1&query=$q');
                },
                icon: const Icon(Icons.map_outlined, size: 18),
                label: Text(tr('Open in Maps', 'Open in Maps')),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Posted by
// ---------------------------------------------------------------------------

class _PostedBy extends StatelessWidget {
  final fl.Data d;
  final FrontendListingController ctrl;
  const _PostedBy({required this.d, required this.ctrl});

  String? _memberSince() {
    if (d.poster?.memberSince != null) return d.poster!.memberSince;
    final raw = d.user?.created_at;
    if (raw == null) return null;
    final dt = DateTime.tryParse(raw.toString());
    if (dt == null) return null;
    return DateFormat('MMMM yyyy').format(dt);
  }

  @override
  Widget build(BuildContext context) {
    final p = d.poster;
    final u = d.user;
    final username = p?.username ?? u?.username?.toString();
    String name = p?.name ?? '';
    if (name.isEmpty && u != null) {
      name = [u.firstname, u.lastname]
          .where((e) => e != null && e.toString() != 'null')
          .join(' ')
          .trim();
    }
    if (name.isEmpty) name = username ?? '';
    if (name.isEmpty) return const SizedBox.shrink();
    final image = p?.image ?? u?.image?.toString();
    final since = _memberSince();
    final active = p?.totalActiveListings ??
        int.tryParse(u?.totalListingsAnUser?.toString() ?? '');
    final t = Theme.of(context).textTheme;
    final grey = AppThemes.getGreyColor();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(context, tr('Posted by', 'Posted by')),
        Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: Dimensions.kBorderRadius,
            onTap: username == null || username.isEmpty
                ? null
                : () {
                    ctrl.authorUsername = username;
                    ctrl.getAuthorProfile(userName: username);
                    Get.toNamed(RoutesName.authorProfileScreen);
                  },
            child: Ink(
              decoration: _cardDeco(),
              padding: EdgeInsets.all(12.h),
              child: Row(
                children: [
                  ClipOval(
                    child: SizedBox(
                        width: 48,
                        height: 48,
                        child: (image == null || image.isEmpty)
                            ? Container(
                                color: AppColors.indigo,
                                alignment: Alignment.center,
                                child: Text(name[0].toUpperCase(),
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 20,
                                        fontWeight: FontWeight.w600)))
                            : ListingImage(url: image, height: 48, width: 48)),
                  ),
                  HSpace(12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: t.bodyMedium
                                ?.copyWith(fontWeight: FontWeight.w600)),
                        if (since != null)
                          Text('${tr('Member since', 'Member since')} $since',
                              style: t.bodySmall
                                  ?.copyWith(fontSize: 12.sp, color: grey)),
                        if (active != null)
                          Text('$active ${tr('active ads', 'active ads')}',
                              style: t.bodySmall
                                  ?.copyWith(fontSize: 12.sp, color: grey)),
                      ],
                    ),
                  ),
                  if (username != null && username.isNotEmpty)
                    Icon(Icons.chevron_right, color: grey),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Safety tips
// ---------------------------------------------------------------------------

class _SafetyTips extends StatelessWidget {
  final fl.Data d;
  const _SafetyTips({required this.d});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final tips = [
      tr('Meet in a public place and inspect before you pay.',
          'Meet in a public place and inspect before you pay.'),
      tr('Never send a bond or deposit before seeing the room.',
          'Never send a bond or deposit before seeing the room.'),
      tr('Don\'t share bank logins, passport or visa details.',
          'Don\'t share bank logins, passport or visa details.'),
      tr('Report anything suspicious to MyChautari.',
          'Report anything suspicious to MyChautari.'),
    ];
    return Padding(
      padding: EdgeInsets.only(top: 24.h),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(14.h),
        decoration: BoxDecoration(
          color: Get.isDarkMode ? AppColors.darkCardColor : AppColors.cream,
          borderRadius: Dimensions.kBorderRadius,
          border: Border(
              left: BorderSide(color: AppColors.brass, width: 4.w)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              const Icon(Icons.shield_outlined, color: AppColors.brass),
              HSpace(8.w),
              Text(tr('Safety tips', 'Safety tips'),
                  style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
            ]),
            VSpace(8.h),
            ...tips.map((s) => Padding(
                  padding: EdgeInsets.only(bottom: 4.h),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('•  ', style: t.bodySmall),
                      Expanded(
                          child: Text(s,
                              style: t.bodySmall?.copyWith(height: 1.4))),
                    ],
                  ),
                )),
            if (!_isMyAd(d) && _adId(d) != null)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  style: TextButton.styleFrom(
                      foregroundColor: AppColors.crimson,
                      padding: EdgeInsets.symmetric(horizontal: 4.w)),
                  onPressed: () => showReportSheet(context,
                      listingId: _adId(d),
                      title: tr('Report this ad', 'Report this ad')),
                  icon: const Icon(Icons.flag_outlined, size: 20),
                  label: Text(tr('Report this ad', 'Report this ad')),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Related posts
// ---------------------------------------------------------------------------

class _Related extends StatelessWidget {
  final fl.Data d;
  final FrontendListingController ctrl;
  final ScrollController scroll;
  const _Related(
      {required this.d, required this.ctrl, required this.scroll});

  @override
  Widget build(BuildContext context) {
    final items = d.relatedPosts.where((e) => e.slug != null).toList();
    if (items.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(context, tr('Related posts', 'Related posts')),
        SizedBox(
          height: 236.h,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: items.length,
            separatorBuilder: (_, __) => HSpace(12.w),
            itemBuilder: (_, i) {
              final r = items[i];
              return SizedBox(
                width: 168.w,
                child: ListingCard(
                  image: r.thumbnail,
                  title: r.title ?? '',
                  location: r.city,
                  price: r.price,
                  isWanted: r.isWanted,
                  postedAgo: r.postedAgo,
                  listingId: r.id,
                  showSave: false,
                  onTap: () {
                    // Same route: reload in place and scroll to top.
                    ctrl.carouselIndex = 0;
                    ctrl.getFrontendListingDetailsList(slug: r.slug!);
                    if (scroll.hasClients) scroll.jumpTo(0);
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Sticky contact bar: Call / WhatsApp / Message
// ---------------------------------------------------------------------------

class _ContactBar extends StatelessWidget {
  final fl.Data d;
  final FrontendListingController ctrl;
  const _ContactBar({required this.d, required this.ctrl});

  bool get _isGuest => HiveHelp.read(Keys.token) == null;

  String? _tel() {
    final c = d.contact;
    final v = c?.phoneTel ?? c?.phoneDisplay ?? nullableText(d.phone);
    if (v == null) return null;
    final digits = v.replaceAll(RegExp(r'[^0-9+]'), '');
    return digits.length >= 6 ? digits : null;
  }

  String? _whatsapp() {
    final link = d.contact?.whatsappLink;
    if (link != null) return link;
    final n = nullableText(d.whatsappNumber);
    if (n == null) return null;
    final digits = n.replaceAll(RegExp(r'[^0-9]'), '');
    return digits.length >= 6 ? 'https://wa.me/$digits' : null;
  }

  void _toLogin() {
    Helpers.showSnackBar(
        msg: tr('Sign in to contact the poster',
            'Sign in to contact the poster'));
    Get.toNamed(RoutesName.loginScreen);
  }

  @override
  Widget build(BuildContext context) {
    final myId = HiveHelp.read(Keys.userId)?.toString();
    final isMine = myId != null && myId == d.userId?.toString();
    final tel = _tel();
    final wa = _whatsapp();

    if (isMine) {
      return SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 8.h),
          child: Text(tr('This is your ad', 'This is your ad'),
              textAlign: TextAlign.center,
              style: TextStyle(color: AppThemes.getGreyColor())),
        ),
      );
    }

    final buttons = <Widget>[
      if (tel != null || _isGuest)
        _barButton(
          icon: Icons.call_outlined,
          label: tr('Call', 'Call'),
          filled: false,
          onTap: tel == null ? _toLogin : () => launchExternal('tel:$tel'),
        ),
      if (wa != null)
        _barButton(
          icon: Icons.chat_outlined,
          label: tr('WhatsApp', 'WhatsApp'),
          filled: false,
          color: const Color(0xff1B7F4B),
          onTap: () => launchExternal(wa),
        ),
      if (d.contact == null || d.contact!.canMessage || _isGuest)
        _barButton(
          icon: Icons.mail_outline,
          label: tr('Message', 'Message'),
          filled: true,
          onTap: _isGuest ? _toLogin : () => _openMessageSheet(context),
        ),
    ];
    if (buttons.isEmpty) return const SizedBox.shrink();

    return Container(
      decoration: BoxDecoration(
        color: AppThemes.getDarkBgColor(),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: .08),
              blurRadius: 8,
              offset: const Offset(0, -2)),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(12.w, 8.h, 12.w, 8.h),
          child: Row(
            children: [
              for (int i = 0; i < buttons.length; i++) ...[
                if (i > 0) SizedBox(width: 8.w),
                Expanded(child: buttons[i]),
              ]
            ],
          ),
        ),
      ),
    );
  }

  Widget _barButton(
      {required IconData icon,
      required String label,
      required bool filled,
      required VoidCallback onTap,
      Color? color}) {
    final c = color ?? AppColors.crimson;
    final shape =
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r));
    if (filled) {
      return SizedBox(
        height: 48,
        child: FilledButton.icon(
          style: FilledButton.styleFrom(
              backgroundColor: c,
              foregroundColor: Colors.white,
              shape: shape,
              padding: EdgeInsets.symmetric(horizontal: 8.w)),
          onPressed: onTap,
          icon: Icon(icon, size: 20),
          label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
      );
    }
    return SizedBox(
      height: 48,
      child: OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
            foregroundColor: Get.isDarkMode ? AppColors.whiteColor : c,
            side: BorderSide(color: c, width: 1.4),
            shape: shape,
            padding: EdgeInsets.symmetric(horizontal: 8.w)),
        onPressed: onTap,
        icon: Icon(icon, size: 20),
        label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
    );
  }

  void _openMessageSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppThemes.getDarkBgColor(),
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20.r))),
      builder: (sheetCtx) {
        final t = Theme.of(sheetCtx).textTheme;
        return Padding(
          padding: EdgeInsets.only(
              left: 20.w,
              right: 20.w,
              top: 16.h,
              bottom: MediaQuery.of(sheetCtx).viewInsets.bottom + 16.h),
          child: GetBuilder<FrontendListingController>(builder: (fc) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tr('Message the poster', 'Message the poster'),
                    style: t.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
                VSpace(4.h),
                Text((d.title ?? '').toString(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.bodySmall
                        ?.copyWith(color: AppThemes.getGreyColor())),
                VSpace(14.h),
                TextField(
                  controller: fc.sendMsgMessageEditingCtrl,
                  minLines: 4,
                  maxLines: 8,
                  autofocus: true,
                  decoration: InputDecoration(
                    hintText: tr('Hi, is this still available?',
                        'Hi, is this still available?'),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10.r)),
                  ),
                ),
                VSpace(14.h),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                        backgroundColor: AppColors.crimson,
                        foregroundColor: Colors.white),
                    onPressed: fc.isSubmittingListingMsg
                        ? null
                        : () => fc.sendMessageToPoster(
                            listingId: d.id.toString(), context: sheetCtx),
                    child: fc.isSubmittingListingMsg
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white))
                        : Text(tr('Send Message Now', 'Send message')),
                  ),
                ),
              ],
            );
          }),
        );
      },
    );
  }
}
