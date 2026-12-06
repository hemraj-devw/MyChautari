import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../data/repositories/ad_repo.dart';
import '../routes/routes_name.dart';
import '../utils/mc_toast.dart';
import '../utils/services/localstorage/hive.dart';
import '../utils/services/localstorage/keys.dart';
import '../views/widgets/listing_ui.dart' show tr;

/// One key-detail field of a category (from GET /api/ad-form "fields").
class AdField {
  final String key;
  final String label;
  final String type; // money | select | text | date | datetime | number
  final List<String> options;
  final List<String> units;
  final String? suffix;
  final String? placeholder;

  AdField.fromJson(Map<String, dynamic> j)
      : key = '${j['key']}',
        label = '${j['title'] ?? j['label']}',
        type = '${j['type'] ?? 'text'}',
        options = ((j['options'] as List?) ?? []).map((e) => '$e').toList(),
        units = ((j['units'] as List?) ?? []).map((e) => '$e').toList(),
        suffix = j['suffix']?.toString(),
        placeholder = j['placeholder']?.toString();
}

class AdCategory {
  final int id;
  final String name;
  final String icon;
  AdCategory(this.id, this.name, this.icon);
}

class AdPlace {
  final int id;
  final String name;
  final String state;
  AdPlace(this.id, this.name, this.state);
  String get label => '$name, $state';
}

/// MyChautari: 3-step "Post an ad" (1 What · 2 Details · 3 Contact & publish).
///
/// Guests can fill everything in. Publishing asks them to sign in; the
/// controller is permanent, so the ad is still here afterwards and is
/// published straight after login / sign-up (see [resumeAfterAuth]).
class PostAdController extends GetxController {
  static PostAdController get to => Get.isRegistered<PostAdController>()
      ? Get.find<PostAdController>()
      : Get.put(PostAdController(), permanent: true);

  // ---------- form data from the server ----------
  bool isLoadingForm = false;
  List<AdCategory> categories = [];
  Map<int, List<AdField>> fields = {};
  List<AdPlace> places = [];
  int maxPhotos = 8;

  // ---------- the ad ----------
  int? editingId; // null = new ad
  int step = 1;
  int? categoryId;
  String postType = 'Offer';
  Map<String, String> facts = {};
  AdPlace? place;
  final suburbCtrl = TextEditingController();
  final addressCtrl = TextEditingController();
  final descriptionCtrl = TextEditingController();
  final titleCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  final whatsappCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  bool whatsappSame = false;
  bool titleTouched = false;
  List<XFile> newPhotos = [];
  List<Map<String, dynamic>> keptPhotos = []; // {id, src} when editing

  bool isPublishing = false;
  bool _publishAfterAuth = false;

  bool get isGuest => HiveHelp.read(Keys.token) == null;
  bool get isEditing => editingId != null;
  int get photoCount => keptPhotos.length + newPhotos.length;
  List<AdField> get currentFields => fields[categoryId] ?? [];

  // ---------------------------------------------------------------- loading
  /// Opens the form for a new ad ([category] optional) or for editing [editId].
  Future<void> open({int? editId, int? category}) async {
    if (editId == null && editingId != null) _reset();
    if (editId != null && editId != editingId) _reset();
    editingId = editId;
    if (category != null && editId == null) {
      categoryId = category;
    }
    step = editId != null ? 2 : (categoryId == null ? 1 : step);
    update();
    await _loadForm();
    if (editId != null) await _loadAd(editId);
  }

  void _reset() {
    editingId = null;
    step = 1;
    categoryId = null;
    postType = 'Offer';
    facts = {};
    place = null;
    for (final c in [suburbCtrl, addressCtrl, descriptionCtrl, titleCtrl, phoneCtrl, whatsappCtrl, emailCtrl]) {
      c.clear();
    }
    whatsappSame = false;
    titleTouched = false;
    newPhotos = [];
    keptPhotos = [];
    _publishAfterAuth = false;
  }

