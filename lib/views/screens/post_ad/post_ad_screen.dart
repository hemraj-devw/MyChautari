import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../config/app_colors.dart';
import '../../../themes/themes.dart';
import '../../../controllers/post_ad_controller.dart';
import '../../widgets/listing_ui.dart';

/// MyChautari: 3-step "Post an ad" — 1 What · 2 Details · 3 Contact & publish.
/// Arguments (optional): {'editId': int} to edit, {'category': int} to preselect,
/// {'resume': true} after signing in (keeps the ad that is already filled in).
class PostAdScreen extends StatefulWidget {
  const PostAdScreen({super.key});

  @override
  State<PostAdScreen> createState() => _PostAdScreenState();
}

class _PostAdScreenState extends State<PostAdScreen> {
  final c = PostAdController.to;

  @override
  void initState() {
    super.initState();
    final a = Get.arguments is Map ? Get.arguments as Map : const {};
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (a['resume'] == true) {
        c.open(editId: c.editingId);
      } else {
        c.open(editId: a['editId'] as int?, category: a['category'] as int?);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<PostAdController>(builder: (_) {
      final dark = Get.isDarkMode;
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (didPop) return;
          if (c.back()) Navigator.of(context).pop();
        },
        child: Scaffold(
          backgroundColor: dark ? AppColors.darkBgColor : const Color(0xffFAF8F4),
          appBar: AppBar(
            title: Text(c.isEditing ? tr('Edit your ad') : tr('Post an ad')),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              tooltip: tr('Back'),
              onPressed: () {
                if (c.back()) Navigator.of(context).pop();
              },
            ),
          ),
          body: c.isLoadingForm && c.categories.isEmpty
              ? const Center(child: CircularProgressIndicator(color: AppColors.crimson))
              : SafeArea(
                  child: Column(
                    children: [
                      _Progress(step: c.step),
                      Expanded(
                        child: SingleChildScrollView(
                          padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
                          child: [_step1, _step2, _step3][c.step - 1](context),
                        ),
                      ),
                      _bottomBar(context),
                    ],
                  ),
                ),
        ),
      );
    });
  }

  // ------------------------------------------------------------------ step 1
  Widget _step1(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final labels = c.typeLabels;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(tr('What are you posting?'), style: t.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
        SizedBox(height: 14.h),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12.h,
          crossAxisSpacing: 12.w,
          childAspectRatio: 1.35,
          children: c.categories.map((cat) {
            final on = cat.id == c.categoryId;
            return Semantics(
              selected: on,
              button: true,
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => c.setCategory(cat.id),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  decoration: BoxDecoration(
                    color: on ? (Get.isDarkMode ? AppColors.darkCardColorDeep : const Color(0xffFFF6F6)) : Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: on ? AppColors.crimson : AppColors.black10, width: 2),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircleAvatar(
                        radius: 26.r,
                        backgroundColor: AppColors.cream,
                        child: Icon(categoryIcon(cat.name, icon: cat.icon), color: AppColors.crimson, size: 28.sp),
                      ),
                      SizedBox(height: 8.h),
                      Text(tr(cat.name), style: t.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        if (c.categoryId != null) ...[
          SizedBox(height: 22.h),
          Text(tr('Are you…'), style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: AppColors.indigo)),
          SizedBox(height: 10.h),
          Row(
            children: [
              Expanded(child: _choice(labels[0]!, c.postType == 'Offer', () => c.setPostType('Offer'))),
              if (labels[1] != null) ...[
                SizedBox(width: 10.w),
                Expanded(child: _choice(labels[1]!, c.postType == 'Wanted', () => c.setPostType('Wanted'))),
              ],
            ],
          ),
        ],
      ],
    );
  }

  Widget _choice(String text, bool on, VoidCallback onTap) {
    return Semantics(
      selected: on,
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 14.h, horizontal: 8.w),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: on ? const Color(0xffEEF2F8) : Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: on ? AppColors.indigo : AppColors.black10, width: 2),
          ),
          child: Text(text,
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.w700, color: on ? AppColors.indigo : null)),
        ),
      ),
    );
  }

  // ------------------------------------------------------------------ step 2
  Widget _step2(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final catName = c.categories.firstWhereOrNull((x) => x.id == c.categoryId)?.name ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(tr('Details'), style: t.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
        SizedBox(height: 14.h),
        _label(tr('Suburb')),
        _SuburbField(c: c),
        SizedBox(height: 14.h),
        _label(tr('Street or area'), optional: tr('optional — shown on the ad')),
        _input(c.addressCtrl, hint: tr('e.g. near Auburn station')),
        SizedBox(height: 20.h),
        Text('${tr(catName)} — ${tr('key details')}',
            style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: AppColors.indigo)),
        SizedBox(height: 10.h),
        ...c.currentFields.map((f) => Padding(padding: EdgeInsets.only(bottom: 14.h), child: _factField(context, f))),
        SizedBox(height: 6.h),
        Text('${tr('Photos')}  ', style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: AppColors.indigo)),
        Text(tr('optional, up to :n — the first one is the cover').replaceAll(':n', '${c.maxPhotos}'),
            style: t.bodySmall?.copyWith(color: AppColors.black50)),
        SizedBox(height: 10.h),
        _photos(context),
        SizedBox(height: 20.h),
        _label(tr('Description'), optional: tr('optional')),
        _input(c.descriptionCtrl, hint: c.typeLabels[2] ?? '', maxLines: 5, maxLength: 5000),
        SizedBox(height: 10.h),
        _label(tr('Title')),
        _input(c.titleCtrl, maxLength: 120, onChanged: c.onTitleEdited),
        Text(tr('We write one for you from your details — change it if you like.'),
            style: t.bodySmall?.copyWith(color: AppColors.black50)),
      ],
    );
  }

  Widget _factField(BuildContext context, AdField f) {
    final key = ValueKey('${c.categoryId}-${f.key}-${c.editingId}');
    final value = c.facts[f.key] ?? '';
    final label = _label(tr(f.label));
    final opts = f.options;

    if (f.type == 'select' || (f.type == 'text' && opts.isNotEmpty)) {
      final items = [...opts];
      if (value.isNotEmpty && !items.contains(value)) items.add(value);
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        label,
        DropdownButtonFormField<String>(
          key: key,
          value: value.isEmpty ? null : value,
          isExpanded: true,
          decoration: _deco(hint: tr('Choose')),
          items: items.map((o) => DropdownMenuItem(value: o, child: Text(tr(o)))).toList(),
          onChanged: (v) => c.setFact(f.key, v ?? ''),
        ),
      ]);
    }

    if (f.type == 'money') {
      final unitKey = '${f.key}_unit';
      final unit = c.facts[unitKey]?.isNotEmpty == true ? c.facts[unitKey]! : (f.units.isNotEmpty ? f.units.first : '');
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        label,
        Row(children: [
          Expanded(
            child: TextFormField(
              key: key,
              initialValue: value,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: _deco(hint: f.placeholder ?? '').copyWith(
                prefixText: '\$ ',
                suffixText: f.units.isEmpty && f.suffix != null ? tr(f.suffix!) : null,
              ),
              onChanged: (v) => c.setFact(f.key, v),
            ),
          ),
          if (f.units.isNotEmpty) ...[
            SizedBox(width: 8.w),
            SizedBox(
              width: 130.w,
              child: DropdownButtonFormField<String>(
                key: ValueKey('$key-unit'),
                value: unit,
                isExpanded: true,
                decoration: _deco(),
                items: f.units.map((u) => DropdownMenuItem(value: u, child: Text(tr('per $u')))).toList(),
                onChanged: (v) => c.setFact(unitKey, v ?? f.units.first),
              ),
            ),
          ],
        ]),
      ]);
    }

    if (f.type == 'date' || f.type == 'datetime') {
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        label,
        InkWell(
          onTap: () => _pickDate(context, f),
          borderRadius: BorderRadius.circular(10),
          child: InputDecorator(
            decoration: _deco().copyWith(suffixIcon: const Icon(Icons.calendar_today_outlined, size: 20)),
            child: Text(value.isEmpty ? tr('Choose') : _prettyDate(value, f.type == 'datetime'),
                style: TextStyle(color: value.isEmpty ? AppColors.black40 : null)),
          ),
        ),
      ]);
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      label,
      TextFormField(
        key: key,
        initialValue: value,
        keyboardType: f.type == 'number' ? TextInputType.number : TextInputType.text,
        inputFormatters: f.type == 'number' ? [FilteringTextInputFormatter.digitsOnly] : null,
        maxLength: f.type == 'number' ? 2 : 120,
        decoration: _deco(hint: f.placeholder ?? '').copyWith(counterText: ''),
        onChanged: (v) => c.setFact(f.key, v),
      ),
    ]);
  }

  String _prettyDate(String v, bool withTime) {
    final d = DateTime.tryParse(v);
    if (d == null) return v;
    const m = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final base = '${d.day} ${m[d.month - 1]} ${d.year}';
    if (!withTime) return base;
    final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
    return '$base, $h:${d.minute.toString().padLeft(2, '0')} ${d.hour < 12 ? 'am' : 'pm'}';
  }

  Future<void> _pickDate(BuildContext context, AdField f) async {
    final now = DateTime.now();
    final current = DateTime.tryParse(c.facts[f.key] ?? '') ?? now;
    final d = await showDatePicker(
      context: context,
      initialDate: current.isBefore(now.subtract(const Duration(days: 365))) ? now : current,
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now.add(const Duration(days: 730)),
    );
    if (d == null) return;
    String two(int n) => n.toString().padLeft(2, '0');
    var out = '${d.year}-${two(d.month)}-${two(d.day)}';
    if (f.type == 'datetime') {
      if (!context.mounted) return;
      final tm = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(current));
      if (tm == null) return;
      out = '${out}T${two(tm.hour)}:${two(tm.minute)}';
    }
    c.setFact(f.key, out);
  }

  Widget _photos(BuildContext context) {
    final tiles = <Widget>[];
    var index = 0;
    for (var i = 0; i < c.keptPhotos.length; i++) {
      final first = index++ == 0;
      tiles.add(_photoTile(
        CachedNetworkImage(imageUrl: '${c.keptPhotos[i]['src']}', fit: BoxFit.cover),
        first,
        () => c.removeKeptPhoto(i),
      ));
    }
    for (var i = 0; i < c.newPhotos.length; i++) {
      final first = index++ == 0;
      tiles.add(_photoTile(Image.file(File(c.newPhotos[i].path), fit: BoxFit.cover), first, () => c.removeNewPhoto(i)));
    }
    if (c.photoCount < c.maxPhotos) {
      tiles.add(Semantics(
        button: true,
        label: tr('Add photos'),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => _photoSource(context),
          child: Container(
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.black20, width: 1.5),
            ),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Icon(Icons.add_a_photo_outlined, color: AppColors.crimson, size: 28),
              SizedBox(height: 4.h),
              Text(tr('Add photos'), style: const TextStyle(color: AppColors.crimson, fontWeight: FontWeight.w600, fontSize: 12)),
            ]),
          ),
        ),
      ));
    }
    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      children: tiles,
    );
  }

  Widget _photoTile(Widget img, bool cover, VoidCallback onRemove) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Stack(fit: StackFit.expand, children: [
        img,
        Positioned(
          top: 4,
          right: 4,
          child: Material(
            color: Colors.black54,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onRemove,
              child: Padding(
                padding: const EdgeInsets.all(5),
                child: Icon(Icons.close, color: Colors.white, size: 16, semanticLabel: tr('Remove photo')),
              ),
            ),
          ),
        ),
        if (cover)
          Positioned(
            left: 6,
            bottom: 6,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(color: AppColors.crimson, borderRadius: BorderRadius.circular(20)),
              child: Text(tr('Cover'), style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
            ),
          ),
      ]),
    );
  }

  void _photoSource(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (sheetCtx) => SafeArea(
        child: Wrap(children: [
          ListTile(
            leading: const Icon(Icons.photo_library_outlined),
            title: Text(tr('Choose from gallery')),
            onTap: () {
              Navigator.of(sheetCtx).pop();
              c.addPhotos();
            },
          ),
          ListTile(
            leading: const Icon(Icons.photo_camera_outlined),
            title: Text(tr('Take a photo')),
            onTap: () {
              Navigator.of(sheetCtx).pop();
              c.takePhoto();
            },
          ),
        ]),
      ),
    );
  }

  // ------------------------------------------------------------------ step 3
  Widget _step3(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final cover = c.keptPhotos.isNotEmpty
        ? CachedNetworkImage(imageUrl: '${c.keptPhotos.first['src']}', fit: BoxFit.cover)
        : (c.newPhotos.isNotEmpty ? Image.file(File(c.newPhotos.first.path), fit: BoxFit.cover) : null);
    final wanted = c.postType == 'Wanted';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(tr('How should people contact you?'), style: t.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
        SizedBox(height: 14.h),
        _label(tr('Phone'), optional: tr('optional')),
        _input(c.phoneCtrl, hint: '04xx xxx xxx', keyboard: TextInputType.phone, onChanged: (v) {
          if (c.whatsappSame) c.whatsappCtrl.text = v;
        }),
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          activeColor: AppColors.crimson,
          value: c.whatsappSame,
          title: Text(tr('Same number on WhatsApp')),
          onChanged: (v) => c.setWhatsappSame(v ?? false),
        ),
        if (!c.whatsappSame) ...[
          _label(tr('WhatsApp'), optional: tr('optional')),
          _input(c.whatsappCtrl, hint: '04xx xxx xxx', keyboard: TextInputType.phone),
          SizedBox(height: 14.h),
        ],
        _label(tr('Email'), optional: tr('optional')),
        _input(c.emailCtrl, keyboard: TextInputType.emailAddress),
        SizedBox(height: 8.h),
        Text(tr('Your phone number stays hidden until someone taps "Call". People can also message you on MyChautari.'),
            style: t.bodySmall?.copyWith(color: AppColors.black50)),
        SizedBox(height: 20.h),
        Text(tr('Preview'), style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: AppColors.indigo)),
        SizedBox(height: 10.h),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.black10),
          ),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                width: 88,
                height: 88,
                child: cover ?? Container(color: AppColors.cream, child: const Icon(Icons.image_outlined, color: AppColors.crimson)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(color: wanted ? AppColors.indigo : AppColors.crimson, borderRadius: BorderRadius.circular(20)),
                  child: Text(wanted ? tr('Wanted') : tr('Offer'),
                      style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
                ),
                const SizedBox(height: 4),
                Text(c.titleCtrl.text.trim().isNotEmpty ? c.titleCtrl.text.trim() : c.makeTitle(),
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                if (c.previewPrice().isNotEmpty)
                  Text(c.previewPrice(), style: const TextStyle(color: AppColors.crimson, fontWeight: FontWeight.w700)),
                Text([c.addressCtrl.text.trim(), c.place?.label ?? ''].where((s) => s.isNotEmpty).join(' · '),
                    style: t.bodySmall?.copyWith(color: AppColors.black50)),
              ]),
            ),
          ]),
        ),
        SizedBox(height: 16.h),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Get.isDarkMode ? AppColors.darkCardColorDeep : AppColors.cream,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            c.isGuest
                ? tr("Next you'll sign in or create a free account (30 seconds). Your ad is kept and published straight after.")
                : tr('Your ad goes live straight away. Ads that look like scams or offer pay below the minimum wage are checked by our team first.'),
            style: t.bodyMedium,
          ),
        ),
        SizedBox(height: 10.h),
        // Apple 1.2 / Google Play UGC: objectionable content is not tolerated.
        Text(
          tr('By publishing you agree to our Terms of Use. Objectionable, offensive or abusive content is not tolerated and will be removed, and the account may be banned.'),
          style: t.bodySmall?.copyWith(color: AppThemes.getGreyColor()),
        ),
      ],
    );
  }

  // ------------------------------------------------------------------ shared bits
  Widget _bottomBar(BuildContext context) {
    final last = c.step == 3;
    final mainText = last
        ? (c.isEditing ? tr('Save changes') : (c.isGuest ? tr('Sign in & publish') : tr('Publish ad')))
        : tr('Next');
    final showBack = c.step > 1 && !(c.isEditing && c.step == 2);
    return Container(
      padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 12.h),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 8, offset: Offset(0, -2))],
      ),
      child: Row(children: [
        if (showBack) ...[
          OutlinedButton(
            style: OutlinedButton.styleFrom(minimumSize: Size(90.w, 50), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            onPressed: () => c.back(),
            child: Text(tr('Back')),
          ),
          SizedBox(width: 12.w),
        ],
        Expanded(
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.crimson,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(50),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
            ),
            onPressed: c.isPublishing
                ? null
                : () {
                    FocusScope.of(context).unfocus();
                    if (last) {
                      c.publish();
                    } else {
                      c.goTo(c.step + 1);
                    }
                  },
            child: c.isPublishing
                ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                : Text(mainText),
          ),
        ),
      ]),
    );
  }

  Widget _label(String text, {String? optional}) {
    return Padding(
      padding: EdgeInsets.only(bottom: 6.h),
      child: Text.rich(TextSpan(children: [
        TextSpan(text: text, style: const TextStyle(fontWeight: FontWeight.w600)),
        if (optional != null) TextSpan(text: '  ($optional)', style: const TextStyle(color: AppColors.black50, fontSize: 12)),
      ])),
    );
  }

  InputDecoration _deco({String? hint}) => InputDecoration(
        hintText: hint,
        isDense: false,
        filled: true,
        fillColor: Theme.of(context).cardColor,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.black20)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.black20)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.indigo, width: 1.5)),
      );

  Widget _input(TextEditingController ctrl,
      {String? hint, int maxLines = 1, int? maxLength, TextInputType? keyboard, ValueChanged<String>? onChanged}) {
    return TextField(
      controller: ctrl,
      maxLines: maxLines,
      maxLength: maxLength,
      keyboardType: keyboard ?? (maxLines > 1 ? TextInputType.multiline : TextInputType.text),
      decoration: _deco(hint: hint).copyWith(counterText: maxLines > 1 ? null : ''),
      onChanged: onChanged,
    );
  }
}

