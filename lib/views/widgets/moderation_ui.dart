import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../config/app_colors.dart';
import '../../controllers/moderation_controller.dart';
import '../../routes/routes_name.dart';
import '../../themes/themes.dart';
import 'listing_ui.dart' show tr;
import 'spacing.dart';

/// Opens the "Report" bottom sheet for an ad ([listingId]) or a user
/// ([reportedUserId]). Asks guests to sign in first.
Future<void> showReportSheet(BuildContext context,
    {int? listingId, int? reportedUserId, String? title}) async {
  if (!ModerationController.requireLogin()) return;
  await showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppThemes.getDarkBgColor(),
    shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r))),
    builder: (_) => _ReportSheet(
      listingId: listingId,
      reportedUserId: reportedUserId,
      title: title ??
          (listingId != null
              ? tr('Report this ad', 'Report this ad')
              : tr('Report this user', 'Report this user')),
    ),
  );
}

class _ReportSheet extends StatefulWidget {
  final int? listingId;
  final int? reportedUserId;
  final String title;
  const _ReportSheet(
      {this.listingId, this.reportedUserId, required this.title});

  @override
  State<_ReportSheet> createState() => _ReportSheetState();
}

class _ReportSheetState extends State<_ReportSheet> {
  String? _reason;
  final TextEditingController _details = TextEditingController();

  @override
  void dispose() {
    _details.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_reason == null) return;
    FocusManager.instance.primaryFocus?.unfocus();
    final ok = await ModerationController.to.report(
        listingId: widget.listingId,
        reportedUserId: widget.reportedUserId,
        reason: _reason!,
        details: _details.text);
    if (ok && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: EdgeInsets.only(
          left: 20.w,
          right: 20.w,
          top: 16.h,
          bottom: MediaQuery.of(context).viewInsets.bottom + 16.h),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.title,
                style: t.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
            VSpace(4.h),
            Text(
                tr('Why are you reporting this? Reports are confidential.',
                    'Why are you reporting this? Reports are confidential.'),
                style: t.bodySmall?.copyWith(color: AppThemes.getGreyColor())),
            VSpace(8.h),
            // Radio-style options (plain ListTiles: works on every Flutter
            // version, independent of the Radio/RadioGroup API changes).
            ...reportReasons.entries.map((e) {
              final selected = _reason == e.key;
              return Semantics(
                selected: selected,
                inMutuallyExclusiveGroup: true,
                child: ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  onTap: () => setState(() => _reason = e.key),
                  leading: Icon(
                      selected
                          ? Icons.radio_button_checked
                          : Icons.radio_button_unchecked,
                      color: selected
                          ? AppColors.crimson
                          : AppThemes.getGreyColor()),
                  title: Text(tr(e.value, e.value), style: t.bodyMedium),
                ),
              );
            }),
            VSpace(8.h),
            TextField(
              controller: _details,
              minLines: 3,
              maxLines: 6,
              maxLength: 1000,
              decoration: InputDecoration(
                hintText: tr('Add details (optional)', 'Add details (optional)'),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10.r)),
              ),
            ),
            VSpace(8.h),
            GetBuilder<ModerationController>(builder: (mc) {
              return SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                      backgroundColor: AppColors.crimson,
                      foregroundColor: Colors.white),
                  onPressed: _reason == null || mc.isSubmittingReport
                      ? null
                      : _submit,
                  child: mc.isSubmittingReport
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white))
                      : Text(tr('Submit report', 'Submit report')),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

/// Asks for confirmation, then blocks [userId]. On success leaves the
/// blocked user's ad/profile screens and returns to the (refreshed) feed.
Future<void> confirmAndBlockUser(BuildContext context,
    {required int userId, required String name}) async {
  if (!ModerationController.requireLogin()) return;
  final who = name.trim().isEmpty ? tr('this user', 'this user') : name.trim();
  final t = Theme.of(context).textTheme;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => CupertinoAlertDialog(
      title: Text('${tr('Block', 'Block')} $who?',
          style: t.bodyLarge?.copyWith(fontSize: 18.sp)),
      content: Padding(
        padding: EdgeInsets.only(top: 8.h),
        child: Text(
          tr('blockUserExplain',
              'You won\'t see their ads, and they won\'t be able to contact you. You can unblock them any time from Profile > Blocked users.'),
          style: t.bodyMedium,
        ),
      ),
      actions: [
        MaterialButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: Text(tr('Cancel', 'Cancel'), style: t.bodyLarge),
        ),
        MaterialButton(
          onPressed: () => Navigator.of(ctx).pop(true),
          child: Text(tr('Block', 'Block'),
              style: t.bodyLarge?.copyWith(color: AppColors.crimson)),
        ),
      ],
    ),
  );
  if (confirmed != true) return;
  final ok = await ModerationController.to.blockUser(userId);
  if (!ok) return;
  // Leave every screen showing the blocked user's content.
  Get.until((route) =>
      route.settings.name != RoutesName.listingDetailsScreen &&
      route.settings.name != RoutesName.authorProfileScreen);
}
