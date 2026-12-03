// User-visible strings, externalized into one catalog.
//
// English is the only shipped locale. Adding a real translation is a
// one-file job: add a locale map to [_values], list its code in
// [supportedLocales], and add its display name to [localeNames].
// Machine translations are deliberately NOT shipped — unverified
// translations would harm a language app.
//
// The locale preference is stored by LocaleService (SafePrefs) and
// applied at startup in main.dart. Screens read strings through the
// getters below, never through literals.

abstract final class Strings {
  static String _locale = defaultLocale;

  static const String defaultLocale = 'en';

  /// Locales with a complete, human-reviewed catalog.
  static const List<String> supportedLocales = ['en'];

  static const Map<String, String> localeNames = {
    'en': 'English',
  };

  static String get locale => _locale;

  /// Switch the UI locale. Returns false for unknown codes (the
  /// locale is left unchanged).
  static bool setLocale(String code) {
    if (!_values.containsKey(code)) return false;
    _locale = code;
    return true;
  }

  static String _t(String key) =>
      _values[_locale]?[key] ?? _values[defaultLocale]![key] ?? key;

  static String _tf(String key, Map<String, String> args) {
    var value = _t(key);
    args.forEach((k, v) => value = value.replaceAll('{$k}', v));
    return value;
  }

