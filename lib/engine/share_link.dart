// Share-link codec for the static web page + Android App Links.
// Pure Dart: no Flutter imports.
//
// A shared link carries ONLY the finished result — never birth data,
// birth place, gender, or any other input. Anyone with the link sees
// exactly what the share page shows, and nothing else. The static
// page renders the same params; the app opens the same URL through
// App Links and shows the same payload display-only.

/// A name shared through a link: the finished result only.
class SharedName {
  /// Surname in Hangul, e.g. '이'.
  final String surname;

  /// Given name in Hangul, e.g. '채미'.
  final String givenName;

  /// Surname hanja, e.g. '李'. Empty when unknown.
  final String surnameHanja;

  /// Given-name hanja characters, e.g. '彩美'. Empty for pure
  /// Korean names.
  final String hanja;

  /// English spelling, e.g. 'Lee Chae-mi'.
  final String romanization;

  /// Score out of 100.
  final int score;

  /// Short English meaning gloss: the per-syllable glosses joined
  /// with ' · ', or a single gloss for pure Korean names.
  final String meaning;

  const SharedName({
    required this.surname,
    required this.givenName,
    this.surnameHanja = '',
    this.hanja = '',
    required this.romanization,
    required this.score,
    this.meaning = '',
  });

  String get fullName => '$surname$givenName';
  String get hanjaName => '$surnameHanja$hanja';
  bool get isPureKorean => hanja.isEmpty;

  /// Per-syllable meanings, split from the joined gloss.
  List<String> get meanings =>
      meaning.isEmpty ? const [] : meaning.split(' · ');

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SharedName &&
          runtimeType == other.runtimeType &&
          surname == other.surname &&
          givenName == other.givenName &&
          surnameHanja == other.surnameHanja &&
          hanja == other.hanja &&
          romanization == other.romanization &&
          score == other.score &&
          meaning == other.meaning;

  @override
  int get hashCode => Object.hash(
        surname,
        givenName,
        surnameHanja,
        hanja,
        romanization,
        score,
        meaning,
      );

  @override
  String toString() =>
      'SharedName($fullName, hanja: $hanjaName, score: $score)';
}

/// Builds and parses share links of the form
/// `https://busstop22106.github.io/make-korean-name/s/?<params>`.
/// Parsing never throws: anything missing or invalid yields null.
abstract final class ShareLinkCodec {
  static const String scheme = 'https';
  static const String host = 'busstop22106.github.io';
  static const String pathPrefix = '/make-korean-name/s/';
  static const String baseUrl =
      'https://busstop22106.github.io/make-korean-name/s/';

  static Uri buildUri(SharedName shared) => Uri(
        scheme: scheme,
        host: host,
        path: pathPrefix,
        queryParameters: {
          'surname': shared.surname,
          'given': shared.givenName,
          'shanja': shared.surnameHanja,
          'hanja': shared.hanja,
          'roman': shared.romanization,
          'score': shared.score.toString(),
          'meaning': shared.meaning,
        },
      );

  static String buildLink(SharedName shared) => buildUri(shared).toString();

  /// Parses a share link. Returns null for any URI that is not a
  /// well-formed share link — never throws.
  static SharedName? tryParse(Uri uri) {
    try {
      if (uri.scheme != scheme || uri.host != host) return null;
      if (uri.path != '/make-korean-name/s' &&
          uri.path != '/make-korean-name/s/') {
        return null;
      }
      final q = uri.queryParameters;
      final surname = q['surname'];
      final given = q['given'];
      final roman = q['roman'];
      final scoreRaw = q['score'];
      if (surname == null || !_isHangul(surname) || surname.length > 10) {
        return null;
      }
      if (given == null || !_isHangul(given) || given.length > 10) {
        return null;
      }
      if (roman == null || roman.isEmpty || roman.length > 60) return null;
      if (scoreRaw == null) return null;
      final score = int.tryParse(scoreRaw);
      if (score == null || score < 0 || score > 100) return null;
      final surnameHanja = q['shanja'] ?? '';
      final hanja = q['hanja'] ?? '';
      final meaning = q['meaning'] ?? '';
      if (!_isHanja(surnameHanja) ||
          !_isHanja(hanja) ||
          meaning.length > 200) {
        return null;
      }
      return SharedName(
        surname: surname,
        givenName: given,
        surnameHanja: surnameHanja,
        hanja: hanja,
        romanization: roman,
        score: score,
        meaning: meaning,
      );
    } catch (_) {
      return null;
    }
  }

  /// Parses a raw link string; null when it is not a share link.
  static SharedName? tryParseLink(String link) {
    final uri = Uri.tryParse(link);
    if (uri == null) return null;
    return tryParse(uri);
  }

  static bool _isHangul(String value) {
    if (value.isEmpty) return false;
    for (final unit in value.codeUnits) {
      if (unit < 0xAC00 || unit > 0xD7A3) return false;
    }
    return true;
  }

  static bool _isHanja(String value) {
    for (final unit in value.codeUnits) {
      final isUnified = unit >= 0x4E00 && unit <= 0x9FFF;
      final isExtensionA = unit >= 0x3400 && unit <= 0x4DBF;
      if (!isUnified && !isExtensionA) return false;
    }
    return true;
  }
}
