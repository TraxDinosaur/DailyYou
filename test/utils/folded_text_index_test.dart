// Copyright (C) 2026 Demizo and contributors
// SPDX-License-Identifier: GPL-3.0-only
// Additional terms under GPLv3 section 7 apply; see ADDITIONAL_TERMS.md.

import 'package:daily_you/utils/folded_text_index.dart';
import 'package:daily_you/utils/search_matcher.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FoldedTextIndex', () {
    test('posting lists preserve fuzzy tiers, duplicates and reordered rows',
        () {
      var index = FoldedTextIndex.empty;
      const rows = ['Café', 'Café', 'writing', 'writign', 'aaaaa', '東京', 'xyz'];
      for (final texts in [rows, rows.reversed.toList(), rows.sublist(2)]) {
        index = index.patched(texts);
        final folded = index.foldedTexts(texts);
        for (final q in [
          'cafe',
          'writing',
          'aaaaa',
          '東京',
          'writign',
          'zzzzz',
          'xyz',
          ''
        ]) {
          final expected = tierByMatch(folded, q);
          final actual = tierByMatch(folded, q, postings: index.postings);
          expect(actual.exact, expected.exact);
          expect(actual.partial, expected.partial);
        }
      }
    });
    test('returns folded texts in the order requested', () {
      final index = FoldedTextIndex.empty.patched(['Café', 'Zürich']);
      expect(index.foldedTexts(['Zürich', 'Café']), ['zurich', 'cafe']);
    });

    test('keeps folded texts of unchanged entries and adds new ones', () {
      final first = FoldedTextIndex.empty.patched(['Café']);
      final second = first.patched(['Café', 'Zürich']);
      expect(second.foldedTexts(['Café', 'Zürich']), ['cafe', 'zurich']);
    });
  });
}