  static const Map<String, Map<String, String>> _values = {
    'en': {
      'app_title': 'Make Korean Name',
      'saved_names': 'Saved names',
      'input_headline': "What's your\nKorean name?",
      'input_subtitle':
          'Saju-balanced names, made from the sound of your name.',
      'label_your_name': 'YOUR NAME',
      'hint_english_name': 'e.g. Charlie Brown',
      'label_korean_sound': 'KOREAN SOUND',
      'hint_korean_sound': 'e.g. 찰리',
      'sound_hint':
          'Converted from your name. Edit it if the pronunciation differs.',
      'label_birth_date': 'BIRTH DATE',
      'pick_birth_date': 'Select your birth date',
      'label_birth_time': 'BIRTH TIME (OPTIONAL)',
      'pick_birth_time': 'Select your birth time',
      'time_unknown': 'Unknown',
      'select_time': 'Select time',
      'dont_know': "I don't know",
      'time_note':
          'Without a birth time, the reading uses 6 characters instead of 8. The time you enter is used as the local clock time where you were born — no conversion is applied.',
      'label_gender': 'GENDER (OPTIONAL)',
      'gender_boy': 'Boy',
      'gender_girl': 'Girl',
      'gender_skip': 'Prefer not to say',
      'label_surname': 'SURNAME',
      'surname_recommended': 'Recommended',
      'surname_hint':
          'Tap to change. The surname is scored together with the given name.',
      'reveal_button': 'Reveal my name',
      'input_footer':
          'A fun name guide based on simplified saju. Not a legal name. Your birth data stays on this device.',
      'error_enter_name': 'Please enter your name.',
      'error_english_letters': 'Please enter your name in English letters.',
      'strokes_count': '{count} strokes',
      'results_title': 'Your Korean names',
      'results_empty':
          'No names could be generated. Please try a different spelling.',
      'results_deterministic':
          'Deterministic mode: the same inputs always give these names.',
      'score_label': 'score',
      'detail_title': 'Name detail',
      'score_of': 'Score {score} / 100',
      'saju_label': 'SAJU',
      'pillar_year': 'Year',
      'pillar_month': 'Month',
      'pillar_day': 'Day',
      'pillar_hour': 'Hour',
      'hanja_meanings': 'HANJA MEANINGS',
      'scores_label': 'SCORES',
      'weakening_note':
          'Note: one of the characters weakens your saju balance — consider another candidate.',
      'name_card_label': 'YOUR NAME CARD',
      'share_card': 'Share name card',
      'save_button': 'Save',
      'saved_button': 'Saved',
      'saved_snack': 'Saved.',
      'removed_snack': 'Removed from saved names.',
      'save_failed': 'Could not save. Please try again.',
      'share_failed': 'Could not share. Please try again.',
      'share_link': 'Share link',
      'shared_title': 'Shared Korean name',
      'shared_note': 'Someone shared this Korean name with you.',
      'shared_cta': 'Make your own name',
      'shared_meaning': 'MEANING',
      'shared_pure_korean':
          'Pure Korean name — written in Hangul only, no hanja.',
      'detail_footer': 'Simplified saju reading for fun. Not a legal name.',
      'saved_empty': 'No saved names yet. Tap Save on a name you like.',
      'remove_tooltip': 'Remove',
      'month_1': 'January',
      'month_2': 'February',
      'month_3': 'March',
      'month_4': 'April',
      'month_5': 'May',
      'month_6': 'June',
      'month_7': 'July',
      'month_8': 'August',
      'month_9': 'September',
      'month_10': 'October',
      'month_11': 'November',
      'month_12': 'December',
      'listen_button': 'Listen',
      'slow_button': 'Slow',
      'tts_unavailable':
          'Korean voice is not installed on this device. You can install one in your system text-to-speech settings.',
      'section_explore': 'EXPLORE MORE',
      'explore_own_name': 'Your name in Hangul',
      'explore_own_name_sub': 'See your name spelled in Korean',
      'explore_build': 'Build your own',
      'explore_build_sub': 'Pick the syllables and hanja yourself',
      'explore_compare': 'Compare saved names',
      'explore_compare_sub': 'Side-by-side scores',
      'explore_saju': 'Full saju reading',
      'explore_saju_sub': 'Day master, ten gods, luck pillars',
      'explore_daily': "Today's fortune",
      'explore_daily_sub': 'Daily energy from your chart',
      'explore_analyze': 'Analyze a name',
      'explore_analyze_sub': 'Score any Hangul name you have',
      'explore_compat': 'Compatibility',
      'explore_compat_sub': 'Name game and idol chemistry',
      'explore_namesakes': 'Famous & popular names',
      'explore_namesakes_sub': 'Celebrities, rankings, surnames',
      'explore_learn': 'Learn Korean names',
      'explore_learn_sub': 'Guides, Hangul chart, quiz',
      'explore_birthday': 'Birthday chart (fun)',
      'explore_birthday_sub': 'A game — not a real naming method',
      'explore_badges': 'My badges',
      'explore_badges_sub': 'Streaks and collections',
      'refine_title': 'Refine results (optional)',
      'refine_meanings': 'MEANINGS (UP TO 3)',
      'refine_style': 'STYLE',
      'refine_era': 'ERA',
      'refine_pure': 'Pure Korean names only',
      'refine_deterministic': 'Same result every time',
      'refine_deterministic_hint':
          'The same inputs always give the same names, so friends get the same result.',
      'filter_no_match': 'No names match those filters. Try fewer filters.',
      'deterministic_note':
          'Deterministic mode — the same inputs always give the same names.',
      'streak_label': '{count}-day streak',
      'streak_hint': 'Come back tomorrow to keep it going.',
      'phrase_title': 'Phrase of the day',
      'birthday_banner':
          'Your birthday is coming up — see your birthday-chart name!',
      'birthday_banner_button': 'See it',
      'language_label': 'Language',
      'language_current': 'English',
      'language_note':
          'More languages are coming. Translations are added only after human review.',
      'language_dialog_title': 'Choose language',
      'own_name_title': 'Your name in Hangul',
      'own_name_common': 'Common spelling',
      'own_name_common_note':
          'Built from the pronunciation rules — the starting point most converters give.',
      'own_name_official': 'Official spelling',
      'own_name_official_note':
          'The established spelling used in Korean passports and textbooks.',
      'own_name_unknown_note':
          'This name is not in the common-names list, so the official spelling shown is the rule-based one.',
      'own_name_breakdown': 'SYLLABLE BY SYLLABLE',
      'own_name_copy': 'Copy',
      'copied_snack': 'Copied.',
      'sounds_like_label': 'Sounds like',
      'call_form_label': 'Friends would call you',
      'spelling_options': 'ENGLISH SPELLING OPTIONS',
      'spelling_note':
          'Pick one spelling and use it everywhere — switching confuses people.',
      'change_hanja': 'Change character',
      'change_hanja_title': 'Choose a character for {syllable}',
      'famous_note':
          'This is also the name of {name} ({field}). Borrowing a famous person\'s exact full name can feel awkward — consider a different candidate.',
      'card_design': 'CARD DESIGN',
      'design_classic': 'Classic',
      'design_calligraphy': 'Calligraphy',
      'design_dojang': 'Seal',
      'card_ratio': 'SHAPE',
      'ratio_square': 'Square',
      'ratio_story': 'Story',
      'ratio_card': 'Card',
      'card_bg': 'BACKGROUND',
      'full_reading_button': 'Full saju reading',
      'build_title': 'Build your own name',
      'build_syllable_first': 'FIRST SYLLABLE',
      'build_syllable_second': 'SECOND SYLLABLE',
      'build_hanja_for': 'CHARACTER FOR {syllable}',
      'build_custom_syllable': 'Or type a syllable',
      'build_preview': 'PREVIEW',
      'build_view_detail': 'See full detail',
      'build_no_hanja': 'No hanja found for that syllable. Try another one.',
      'compare_title': 'Compare names',
      'compare_empty': 'Save at least 2 names to compare them.',
      'compare_pick': 'Pick 2 to 4 names to compare.',
      'compare_strengths': 'Why it stands out',
      'saju_reading_title': 'Full saju reading',
      'day_master_label': 'DAY MASTER',
      'ten_gods_label': 'TEN GODS',
      'balance_label': 'FIVE-ELEMENT BALANCE',
      'luck_pillars_label': 'LUCK PILLARS (10-YEAR PERIODS)',
      'luck_pillars_note':
          'Simplified: the start age is approximate (3 days ≈ 1 year).',
      'reading_label': 'READING',
      'daily_title': "Today's fortune",
      'daily_forfun': 'For fun — a simplified daily reading from your chart.',
      'lucky_color': 'Lucky color',
      'lucky_number': 'Lucky number',
      'day_pillar': 'Day pillar',
      'analyze_title': 'Analyze a name',
      'analyze_surname': 'SURNAME',
      'analyze_given': 'GIVEN NAME (2 SYLLABLES)',
      'analyze_hanja': 'CHARACTERS',
      'analyze_no_hanja': 'No hanja',
      'analyze_pure_korean': 'Pure Korean (no hanja)',
      'analyze_button': 'Analyze this name',
      'analyze_invalid':
          'Enter two Hangul syllables and pick characters for them.',
      'compat_title': 'Compatibility',
      'compat_forfun': 'For fun — a traditional name game, not a verdict.',
      'compat_your_name': 'YOUR NAME',
      'compat_other_name': 'THE OTHER NAME',
      'compat_birth_optional': 'Birth date (optional, for the element reading)',
      'compat_calculate': 'Calculate compatibility',
      'compat_result': 'RESULT',
      'compat_stroke_game': 'Name game',
      'compat_element': 'Element balance',
      'compat_share': 'Share result',
      'compat_idol': 'IDOL CHEMISTRY',
      'compat_idol_pick': 'Pick an idol',
      'compat_idol_note':
          'Birth dates are public. The score is a game, not a real reading.',
      'compat_couple': 'MATCHING COUPLE NAMES',
      'compat_couple_button': 'Find matching pairs',
      'compat_couple_empty':
          'No matching pairs in this set. Try different birth data.',
      'compat_enter_names': 'Enter both names to calculate.',
      'namesakes_title': 'Famous & popular names',
      'namesakes_search': 'Search names',
      'namesakes_celebrities': 'CELEBRITIES',
      'namesakes_popular': 'MOST POPULAR {year}',
      'namesakes_surnames': 'SURNAMES',
      'namesakes_no_hanja': 'No hanja — written in Hangul only.',
      'namesakes_source':
          'Source: South Korea court birth-name statistics (electronic family registry). Counts are as published for the year.',
      'learn_title': 'Learn Korean names',
      'learn_guides': 'GUIDES',
      'learn_chart': 'HANGUL CHART',
      'learn_quiz': '30-SECOND QUIZ',
      'quiz_start': 'Start quiz',
      'quiz_question': 'How do you say this name in English?',
      'quiz_time_left': '{seconds}s left',
      'quiz_score': 'You got {score} out of {total}.',
      'quiz_best': 'Best: {score}',
      'quiz_again': 'Play again',
      'quiz_listen_hint': 'Tap the speaker to hear it, then answer.',
      'quiz_intro':
          'You have 30 seconds to read as many Korean names as you can. Tap the speaker to hear each name, then pick its English reading.',
      'quiz_progress': 'Question {current} of {total}',
      'quiz_correct': 'Correct!',
      'quiz_wrong': 'Not quite — the answer is {answer}.',
      'chart_consonants': 'CONSONANTS',
      'chart_vowels': 'VOWELS',
      'chart_note':
          'Tap the speaker on a letter to hear a word that starts with it. Korean letters are pronounced the same way in every word.',
      'chart_listen': 'Listen to {example}',
      'birthday_title': 'Birthday chart',
      'birthday_forfun':
          'FOR FUN — A GAME, NOT A NAMING METHOD. This chart is not saju and does not score names.',
      'birthday_chart_table': 'THE CHART',
      'birthday_chart_title': 'Birthday-Chart Name',
      'birthday_chart_share': 'Share the chart name',
      'birthday_chart_result': 'YOUR BIRTHDAY-CHART NAME',
      'birthday_month': 'Birth month → surname',
      'birthday_day': 'Birth day → syllables',
      'birthday_your_name': 'YOUR BIRTHDAY-CHART NAME',
      'birthday_share': 'Share birthday-chart name',
      'badges_title': 'My badges',
      'badges_streak': 'Current streak: {count} days',
      'badges_locked': 'Locked',
      'badges_earned': 'Earned',
      'detail_sounds_like': 'SOUNDS LIKE',
      'hanja_swap_done': 'Character changed.',
      'detail_listen_label': 'Listen to the name',
      'spelling_recommended': 'Recommended',
      'hanja_swap': 'CHANGE A CHARACTER',
      'hanja_swap_hint':
          'Tap a character to try a different hanja with the same sound. The score updates.',
      'card_bg_navy': 'Navy',
      'card_bg_midnight': 'Midnight',
      'card_bg_plum': 'Plum',
      'card_bg_forest': 'Forest',
      'saju_strong_body': 'Strong body — the day master is well supported.',
      'saju_weak_body': 'Weak body — the day master has less support.',
      'luck_age_range': 'Age {start}–{end}',
      'weekday_1': 'Mon',
      'weekday_2': 'Tue',
      'weekday_3': 'Wed',
      'weekday_4': 'Thu',
      'weekday_5': 'Fri',
      'weekday_6': 'Sat',
      'weekday_7': 'Sun',
    },
  };

