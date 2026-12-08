import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:abscondix/features/sync/sync_client.dart';

void main() {
  test('getKeys(kind=recovery) 走 queryParameters，不得编码成 %3F（2026-10-21 实锚）', () async {
    late Uri seen;
    final httpClient = MockClient((req) async {
      seen = req.url;
      return http.Response(
          jsonEncode({'kind': 'recovery', 'wrapped_dek': '{"a":1}'}), 200);
    });
    final client = SyncHttpClient(httpClient);
    final got = await client.getKeys(Uri.parse('https://example.com'), 'tok',
        kind: 'recovery');
    expect(got?['kind'], 'recovery');
    expect(seen.path, '/e2ee/keys');
    expect(seen.queryParameters['kind'], 'recovery');
    expect(seen.toString(), isNot(contains('%3F')));
    client.close();
  });
}
