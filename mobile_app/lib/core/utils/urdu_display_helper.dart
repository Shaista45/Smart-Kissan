class UrduDisplayHelper {
  static const Map<String, String> _cityMap = {
    'lahore': 'لاہور، پاکستان',
    'faisalabad': 'فیصل آباد، پاکستان',
    'multan': 'ملتان، پاکستان',
    'islamabad': 'اسلام آباد، پاکستان',
    'rawalpindi': 'راولپنڈی، پاکستان',
    'gujranwala': 'گوجرانوالہ، پاکستان',
    'sargodha': 'سرگودھا، پاکستان',
    'karachi': 'کراچی، پاکستان',
    'peshawar': 'پشاور، پاکستان',
    'quetta': 'کوئٹہ، پاکستان',
    'sialkot': 'سیالکوٹ، پاکستان',
    'bahawalpur': 'بہاولپور، پاکستان',
    'sahiwal': 'ساہیوال، پاکستان',
    'hyderabad': 'حیدرآباد، پاکستان',
  };

  static const Map<String, String> _commonNames = {
    'shaista': 'شائستہ',
    'noureen': 'نورین',
    'noreen': 'نورین',
    'muhammad': 'محمد',
    'mohammad': 'محمد',
    'ali': 'علی',
    'ahmed': 'احمد',
    'ahmad': 'احمد',
    'fatima': 'فاطمہ',
    'ayesha': 'عائشہ',
    'aisha': 'عائشہ',
    'hassan': 'حسن',
    'hasan': 'حسن',
    'hussain': 'حسین',
    'usman': 'عثمان',
    'bilal': 'بلال',
    'hamza': 'حمزہ',
    'omar': 'عمر',
    'umar': 'عمر',
    'zainab': 'زینب',
    'sana': 'ثناء',
    'hina': 'حنا',
    'imran': 'عمران',
    'kamran': 'کامران',
    'irfan': 'عرفان',
    'salman': 'سلمان',
    'tariq': 'طارق',
    'khalid': 'خالد',
    'nadeem': 'ندیم',
    'guest': 'مہمان',
    'farmer': 'کسان',
    'kisaan': 'کسان',
    'kisan': 'کسان',
  };

  static String localizeLocation(
    String location,
    bool isUrdu, {
    String? locationUr,
  }) {
    if (!isUrdu) return location;
    if (locationUr != null && locationUr.trim().isNotEmpty) {
      return locationUr.trim();
    }

    final lower = location.trim().toLowerCase();
    for (final entry in _cityMap.entries) {
      if (lower.contains(entry.key)) {
        return entry.value;
      }
    }
    if (lower.contains('pakistan')) {
      return 'پاکستان';
    }
    return location;
  }

  static String localizeName(
    String name,
    bool isUrdu, {
    String? nameUr,
  }) {
    if (!isUrdu) return name;
    if (nameUr != null && nameUr.trim().isNotEmpty) {
      return nameUr.trim();
    }

    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'کسان';
    if (RegExp(r'[\u0600-\u06FF]').hasMatch(trimmed)) {
      return trimmed;
    }

    final words = trimmed.split(RegExp(r'\s+'));
    return words.map(_transliterateWord).join(' ');
  }

  static String _transliterateWord(String word) {
    final clean = word.trim().toLowerCase();
    if (clean.isEmpty) return '';

    final direct = _commonNames[clean];
    if (direct != null) return direct;

    const digraphs = <String, String>{
      'sh': 'ش',
      'ch': 'چ',
      'kh': 'خ',
      'gh': 'غ',
      'th': 'تھ',
      'ph': 'ف',
      'bh': 'بھ',
      'dh': 'دھ',
      'jh': 'جھ',
      'oo': 'و',
      'ou': 'و',
      'ee': 'ی',
      'ea': 'ی',
      'ai': 'ائ',
      'au': 'او',
    };

    const singles = <String, String>{
      'a': 'ا',
      'b': 'ب',
      'c': 'ک',
      'd': 'د',
      'e': 'ی',
      'f': 'ف',
      'g': 'گ',
      'h': 'ہ',
      'i': 'ی',
      'j': 'ج',
      'k': 'ک',
      'l': 'ل',
      'm': 'م',
      'n': 'ن',
      'o': 'و',
      'p': 'پ',
      'q': 'ق',
      'r': 'ر',
      's': 'س',
      't': 'ت',
      'u': 'و',
      'v': 'و',
      'w': 'و',
      'x': 'کس',
      'y': 'ی',
      'z': 'ز',
    };

    final buffer = StringBuffer();
    int i = 0;
    while (i < clean.length) {
      if (i + 1 < clean.length) {
        final pair = clean.substring(i, i + 2);
        final mappedPair = digraphs[pair];
        if (mappedPair != null) {
          buffer.write(mappedPair);
          i += 2;
          continue;
        }
      }
      final ch = clean[i];
      if (ch == 'a' && i > 0 && i < clean.length - 1) {
        // Skip short medial 'a' for more natural Urdu spelling
        i++;
        continue;
      }
      if (ch == 'e' && i == clean.length - 1 && clean.length > 2) {
        buffer.write('ہ');
        i++;
        continue;
      }
      buffer.write(singles[ch] ?? ch);
      i++;
    }
    return buffer.toString();
  }
}