  // ── App shell / input screen ──
  static String get appTitle => _t('app_title');
  static String get savedNames => _t('saved_names');
  static String get inputHeadline => _t('input_headline');
  static String get inputSubtitle => _t('input_subtitle');
  static String get labelYourName => _t('label_your_name');
  static String get hintEnglishName => _t('hint_english_name');
  static String get labelKoreanSound => _t('label_korean_sound');
  static String get hintKoreanSound => _t('hint_korean_sound');
  static String get soundHint => _t('sound_hint');
  static String get labelBirthDate => _t('label_birth_date');
  static String get pickBirthDate => _t('pick_birth_date');
  static String get labelBirthTime => _t('label_birth_time');
  static String get pickBirthTime => _t('pick_birth_time');
  static String get timeUnknown => _t('time_unknown');
  static String get selectTime => _t('select_time');
  static String get dontKnow => _t('dont_know');
  static String get timeNote => _t('time_note');
  static String get labelGender => _t('label_gender');
  static String get genderBoy => _t('gender_boy');
  static String get genderGirl => _t('gender_girl');
  static String get genderSkip => _t('gender_skip');
  static String get labelSurname => _t('label_surname');
  static String get surnameRecommended => _t('surname_recommended');
  static String get surnameHint => _t('surname_hint');
  static String get revealButton => _t('reveal_button');
  static String get inputFooter => _t('input_footer');
  static String get errorEnterName => _t('error_enter_name');
  static String get errorEnglishLetters => _t('error_english_letters');
  static String strokesCount(int count) =>
      _tf('strokes_count', {'count': '$count'});
  static String monthName(int month) => _t('month_$month');