  Future<void> _loadForm() async {
    // Reload only when needed, or when a member (now signed in) has empty contact fields to prefill.
    final wantPrefill = !isGuest && editingId == null && phoneCtrl.text.isEmpty && emailCtrl.text.isEmpty;
    if (categories.isNotEmpty && !wantPrefill) return;
    isLoadingForm = true;
    update();
    try {
      final res = await AdRepo.form();
      final j = jsonDecode(res.body);
      if (j is Map && j['status'] == 'success') {
        final d = j['data'] as Map;
        categories = ((d['categories'] as List?) ?? [])
            .map((c) => AdCategory(int.parse('${c['id']}'), '${c['name']}', '${c['icon'] ?? ''}'))
            .toList();
        fields = {};
        (d['fields'] as Map? ?? {}).forEach((k, v) {
          final list = ((v as Map)['fields'] as List? ?? [])
              .map((f) => AdField.fromJson(Map<String, dynamic>.from(f)))
              .toList();
          fields[int.parse('$k')] = list;
        });
        places = ((d['places'] as List?) ?? [])
            .map((p) => AdPlace(int.parse('${p['id']}'), '${p['name']}', '${p['state']}'))
            .toList();
        maxPhotos = int.tryParse('${d['max_photos']}') ?? 8;
        final pre = d['prefill'] as Map? ?? {};
        if (editingId == null) {
          if (phoneCtrl.text.isEmpty) phoneCtrl.text = '${pre['phone'] ?? ''}';
          if (emailCtrl.text.isEmpty) emailCtrl.text = '${pre['email'] ?? ''}';
        }
      }
    } catch (_) {
      // ApiClient already told the user what went wrong.
    }
    isLoadingForm = false;
    update();
  }

  Future<void> _loadAd(int id) async {
    isLoadingForm = true;
    update();
    try {
      final res = await AdRepo.show(id);
      final j = jsonDecode(res.body);
      if (j is Map && j['status'] == 'success') {
        final f = j['data']['form'] as Map;
        categoryId = int.tryParse('${f['category_id']}');
        postType = '${f['post_type'] ?? 'Offer'}';
        final allFacts = f['facts'] as Map? ?? {};
        final mine = allFacts['$categoryId'] as Map? ?? {};
        facts = mine.map((k, v) => MapEntry('$k', '${v ?? ''}'));
        final cityId = int.tryParse('${f['city_id']}');
        place = places.firstWhereOrNull((p) => p.id == cityId);
        suburbCtrl.text = place?.label ?? '';
        addressCtrl.text = '${f['address'] ?? ''}';
        descriptionCtrl.text = '${f['description'] ?? ''}';
        titleCtrl.text = '${f['title'] ?? ''}';
        titleTouched = titleCtrl.text.isNotEmpty;
        phoneCtrl.text = '${f['phone'] ?? ''}';
        whatsappCtrl.text = '${f['whatsapp_number'] ?? ''}';
        emailCtrl.text = '${f['email'] ?? ''}';
        whatsappSame = whatsappCtrl.text.isNotEmpty && whatsappCtrl.text == phoneCtrl.text;
        keptPhotos = ((j['data']['photos'] as List?) ?? [])
            .map((p) => {'id': int.parse('${p['id']}'), 'src': '${p['src']}'})
            .toList();
        newPhotos = [];
      } else {
        mcToast('${j['message'] ?? tr('Ad not found.')}', error: true);
        Get.key.currentState?.maybePop();
      }
    } catch (_) {}
    isLoadingForm = false;
    update();
  }

  // ---------------------------------------------------------------- editing
  void setCategory(int id) {
    categoryId = id;
    if (!hasWanted) postType = 'Offer';
    autoTitle();
    update();
  }

  void setPostType(String v) {
    postType = v;
    autoTitle();
    update();
  }

  void setFact(String key, String value) {
    facts[key] = value;
    autoTitle();
    update();
  }

  void setPlace(AdPlace p) {
    place = p;
    suburbCtrl.text = p.label;
    autoTitle();
    update();
  }

  List<AdPlace> searchPlaces(String q) {
    final s = q.trim().toLowerCase().split(',').first;
    if (s.isEmpty) return [];
    final starts = places.where((p) => p.name.toLowerCase().startsWith(s));
    final has = places.where((p) => !p.name.toLowerCase().startsWith(s) && p.name.toLowerCase().contains(s));
    return [...starts, ...has].take(8).toList();
  }

  void onTitleEdited(String v) {
    titleTouched = v.trim().isNotEmpty;
  }

  void setWhatsappSame(bool v) {
    whatsappSame = v;
    if (v) whatsappCtrl.text = phoneCtrl.text;
    update();
  }

