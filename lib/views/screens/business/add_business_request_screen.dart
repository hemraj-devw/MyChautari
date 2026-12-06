import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../../../config/app_colors.dart';
import '../../../config/dimensions.dart';
import '../../../controllers/claim_business_controller.dart';
import '../../../data/models/business_model.dart';
import '../../../data/repositories/business_repo.dart';
import '../../../data/source/errors/check_api_status.dart';
import '../../../routes/routes_name.dart';
import '../../../themes/themes.dart';
import '../../../utils/services/helpers.dart';
import '../../../utils/services/localstorage/hive.dart';
import '../../../utils/services/localstorage/keys.dart';
import '../../widgets/app_button.dart';
import '../../widgets/custom_appbar.dart';
import '../../widgets/custom_textfield.dart';
import '../../widgets/spacing.dart';

/// MyChautari: "Add my business". The user asks an admin to add their business.
class AddBusinessRequestScreen extends StatefulWidget {
  const AddBusinessRequestScreen({super.key});

  @override
  State<AddBusinessRequestScreen> createState() =>
      _AddBusinessRequestScreenState();
}

class _AddBusinessRequestScreenState extends State<AddBusinessRequestScreen> {
  final _name = TextEditingController();
  final _suburb = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _website = TextEditingController();
  final _about = TextEditingController();
  final _offerings = TextEditingController();
  final _note = TextEditingController();

  List<BusinessType> _types = [];
  int? _typeId;
  bool _submitting = false;

  bool get _isLoggedIn => HiveHelp.read(Keys.token) != null;

  @override
  void initState() {
    super.initState();
    _loadTypes();
  }

