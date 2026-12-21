import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:daily_you/config_provider.dart';
import 'package:daily_you/utils/app_distribution.dart';
import 'package:daily_you/utils/network_gate.dart';
import 'package:daily_you/utils/wall_clock.dart';

bool newerRelease(String tag, String installed) {
  final pattern = RegExp(r'^v?(\d{1,8})\.(\d{1,8})\.(\d{1,8})$');
  final remote = pattern.firstMatch(tag);
  final local = pattern.firstMatch(installed);
  if (remote == null || local == null) return false;
  for (var i = 1; i <= 3; i++) {
    final delta = int.parse(remote[i]!) - int.parse(local[i]!);
    if (delta != 0) return delta > 0;
  }
  return false;
}

Future<String?> checkRelease(String installed) async {
  final config = ConfigProvider.instance;
  bool allowed() =>
      !isPlayStoreBuild &&
      NetworkGate.isNetworkAllowed &&
      config.get(Settings.checkUpdates);
  if (!allowed()) return null;
  final now = WallClock.now().millisecondsSinceEpoch;
  final elapsed = now - config.get(Settings.lastUpdateCheck);
  if (elapsed >= 0 && elapsed < Duration.millisecondsPerDay) return null;
  await config.set(Settings.lastUpdateCheck, now);
  if (!allowed()) return null;
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 5);
  try {
    final request = await client.getUrl(Uri.https(
        'api.github.com', '/repos/TraxDinosaur/DailyYou/releases/latest'));
    request.followRedirects = false;
    if (!allowed()) return null;
    final response = await request.close().timeout(const Duration(seconds: 5));
    if (response.statusCode != 200) return null;
    final bytes = await response.take(256).fold<List<int>>([], (data, chunk) {
      if (data.length + chunk.length > 262144) throw const FormatException();
      return data..addAll(chunk);
    }).timeout(const Duration(seconds: 5));
    final data = jsonDecode(utf8.decode(bytes));
    if (data is! Map || data['draft'] != false || data['prerelease'] != false) {
      return null;
    }
    final tag = data['tag_name'];
    return tag is String && allowed() && newerRelease(tag, installed)
        ? tag
        : null;
  } on IOException {
    return null;
  } on FormatException {
    return null;
  } on TimeoutException {
    return null;
  } finally {
    client.close(force: true);
  }
}