class _Progress extends StatelessWidget {
  final int step;
  const _Progress({required this.step});

  @override
  Widget build(BuildContext context) {
    final names = [tr('What'), tr('Details'), tr('Contact')];
    return Semantics(
      label: '${tr('Step')} $step / 3',
      child: Padding(
        padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 4.h),
        child: Row(
          children: List.generate(3, (i) {
            final on = i + 1 <= step;
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: i < 2 ? 8.w : 0),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Container(height: 5, decoration: BoxDecoration(color: on ? AppColors.crimson : AppColors.black10, borderRadius: BorderRadius.circular(4))),
                  const SizedBox(height: 4),
                  Text('${i + 1}. ${names[i]}',
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: i + 1 == step ? FontWeight.w700 : FontWeight.w400,
                          color: i + 1 == step ? AppColors.indigo : AppColors.black50)),
                ]),
              ),
            );
          }),
        ),
      ),
    );
  }
}

/// Suburb search over the server's place list (no map or geocoder needed).
class _SuburbField extends StatefulWidget {
  final PostAdController c;
  const _SuburbField({required this.c});

  @override
  State<_SuburbField> createState() => _SuburbFieldState();
}

class _SuburbFieldState extends State<_SuburbField> {
  final focus = FocusNode();

  @override
  void dispose() {
    focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.c;
    return RawAutocomplete<AdPlace>(
      textEditingController: c.suburbCtrl,
      focusNode: focus,
      optionsBuilder: (v) => c.searchPlaces(v.text),
      displayStringForOption: (p) => p.label,
      onSelected: c.setPlace,
      fieldViewBuilder: (context, ctrl, focus, onSubmit) => TextField(
        controller: ctrl,
        focusNode: focus,
        textInputAction: TextInputAction.done,
        onChanged: (_) {
          if (c.place != null && ctrl.text != c.place!.label) {
            c.place = null;
            c.update();
          }
        },
        decoration: InputDecoration(
          hintText: tr('Start typing, e.g. Auburn'),
          prefixIcon: const Icon(Icons.location_on_outlined),
          suffixIcon: c.place != null ? const Icon(Icons.check_circle, color: AppColors.greenColor) : null,
          filled: true,
          fillColor: Theme.of(context).cardColor,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.black20)),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.black20)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.indigo, width: 1.5)),
        ),
      ),
      optionsViewBuilder: (context, onSelected, options) => Align(
        alignment: Alignment.topLeft,
        child: Material(
          elevation: 6,
          borderRadius: BorderRadius.circular(10),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: 260, maxWidth: MediaQuery.of(context).size.width - 32),
            child: ListView(
              padding: EdgeInsets.zero,
              shrinkWrap: true,
              children: options
                  .map((p) => ListTile(dense: true, title: Text(p.label), onTap: () => onSelected(p)))
                  .toList(),
            ),
          ),
        ),
      ),
    );
  }
}
