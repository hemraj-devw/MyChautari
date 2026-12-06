import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../config/app_colors.dart';

/// MyChautari: short message at the bottom of the screen.
///
/// Uses Flutter's ScaffoldMessenger instead of Get.snackbar: a failed
/// Get.snackbar leaves GetX's snackbar queue half-built, after which every
/// Get.back() throws (dialogs stop closing). Plain Navigator/ScaffoldMessenger
/// calls don't share that state.
void mcToast(String msg, {bool error = false}) {
  if (msg.trim().isEmpty) return;
  final ctx = Get.context;
  if (ctx == null) return;
  final messenger = ScaffoldMessenger.maybeOf(ctx);
  if (messenger == null) return;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(msg),
      behavior: SnackBarBehavior.floating,
      backgroundColor: error ? AppColors.crimson : AppColors.indigo,
      duration: const Duration(seconds: 3),
    ));
}
