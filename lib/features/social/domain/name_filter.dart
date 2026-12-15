/// Keeps slurs and obscenities out of the few things people type that
/// others see: nicknames, guest names and room names. Not perfect, but it
/// catches the usual words and their l33t / spaced-out spellings; the rest
/// is what block and report are for.
abstract final class NameFilter {
  /// Whether [text] may be shown to other people.
  static bool allowed(String text) {
    final flat = _flatten(text);
    if (flat.isEmpty) return true;
    for (final w in _words) {
      if (flat.contains(w)) return false;
    }
    return true;
  }

  /// Lower case, look-alike digits and symbols to letters, Turkish letters
  /// to plain ones, everything else dropped (so "s.i.k" reads "sik").
  static String _flatten(String s) {
    const map = {
      '0': 'o', '1': 'i', '3': 'e', '4': 'a', '5': 's', '7': 't', '8': 'b', '9': 'g',
      '@': 'a', r'$': 's', '!': 'i', '|': 'i',
      'ı': 'i', 'İ': 'i', 'ş': 's', 'ğ': 'g', 'ü': 'u', 'ö': 'o', 'ç': 'c',
      'â': 'a', 'î': 'i', 'û': 'u',
    };
    final b = StringBuffer();
    for (final ch in s.toLowerCase().split('')) {
      final c = map[ch] ?? ch;
      if (RegExp(r'[a-z]').hasMatch(c)) b.write(c);
    }
    // "fuuuck" -> "fuck"
    return b.toString().replaceAllMapped(RegExp(r'(.)\1+'), (m) => m[1]!);
  }

  // Stems, already flattened (no repeated letters). Kept to words that are
  // offensive on their own, so ordinary names are not caught.
  static const _words = [
    // Turkish
    // (Short stems that hide inside ordinary words, such as "pic" in "epic"
    // or "puta" in "computation", are left out on purpose.)
    'amcik', 'amcuk', 'aminako', 'aminakoy', 'ananisik', 'ananizi', 'anasini',
    'orospu', 'orosbu', 'oruspu', 'pezevenk', 'sikerim', 'sikis', 'sikik',
    'siktir', 'sokarim', 'yarak', 'yarag', 'gavat', 'kahpe', 'kaltak', 'ibne',
    'gotveren', 'gotune', 'serefsiz', 'dalyarak', 'surtuk', 'fahise',
    // English
    'fuck', 'shit', 'bitch', 'cunt', 'pusy', 'whore', 'slut',
    'bastard', 'ashole', 'nigers', 'niga', 'fagot', 'retard', 'rapist',
    'porn', 'nazi', 'hitler',
    // German, Spanish, French, Italian, Portuguese, Polish, Russian
    'fotze', 'hurensohn', 'schlampe', 'pendejo', 'cabron', 'gilipolas',
    'merde', 'salope', 'encule', 'conard', 'stronzo', 'vafancul', 'caralho', 'buceta',
    'kurwa', 'blyat', 'pizda',
  ];
}
