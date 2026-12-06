import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../../config/app_colors.dart';
import '../../../../config/dimensions.dart';
import '../../../../controllers/manage_listing_controller.dart';
import '../../../../themes/themes.dart';
import '../../../widgets/listing_ui.dart';
import '../../../widgets/spacing.dart';
import 'classified_fields.dart';

/// Offer / Wanted toggle for the add-listing form.
class PostTypeSelector extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;
  const PostTypeSelector(
      {super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    Widget option(String v, String label, String hint) {
      final sel = value == v;
      final color = v == 'Wanted' ? AppColors.brass : AppColors.crimson;
      return Expanded(
        child: Semantics(
          button: true,
          selected: sel,
          child: InkWell(
            borderRadius: Dimensions.kBorderRadius,
            onTap: () => onChanged(v),
            child: Container(
              constraints: const BoxConstraints(minHeight: 56),
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
              decoration: BoxDecoration(
                color: sel
                    ? color.withValues(alpha: .12)
                    : AppThemes.getDarkBgColor(),
                borderRadius: Dimensions.kBorderRadius,
                border: Border.all(
                    color: sel ? color : AppColors.black20,
                    width: sel ? 1.6 : 1),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(label,
                      style:
                          t.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                  Text(hint,
                      style: t.bodySmall?.copyWith(
                          fontSize: 12.sp, color: AppThemes.getGreyColor())),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(tr('Post type', 'Post type'), style: t.bodyMedium),
        VSpace(8.h),
        Row(children: [
          option('Offer', tr('Offer', 'Offer'),
              tr('I have something', 'I have something')),
          HSpace(10.w),
          option('Wanted', tr('Wanted', 'Wanted'),
              tr('I am looking for something', 'I am looking for something')),
        ]),
      ],
    );
  }
}

/// Category-specific key details (Rooms, Jobs, Buy & Sell, Services, Events).
class ClassifiedFactFields extends StatelessWidget {
  final ManageListingController ctrl;
  const ClassifiedFactFields({super.key, required this.ctrl});

  @override
  Widget build(BuildContext context) {
    final fields = ctrl.classifiedFields;
    if (fields.isEmpty) return const SizedBox.shrink();
    final t = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        VSpace(20.h),
        Text(tr('Key details', 'Key details'),
            style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
        VSpace(4.h),
        Text(
            tr('Optional, but ads with details get more replies.',
                'Optional, but ads with details get more replies.'),
            style: t.bodySmall
                ?.copyWith(fontSize: 12.sp, color: AppThemes.getGreyColor())),
        ...fields.map((f) => Padding(
              padding: EdgeInsets.only(top: 12.h),
              child: _field(context, f),
            )),
      ],
    );
  }

  InputDecoration _deco(String label, {String? hint, String? prefix}) =>
      InputDecoration(
        labelText: label,
        hintText: hint,
        prefixText: prefix,
        filled: true,
        fillColor: AppThemes.getDarkBgColor(),
        isDense: true,
        contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 14.h),
        border: OutlineInputBorder(
            borderRadius: Dimensions.kBorderRadius,
            borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
            borderRadius: Dimensions.kBorderRadius,
            borderSide: const BorderSide(color: AppColors.crimson)),
      );

  Widget _field(BuildContext context, ClassifiedField f) {
    final c = ctrl.factCtrl(f.key);
    final label = tr(f.formLabel, f.formLabel);
    switch (f.type) {
      case FactType.select:
        final opts = [...f.options];
        if (c.text.isNotEmpty && !opts.contains(c.text)) opts.add(c.text);
        return DropdownButtonFormField<String>(
          // ignore: deprecated_member_use
          value: c.text.isEmpty ? null : c.text,
          isExpanded: true,
          decoration: _deco(label),
          dropdownColor: AppThemes.getDarkCardColor(),
          items: opts
              .map((o) =>
                  DropdownMenuItem(value: o, child: Text(tr(o, o))))
              .toList(),
          onChanged: (v) {
            c.text = v ?? '';
            ctrl.update();
          },
        );
      case FactType.money:
        final field = TextField(
          controller: c,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: _deco(label, hint: f.placeholder, prefix: '\$ '),
        );
        if (f.units.isEmpty) return field;
        final unit = ctrl.factUnits[f.key] ?? f.units.first;
        return Row(children: [
          Expanded(flex: 3, child: field),
          HSpace(8.w),
          Expanded(
            flex: 2,
            child: DropdownButtonFormField<String>(
              // ignore: deprecated_member_use
              value: unit,
              isExpanded: true,
              decoration: _deco(tr('Pay unit', 'Per')),
              dropdownColor: AppThemes.getDarkCardColor(),
              items: f.units
                  .map((u) => DropdownMenuItem(value: u, child: Text(tr(u, u))))
                  .toList(),
              onChanged: (v) {
                ctrl.factUnits[f.key] = v ?? f.units.first;
                ctrl.update();
              },
            ),
          ),
        ]);
      case FactType.number:
        return TextField(
          controller: c,
          keyboardType: TextInputType.number,
          decoration: _deco(label, hint: f.placeholder),
        );
      case FactType.date:
      case FactType.datetime:
        return TextField(
          controller: c,
          readOnly: true,
          decoration: _deco(label,
                  hint: f.type == FactType.date ? 'Pick a date' : 'Pick date & time')
              .copyWith(suffixIcon: const Icon(Icons.event_outlined)),
          onTap: () => _pickDate(context, f, c),
        );
      case FactType.text:
        return TextField(
          controller: c,
          maxLength: 120,
          decoration:
              _deco(label, hint: f.placeholder).copyWith(counterText: ''),
        );
    }
  }

  Future<void> _pickDate(
      BuildContext context, ClassifiedField f, TextEditingController c) async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 3),
    );
    if (d == null) return;
    if (f.type == FactType.date) {
      c.text = DateFormat('d MMMM y').format(d);
    } else {
      if (!context.mounted) return;
      final tm = await showTimePicker(
          context: context, initialTime: const TimeOfDay(hour: 18, minute: 0));
      final dt = DateTime(d.year, d.month, d.day, tm?.hour ?? 0, tm?.minute ?? 0);
      c.text = DateFormat('d MMMM y, h:mm a').format(dt);
    }
    ctrl.update();
    Get.focusScope?.unfocus();
  }
}
