/// Normalizes a name for matching (slice 3 spec §4.8): letters that Amharic
/// writers use interchangeably for one sound are folded together, Latin text
/// loses case and accents, and punctuation becomes single spaces.
///
/// The API has the same function (`name-search.ts`). Both are tested against
/// `packages/name-search/cases.json`, so they can't drift apart.
library;

/// Ethiopic rows (8 code points each, one per vowel form) that fold into another row.
const _rowFolds = {
  0x1210: 0x1200, // ሐ → ሀ
  0x1280: 0x1200, // ኀ → ሀ
  0x1220: 0x1230, // ሠ → ሰ
  0x12d0: 0x12a0, // ዐ → አ
  0x1340: 0x1338, // ፀ → ጸ
};

/// Rows whose first and fourth forms are the same sound (ሀ/ሃ, አ/ኣ).
const _firstIsFourth = {0x1200, 0x12a0};

int _foldEthiopic(int code) {
  if (code < 0x1200 || code > 0x137f) return code;
  var row = code & ~7;
  var form = code & 7;
  row = _rowFolds[row] ?? row;
  if (_firstIsFourth.contains(row) && form == 3) form = 0;
  return row + form;
}

/// Latin letters with an accent, and their plain letter. Dart has no
/// Unicode decomposition built in; these cover what names in this market use.
const _latinPlain = {
  'à': 'a', 'á': 'a', 'â': 'a', 'ã': 'a', 'ä': 'a', 'å': 'a', 'ç': 'c', 'è': 'e', 'é': 'e', 'ê': 'e', 'ë': 'e',
  'ì': 'i', 'í': 'i', 'î': 'i', 'ï': 'i', 'ñ': 'n', 'ò': 'o', 'ó': 'o', 'ô': 'o', 'õ': 'o', 'ö': 'o', 'ù': 'u',
  'ú': 'u', 'û': 'u', 'ü': 'u', 'ý': 'y', 'ÿ': 'y',
};

final _separators = RegExp(r'[^\p{L}\p{N}]+', unicode: true);
final _combiningMarks = RegExp(r'[̀-ͯ]');

String normalizeName(String name) {
  final lower = name.toLowerCase().replaceAll(_combiningMarks, '');
  final folded = StringBuffer();
  for (final rune in lower.runes) {
    final plain = _latinPlain[String.fromCharCode(rune)];
    if (plain != null) {
      folded.write(plain);
    } else {
      folded.writeCharCode(_foldEthiopic(rune));
    }
  }
  return folded.toString().replaceAll(_separators, ' ').trim();
}