  // ── New features ──
  static String get listenButton => _t('listen_button');
  static String get slowButton => _t('slow_button');
  static String get ttsUnavailable => _t('tts_unavailable');
  static String get sectionExplore => _t('section_explore');
  static String get exploreOwnName => _t('explore_own_name');
  static String get exploreOwnNameSub => _t('explore_own_name_sub');
  static String get exploreBuild => _t('explore_build');
  static String get exploreBuildSub => _t('explore_build_sub');
  static String get exploreCompare => _t('explore_compare');
  static String get exploreCompareSub => _t('explore_compare_sub');
  static String get exploreSaju => _t('explore_saju');
  static String get exploreSajuSub => _t('explore_saju_sub');
  static String get exploreDaily => _t('explore_daily');
  static String get exploreDailySub => _t('explore_daily_sub');
  static String get exploreAnalyze => _t('explore_analyze');
  static String get exploreAnalyzeSub => _t('explore_analyze_sub');
  static String get exploreCompat => _t('explore_compat');
  static String get exploreCompatSub => _t('explore_compat_sub');
  static String get exploreNamesakes => _t('explore_namesakes');
  static String get exploreNamesakesSub => _t('explore_namesakes_sub');
  static String get exploreLearn => _t('explore_learn');
  static String get exploreLearnSub => _t('explore_learn_sub');
  static String get exploreBirthday => _t('explore_birthday');
  static String get exploreBirthdaySub => _t('explore_birthday_sub');
  static String get exploreBadges => _t('explore_badges');
  static String get exploreBadgesSub => _t('explore_badges_sub');
  static String get refineTitle => _t('refine_title');
  static String get refineMeanings => _t('refine_meanings');
  static String get refineStyle => _t('refine_style');
  static String get refineEra => _t('refine_era');
  static String get refinePure => _t('refine_pure');
  static String get refineDeterministic => _t('refine_deterministic');
  static String get refineDeterministicHint => _t('refine_deterministic_hint');
  static String get filterNoMatch => _t('filter_no_match');
  static String get deterministicNote => _t('deterministic_note');
  static String streakLabel(int count) =>
      _tf('streak_label', {'count': '$count'});
  static String get streakHint => _t('streak_hint');
  static String get phraseTitle => _t('phrase_title');
  static String get birthdayBanner => _t('birthday_banner');
  static String get birthdayBannerButton => _t('birthday_banner_button');
  static String get languageLabel => _t('language_label');
  static String get languageCurrent => _t('language_current');
  static String get languageNote => _t('language_note');
  static String get languageDialogTitle => _t('language_dialog_title');
  static String get ownNameTitle => _t('own_name_title');
  static String get ownNameCommon => _t('own_name_common');
  static String get ownNameCommonNote => _t('own_name_common_note');
  static String get ownNameOfficial => _t('own_name_official');
  static String get ownNameOfficialNote => _t('own_name_official_note');
  static String get ownNameUnknownNote => _t('own_name_unknown_note');
  static String get ownNameBreakdown => _t('own_name_breakdown');
  static String get ownNameCopy => _t('own_name_copy');
  static String get copiedSnack => _t('copied_snack');
  static String get soundsLikeLabel => _t('sounds_like_label');
  static String get callFormLabel => _t('call_form_label');
  static String get spellingOptions => _t('spelling_options');
  static String get spellingNote => _t('spelling_note');
  static String get changeHanja => _t('change_hanja');
  static String changeHanjaTitle(String syllable) =>
      _tf('change_hanja_title', {'syllable': syllable});
  static String famousNote(String name, String field) =>
      _tf('famous_note', {'name': name, 'field': field});
  static String get cardDesign => _t('card_design');
  static String get designClassic => _t('design_classic');
  static String get designCalligraphy => _t('design_calligraphy');
  static String get designDojang => _t('design_dojang');
  static String get cardRatio => _t('card_ratio');
  static String get ratioSquare => _t('ratio_square');
  static String get ratioStory => _t('ratio_story');
  static String get ratioCard => _t('ratio_card');
  static String get cardBg => _t('card_bg');
  static String get fullReadingButton => _t('full_reading_button');
  static String get buildTitle => _t('build_title');
  static String get buildSyllableFirst => _t('build_syllable_first');
  static String get buildSyllableSecond => _t('build_syllable_second');
  static String buildHanjaFor(String syllable) =>
      _tf('build_hanja_for', {'syllable': syllable});
  static String get buildCustomSyllable => _t('build_custom_syllable');
  static String get buildPreview => _t('build_preview');
  static String get buildViewDetail => _t('build_view_detail');
  static String get buildNoHanja => _t('build_no_hanja');
  static String get compareTitle => _t('compare_title');
  static String get compareEmpty => _t('compare_empty');
  static String get comparePick => _t('compare_pick');
  static String get compareStrengths => _t('compare_strengths');
  static String get sajuReadingTitle => _t('saju_reading_title');
  static String get dayMasterLabel => _t('day_master_label');
  static String get tenGodsLabel => _t('ten_gods_label');
  static String get balanceLabel => _t('balance_label');
  static String get luckPillarsLabel => _t('luck_pillars_label');
  static String get luckPillarsNote => _t('luck_pillars_note');
  static String get readingLabel => _t('reading_label');
  static String get dailyTitle => _t('daily_title');
  static String get dailyForFun => _t('daily_forfun');
  static String get luckyColor => _t('lucky_color');
  static String get luckyNumber => _t('lucky_number');
  static String get dayPillar => _t('day_pillar');
  static String get analyzeTitle => _t('analyze_title');
  static String get analyzeSurname => _t('analyze_surname');
  static String get analyzeGiven => _t('analyze_given');
  static String get analyzeHanja => _t('analyze_hanja');
  static String get analyzeNoHanja => _t('analyze_no_hanja');
  static String get analyzePureKorean => _t('analyze_pure_korean');
  static String get analyzeButton => _t('analyze_button');
  static String get analyzeInvalid => _t('analyze_invalid');
  static String get compatTitle => _t('compat_title');
  static String get compatForFun => _t('compat_forfun');
  static String get compatYourName => _t('compat_your_name');
  static String get compatOtherName => _t('compat_other_name');
  static String get compatBirthOptional => _t('compat_birth_optional');
  static String get compatCalculate => _t('compat_calculate');
  static String get compatResult => _t('compat_result');
  static String get compatStrokeGame => _t('compat_stroke_game');
  static String get compatElement => _t('compat_element');
  static String get compatShare => _t('compat_share');
  static String get compatIdol => _t('compat_idol');
  static String get compatIdolPick => _t('compat_idol_pick');
  static String get compatIdolNote => _t('compat_idol_note');
  static String get compatCouple => _t('compat_couple');
  static String get compatCoupleButton => _t('compat_couple_button');
  static String get compatCoupleEmpty => _t('compat_couple_empty');
  static String get compatEnterNames => _t('compat_enter_names');
  static String get namesakesTitle => _t('namesakes_title');
  static String get namesakesSearch => _t('namesakes_search');
  static String get namesakesCelebrities => _t('namesakes_celebrities');
  static String namesakesPopular(int year) =>
      _tf('namesakes_popular', {'year': '$year'});
  static String get namesakesSurnames => _t('namesakes_surnames');
  static String get namesakesNoHanja => _t('namesakes_no_hanja');
  static String get namesakesSource => _t('namesakes_source');
  static String get learnTitle => _t('learn_title');
  static String get learnGuides => _t('learn_guides');
  static String get learnChart => _t('learn_chart');
  static String get learnQuiz => _t('learn_quiz');
  static String get quizStart => _t('quiz_start');
  static String get quizQuestion => _t('quiz_question');
  static String quizTimeLeft(int seconds) =>
      _tf('quiz_time_left', {'seconds': '$seconds'});
  static String quizScore(int score, int total) =>
      _tf('quiz_score', {'score': '$score', 'total': '$total'});
  static String quizBest(int score) => _tf('quiz_best', {'score': '$score'});
  static String get quizAgain => _t('quiz_again');
  static String get quizListenHint => _t('quiz_listen_hint');
  static String get quizIntro => _t('quiz_intro');
  static String quizProgress(int current, int total) =>
      _tf('quiz_progress', {'current': '$current', 'total': '$total'});
  static String get quizCorrect => _t('quiz_correct');
  static String quizWrong(String answer) =>
      _tf('quiz_wrong', {'answer': answer});
  static String get chartConsonants => _t('chart_consonants');
  static String get chartVowels => _t('chart_vowels');
  static String get chartNote => _t('chart_note');
  static String chartListen(String example) =>
      _tf('chart_listen', {'example': example});
  static String get birthdayTitle => _t('birthday_title');
  static String get birthdayForFun => _t('birthday_forfun');
  static String get birthdayChartTable => _t('birthday_chart_table');
  static String get birthdayChartTitle => _t('birthday_chart_title');
  static String get birthdayChartShare => _t('birthday_chart_share');
  static String get birthdayChartResult => _t('birthday_chart_result');
  static String get birthdayMonth => _t('birthday_month');
  static String get birthdayDay => _t('birthday_day');
  static String get birthdayYourName => _t('birthday_your_name');
  static String get birthdayShare => _t('birthday_share');
  static String get badgesTitle => _t('badges_title');
  static String badgesStreak(int count) =>
      _tf('badges_streak', {'count': '$count'});
  static String get badgesLocked => _t('badges_locked');
  static String get badgesEarned => _t('badges_earned');
  static String get detailSoundsLike => _t('detail_sounds_like');
  static String get hanjaSwapDone => _t('hanja_swap_done');
  static String get detailListenLabel => _t('detail_listen_label');
  static String get spellingRecommended => _t('spelling_recommended');
  static String get hanjaSwap => _t('hanja_swap');
  static String get hanjaSwapHint => _t('hanja_swap_hint');
  static String get cardBgNavy => _t('card_bg_navy');
  static String get cardBgMidnight => _t('card_bg_midnight');
  static String get cardBgPlum => _t('card_bg_plum');
  static String get cardBgForest => _t('card_bg_forest');
  static String get sajuStrongBody => _t('saju_strong_body');
  static String get sajuWeakBody => _t('saju_weak_body');
  static String luckAgeRange(int start, int end) =>
      _tf('luck_age_range', {'start': '$start', 'end': '$end'});
  static String weekdayShort(int weekday) => _t('weekday_$weekday');

