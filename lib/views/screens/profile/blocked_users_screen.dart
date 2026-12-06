import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../config/app_colors.dart';
import '../../../config/dimensions.dart';
import '../../../controllers/moderation_controller.dart';
import '../../../themes/themes.dart';
import '../../../utils/services/helpers.dart';
import '../../widgets/custom_appbar.dart';
import '../../widgets/listing_ui.dart';

/// Users the logged-in user has blocked, with an Unblock button for each.
class BlockedUsersScreen extends StatefulWidget {
  const BlockedUsersScreen({super.key});

  @override
  State<BlockedUsersScreen> createState() => _BlockedUsersScreenState();
}

class _BlockedUsersScreenState extends State<BlockedUsersScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
        (_) => ModerationController.to.getBlockedUsers());
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return GetBuilder<ModerationController>(builder: (mc) {
      Widget body;
      if (!ModerationController.isLoggedIn) {
        body = EmptyState(
          icon: Icons.person_outline,
          title: tr('Sign in to manage blocked users',
              'Sign in to manage blocked users'),
        );
      } else if (mc.isLoadingBlocked && mc.blockedUsers.isEmpty) {
        body = Helpers.appLoader();
      } else if (mc.blockedUsers.isEmpty) {
        body = ListView(children: [
          EmptyState(
            icon: Icons.block,
            title: tr('No blocked users', 'No blocked users'),
            message: tr(
                'People you block can\'t contact you and their ads are hidden from you.',
                'People you block can\'t contact you and their ads are hidden from you.'),
          ),
        ]);
      } else {
        body = ListView.separated(
          padding: Dimensions.kDefaultPadding,
          itemCount: mc.blockedUsers.length,
          separatorBuilder: (_, __) => Divider(
              height: 1,
              color: Get.isDarkMode
                  ? AppColors.darkCardColorDeep
                  : AppColors.black10),
          itemBuilder: (_, i) {
            final u = mc.blockedUsers[i];
            final busy = mc.unblocking.contains(u.id);
            return ListTile(
              contentPadding: EdgeInsets.symmetric(vertical: 4.h),
              leading: ClipOval(
                child: SizedBox(
                  width: 44,
                  height: 44,
                  child: u.image == null
                      ? Container(
                          color: AppColors.indigo,
                          alignment: Alignment.center,
                          child: Text(
                              u.name.isEmpty ? '?' : u.name[0].toUpperCase(),
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600)),
                        )
                      : ListingImage(url: u.image, height: 44, width: 44),
                ),
              ),
              title: Text(u.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
              subtitle: u.username.isEmpty
                  ? null
                  : Text('@${u.username}',
                      style: t.bodySmall
                          ?.copyWith(color: AppThemes.getGreyColor())),
              trailing: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor:
                      Get.isDarkMode ? AppColors.whiteColor : AppColors.crimson,
                  side: const BorderSide(color: AppColors.crimson),
                ),
                onPressed: busy ? null : () => mc.unblockUser(u.id),
                child: busy
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : Text(tr('Unblock', 'Unblock')),
              ),
            );
          },
        );
      }
      return Scaffold(
        appBar: CustomAppBar(title: tr('Blocked users', 'Blocked users')),
        body: RefreshIndicator(
          color: AppColors.mainColor,
          onRefresh: mc.getBlockedUsers,
          child: body,
        ),
      );
    });
  }
}