  Future<void> addPhotos() async {
    final room = maxPhotos - photoCount;
    if (room <= 0) {
      mcToast(tr('You can add up to :n photos.').replaceAll(':n', '$maxPhotos'), error: true);
      return;
    }
    try {
      final picked = await ImagePicker().pickMultiImage(maxWidth: 1600, maxHeight: 1600, imageQuality: 82);
      if (picked.isEmpty) return;
      if (picked.length > room) {
        mcToast(tr('You can add up to :n photos.').replaceAll(':n', '$maxPhotos'), error: true);
      }
      newPhotos.addAll(picked.take(room));
      update();
    } catch (_) {
      mcToast(tr('Could not open your photos.'), error: true);
    }
  }

  Future<void> takePhoto() async {
    if (photoCount >= maxPhotos) return;
    try {
      final shot = await ImagePicker().pickImage(source: ImageSource.camera, maxWidth: 1600, maxHeight: 1600, imageQuality: 82);
      if (shot != null) {
        newPhotos.add(shot);
        update();
      }
    } catch (_) {
      mcToast(tr('Could not open the camera.'), error: true);
    }
  }

  void removeNewPhoto(int i) {
    newPhotos.removeAt(i);
    update();
  }

  void removeKeptPhoto(int i) {
    keptPhotos.removeAt(i);
    update();
  }

  // ---------------------------------------------------------------- labels
  /// [offer label, wanted label or null, description hint]
  List<String?> get typeLabels {
    switch (categoryId) {
      case 21:
        return [tr('I have a room'), tr('I need a room'), tr('e.g. Room in a 3-bedroom unit, 5 minutes walk to the station. Quiet Nepali household, no smoking.')];
      case 22:
        return [tr("I'm hiring"), tr('I need work'), tr('e.g. Kitchen hand for a Nepali restaurant. Weekend shifts, training given.')];
      case 23:
        return [tr('I offer a service'), tr('I need a service'), tr('e.g. House cleaning across Western Sydney. Police-checked, own supplies.')];
      case 24:
        return [tr("I'm selling"), tr('I want to buy'), tr('e.g. Single bed with mattress, 1 year old. Pickup from Rockdale.')];
      case 25:
        return [tr("I'm organising it"), null, tr('e.g. Dashain get-together with food and music. Families welcome.')];
    }
    return [tr('Offering'), tr('Looking for'), ''];
  }

  bool get hasWanted => typeLabels[1] != null;

  String _money(String v) {
    final n = double.tryParse(v.replaceAll(RegExp(r'[^0-9.]'), ''));
    if (n == null) return v;
    return n == n.roundToDouble() ? '\$${n.toInt()}' : '\$${n.toStringAsFixed(2)}';
  }

  String _f(String k) => (facts[k] ?? '').trim();

  /// Same wording as the website (post_ad.blade.php / MyListingController::autoTitle).
  String makeTitle() {
    final w = postType == 'Wanted';
    final s = place?.name ?? '';
    final inS = s.isEmpty ? '' : ' in $s';
    final bits = <String>[];
    switch (categoryId) {
      case 21:
        bits.add(w ? 'Looking for a room$inS' : 'Room for rent$inS');
        if (_f('rent').isNotEmpty) bits.add('${_money(_f('rent'))}/wk');
        if (_f('preferred_tenant').isNotEmpty && _f('preferred_tenant') != 'Anyone') bits.add(_f('preferred_tenant'));
        break;
      case 22:
        final et = _f('employment_type');
        bits.add(w ? 'Looking for work$inS' : '${et.isNotEmpty ? '$et job' : 'Job'}$inS');
        if (_f('pay').isNotEmpty) {
          bits.add('${_money(_f('pay'))}/${{'hour': 'hr', 'week': 'wk', 'year': 'yr'}[_f('pay_unit')] ?? 'hr'}');
        }
        break;
      case 23:
        bits.add(w ? 'Looking for a service$inS' : 'Service available$inS');
        break;
      case 24:
        bits.add(w ? 'Wanted to buy$inS' : 'For sale$inS');
        if (_f('price').isNotEmpty) bits.add(_money(_f('price')));
        break;
      case 25:
        bits.add(_f('venue').isNotEmpty ? 'Event at ${_f('venue')}' : 'Event$inS');
        break;
      default:
        bits.add('${w ? 'Wanted' : 'Ad'}$inS');
    }
    return bits.join(' · ');
  }

  void autoTitle() {
    if (!titleTouched) titleCtrl.text = makeTitle();
  }

