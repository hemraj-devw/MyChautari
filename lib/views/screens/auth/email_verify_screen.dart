import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../config/app_colors.dart';
import '../../../controllers/post_ad_controller.dart';
import '../../../data/repositories/verification_repo.dart';
import '../../../routes/routes_name.dart';
import '../../../utils/mc_toast.dart';
import '../../../utils/services/localstorage/hive.dart';
import '../../widgets/listing_ui.dart' show tr;

/// MyChautari: "Check your email" — the member types the 6-digit code we emailed.
/// Afterwards they continue where they were (usually publishing their ad).
class EmailVerifyScreen extends StatefulWidget {
  const EmailVerifyScreen({super.key});

  @override
  State<EmailVerifyScreen> createState() => _EmailVerifyScreenState();
}

class _EmailVerifyScreenState extends State<EmailVerifyScreen> {
  final codeCtrl = TextEditingController();
  bool verifying = false;
  bool resending = false;
  int wait = 60; // seconds until "Resend" is allowed (the server allows one every 2 min)
  Timer? _timer;
  late final String email;

  @override
  void initState() {
    super.initState();
    final args = Get.arguments;
    email = (args is Map && '${args['email'] ?? ''}'.isNotEmpty) ? '${args['email']}' : '';
    _startTimer(60);
  }

  void _startTimer(int seconds) {
    _timer?.cancel();
    setState(() => wait = seconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return t.cancel();
      setState(() => wait = wait > 0 ? wait - 1 : 0);
      if (wait == 0) t.cancel();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    codeCtrl.dispose();
    super.dispose();
  }

  String _msg(dynamic j) {
    final d = j is Map ? (j['data'] ?? j['message']) : null;
    if (d is List) return d.join('\n');
    return '${d ?? tr('Something went wrong. Please try again.')}';
  }

  Future<void> _verify() async {
    final code = codeCtrl.text.trim();
    if (code.length != 6) {
      mcToast(tr('Enter the 6-digit code from the email.'), error: true);
      return;
    }
    setState(() => verifying = true);
    try {
      final res = await VerificationRepo.mailVerify(code: code);
      final j = jsonDecode(res.body);
      if (j is Map && j['status'] == 'success') {
        mcToast(tr('Email confirmed. Welcome to MyChautari!'));
        if (!PostAdController.to.resumeAfterAuth()) {
          Get.offAllNamed(RoutesName.mainDrawerScreen);
        }
        return;
      }
      mcToast(_msg(j), error: true);
    } catch (_) {
      mcToast(tr('Could not reach MyChautari. Check your connection.'), error: true);
    }
    if (mounted) setState(() => verifying = false);
  }

  Future<void> _resend() async {
    setState(() => resending = true);
    try {
      final res = await VerificationRepo.resendCode(type: 'email');
      final j = jsonDecode(res.body);
      final ok = j is Map && j['status'] == 'success';
      mcToast(ok ? tr('New code sent. Check your inbox and spam folder.') : _msg(j), error: !ok);
      if (ok) _startTimer(120);
    } catch (_) {
      mcToast(tr('Could not reach MyChautari. Check your connection.'), error: true);
    }
    if (mounted) setState(() => resending = false);
  }

  Future<void> _useDifferentEmail() async {
    await HiveHelp.clearSession();
    Get.offAllNamed(RoutesName.signUpScreen);
  }

  @override
  Widget build(BuildContext context) {
    final dark = Get.isDarkMode;
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: dark ? AppColors.darkBgColor : const Color(0xffFAF8F4),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
            children: [
              Center(
                child: Container(
                  width: 84,
                  height: 84,
                  decoration: const BoxDecoration(color: AppColors.cream, shape: BoxShape.circle),
                  child: const Icon(Icons.mark_email_unread_outlined, size: 40, color: AppColors.crimson),
                ),
              ),
              const SizedBox(height: 20),
              Text(tr('Check your email'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Text(
                email.isEmpty
                    ? tr('We sent a 6-digit code to your email. Enter it below to finish signing up.')
                    : tr('We sent a 6-digit code to :email. Enter it below to finish signing up.')
                        .replaceAll(':email', email),
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.black50, height: 1.4),
              ),
              const SizedBox(height: 28),
              TextField(
                controller: codeCtrl,
                autofocus: true,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                maxLength: 6,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                style: const TextStyle(fontSize: 28, letterSpacing: 12, fontWeight: FontWeight.w700),
                decoration: InputDecoration(
                  counterText: '',
                  hintText: '••••••',
                  filled: true,
                  fillColor: dark ? null : Colors.white,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.black20),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.indigo, width: 1.5),
                  ),
                ),
                onChanged: (v) {
                  if (v.length == 6 && !verifying) _verify();
                },
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.crimson,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: verifying ? null : _verify,
                  child: verifying
                      ? const SizedBox(
                          width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : Text(tr('Confirm email'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: TextButton(
                  onPressed: (wait > 0 || resending) ? null : _resend,
                  child: Text(
                    wait > 0
                        ? tr('Resend code in :s s').replaceAll(':s', '$wait')
                        : tr("Didn't get it? Resend code"),
                    style: TextStyle(color: wait > 0 ? AppColors.black50 : AppColors.crimson),
                  ),
                ),
              ),
              Text(tr('Tip: check your spam or promotions folder.'),
                  textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: AppColors.black50)),
              const SizedBox(height: 24),
              Center(
                child: TextButton(
                  onPressed: _useDifferentEmail,
                  child: Text(tr('Wrong email? Sign up again'),
                      style: const TextStyle(color: AppColors.indigo)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
