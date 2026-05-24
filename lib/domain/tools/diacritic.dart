class Diacritic {
  static String toSlug(
    String s, {
    String separator = '-',
    String preserve = '', // ← characters to preserve (e.g. '/.@')
  }) {
    if (s.isEmpty) return '';

    // Step 1: Replace Vietnamese accented characters
    const vietnameseMap = {
      'a': 'àáảãạâầấẩẫậăằắẳẵặ',
      'e': 'èéẻẽẹêềếểễệ',
      'i': 'ìíỉĩị',
      'o': 'òóỏõọôồốổỗộơờớởỡợ',
      'u': 'ùúủũụưừứửữự',
      'y': 'ỳýỷỹỵ',
      'd': 'đ',
    };

    var result = s;

    vietnameseMap.forEach((noAccent, withAccent) {
      final pattern = withAccent + withAccent.toUpperCase();
      result = result.replaceAll(RegExp('[$pattern]'), noAccent);
    });

    // Step 2: Only keep letters, digits and preserved characters
    final preservedEscaped = preserve.split('').map(RegExp.escape).join();
    final keepPattern = 'a-z0-9$preservedEscaped';

    return result
        .toLowerCase()
        .replaceAll(RegExp('[^$keepPattern]+'), separator)
        .replaceAll(RegExp('${RegExp.escape(separator)}+'), separator)
        .replaceAll(RegExp('^${RegExp.escape(separator)}+'), '')
        .replaceAll(RegExp('${RegExp.escape(separator)}+\$'), '');
  }

  static String toSlugFast(String s) => s
      .toLowerCase()
      .replaceAllMapped(RegExp('[àáảãạâầấẩẫậăằắẳẵặ]'), (_) => 'a')
      .replaceAllMapped(RegExp('[èéẻẽẹêềếểễệ]'), (_) => 'e')
      .replaceAllMapped(RegExp('[ìíỉĩị]'), (_) => 'i')
      .replaceAllMapped(RegExp('[òóỏõọôồốổỗộơờớởỡợ]'), (_) => 'o')
      .replaceAllMapped(RegExp('[ùúủũụưừứửữự]'), (_) => 'u')
      .replaceAllMapped(RegExp('[ỳýỷỹỵ]'), (_) => 'y')
      .replaceAll('đ', 'd')
      .replaceAll(RegExp('[^a-z0-9]+'), '-')
      .replaceAll(RegExp('-+'), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');
}
