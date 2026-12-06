import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../config/app_colors.dart';
import '../../themes/themes.dart';
import '../../utils/app_constants.dart';
import 'listing_ui.dart' show launchExternal, tr;

/// Privacy policy, terms and support pages (opened in the browser).
class LegalLinks {
  static Future<void> openPrivacyPolicy() =>
      launchExternal(AppConstants.privacyPolicyUrl);
  static Future<void> openTerms() => launchExternal(AppConstants.termsUrl);
  static Future<void> openSupport() => launchExternal(AppConstants.supportUrl);
  static Future<void> emailSupport() =>
      launchExternal('mailto:${AppConstants.supportEmail}');
}

/// Body text with tappable "Terms of Use" and "Privacy Policy" links.
/// [prefix] comes before the links, [suffix] after them.
class LegalAgreementText extends StatefulWidget {
  final String prefix;
  final String suffix;
  final TextAlign textAlign;
  final double? fontSize;
  const LegalAgreementText(
      {super.key,
      required this.prefix,
      this.suffix = '',
      this.textAlign = TextAlign.start,
      this.fontSize});

  @override
  State<LegalAgreementText> createState() => _LegalAgreementTextState();
}

class _LegalAgreementTextState extends State<LegalAgreementText> {
  late final TapGestureRecognizer _terms = TapGestureRecognizer()
    ..onTap = LegalLinks.openTerms;
  late final TapGestureRecognizer _privacy = TapGestureRecognizer()
    ..onTap = LegalLinks.openPrivacyPolicy;

  @override
  void dispose() {
    _terms.dispose();
    _privacy.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = Theme.of(context).textTheme.bodySmall?.copyWith(
        fontSize: widget.fontSize ?? 13.sp,
        height: 1.45,
        color: AppThemes.getParagraphColor());
    final link = base?.copyWith(
        color: AppColors.crimson,
        fontWeight: FontWeight.w600,
        decoration: TextDecoration.underline);
    return Text.rich(
      TextSpan(style: base, children: [
        TextSpan(text: widget.prefix),
        TextSpan(
            text: tr('Terms of Use', 'Terms of Use'),
            style: link,
            recognizer: _terms),
        TextSpan(text: ' ${tr('and', 'and')} '),
        TextSpan(
            text: tr('Privacy Policy', 'Privacy Policy'),
            style: link,
            recognizer: _privacy),
        TextSpan(text: widget.suffix),
      ]),
      textAlign: widget.textAlign,
    );
  }
}
