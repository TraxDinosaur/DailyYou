// Copyright (C) 2026 Demizo and contributors
// SPDX-License-Identifier: GPL-3.0-only
// Additional terms under GPLv3 section 7 apply; see ADDITIONAL_TERMS.md.

import 'package:daily_you/utils/text_folding.dart';

class FoldedTextIndex {
  const FoldedTextIndex._(this._foldedByText, this._texts, this.postings);

  static const FoldedTextIndex empty = FoldedTextIndex._({}, [], {});

  final Map<String, String> _foldedByText;

  final List<String> _texts;
  final Map<int, List<int>> postings;

  FoldedTextIndex patched(Iterable<String> texts) {
    final ordered = texts.toList();
    if (ordered.length == _texts.length &&
        ordered.asMap().entries.every((e) => _texts[e.key] == e.value)) {
      return this;
    }
    final folded = {
      for (final text in ordered) text: _foldedByText[text] ?? foldText(text)
    };
    final positions = <int, List<int>>{};
    for (var i = 0; i < ordered.length; i++) {
      for (final unit in folded[ordered[i]]!.codeUnits.toSet()) {
        (positions[unit] ??= []).add(i);
      }
    }
    return FoldedTextIndex._(folded, ordered, positions);
  }

  List<String> foldedTexts(Iterable<String> texts) => [
        for (final text in texts) _foldedByText[text]!,
      ];
}