  @override
  void dispose() {
    for (final c in [
      _name,
      _suburb,
      _phone,
      _email,
      _website,
      _about,
      _offerings,
      _note,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _loadTypes() async {
    http.Response response = await BusinessRepo.types();
    if (!mounted || response.statusCode != 200) return;
    try {
      var data = jsonDecode(response.body);
      if (data['status'] == 'success' && data['data'] is List) {
        setState(() {
          _types =
              (data['data'] as List)
                  .whereType<Map>()
                  .map(
                    (e) => BusinessType.fromJson(Map<String, dynamic>.from(e)),
                  )
                  .toList();
        });
      }
    } catch (_) {}
  }

  static String _withScheme(String url) {
    final u = url.trim();
    if (u.isEmpty) return u;
    return RegExp(r'^[a-zA-Z][a-zA-Z0-9+.-]*://').hasMatch(u)
        ? u
        : 'https://$u';
  }

  Future<void> _submit(dynamic storedLanguage) async {
    if (!_isLoggedIn) {
      Get.toNamed(RoutesName.loginScreen);
      return;
    }
    if (_submitting) return;
    String? error;
    if (_name.text.trim().isEmpty) {
      error =
          storedLanguage['Business name is required.'] ??
          "Business name is required.";
    } else if (_suburb.text.trim().isEmpty) {
      error = storedLanguage['Suburb is required.'] ?? "Suburb is required.";
    } else if (_about.text.trim().isEmpty) {
      error =
          storedLanguage['Please tell us about your business.'] ??
          "Please tell us about your business.";
    } else if (_email.text.trim().isNotEmpty &&
        !GetUtils.isEmail(_email.text.trim())) {
      error =
          storedLanguage['Please enter a valid email.'] ??
          "Please enter a valid email.";
    }
    if (error != null) {
      Helpers.showSnackBar(msg: error);
      return;
    }

    Helpers.hideKeyboard();
    setState(() => _submitting = true);
    final fields = <String, dynamic>{
      'name': _name.text.trim(),
      'suburb': _suburb.text.trim(),
      'description': _about.text.trim(),
      if (_typeId != null) 'business_type_id': _typeId,
      if (_phone.text.trim().isNotEmpty) 'phone': _phone.text.trim(),
      if (_email.text.trim().isNotEmpty) 'email': _email.text.trim(),
      if (_website.text.trim().isNotEmpty)
        'website': _withScheme(_website.text),
      if (_offerings.text.trim().isNotEmpty)
        'offerings': _offerings.text.trim(),
      if (_note.text.trim().isNotEmpty) 'note': _note.text.trim(),
    };
    http.Response response = await BusinessRepo.submitRequest(fields);
    if (!mounted) return;
    setState(() => _submitting = false);

    if (response.statusCode != 200) {
      Helpers.showSnackBar(
        msg: storedLanguage['Something went wrong!'] ?? "Something went wrong!",
      );
      return;
    }
    dynamic data;
    try {
      data = jsonDecode(response.body);
    } catch (_) {
      Helpers.showSnackBar(
        msg: storedLanguage['Something went wrong!'] ?? "Something went wrong!",
      );
      return;
    }
    if (data['status'] == 'success') {
      Navigator.of(context).pop();
      Helpers.showSnackBar(msg: '${data['data']}', title: 'Success');
      if (Get.isRegistered<ClaimBusinessController>()) {
        final c = Get.find<ClaimBusinessController>();
        if (c.selectedIndex == 1) {
          c.resetDataAfterSearching();
          c.reloadCurrentTab();
        }
      }
    } else {
      // Validation errors arrive as a list; the pending-limit message as a string.
      ApiStatus.checkStatus('${data['status']}', data['data']);
    }
  }

  Widget _label(TextTheme t, String text, {bool required = false}) => Padding(
    padding: EdgeInsets.only(bottom: 6.h, top: 14.h),
    child: Text(required ? '$text *' : text, style: t.bodyMedium),
  );

  Widget _field(
    TextEditingController c,
    String hint, {
    TextInputType keyboardType = TextInputType.text,
    bool multi = false,
  }) {
    return CustomTextField(
      controller: c,
      hintext: hint,
      keyboardType: multi ? TextInputType.multiline : keyboardType,
      minLines: multi ? 3 : 1,
      maxLines: multi ? 6 : 1,
      contentPadding:
          multi ? EdgeInsets.symmetric(horizontal: 15.w, vertical: 12.h) : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    var storedLanguage = HiveHelp.read(Keys.languageData) ?? {};
    TextTheme t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: CustomAppBar(
        title: storedLanguage['Add my business'] ?? "Add my business",
      ),
      body: ListView(
        padding: Dimensions.kDefaultPadding.copyWith(bottom: 32.h),
        children: [
          Text(
            storedLanguage['Tell us about your business. Our team will review it and add it to the directory.'] ??
                "Tell us about your business. Our team will review it and add it to the directory.",
            style: t.bodySmall?.copyWith(color: AppThemes.getGreyColor()),
          ),
          _label(
            t,
            storedLanguage['Business name'] ?? "Business name",
            required: true,
          ),
          _field(_name, storedLanguage['Business name'] ?? "Business name"),
          _label(t, storedLanguage['Business type'] ?? "Business type"),
          DropdownButtonFormField<int?>(
            initialValue: _typeId,
            isExpanded: true,
            decoration: InputDecoration(
              contentPadding: EdgeInsets.symmetric(
                horizontal: 15.w,
                vertical: 12.h,
              ),
              border: OutlineInputBorder(
                borderRadius: Dimensions.kBorderRadius,
                borderSide: BorderSide(
                  color: AppThemes.getSliderInactiveColor(),
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: Dimensions.kBorderRadius,
                borderSide: BorderSide(
                  color: AppThemes.getSliderInactiveColor(),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: Dimensions.kBorderRadius,
                borderSide: BorderSide(color: AppColors.mainColor),
              ),
            ),
            hint: Text(
              storedLanguage['Select type'] ?? "Select type",
              style: t.bodySmall,
            ),
            items: [
              for (final ty in _types)
                DropdownMenuItem<int?>(
                  value: ty.id,
                  child: Text(ty.name, style: t.bodyMedium),
                ),
            ],
            onChanged: (v) => setState(() => _typeId = v),
          ),
          _label(t, storedLanguage['Suburb'] ?? "Suburb", required: true),
          _field(_suburb, storedLanguage['Suburb'] ?? "Suburb"),
          _label(t, storedLanguage['Phone'] ?? "Phone"),
          _field(
            _phone,
            storedLanguage['Phone'] ?? "Phone",
            keyboardType: TextInputType.phone,
          ),
          _label(t, storedLanguage['Email'] ?? "Email"),
          _field(
            _email,
            storedLanguage['Email'] ?? "Email",
            keyboardType: TextInputType.emailAddress,
          ),
          _label(t, storedLanguage['Website'] ?? "Website"),
          _field(
            _website,
            storedLanguage['Website'] ?? "Website",
            keyboardType: TextInputType.url,
          ),
          _label(
            t,
            storedLanguage['About your business'] ?? "About your business",
            required: true,
          ),
          _field(
            _about,
            storedLanguage['About your business'] ?? "About your business",
            multi: true,
          ),
          _label(t, storedLanguage['What you offer'] ?? "What you offer"),
          _field(
            _offerings,
            storedLanguage['What you offer'] ?? "What you offer",
            multi: true,
          ),
          _label(t, storedLanguage['Note'] ?? "Note"),
          _field(_note, storedLanguage['Note'] ?? "Note", multi: true),
          VSpace(24.h),
          AppButton(
            text: storedLanguage['Submit request'] ?? "Submit request",
            isLoading: _submitting,
            onTap: _submitting ? null : () => _submit(storedLanguage),
          ),
        ],
      ),
    );
  }
}
