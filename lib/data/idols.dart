// Public birth dates of well-known K-pop idols, for the
// "for fun" chemistry feature only. Names are written the way they
// are commonly rendered in Hangul; phonetic renderings are used
// where the idol has no Korean name. Birth dates are public facts.
// Pure Dart: no Flutter imports.

/// A public figure used for idol chemistry.
class IdolInfo {
  final String englishName;
  final String hangulName;
  final String fullHangulName;
  final String group;
  final DateTime birth;
  const IdolInfo({
    required this.englishName,
    required this.hangulName,
    required this.fullHangulName,
    required this.group,
    required this.birth,
  });
}

final List<IdolInfo> idols = [
  IdolInfo(englishName: 'Jin', hangulName: '석진', fullHangulName: '김석진', group: 'BTS', birth: DateTime(1992, 12, 4)),
  IdolInfo(englishName: 'Suga', hangulName: '윤기', fullHangulName: '민윤기', group: 'BTS', birth: DateTime(1993, 3, 9)),
  IdolInfo(englishName: 'j-hope', hangulName: '호석', fullHangulName: '정호석', group: 'BTS', birth: DateTime(1994, 2, 18)),
  IdolInfo(englishName: 'RM', hangulName: '남준', fullHangulName: '김남준', group: 'BTS', birth: DateTime(1994, 9, 12)),
  IdolInfo(englishName: 'Jimin', hangulName: '지민', fullHangulName: '박지민', group: 'BTS', birth: DateTime(1995, 10, 13)),
  IdolInfo(englishName: 'V', hangulName: '태형', fullHangulName: '김태형', group: 'BTS', birth: DateTime(1995, 12, 30)),
  IdolInfo(englishName: 'Jung Kook', hangulName: '정국', fullHangulName: '전정국', group: 'BTS', birth: DateTime(1997, 9, 1)),
  IdolInfo(englishName: 'Jisoo', hangulName: '지수', fullHangulName: '김지수', group: 'BLACKPINK', birth: DateTime(1995, 1, 3)),
  IdolInfo(englishName: 'Jennie', hangulName: '제니', fullHangulName: '김제니', group: 'BLACKPINK', birth: DateTime(1996, 1, 16)),
  IdolInfo(englishName: 'Rosé', hangulName: '채영', fullHangulName: '박채영', group: 'BLACKPINK', birth: DateTime(1997, 2, 11)),
  IdolInfo(englishName: 'Lisa', hangulName: '라리사', fullHangulName: '라리사', group: 'BLACKPINK', birth: DateTime(1997, 3, 27)),
  IdolInfo(englishName: 'Nayeon', hangulName: '나연', fullHangulName: '임나연', group: 'TWICE', birth: DateTime(1995, 9, 22)),
  IdolInfo(englishName: 'Sana', hangulName: '사나', fullHangulName: '사나', group: 'TWICE', birth: DateTime(1996, 12, 29)),
  IdolInfo(englishName: 'Jihyo', hangulName: '지효', fullHangulName: '박지효', group: 'TWICE', birth: DateTime(1997, 2, 1)),
  IdolInfo(englishName: 'Mina', hangulName: '미나', fullHangulName: '미나', group: 'TWICE', birth: DateTime(1997, 3, 24)),
  IdolInfo(englishName: 'Tzuyu', hangulName: '쯔위', fullHangulName: '쯔위', group: 'TWICE', birth: DateTime(1999, 6, 14)),
  IdolInfo(englishName: 'Karina', hangulName: '지민', fullHangulName: '유지민', group: 'aespa', birth: DateTime(2000, 4, 11)),
  IdolInfo(englishName: 'Giselle', hangulName: '애리', fullHangulName: '애리', group: 'aespa', birth: DateTime(2000, 10, 30)),
  IdolInfo(englishName: 'Winter', hangulName: '민정', fullHangulName: '김민정', group: 'aespa', birth: DateTime(2001, 1, 1)),
  IdolInfo(englishName: 'Ningning', hangulName: '닝닝', fullHangulName: '닝닝', group: 'aespa', birth: DateTime(2002, 10, 23)),
  IdolInfo(englishName: 'Bang Chan', hangulName: '찬', fullHangulName: '방찬', group: 'Stray Kids', birth: DateTime(1997, 10, 3)),
  IdolInfo(englishName: 'Felix', hangulName: '필릭스', fullHangulName: '필릭스', group: 'Stray Kids', birth: DateTime(2000, 9, 15)),
  IdolInfo(englishName: 'Hyunjin', hangulName: '현진', fullHangulName: '황현진', group: 'Stray Kids', birth: DateTime(2000, 3, 20)),
  IdolInfo(englishName: 'Han', hangulName: '지성', fullHangulName: '한지성', group: 'Stray Kids', birth: DateTime(2000, 9, 14)),
  IdolInfo(englishName: 'I.N', hangulName: '정인', fullHangulName: '양정인', group: 'Stray Kids', birth: DateTime(2001, 2, 8)),
];
