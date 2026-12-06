import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';

import '../../../config/app_colors.dart';
import '../../../routes/routes_name.dart';
import '../../widgets/listing_ui.dart';

/// MyChautari: shown after publishing. Live ads get share buttons, because the
/// community lives in WhatsApp and Facebook groups — every share is free reach.
class AdPostedScreen extends StatelessWidget {
  const AdPostedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final a = Get.arguments is Map ? Get.arguments as Map : const {};
    final live = a['live'] == true;
    final edited = a['edited'] == true;
    final title = '${a['title'] ?? ''}';
    final url = '${a['url'] ?? ''}';
    final slug = url.split('/').last;
    final t = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(automaticallyImplyLeading: false, title: Text(tr('MyChautari'))),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(20.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(height: 20.h),
              Icon(live ? Icons.check_circle : Icons.hourglass_top_rounded,
                  size: 72, color: live ? AppColors.greenColor : AppColors.brass),
              SizedBox(height: 16.h),
              Text(
                live
                    ? (edited ? tr('Changes saved — your ad is live') : tr('Your ad is live!'))
                    : tr('Thanks — your ad is with our team'),
                textAlign: TextAlign.center,
                style: t.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
              SizedBox(height: 8.h),
              Text(
                live
                    ? tr('Share it where your community already is — more people see it, faster replies.')
                    : tr("Something in it needs a quick check (for example the pay rate or payment wording). We usually review within a few hours, and we'll let you know."),
                textAlign: TextAlign.center,
                style: t.bodyMedium?.copyWith(color: AppColors.black50),
              ),
              SizedBox(height: 10.h),
              Text(title, textAlign: TextAlign.center, style: t.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
              SizedBox(height: 24.h),
              if (live) ...[
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xff25D366),
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(50),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: const Icon(Icons.chat),
                  label: Text(tr('Share on WhatsApp')),
                  onPressed: () => launchExternal('https://wa.me/?text=${Uri.encodeComponent('$title — $url')}'),
                ),
                SizedBox(height: 10.h),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(50), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                  icon: const Icon(Icons.share_outlined),
                  label: Text(tr('Share…')),
                  onPressed: () => Share.share('$title\n$url'),
                ),
                SizedBox(height: 10.h),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(50), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                  onPressed: () => openListingDetails(slug),
                  child: Text(tr('View ad')),
                ),
                SizedBox(height: 10.h),
              ],
              TextButton(
                onPressed: () => Get.offNamed(RoutesName.myAdsScreen),
                child: Text(tr('Go to My ads')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
