import 'package:intl/intl.dart';

/// Category-specific "key details" for MyChautari ads. Labels mirror the
/// website (User\MyListingController::classifiedFields) so both platforms
/// write the same `<ul><li><strong>Label:</strong> value</li></ul>` block.
enum FactType { money, date, datetime, select, text, number }

class ClassifiedField {
  final String key;
  final String label;
  final String? title; // form label when different from the fact label
  final FactType type;
  final List<String> options;
  final List<String> units;
  final String? suffix;
  final String? placeholder;

  const ClassifiedField(
      {required this.key,
      required this.label,
      required this.type,
      this.title,
      this.options = const [],
      this.units = const [],
      this.suffix,
      this.placeholder});

  String get formLabel => title ?? label;
}

const Map<String, List<ClassifiedField>> _fields = {
  'rooms': [
    ClassifiedField(
        key: 'rent',
        label: 'Rent',
        title: 'Rent per week',
        type: FactType.money,
        suffix: 'per week',
        placeholder: '250'),
    ClassifiedField(
        key: 'bond', label: 'Bond', type: FactType.money, placeholder: '500'),
    ClassifiedField(
        key: 'available_from', label: 'Available from', type: FactType.date),
    ClassifiedField(
        key: 'bills',
        label: 'Bills',
        title: 'Bills included?',
        type: FactType.select,
        options: ['Included', 'Not included', 'Partly included', 'Split evenly']),
    ClassifiedField(
        key: 'preferred_tenant',
        label: 'Preferred tenant',
        type: FactType.select,
        options: ['Anyone', 'Female only', 'Male only', 'Couple', 'Student']),
    ClassifiedField(
        key: 'max_occupants',
        label: 'Maximum occupants',
        type: FactType.number),
  ],
  'jobs': [
    ClassifiedField(
        key: 'pay',
        label: 'Pay',
        type: FactType.money,
        units: ['hour', 'week', 'year'],
        placeholder: '25'),
    ClassifiedField(
        key: 'employment_type',
        label: 'Employment type',
        type: FactType.select,
        options: ['Casual', 'Part time', 'Full time', 'Contract']),
    ClassifiedField(
        key: 'work_rights',
        label: 'Work rights',
        type: FactType.select,
        options: [
          'Any work rights',
          'Student visa accepted',
          'Citizen or permanent resident'
        ]),
    ClassifiedField(
        key: 'shifts',
        label: 'Shifts',
        type: FactType.text,
        placeholder: 'e.g. Morning, weekends'),
  ],
  'services': [
    ClassifiedField(
        key: 'price',
        label: 'Price',
        title: 'Price / rate',
        type: FactType.text,
        placeholder: 'e.g. \$50 per hour'),
    ClassifiedField(
        key: 'service_area',
        label: 'Service area',
        type: FactType.text,
        placeholder: 'e.g. All of Sydney'),
  ],
  'buysell': [
    ClassifiedField(
        key: 'price', label: 'Price', type: FactType.money, placeholder: '100'),
    ClassifiedField(
        key: 'condition',
        label: 'Condition',
        type: FactType.select,
        options: ['New', 'Like new', 'Good', 'Fair', 'For parts']),
    ClassifiedField(
        key: 'pickup',
        label: 'Pickup / delivery',
        type: FactType.select,
        options: ['Pickup only', 'Delivery available', 'Pickup or delivery']),
  ],
  'events': [
    ClassifiedField(key: 'starts', label: 'Starts', type: FactType.datetime),
    ClassifiedField(key: 'ends', label: 'Ends', type: FactType.datetime),
    ClassifiedField(key: 'venue', label: 'Venue', type: FactType.text),
    ClassifiedField(
        key: 'entry',
        label: 'Entry',
        type: FactType.text,
        placeholder: 'e.g. Free, or \$15'),
  ],
};

/// Fields for a category by its name (Rooms, Jobs, Services, Buy & Sell, Events).
List<ClassifiedField> fieldsForCategoryName(String? name) {
  final n = (name ?? '').toLowerCase();
  if (n.isEmpty) return const [];
  if (n.contains('room') || n.contains('rent') || n.contains('accom')) {
    return _fields['rooms']!;
  }
  if (n.contains('job') || n.contains('work')) return _fields['jobs']!;
  if (n.contains('service')) return _fields['services']!;
  if (n.contains('buy') || n.contains('sell')) return _fields['buysell']!;
  if (n.contains('event')) return _fields['events']!;
  return const [];
}

String escapeHtml(String s) => s
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;')
    .replaceAll("'", '&#39;');

