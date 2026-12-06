import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:listplace/config/app_colors.dart';
import 'package:listplace/routes/routes_name.dart';
import 'package:listplace/views/screens/onbording/onbording_data.dart';
import 'package:listplace/views/widgets/spacing.dart';

import '../../../controllers/app_controller.dart';
import '../../../controllers/profile_controller.dart';
import '../../../data/models/language_model.dart' as lm;
import '../../../data/repositories/profile_repo.dart';
import '../../../utils/services/localstorage/hive.dart';
import '../../../utils/services/localstorage/keys.dart';
import '../../widgets/listing_ui.dart';

class OnbordingScreen extends StatefulWidget {
  const OnbordingScreen({super.key});

  @override
  State<OnbordingScreen> createState() => _OnbordingScreenState();
}

class _OnbordingScreenState extends State<OnbordingScreen> {
  final PageController controller = PageController();
  int currentIndex = 0;

  List<lm.Language> _languages = [];
  String _lang = 'en'; // 'en' | 'ne'
  bool _switching = false;

  @override
  void initState() {
    super.initState();
    _loadLanguages();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> _loadLanguages() async {
    try {
      final res = await ProfileRepo.getLanguageList();
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data is Map<String, dynamic> && data['status'] == 'success') {
          final list =
              lm.LanguageModel.fromJson(data).data?.languages ?? <lm.Language>[];
          if (mounted) setState(() => _languages = list);
        }
      }
    } catch (_) {
      // Offline: keep English fallbacks.
    }
  }

  lm.Language? _find(String code) {
    for (final l in _languages) {
      final short = (l.shortName ?? '').toString().toLowerCase();
      final name = (l.name ?? '').toString().toLowerCase();
      if (code == 'ne' &&
          (short == 'ne' || short == 'np' || name.contains('nepal') ||
              name.contains('नेपाली'))) {
        return l;
      }
      if (code == 'en' && (short == 'en' || name.contains('english'))) {
        return l;
      }
    }
    return null;
  }

  /// Same path as Edit Profile: AppController.getLanguageListBuyId stores
  /// the translations in Hive (Keys.languageData).
  Future<void> _setLanguage(String code) async {
    if (_lang == code || _switching) return;
    final lang = _find(code);
    setState(() {
      _lang = code;
      _switching = true;
    });
    if (lang != null) {
      Get.find<ProfileController>().selectedLanguageId = lang.id.toString();
      await Get.find<AppController>()
          .getLanguageListBuyId(id: lang.id.toString());
    }
    if (mounted) setState(() => _switching = false);
  }

  void _finish() {
    HiveHelp.write(Keys.isNewUser, false);
    Get.offAllNamed(RoutesName.mainDrawerScreen);
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final last = currentIndex == onBordingDataList.length - 1;
    return Scaffold(
      backgroundColor: Get.isDarkMode ? AppColors.darkBgColor : AppColors.cream,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 8.h, 8.w, 0),
              child: Row(
                children: [
                  _LangToggle(
                    value: _lang,
                    busy: _switching,
                    onChanged: _setLanguage,
                  ),
                  const Spacer(),
                  TextButton(
                    style: TextButton.styleFrom(
                        minimumSize: const Size(48, 48),
                        foregroundColor: Get.isDarkMode
                            ? AppColors.whiteColor
                            : AppColors.indigo),
                    onPressed: _finish,
                    child: Text(tr('Skip', 'Skip'),
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: controller,
                itemCount: onBordingDataList.length,
                onPageChanged: (i) => setState(() => currentIndex = i),
                itemBuilder: (context, i) {
                  final d = onBordingDataList[i];
                  return Padding(
                    padding: EdgeInsets.symmetric(horizontal: 28.w),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (i == 0) ...[
                          Image.asset(
                              Get.isDarkMode ? logoLightAsset : logoAsset,
                              height: 40.h),
                          VSpace(32.h),
                        ],
                        Container(
                          width: 180.h,
                          height: 180.h,
                          decoration: BoxDecoration(
                            color: Get.isDarkMode
                                ? AppColors.darkCardColor
                                : AppColors.whiteColor,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: d.useLeaf
                              ? Image.asset(leafAsset, height: 96.h)
                              : Icon(d.icon,
                                  size: 88.h, color: AppColors.crimson),
                        ),
                        VSpace(36.h),
                        Text(
                          tr(d.title, d.title),
                          textAlign: TextAlign.center,
                          style: t.titleLarge?.copyWith(
                              fontSize: 26.sp,
                              height: 1.2,
                              fontWeight: FontWeight.w600,
                              color: Get.isDarkMode
                                  ? AppColors.whiteColor
                                  : AppColors.indigo),
                        ),
                        VSpace(14.h),
                        Text(
                          tr(d.description, d.description),
                          textAlign: TextAlign.center,
                          style: t.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w400,
                              height: 1.45,
                              color: Get.isDarkMode
                                  ? AppColors.black20
                                  : AppColors.black70),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(onBordingDataList.length, (i) {
                final active = i == currentIndex;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: EdgeInsets.symmetric(horizontal: 4.w),
                  width: active ? 28.w : 10.w,
                  height: 8.h,
                  decoration: BoxDecoration(
                    color: active ? AppColors.crimson : AppColors.black20,
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                );
              }),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(24.w, 24.h, 24.w, 20.h),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.crimson,
                    foregroundColor: AppColors.whiteColor,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r)),
                  ),
                  onPressed: () {
                    if (last) {
                      _finish();
                    } else {
                      controller.nextPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeOut);
                    }
                  },
                  child: Text(
                    last ? tr('Get started', 'Get started') : tr('Next', 'Next'),
                    style: TextStyle(
                        fontSize: 17.sp, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LangToggle extends StatelessWidget {
  final String value;
  final bool busy;
  final ValueChanged<String> onChanged;
  const _LangToggle(
      {required this.value, required this.busy, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    Widget seg(String code, String label) {
      final sel = value == code;
      return Semantics(
        button: true,
        selected: sel,
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () => onChanged(code),
          child: Container(
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: sel ? AppColors.indigo : Colors.transparent,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Text(label,
                style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: sel
                        ? AppColors.whiteColor
                        : (Get.isDarkMode
                            ? AppColors.whiteColor
                            : AppColors.indigo))),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: AppColors.indigo.withValues(alpha: .35)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        seg('en', 'EN'),
        seg('ne', 'नेपाली'),
        if (busy)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 8),
            child: SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(strokeWidth: 2)),
          ),
      ]),
    );
  }
}
