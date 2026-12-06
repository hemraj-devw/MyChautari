import 'package:flutter/material.dart';
import '../../../utils/services/localstorage/hive.dart';
import '../../../utils/services/localstorage/keys.dart';
import '../../widgets/custom_appbar.dart';

/// MyChautari: placeholder so the Businesses tab compiles. Task 10 replaces it.
class AddBusinessRequestScreen extends StatelessWidget {
  const AddBusinessRequestScreen({super.key});

  @override
  Widget build(BuildContext context) {
    var storedLanguage = HiveHelp.read(Keys.languageData) ?? {};
    return Scaffold(
      appBar: CustomAppBar(
          title: storedLanguage['Add my business'] ?? "Add my business"),
      body: const SizedBox.shrink(),
    );
  }
}
