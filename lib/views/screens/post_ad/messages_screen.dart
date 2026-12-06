import 'dart:convert';

import 'package:flutter/material.dart';

import '../../../config/app_colors.dart';
import '../../../data/repositories/ad_repo.dart';
import '../../widgets/listing_ui.dart';

/// MyChautari: messages people sent from the "Message" button on your ads.
/// Reply by email, WhatsApp or phone (we also email each new message).
class AdMessagesScreen extends StatefulWidget {
  const AdMessagesScreen({super.key});

  @override
  State<AdMessagesScreen> createState() => _AdMessagesScreenState();
}

class _AdMessagesScreenState extends State<AdMessagesScreen> {
  bool loading = true;
  List<Map<String, dynamic>> items = [];

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    setState(() => loading = true);
    try {
      final res = await AdRepo.messages();
      final j = jsonDecode(res.body);
      if (j is Map && j['status'] == 'success') {
        items = ((j['data']['items'] as List?) ?? []).map((e) => Map<String, dynamic>.from(e)).toList();
      }
    } catch (_) {}
    if (mounted) setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tr('Messages'))),
      body: RefreshIndicator(
        color: AppColors.crimson,
        onRefresh: load,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (loading)
              const Padding(padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator(color: AppColors.crimson)))
            else if (items.isEmpty)
              Container(
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.black10),
                ),
                child: Column(children: [
                  const Icon(Icons.mark_email_unread_outlined, size: 44, color: AppColors.crimson),
                  const SizedBox(height: 8),
                  Text(tr('No messages yet'), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                  const SizedBox(height: 4),
                  Text(tr('When someone taps "Message" on one of your ads, it shows up here and we email you.'),
                      textAlign: TextAlign.center, style: const TextStyle(color: AppColors.black50)),
                ]),
              )
            else
              ...items.map(_card),
          ],
        ),
      ),
    );
  }

  Widget _card(Map<String, dynamic> m) {
    final email = m['from_email'] as String?;
    final phone = m['from_phone'] as String?;
    final subject = Uri.encodeComponent('Re: ${m['listing_title'] ?? 'your ad'}');
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.black10),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text('${m['from_name']}', style: const TextStyle(fontWeight: FontWeight.w700))),
          Text('${m['sent_ago'] ?? ''}', style: const TextStyle(fontSize: 12, color: AppColors.black50)),
        ]),
        if (m['listing_title'] != null)
          InkWell(
            onTap: m['listing_slug'] != null ? () => openListingDetails(m['listing_slug']) : null,
            child: Padding(
              padding: const EdgeInsets.only(top: 2, bottom: 8),
              child: Text('${tr('About')} ${m['listing_title']}', style: const TextStyle(fontSize: 12, color: AppColors.indigo)),
            ),
          ),
        Text('${m['message']}'),
        const SizedBox(height: 10),
        Wrap(spacing: 8, runSpacing: 6, children: [
          if (email != null)
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.crimson, foregroundColor: Colors.white, visualDensity: VisualDensity.compact),
              onPressed: () => launchExternal('mailto:$email?subject=$subject'),
              icon: const Icon(Icons.reply, size: 16),
              label: Text(tr('Reply by email')),
            ),
          if (phone != null) ...[
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(visualDensity: VisualDensity.compact),
              onPressed: () => launchExternal('https://wa.me/${phone.replaceAll('+', '')}'),
              icon: const Icon(Icons.chat_outlined, size: 16),
              label: Text(tr('WhatsApp')),
            ),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(visualDensity: VisualDensity.compact),
              onPressed: () => launchExternal('tel:$phone'),
              icon: const Icon(Icons.call_outlined, size: 16),
              label: Text(tr('Call')),
            ),
          ],
        ]),
      ]),
    );
  }
}
