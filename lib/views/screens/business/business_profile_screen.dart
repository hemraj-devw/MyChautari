import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:photo_view/photo_view.dart';
import '../../../config/app_colors.dart';
import '../../../config/dimensions.dart';
import '../../../controllers/business_profile_controller.dart';
import '../../../controllers/frontend_listing_controller.dart';
import '../../../data/models/business_model.dart';
import '../../../routes/routes_name.dart';
import '../../../themes/themes.dart';
import '../../../utils/services/helpers.dart';
import '../../../utils/services/localstorage/hive.dart';
import '../../../utils/services/localstorage/keys.dart';
import '../../widgets/app_button.dart';
import '../../widgets/custom_appbar.dart';
import '../../widgets/custom_textfield.dart';
import '../../widgets/listing_ui.dart' show launchExternal;
import '../../widgets/spacing.dart';

/// MyChautari: a business directory profile. Contacts are shown to everyone.
class BusinessProfileScreen extends StatefulWidget {
  final String slug;
  const BusinessProfileScreen({super.key, required this.slug});

  @override
  State<BusinessProfileScreen> createState() => _BusinessProfileScreenState();
}

class _BusinessProfileScreenState extends State<BusinessProfileScreen> {
  late final String _tag;

  @override
  void initState() {
    super.initState();
    _tag = 'business-${widget.slug}-${identityHashCode(this)}';
    Get.put(BusinessProfileController(slug: widget.slug), tag: _tag);
  }

  @override
  void dispose() {
    Get.delete<BusinessProfileController>(tag: _tag);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var storedLanguage = HiveHelp.read(Keys.languageData) ?? {};
    TextTheme t = Theme.of(context).textTheme;
    return GetBuilder<BusinessProfileController>(
      tag: _tag,
      builder: (c) {
        final p = c.profile;
        return Scaffold(
          appBar: CustomAppBar(
            title: p?.name ?? (storedLanguage['Business'] ?? "Business"),
            actions: [
              if (p != null)
                IconButton(
                  tooltip:
                      c.isBookmarked
                          ? (storedLanguage['Saved'] ?? "Saved")
                          : (storedLanguage['Save'] ?? "Save"),
                  onPressed: c.isBookmarking ? null : c.toggleBookmark,
                  icon: Icon(
                    c.isBookmarked ? Icons.favorite : Icons.favorite_border,
                    color:
                        c.isBookmarked
                            ? AppColors.mainColor
                            : AppThemes.getIconBlackColor(),
                  ),
                ),
            ],
          ),
          body: _body(context, t, storedLanguage, c),
          bottomNavigationBar:
              p == null ? null : _bottomButton(context, t, storedLanguage, c),
        );
      },
    );
  }