  // ── Results / detail / saved ──
  static String get resultsTitle => _t('results_title');
  static String get resultsEmpty => _t('results_empty');
  static String get scoreLabel => _t('score_label');
  static String get resultsDeterministic => _t('results_deterministic');
  static String get detailTitle => _t('detail_title');
  static String scoreOf(int score) => _tf('score_of', {'score': '$score'});
  static String get sajuLabel => _t('saju_label');
  static String get pillarYear => _t('pillar_year');
  static String get pillarMonth => _t('pillar_month');
  static String get pillarDay => _t('pillar_day');
  static String get pillarHour => _t('pillar_hour');
  static String get hanjaMeanings => _t('hanja_meanings');
  static String get scoresLabel => _t('scores_label');
  static String get weakeningNote => _t('weakening_note');
  static String get nameCardLabel => _t('name_card_label');
  static String get shareCard => _t('share_card');
  static String get saveButton => _t('save_button');
  static String get savedButton => _t('saved_button');
  static String get savedSnack => _t('saved_snack');
  static String get removedSnack => _t('removed_snack');
  static String get saveFailed => _t('save_failed');
  static String get shareFailed => _t('share_failed');
  static String get shareLink => _t('share_link');
  static String get sharedTitle => _t('shared_title');
  static String get sharedNote => _t('shared_note');
  static String get sharedCta => _t('shared_cta');
  static String get sharedMeaning => _t('shared_meaning');
  static String get sharedPureKorean => _t('shared_pure_korean');
  static String get detailFooter => _t('detail_footer');
  static String get savedEmpty => _t('saved_empty');
  static String get removeTooltip => _t('remove_tooltip');
}
