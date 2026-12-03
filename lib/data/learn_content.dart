// Short bundled guides about Korean names, written for a
// foreign reader. Name-focused only — this is not a Hangul course.
// Pure Dart: no Flutter imports.

/// One short guide article.
class GuideArticle {
  final String id;
  final String title;
  final String summary;
  final List<String> paragraphs;
  const GuideArticle({
    required this.id,
    required this.title,
    required this.summary,
    required this.paragraphs,
  });
}

const List<GuideArticle> guideArticles = [
  GuideArticle(
    id: 'how-names-work',
    title: 'How Korean names work',
    summary: 'Surname first, two-syllable given names, and what hanja are.',
    paragraphs: [
      'A Korean name is written surname first: Kim Min-jun is Mr. Kim, whose given name is Min-jun. Most given names have two syllables, and each syllable is usually written with one hanja — a Chinese character borrowed into Korean.',
      'The same Hangul syllable can be written with many different hanja, and the hanja decides the meaning. Min (민) can mean quick, clever, or of the people, depending on the character. That is why two people called Min-jun can have completely different name meanings.',
      'When you introduce yourself, give the full name in Korean order — surname first — and say the hanja meaning if you know it. Koreans usually ask about the meaning first: it is the fastest way to make a name feel real.',
    ],
  ),
  GuideArticle(
    id: 'hanja-vs-pure',
    title: 'Hanja names vs pure Korean names',
    summary: 'Most names use hanja. Some use only Hangul — and that is a style choice.',
    paragraphs: [
      'Most Korean names use hanja, so each syllable carries a written meaning. Pure Korean names (순우리말 이름) use only Hangul — Haneul (하늘, sky), Nari (나리, lily), or Ga-ram (가람, river). They have no hanja, and their meaning comes from the Korean word itself.',
      'Pure Korean names have become more popular in recent years, especially short, soft ones. They read as modern and gentle, while hanja names read as classic and meaningful.',
      'Neither is more "correct". This app scores both: hanja names by stroke counts and elements, pure Korean names by Hangul letter strokes and the sound elements of their first letters.',
    ],
  ),
  GuideArticle(
    id: 'surnames-clans',
    title: 'Surnames and clans',
    summary: 'Why Koreans ask which Kim you are.',
    paragraphs: [
      'About one in five Koreans is a Kim, and about one in seven is a Lee or a Park. A surname alone says very little — so Koreans ask about the clan (본관), the ancestral seat of the family, like Gimhae Kim or Jeonju Lee.',
      'Two people can share the surname Kim and the same hanja and still belong to different clans with different family histories. The clan is part of the identity, and older relatives may know it.',
      'For a foreigner choosing a Korean name, the surname is usually picked for sound and balance rather than clan. The app recommends one that balances your saju, and you can change it from the list of common surnames.',
    ],
  ),
  GuideArticle(
    id: 'generation-names',
    title: 'Generation names (dollimja)',
    summary: 'The shared syllable that ties siblings and cousins together.',
    paragraphs: [
      'In many families, siblings and cousins of the same generation share one syllable of their given name — the dollimja (돌림자). One child might be Ji-hoon and the next Ji-woo, sharing Ji.',
      'The shared syllable is usually fixed by the family, sometimes following a generation poem written long ago. It is a way of saying "we belong to the same generation" without a word.',
      'If you want a dollimja feel for a chosen name, pick the syllable you want to keep and let the app choose the other one — or build the name yourself and keep the syllable in either position.',
    ],
  ),
  GuideArticle(
    id: 'introduce-yourself',
    title: 'Introducing yourself and the call form',
    summary: 'How friends actually call you — and why -ah/-ya matters.',
    paragraphs: [
      'Friends call you by your given name plus -아 (-ah) after a syllable with a final consonant, or -야 (-ya) after an open syllable: Ji-hoon becomes Ji-hoon-ah, Seo-ah becomes Seo-ah-ya. Saying the call form out loud is the fastest test of a name — if it feels awkward, you will not use it.',
      'In polite or work settings, add -ssi (씨) after the full name: Kim Min-jun-ssi. It is the safe default with people you do not know well.',
      'When you introduce yourself, try: "안녕하세요, 제 이름은 김민준이에요" — "Hello, my name is Kim Min-jun." Saying it in Korean, even slowly, is always welcomed.',
    ],
  ),
  GuideArticle(
    id: 'aging-well',
    title: 'Choosing a name that ages well',
    summary: 'Names carry an era. Pick one that fits the age you want to be read as.',
    paragraphs: [
      'Names carry an age. Yeong-suk or Soon-ja read as a grandmother\'s generation; Ji-hoon or Min-ji read as born in the 1990s; Seo-ah, Ha-rin and Do-yoon read as children of today. The same syllables, twenty years apart, tell a different story.',
      'Borrowing a famous person\'s exact full name reads as fandom, not as a name. Borrow a given name you like, not the whole person — and check that your full name does not exactly match a celebrity\'s.',
      'Short, soft names with open syllables travel best in English: they are easy to say, hard to misspell, and do not date quickly.',
    ],
  ),
  GuideArticle(
    id: 'romanization',
    title: 'Romanization: pick one spelling and keep it',
    summary: 'One name, five spellings. Choose one and use it everywhere.',
    paragraphs: [
      'The same Korean name can be written five ways in English: Lee, Yi and Rhee are all the surname 이. Cha-woon, Chaun and Cha Woon are all 차운. None is wrong, but switching between them confuses everyone.',
      'The official system is Revised Romanization, but passports and media often use familiar spellings — Kim instead of Gim, Park instead of Bak, Lee instead of I. This app recommends the familiar spelling and shows the strict one as an option.',
      'Pick one spelling for your name and use it on every profile, reservation and email. Consistency is what makes a romanized name feel like a real name.',
    ],
  ),
  GuideArticle(
    id: 'native-check',
    title: 'The native-speaker check',
    summary: 'Before you commit: five checks a Korean friend would make.',
    paragraphs: [
      'Say the full name out loud, with the surname, and in the call form (-아/-야). If you cannot say it comfortably, you will not use it.',
      'Check the meaning of each hanja, not just the sound. A name you can explain is a name you are honoring; characters picked by looks alone can carry meanings you did not intend.',
      'Check for teasing: does the name sound like a funny word, a brand, or a joke when said quickly? Korean schoolchildren are thorough testers.',
      'Check the era: does it read as the age you want? And check the famous-name test: does the full name exactly match a celebrity?',
      'Then ask a Korean friend or teacher to say it out loud with your surname. Five minutes of checking saves years of explaining.',
    ],
  ),
];