  Widget _body(
    BuildContext context,
    TextTheme t,
    dynamic storedLanguage,
    BusinessProfileController c,
  ) {
    if (c.isLoading && c.profile == null) return Helpers.appLoader();
    final p = c.profile;
    if (p == null) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(24.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                c.errorMessage ??
                    (storedLanguage['Could not load this business'] ??
                        "Could not load this business"),
                textAlign: TextAlign.center,
                style: t.bodyMedium,
              ),
              VSpace(12.h),
              TextButton(
                onPressed: () => c.loadProfile(),
                child: Text(storedLanguage['Retry'] ?? "Retry"),
              ),
            ],
          ),
        ),
      );
    }
    return RefreshIndicator(
      color: AppColors.mainColor,
      onRefresh: () => c.loadProfile(silent: true),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.only(bottom: 24.h),
        children: [
          _Carousel(images: _images(p)),
          Padding(
            padding: Dimensions.kDefaultPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                VSpace(12.h),
                _header(t, storedLanguage, p),
                VSpace(14.h),
                _actions(t, storedLanguage, p),
                _about(t, storedLanguage, p),
                _offerings(t, storedLanguage, p),
                _hours(t, storedLanguage, p),
                _socials(t, storedLanguage, p),
                _address(t, storedLanguage, p),
                _reviews(t, storedLanguage, p),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------- helpers

  static List<String> _images(BusinessProfile p) {
    final out = <String>[];
    if ((p.thumbnail ?? '').isNotEmpty) out.add(p.thumbnail!);
    for (final ph in p.photos) {
      if (ph.isNotEmpty && !out.contains(ph)) out.add(ph);
    }
    return out;
  }

  static bool _has(String? v) => v != null && v.trim().isNotEmpty;

  static TextStyle? _muted(TextTheme t) =>
      t.bodySmall?.copyWith(color: AppThemes.getGreyColor());

  Widget _sectionTitle(TextTheme t, String text) => Padding(
    padding: EdgeInsets.only(top: 20.h, bottom: 8.h),
    child: Text(text, style: t.displayMedium),
  );

  BoxDecoration _cardDeco() => BoxDecoration(
    color: AppThemes.getFillColor(),
    borderRadius: Dimensions.kBorderRadius,
  );

  Widget _pill(TextTheme t, String text, Color color) => Container(
    padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
    decoration: BoxDecoration(
      color: color.withValues(alpha: .12),
      borderRadius: BorderRadius.circular(20.r),
    ),
    child: Text(
      text,
      style: t.bodySmall?.copyWith(color: color, fontSize: 12.sp),
    ),
  );

  // ------------------------------------------------------------- header

  Widget _header(TextTheme t, dynamic storedLanguage, BusinessProfile p) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          p.name,
          style: t.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        if (p.isClaimed) ...[
          VSpace(6.h),
          _pill(
            t,
            storedLanguage['Claimed ✓'] ?? "Claimed ✓",
            AppColors.greenColor,
          ),
        ],
        if (_has(p.tagline)) ...[
          VSpace(6.h),
          Text(p.tagline!, style: _muted(t)),
        ],
        VSpace(8.h),
        Wrap(
          spacing: 10.w,
          runSpacing: 6.h,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (_has(p.type?.name)) Text(p.type!.name, style: t.bodyMedium),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.star, size: 16.h, color: AppColors.starColor),
                HSpace(3.w),
                Text(
                  "${p.averageRating.toStringAsFixed(1)} (${p.reviewCount})",
                  style: t.bodyMedium,
                ),
              ],
            ),
            if (p.openNowKnown)
              _pill(
                t,
                p.openNow
                    ? (storedLanguage['Open'] ?? "Open")
                    : (storedLanguage['Closed'] ?? "Closed"),
                p.openNow ? AppColors.greenColor : AppColors.redColor,
              ),
          ],
        ),
      ],
    );
  }

  // ------------------------------------------------------------- actions

  static String? _directionsUrl(BusinessProfile p) {
    final lat = p.lat, lng = p.long;
    if (lat != null && lng != null && !(lat == 0 && lng == 0)) {
      return 'https://www.google.com/maps/search/?api=1&query=$lat,$lng';
    }
    final addr = [
      p.address,
      p.suburb,
      p.state,
    ].where((e) => _has(e)).map((e) => e!.trim()).join(', ');
    if (addr.isEmpty) return null;
    return 'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(addr)}';
  }

  static String _withScheme(String url) {
    final u = url.trim();
    return RegExp(r'^[a-zA-Z][a-zA-Z0-9+.-]*://').hasMatch(u)
        ? u
        : 'https://$u';
  }

  Widget _actions(TextTheme t, dynamic storedLanguage, BusinessProfile p) {
    final waDigits = (p.whatsapp ?? '').replaceAll(RegExp(r'\D'), '');
    final directions = _directionsUrl(p);
    final buttons = <Widget>[
      if (_has(p.phone))
        _actionButton(
          t,
          Icon(Icons.call_outlined, size: 20.h, color: AppColors.mainColor),
          storedLanguage['Call'] ?? "Call",
          () => launchExternal('tel:${p.phone!.replaceAll(' ', '')}'),
        ),
      if (_has(p.email))
        _actionButton(
          t,
          Icon(Icons.email_outlined, size: 20.h, color: AppColors.mainColor),
          storedLanguage['Email'] ?? "Email",
          () => launchExternal('mailto:${p.email!.trim()}'),
        ),
      if (waDigits.isNotEmpty)
        _actionButton(
          t,
          FaIcon(
            FontAwesomeIcons.whatsapp,
            size: 20.h,
            color: AppColors.mainColor,
          ),
          storedLanguage['WhatsApp'] ?? "WhatsApp",
          () => launchExternal('https://wa.me/$waDigits'),
        ),
      if (_has(p.website))
        _actionButton(
          t,
          Icon(Icons.language, size: 20.h, color: AppColors.mainColor),
          storedLanguage['Website'] ?? "Website",
          () => launchExternal(_withScheme(p.website!)),
        ),
      if (directions != null)
        _actionButton(
          t,
          Icon(
            Icons.directions_outlined,
            size: 20.h,
            color: AppColors.mainColor,
          ),
          storedLanguage['Directions'] ?? "Directions",
          () => launchExternal(directions),
        ),
    ];
    if (buttons.isEmpty) return const SizedBox.shrink();
    return Wrap(spacing: 8.w, runSpacing: 8.h, children: buttons);
  }

  Widget _actionButton(
    TextTheme t,
    Widget icon,
    String label,
    VoidCallback onTap,
  ) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: Dimensions.kBorderRadius,
        child: Ink(
          width: 72.w,
          padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 4.w),
          decoration: _cardDeco(),
          child: Column(
            children: [
              icon,
              VSpace(4.h),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: t.bodySmall?.copyWith(fontSize: 12.sp),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------- sections

  Widget _about(TextTheme t, dynamic storedLanguage, BusinessProfile p) {
    if (!_has(p.description)) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(t, storedLanguage['About'] ?? "About"),
        Text(p.description!.trim(), style: t.bodyMedium),
      ],
    );
  }

  String _price(double v) {
    final symbol = HiveHelp.read(Keys.currencySymbol)?.toString() ?? '\$';
    final s =
        v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(2);
    return '$symbol$s';
  }

  Widget _offerings(TextTheme t, dynamic storedLanguage, BusinessProfile p) {
    final items = p.offerings.where((o) => o.title.isNotEmpty).toList();
    if (items.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(t, storedLanguage['Offerings'] ?? "Offerings"),
        for (final o in items)
          Container(
            width: double.maxFinite,
            margin: EdgeInsets.only(bottom: 8.h),
            padding: EdgeInsets.all(12.h),
            decoration: _cardDeco(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        o.title,
                        style: t.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (o.price != null) ...[
                      HSpace(8.w),
                      Text(
                        _price(o.price!),
                        style: t.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
                if (_has(o.description)) ...[
                  VSpace(4.h),
                  Text(o.description!.trim(), style: _muted(t)),
                ],
              ],
            ),
          ),
      ],
    );
  }

  static String _time(String hhmm) {
    try {
      final parts = hhmm.split(':');
      final d = DateTime(2000, 1, 1, int.parse(parts[0]), int.parse(parts[1]));
      return DateFormat('h:mm a').format(d);
    } catch (_) {
      return hhmm;
    }
  }

  Widget _hours(TextTheme t, dynamic storedLanguage, BusinessProfile p) {
    // No hours set at all: the API sends an empty list. Hide the section.
    if (p.hours.isEmpty) return const SizedBox.shrink();
    final byDay = {for (final h in p.hours) h.day: h};
    final today = DateTime.now().weekday % 7; // 0 = Sunday, like the API.
    const order = [1, 2, 3, 4, 5, 6, 0]; // Monday -> Sunday
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(t, storedLanguage['Opening hours'] ?? "Opening hours"),
        Container(
          width: double.maxFinite,
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
          decoration: _cardDeco(),
          child: Column(
            children: [
              for (final d in order)
                Builder(
                  builder: (_) {
                    final h = byDay[d];
                    final isToday = d == today;
                    final style = t.bodyMedium?.copyWith(
                      fontWeight: isToday ? FontWeight.w700 : FontWeight.w400,
                    );
                    final dayName = BusinessHours.dayNames[d];
                    return Padding(
                      padding: EdgeInsets.symmetric(vertical: 4.h),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              storedLanguage[dayName] ?? dayName,
                              style: style,
                            ),
                          ),
                          Text(
                            (h == null || h.isClosed)
                                ? (storedLanguage['Closed'] ?? "Closed")
                                : '${_time(h.open!)} – ${_time(h.close!)}',
                            style: style,
                          ),
                        ],
                      ),
                    );
                  },
                ),
            ],
          ),
        ),
      ],
    );
  }

  static FaIconData _socialIcon(String icon, String url) {
    final s = '$icon $url'.toLowerCase();
    if (s.contains('facebook')) return FontAwesomeIcons.facebook;
    if (s.contains('instagram')) return FontAwesomeIcons.instagram;
    if (s.contains('youtube')) return FontAwesomeIcons.youtube;
    if (s.contains('tiktok')) return FontAwesomeIcons.tiktok;
    if (s.contains('linkedin')) return FontAwesomeIcons.linkedin;
    if (s.contains('twitter') || s.contains('x.com')) {
      return FontAwesomeIcons.twitter;
    }
    if (s.contains('whatsapp')) return FontAwesomeIcons.whatsapp;
    if (s.contains('telegram')) return FontAwesomeIcons.telegram;
    if (s.contains('pinterest')) return FontAwesomeIcons.pinterest;
    return FontAwesomeIcons.globe;
  }

  Widget _socials(TextTheme t, dynamic storedLanguage, BusinessProfile p) {
    final items = p.socials.where((s) => _has(s.url)).toList();
    if (items.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(t, storedLanguage['Social'] ?? "Social"),
        Wrap(
          spacing: 8.w,
          runSpacing: 8.h,
          children: [
            for (final s in items)
              Material(
                color: Colors.transparent,
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => launchExternal(_withScheme(s.url)),
                  child: Ink(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppThemes.getFillColor(),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: FaIcon(
                        _socialIcon(s.icon, s.url),
                        size: 18,
                        color: AppColors.mainColor,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  /// The listing details screen has no embedded map widget (only an
  /// "Open in Maps" button), so the address shows text plus Directions.
  Widget _address(TextTheme t, dynamic storedLanguage, BusinessProfile p) {
    final line = [
      p.address,
      p.suburb,
      p.state,
    ].where((e) => _has(e)).map((e) => e!.trim()).toSet().join(', ');
    final directions = _directionsUrl(p);
    if (line.isEmpty && directions == null) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(t, storedLanguage['Address'] ?? "Address"),
        Container(
          width: double.maxFinite,
          padding: EdgeInsets.all(12.h),
          decoration: _cardDeco(),
          child: Row(
            children: [
              Icon(Icons.place_outlined, color: AppColors.mainColor),
              HSpace(8.w),
              Expanded(
                child: Text(line.isEmpty ? '' : line, style: t.bodyMedium),
              ),
              if (directions != null)
                TextButton.icon(
                  style: TextButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    foregroundColor: AppColors.mainColor,
                  ),
                  onPressed: () => launchExternal(directions),
                  icon: const Icon(Icons.directions_outlined, size: 18),
                  label: Text(storedLanguage['Directions'] ?? "Directions"),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _reviews(TextTheme t, dynamic storedLanguage, BusinessProfile p) {
    if (p.reviews.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(t, storedLanguage['Latest reviews'] ?? "Latest reviews"),
        for (final r in p.reviews)
          Container(
            width: double.maxFinite,
            margin: EdgeInsets.only(bottom: 8.h),
            padding: EdgeInsets.all(12.h),
            decoration: _cardDeco(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        r.name.isEmpty
                            ? (storedLanguage['User'] ?? "User")
                            : r.name,
                        style: t.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    for (int i = 1; i <= 5; i++)
                      Icon(
                        i <= r.rating ? Icons.star : Icons.star_border,
                        size: 14.h,
                        color: AppColors.starColor,
                      ),
                  ],
                ),
                if (r.review.trim().isNotEmpty) ...[
                  VSpace(4.h),
                  Text(r.review.trim(), style: t.bodySmall),
                ],
              ],
            ),
          ),
      ],
    );
  }

  // ------------------------------------------------------------- claim

  Widget? _bottomButton(
    BuildContext context,
    TextTheme t,
    dynamic storedLanguage,
    BusinessProfileController c,
  ) {
    if (!c.canClaim && !c.claimPending) return null;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 8.h),
        child:
            c.canClaim
                ? AppButton(
                  text:
                      storedLanguage['Claim this business'] ??
                      "Claim this business",
                  onTap: () => _onClaim(context, t, storedLanguage, c),
                )
                : AppButton(
                  text: storedLanguage['Claim pending'] ?? "Claim pending",
                  bgColor: AppColors.greyColor,
                  onTap: null,
                ),
      ),
    );
  }

  Future<void> _onClaim(
    BuildContext context,
    TextTheme t,
    dynamic storedLanguage,
    BusinessProfileController c,
  ) async {
    if (!c.isLoggedIn) {
      Get.toNamed(RoutesName.loginScreen);
      return;
    }
    final listingCtrl = FrontendListingController.to;
    bool submitted = false;
    // A pushed page with its own Scaffold, not a bottom sheet: the claim flow's
    // snackbars (validation and server errors) would be hidden behind a sheet.
    await Get.to(
      () => Scaffold(
        appBar: CustomAppBar(
          title: storedLanguage['Claim this business'] ?? "Claim this business",
        ),
        body: Builder(
          builder:
              (pageContext) => ListView(
                padding: Dimensions.kDefaultPadding.copyWith(
                  top: 8.h,
                  bottom: 24.h,
                ),
                children: [
                  Text(c.profile?.name ?? '', style: t.displayMedium),
                  VSpace(16.h),
                  CustomTextField(
                    hintext: storedLanguage['Full Name'] ?? "Full Name",
                    controller: listingCtrl.claimBusinessFullNameEditingCtrl,
                  ),
                  VSpace(12.h),
                  CustomTextField(
                    hintext: storedLanguage['Message'] ?? "Message",
                    controller: listingCtrl.claimBusinessMsgEditingCtrl,
                    minLines: 4,
                    maxLines: 6,
                    keyboardType: TextInputType.multiline,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 15.w,
                      vertical: 12.h,
                    ),
                  ),
                  VSpace(20.h),
                  GetBuilder<FrontendListingController>(
                    builder:
                        (fc) => AppButton(
                          text: storedLanguage['Submit'] ?? "Submit",
                          isLoading: fc.isCaliming,
                          onTap:
                              fc.isCaliming
                                  ? null
                                  : () async {
                                    submitted = true;
                                    // On success this pops the claim page.
                                    await c.submitClaim(pageContext);
                                  },
                        ),
                  ),
                ],
              ),
        ),
      ),
    );
    // Re-fetch after any submit attempt so the button reflects the server
    // ("Claim pending").
    if (submitted) await c.loadProfile(silent: true);
  }
}

// ---------------------------------------------------------------------------
// Photo carousel: thumbnail first, then photos.
// ---------------------------------------------------------------------------

class _Carousel extends StatefulWidget {
  final List<String> images;
  const _Carousel({required this.images});

  @override
  State<_Carousel> createState() => _CarouselState();
}

class _CarouselState extends State<_Carousel> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final images = widget.images;
    final height = 220.h;
    if (images.isEmpty) {
      return Container(
        height: height,
        color: AppThemes.getFillColor(),
        child: Center(
          child: Icon(
            Icons.storefront,
            size: 48.h,
            color: AppThemes.getGreyColor(),
          ),
        ),
      );
    }
    return SizedBox(
      height: height,
      child: Stack(
        children: [
          PageView.builder(
            itemCount: images.length,
            onPageChanged: (i) => setState(() => _index = i),
            itemBuilder:
                (_, i) => GestureDetector(
                  onTap:
                      () => Get.to(
                        () => Scaffold(
                          appBar: const CustomAppBar(),
                          body: PhotoView(
                            imageProvider: NetworkImage(images[i]),
                          ),
                        ),
                      ),
                  child: CachedNetworkImage(
                    imageUrl: images[i],
                    fit: BoxFit.cover,
                    width: double.maxFinite,
                    errorWidget:
                        (_, _, _) => Container(
                          color: AppThemes.getFillColor(),
                          child: const Icon(Icons.storefront),
                        ),
                  ),
                ),
          ),
          if (images.length > 1)
            Positioned(
              bottom: 8.h,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (int i = 0; i < images.length; i++)
                    Container(
                      width: 7,
                      height: 7,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color:
                            i == _index
                                ? AppColors.whiteColor
                                : AppColors.whiteColor.withValues(alpha: .5),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
