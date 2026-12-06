import 'dart:convert';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../config/app_colors.dart';
import '../../../data/repositories/ad_repo.dart';
import '../../../routes/routes_name.dart';
import '../../../utils/mc_toast.dart';
import '../../widgets/listing_ui.dart';

/// MyChautari: "My ads" — one card per ad: status, views, messages,
/// Edit / Mark as let-filled-sold / Delete.
class MyAdsScreen extends StatefulWidget {
  const MyAdsScreen({super.key});

  @override
  State<MyAdsScreen> createState() => _MyAdsScreenState();
}

class _MyAdsScreenState extends State<MyAdsScreen> {
  String? type; // null = all
  bool loading = true;
  Map<String, dynamic> counts = {};
  List<Map<String, dynamic>> items = [];
  final busy = <int>{};

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    setState(() => loading = true);
    try {
      final res = await AdRepo.myAds(type: type);
      final j = jsonDecode(res.body);
      if (j is Map && j['status'] == 'success') {
        counts = Map<String, dynamic>.from(j['data']['counts'] ?? {});
        items = ((j['data']['items'] as List?) ?? []).map((e) => Map<String, dynamic>.from(e)).toList();
      }
    } catch (_) {}
    if (mounted) setState(() => loading = false);
  }

  Future<void> _toggle(Map<String, dynamic> ad) async {
    final id = ad['id'] as int;
    setState(() => busy.add(id));
    try {
      final res = ad['status'] == 'closed' ? await AdRepo.reopen(id) : await AdRepo.close(id);
      final j = jsonDecode(res.body);
      mcToast('${j['message'] ?? ''}');
    } catch (_) {}
    busy.remove(id);
    await load();
  }

  Future<void> _delete(Map<String, dynamic> ad) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dCtx) => AlertDialog(
      title: Text(tr('Delete this ad?')),
      content: Text(tr('It will be removed for good. If it\'s just been let, filled or sold, use "Mark as…" instead.')),
      actions: [
        TextButton(onPressed: () => Navigator.of(dCtx).pop(false), child: Text(tr('Cancel'))),
        TextButton(
          onPressed: () => Navigator.of(dCtx).pop(true),
          child: Text(tr('Delete'), style: const TextStyle(color: AppColors.crimson)),
        ),
      ],
    ));
    if (ok != true || !mounted) return;
    try {
      final res = await AdRepo.delete(ad['id'] as int);
      final j = jsonDecode(res.body);
      mcToast('${j['message'] ?? (j['data'] is String ? j['data'] : tr('Deleted'))}');
    } catch (_) {}
    await load();
  }

  String _takenLabel(int cat) =>
      {21: tr('Mark as let'), 22: tr('Mark as filled'), 24: tr('Mark as sold')}[cat] ?? tr('Mark as done');

  @override
  Widget build(BuildContext context) {
    final tabs = <List<String?>>[
      [null, tr('All'), '${counts['all'] ?? ''}'],
      ['live', tr('Live'), '${counts['live'] ?? ''}'],
      if ((counts['review'] ?? 0) > 0 || type == 'review') ['review', tr('Under review'), '${counts['review'] ?? ''}'],
      ['closed', tr('Taken'), '${counts['closed'] ?? ''}'],
      if ((counts['rejected'] ?? 0) > 0 || type == 'rejected') ['rejected', tr('Rejected'), '${counts['rejected'] ?? ''}'],
    ];
    return Scaffold(
      appBar: AppBar(title: Text(tr('My ads'))),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.crimson,
        foregroundColor: Colors.white,
        onPressed: () async {
          await Get.toNamed(RoutesName.postAdScreen);
          load();
        },
        icon: const Icon(Icons.add),
        label: Text(tr('Post an ad')),
      ),
      body: RefreshIndicator(
        color: AppColors.crimson,
        onRefresh: load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: tabs.map((tb) {
                  final on = tb[0] == type;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      selected: on,
                      showCheckmark: false,
                      selectedColor: AppColors.indigo,
                      labelStyle: TextStyle(color: on ? Colors.white : null, fontWeight: FontWeight.w600),
                      label: Text('${tb[1]} ${tb[2]}'),
                      onSelected: (_) {
                        type = tb[0];
                        load();
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 12),
            if (loading)
              const Padding(padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator(color: AppColors.crimson)))
            else if (items.isEmpty)
              _empty()
            else
              ...items.map(_card),
          ],
        ),
      ),
    );
  }

  Widget _empty() {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.black10),
      ),
      child: Column(children: [
        const Icon(Icons.campaign_outlined, size: 44, color: AppColors.crimson),
        const SizedBox(height: 8),
        Text(type == null ? tr("You haven't posted an ad yet") : tr('Nothing here'),
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
        const SizedBox(height: 4),
        Text(tr('Rooms, jobs, services, things to sell, events — posting is free.'),
            textAlign: TextAlign.center, style: const TextStyle(color: AppColors.black50)),
      ]),
    );
  }

  Widget _pill(String status) {
    final m = {
      'live': [tr('Live'), const Color(0xffE6F4EA), const Color(0xff1E7B34)],
      'review': [tr('Under review'), const Color(0xffFFF4D6), const Color(0xff8A5A00)],
      'closed': [tr('Taken'), const Color(0xffECEFF3), const Color(0xff475467)],
      'rejected': [tr('Rejected'), const Color(0xffFDECEE), const Color(0xff8A1426)],
      'off': [tr('Turned off by admin'), const Color(0xffFDECEE), const Color(0xff8A1426)],
    }[status]!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(color: m[1] as Color, borderRadius: BorderRadius.circular(20)),
      child: Text(m[0] as String, style: TextStyle(color: m[2] as Color, fontSize: 11, fontWeight: FontWeight.w700)),
    );
  }

  Widget _card(Map<String, dynamic> ad) {
    final id = ad['id'] as int;
    final status = '${ad['status']}';
    final thumb = ad['thumbnail'] as String?;
    final isBusy = busy.contains(id);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
            width: 84,
            height: 84,
            child: thumb != null
                ? CachedNetworkImage(imageUrl: thumb, fit: BoxFit.cover)
                : Container(color: AppColors.cream, child: const Icon(Icons.image_outlined, color: AppColors.crimson)),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              _pill(status),
              const SizedBox(width: 6),
              Flexible(child: Text(tr('${ad['category'] ?? ''}'), style: const TextStyle(fontSize: 12, color: AppColors.black50))),
            ]),
            const SizedBox(height: 4),
            InkWell(
              onTap: status == 'live' ? () => openListingDetails(ad['slug']) : null,
              child: Text('${ad['title']}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
            ),
            Text('${ad['address'] ?? ''} · ${ad['posted_ago'] ?? ''}', style: const TextStyle(fontSize: 12, color: AppColors.black50)),
            if (ad['reason'] != null && '${ad['reason']}'.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text('${tr('Reason:')} ${ad['reason']}', style: const TextStyle(fontSize: 12, color: Color(0xff8A1426))),
              ),
            const SizedBox(height: 6),
            Row(children: [
              const Icon(Icons.visibility_outlined, size: 15, color: AppColors.black50),
              Text(' ${ad['views']} ${tr('views')}   ', style: const TextStyle(fontSize: 12, color: AppColors.black50)),
              const Icon(Icons.mail_outline, size: 15, color: AppColors.black50),
              Text(' ${ad['messages']} ${tr('messages')}', style: const TextStyle(fontSize: 12, color: AppColors.black50)),
            ]),
            const SizedBox(height: 6),
            Wrap(spacing: 6, runSpacing: 4, children: [
              if (status != 'rejected')
                _action(Icons.edit_outlined, tr('Edit'), () async {
                  await Get.toNamed(RoutesName.postAdScreen, arguments: {'editId': id});
                  load();
                }),
              if (status != 'rejected')
                _action(
                  status == 'closed' ? Icons.undo : Icons.check_circle_outline,
                  status == 'closed' ? tr('Show again') : _takenLabel(ad['category_id'] as int? ?? 0),
                  isBusy ? null : () => _toggle(ad),
                ),
              _action(Icons.delete_outline, tr('Delete'), () => _delete(ad)),
            ]),
          ]),
        ),
      ]),
    );
  }

  Widget _action(IconData icon, String text, VoidCallback? onTap) {
    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        visualDensity: VisualDensity.compact,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        minimumSize: const Size(0, 36),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        side: const BorderSide(color: AppColors.black20),
      ),
      onPressed: onTap,
      icon: Icon(icon, size: 16),
      label: Text(text, style: const TextStyle(fontSize: 13)),
    );
  }
}