/// Formats a raw form value like the website does.
String? formatFact(ClassifiedField f, String raw, {String? unit}) {
  raw = raw.trim();
  if (raw.isEmpty) return null;
  switch (f.type) {
    case FactType.money:
      final n = double.tryParse(raw.replaceAll(RegExp(r'[,\$\s]'), ''));
      if (n == null || n < 0) return raw; // e.g. "Negotiable"
      final text = n == n.roundToDouble()
          ? '\$${NumberFormat('#,##0').format(n)}'
          : '\$${NumberFormat('#,##0.00').format(n)}';
      if (f.units.isNotEmpty) {
        final u = f.units.contains(unit) ? unit! : f.units.first;
        return '$text per $u';
      }
      return f.suffix != null ? '$text ${f.suffix}' : text;
    case FactType.number:
      final i = int.tryParse(raw);
      return i?.toString() ?? raw;
    default:
      return raw.length > 120 ? raw.substring(0, 120) : raw;
  }
}

/// `<ul><li><strong>Post type:</strong> Offer</li>…</ul>` + escaped body.
String buildDescriptionWithFacts({
  required String postType,
  required List<MapEntry<String, String>> facts,
  required String body,
}) {
  final b = StringBuffer('<ul>\n');
  b.write('<li><strong>Post type:</strong> ${escapeHtml(postType)}</li>\n');
  for (final f in facts) {
    b.write(
        '<li><strong>${escapeHtml(f.key)}:</strong> ${escapeHtml(f.value)}</li>\n');
  }
  b.write('</ul>\n\n');
  final paragraphs = body
      .trim()
      .split(RegExp(r'\n\s*\n'))
      .map((p) => p.trim())
      .where((p) => p.isNotEmpty)
      .map((p) => '<p>${escapeHtml(p).replaceAll('\n', '<br>')}</p>');
  b.write(paragraphs.join('\n'));
  return b.toString();
}

/// Reverse of [buildDescriptionWithFacts] for the edit form: returns the
/// post type, the raw fact map (label -> value) and the plain body.
class SplitDescription {
  final String? postType;
  final Map<String, String> facts;
  final String body;
  SplitDescription(this.postType, this.facts, this.body);

  static String _decode(String s) => s
      .replaceAll('&quot;', '"')
      .replaceAll('&#39;', "'")
      .replaceAll('&#039;', "'")
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&amp;', '&');

  static SplitDescription parse(String? html) {
    final src = (html ?? '').trim();
    final m = RegExp(r'^\s*<ul[^>]*>(.*?)</ul>', caseSensitive: false, dotAll: true)
        .firstMatch(src);
    String rest = src;
    String? postType;
    final facts = <String, String>{};
    if (m != null) {
      final items = RegExp(r'<li[^>]*>(.*?)</li>', caseSensitive: false, dotAll: true)
          .allMatches(m.group(1)!);
      var ok = items.isNotEmpty;
      final tmp = <String, String>{};
      for (final it in items) {
        final lm = RegExp(r'^\s*<(strong|b)[^>]*>(.*?)</\1>(.*)$',
                caseSensitive: false, dotAll: true)
            .firstMatch(it.group(1)!);
        if (lm == null) {
          ok = false;
          break;
        }
        final label = _decode(lm.group(2)!.replaceAll(RegExp(r'<[^>]+>'), ''))
            .trim()
            .replaceAll(RegExp(r':$'), '')
            .trim();
        final value =
            _decode(lm.group(3)!.replaceAll(RegExp(r'<[^>]+>'), '')).trim();
        if (label.isEmpty) continue;
        tmp[label] = value;
      }
      if (ok) {
        rest = src.substring(m.end);
        tmp.forEach((k, v) {
          if (k.toLowerCase() == 'post type' || k.toLowerCase() == 'type') {
            postType = v;
          } else {
            facts[k] = v;
          }
        });
      }
    }
    final body = _decode(rest
            .replaceAll(RegExp(r'<\s*br\s*/?>', caseSensitive: false), '\n')
            .replaceAll(RegExp(r'</\s*p\s*>', caseSensitive: false), '\n\n')
            .replaceAll(RegExp(r'<[^>]+>'), ''))
        .replaceAll(RegExp(r'\n{3,}'), '\n\n')
        .trim();
    if (m == null) {
      // Plain-text description (tags already stripped by the server):
      // leading "Label: value" lines are the facts block.
      final lines = body.split('\n');
      final re = RegExp(r'^\s*([^:\n]{1,40}?)\s*:\s*(.+?)\s*$');
      var i = 0;
      while (i < lines.length && lines[i].trim().isNotEmpty) {
        final lm = re.firstMatch(lines[i]);
        if (lm == null || lm.group(1)!.contains('http')) break;
        final k = lm.group(1)!.trim();
        if (k.toLowerCase() == 'post type' || k.toLowerCase() == 'type') {
          postType = lm.group(2)!.trim();
        } else {
          facts[k] = lm.group(2)!.trim();
        }
        i++;
      }
      if (i > 0) {
        return SplitDescription(
            postType, facts, lines.sublist(i).join('\n').trim());
      }
    }
    return SplitDescription(postType, facts, body);
  }
}
