import 'package:daily_you/utils/release_check.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('only newer stable hybrid release tags qualify', () {
    expect(newerRelease('v1.10.0', '1.2.0'), isTrue);
    for (final tag in ['v1.2.0', 'v1.1.99', 'v2.0.0-rc', 'v1.2.3/other', '']) {
      expect(newerRelease(tag, '1.2.0'), isFalse);
    }
  });
}
