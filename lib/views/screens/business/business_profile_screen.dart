import 'package:flutter/material.dart';
import '../../../utils/services/localstorage/hive.dart';
import '../../../utils/services/localstorage/keys.dart';
import '../../widgets/custom_appbar.dart';

/// MyChautari: placeholder so the Businesses tab compiles. Task 10 replaces it.
class BusinessProfileScreen extends StatelessWidget {
  final String slug;
  const BusinessProfileScreen({super.key, required this.slug});

  @override
  Widget build(BuildContext context) {
    var storedLanguage = HiveHelp.read(Keys.languageData) ?? {};
    return Scaffold(
      appBar: CustomAppBar(title: storedLanguage['Business'] ?? "Business"),
      body: const SizedBox.shrink(),
    );
  }
}