  String previewPrice() {
    switch (categoryId) {
      case 21:
        return _f('rent').isEmpty ? '' : '${_money(_f('rent'))} ${tr('per week')}';
      case 22:
        return _f('pay').isEmpty ? '' : '${_money(_f('pay'))} ${tr('per')} ${_f('pay_unit').isEmpty ? 'hour' : _f('pay_unit')}';
      case 23:
      case 24:
        final p = _f('price');
        return p.isEmpty ? '' : (RegExp(r'^[0-9.,\s$]+$').hasMatch(p) ? _money(p) : p);
      case 25:
        return _f('entry');
    }
    return '';
  }

  // ---------------------------------------------------------------- steps
  bool _valid(int upTo) {
    if (upTo >= 1 && categoryId == null) {
      step = 1;
      update();
      mcToast(tr('Choose what you are posting.'), error: true);
      return false;
    }
    if (upTo >= 2 && place == null) {
      step = 2;
      update();
      mcToast(tr('Choose a suburb from the list.'), error: true);
      return false;
    }
    return true;
  }

  void goTo(int n) {
    if (n > step && !_valid(step)) return;
    step = n;
    if (n == 2) autoTitle();
    update();
  }

  /// Back button: previous step, or leave the screen from step 1.
  bool back() {
    if (step > 1 && !(isEditing && step == 2)) {
      step--;
      update();
      return false;
    }
    return true;
  }

  // ---------------------------------------------------------------- publish
  Future<void> publish() async {
    if (!_valid(2) || isPublishing) return;
    if (whatsappSame) whatsappCtrl.text = phoneCtrl.text;
    if (isGuest) {
      _publishAfterAuth = true;
      Get.toNamed(RoutesName.loginScreen);
      mcToast(tr('Sign in or create a free account to publish. Your ad is saved.'));
      return;
    }
    isPublishing = true;
    update();
    try {
      final f = <String, String>{
        'category_id': '$categoryId',
        'post_type': postType,
        'title': titleCtrl.text.trim(),
        'description': descriptionCtrl.text.trim(),
        'city_id': '${place!.id}',
        'address': addressCtrl.text.trim(),
        'phone': phoneCtrl.text.trim(),
        'whatsapp_number': whatsappCtrl.text.trim(),
        'email': emailCtrl.text.trim(),
      };
      facts.forEach((k, v) {
        if (v.trim().isNotEmpty) f['facts[$categoryId][$k]'] = v.trim();
      });
      for (var i = 0; i < keptPhotos.length; i++) {
        f['keep_photos[$i]'] = '${keptPhotos[i]['id']}';
      }
      final files = <http.MultipartFile>[];
      for (final p in newPhotos) {
        files.add(await http.MultipartFile.fromPath('photos[]', p.path, filename: p.name));
      }
      final res = isEditing
          ? await AdRepo.update(editingId!, fields: f, photos: files)
          : await AdRepo.create(fields: f, photos: files);
      final j = jsonDecode(res.body);
      // MyChautari: email not confirmed yet -> enter the code, then publish carries on.
      if (j is Map && j['status'] == 'error' && j['data'] == 'Email Verification Required') {
        isPublishing = false;
        update();
        if (!isEditing) _publishAfterAuth = true;
        Get.toNamed(RoutesName.emailVerifyScreen);
        return;
      }
      if (j is Map && j['status'] == 'success') {
        final d = j['data'] as Map;
        final wasEditing = isEditing;
        _reset();
        isPublishing = false;
        update();
        Get.offNamed(RoutesName.adPostedScreen, arguments: {
          'title': '${d['title']}',
          'url': '${d['url']}',
          'live': d['live'] == true,
          'edited': wasEditing,
        });
        return;
      }
      mcToast('${j is Map ? (j['message'] ?? j['data']) : tr('Something went wrong. Please try again.')}', error: true);
    } catch (_) {
      // ApiClient already showed the network error.
    }
    isPublishing = false;
    update();
  }

  /// Called after a successful login or sign-up. Returns true when it took
  /// over navigation (the guest was in the middle of publishing an ad).
  bool resumeAfterAuth() {
    if (!_publishAfterAuth) return false;
    _publishAfterAuth = false;
    Get.offAllNamed(RoutesName.mainDrawerScreen);
    Get.toNamed(RoutesName.postAdScreen, arguments: {'resume': true});
    Future.delayed(const Duration(milliseconds: 400), publish);
    return true;
  }

  @override
  void onClose() {
    for (final c in [suburbCtrl, addressCtrl, descriptionCtrl, titleCtrl, phoneCtrl, whatsappCtrl, emailCtrl]) {
      c.dispose();
    }
    super.onClose();
  }
}
