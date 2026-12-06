import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:listplace/controllers/business_directory_controller.dart';

http.Response okPage(List<String> names, {int current = 1, int last = 1}) =>
    http.Response(
        jsonEncode({
          'status': 'success',
          'data': {
            'current_page': current,
            'last_page': last,
            'data': [
              for (var i = 0; i < names.length; i++)
                {'id': i + 1, 'slug': names[i], 'name': names[i]}
            ],
          },
        }),
        200);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('drops a response from an older filter', () async {
    final pending = <Completer<http.Response>>[];
    final c = BusinessDirectoryController(
        fetcher: ({required int page, String search = '', int? typeId}) {
      final done = Completer<http.Response>();
      pending.add(done);
      return done.future;
    });

    final first = c.refreshList(); // "All"
    c.selectType(3); // chip change while the first request is in flight
    expect(pending.length, 2);

    pending[1].complete(okPage(['newer']));
    pending[0].complete(okPage(['older']));
    await first;
    await Future<void>.delayed(Duration.zero);

    expect(c.items.map((e) => e.slug).toList(), ['newer']);
    expect(c.isLoading, isFalse);
    expect(c.hasError, isFalse);
  });

  test('non-200 sets the error flag and Retry clears it', () async {
    var fail = true;
    final c = BusinessDirectoryController(
        fetcher: ({required int page, String search = '', int? typeId}) async =>
            fail ? http.Response('oops', 500) : okPage(['shop']));

    await c.refreshList();
    expect(c.hasError, isTrue);
    expect(c.items, isEmpty);
    expect(c.isLoading, isFalse);

    fail = false;
    await c.refreshList();
    expect(c.hasError, isFalse);
    expect(c.items.map((e) => e.slug).toList(), ['shop']);
  });

  test('a thrown fetch or bad JSON is an error, not "no businesses"', () async {
    var mode = 0;
    final c = BusinessDirectoryController(
        fetcher: ({required int page, String search = '', int? typeId}) async {
      if (mode == 0) throw Exception('offline');
      return http.Response('<html>', 200);
    });
    await c.refreshList();
    expect(c.hasError, isTrue);
    mode = 1;
    await c.refreshList();
    expect(c.hasError, isTrue);
    expect(c.isLoading, isFalse);
  });
}
