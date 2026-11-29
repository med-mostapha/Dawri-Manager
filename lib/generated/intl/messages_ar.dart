// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a ar locale. All the
// messages from the main program should be duplicated here with the same
// function name.

// Ignore issues from commonly used lints in this file.
// ignore_for_file:unnecessary_brace_in_string_interps, unnecessary_new
// ignore_for_file:prefer_single_quotes,comment_references, directives_ordering
// ignore_for_file:annotate_overrides,prefer_generic_function_type_aliases
// ignore_for_file:unused_import, file_names, avoid_escaping_inner_quotes
// ignore_for_file:unnecessary_string_interpolations, unnecessary_string_escapes

import 'package:intl/intl.dart';
import 'package:intl/message_lookup_by_library.dart';

final messages = new MessageLookup();

typedef String MessageIfAbsent(String messageStr, List<dynamic> args);

class MessageLookup extends MessageLookupByLibrary {
  String get localeName => 'ar';

  static String m0(teamName) => "البطل: ${teamName}";

  static String m1(amount) => "إنقاص بمقدار ${amount}";

  static String m2(teamName) => "حذف ${teamName}؟";

  static String m3(name) => "حذف ${name}؟";

  static String m4(count) => "عدد الأهداف: ${count}";

  static String m5(name) => "مرحبًا، ${name}";

  static String m6(amount) => "زيادة بمقدار ${amount}";

  static String m7(count) =>
      "يحتاج خروج المغلوب إلى 2 أو 4 أو 8 أو 16… فرق (الآن ${count}).";

  static String m8(count) => "${count} فرق: جاهزة لقرعة خروج المغلوب.";

  static String m9(count) =>
      "${Intl.plural(count, zero: 'لا توجد مباريات', one: 'مباراة واحدة', two: 'مباراتان', few: '${count} مباريات', many: '${count} مباراة', other: '${count} مباراة')}";

  static String m10(page, total) => "الصفحة ${page} من ${total}";

  static String m11(age) => "العمر: ${age}";

  static String m12(count) => "عدد اللاعبين: ${count}";

  static String m13(count) =>
      "${Intl.plural(count, zero: 'لا يوجد لاعبون', one: 'لاعب واحد', two: 'لاعبان', few: '${count} لاعبين', many: '${count} لاعباً', other: '${count} لاعب')}";

  static String m14(number) =>
      "انتهت الجولة ${number}. الفرق الفائزة جاهزة للدور التالي.";

  static String m15(number) => "الجولة ${number}";

  static String m16(count) => "عدد الفرق: ${count}";

  static String m17(count) =>
      "${Intl.plural(count, zero: 'لا توجد فرق', one: 'فريق واحد', two: 'فريقان', few: '${count} فرق', many: '${count} فريقاً', other: '${count} فريق')}";

  static String m18(count) =>
      "${Intl.plural(count, zero: 'لا توجد بطولات', one: 'بطولة واحدة', two: 'بطولتان', few: '${count} بطولات', many: '${count} بطولة', other: '${count} بطولة')}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "addChampionship": MessageLookupByLibrary.simpleMessage("إضافة بطولة"),
    "addGoal": MessageLookupByLibrary.simpleMessage("إضافة هدف"),
    "addPlayer": MessageLookupByLibrary.simpleMessage("إضافة لاعب"),
    "addPlayerFailed": MessageLookupByLibrary.simpleMessage(
      "تعذرت إضافة اللاعب. حاول مجددًا.",
    ),
    "addTeam": MessageLookupByLibrary.simpleMessage("إضافة فريق"),
    "addTeamsAndFinishMatches": MessageLookupByLibrary.simpleMessage(
      "أضف الفرق وأنهِ المباريات لعرض الترتيب.",
    ),
    "addTwoTeamsToGenerateSchedule": MessageLookupByLibrary.simpleMessage(
      "أضف فريقين على الأقل لإنشاء جدول المباريات.",
    ),
    "atLeastTwoTeamsRequired": MessageLookupByLibrary.simpleMessage(
      "يجب إضافة فريقين على الأقل.",
    ),
    "bracket": MessageLookupByLibrary.simpleMessage("جدول المواجهات"),
    "cancel": MessageLookupByLibrary.simpleMessage("إلغاء"),
    "cannotDeletePlayer": MessageLookupByLibrary.simpleMessage(
      "لا يمكن حذف اللاعب",
    ),
    "cannotModifyTeamsAfterSchedule": MessageLookupByLibrary.simpleMessage(
      "لا يمكنك إضافة الفرق أو تعديلها أو حذفها بعد إنشاء جدول المباريات.",
    ),
    "cannotReopenMatchLaterRoundFinished": MessageLookupByLibrary.simpleMessage(
      "لا يمكنك إعادة فتح هذه المباراة لأن هناك مباراة واحدة على الأقل في دور لاحق قد انتهت بالفعل.",
    ),
    "cannotSaveTournament": MessageLookupByLibrary.simpleMessage(
      "تعذّر حفظ البطولة",
    ),
    "championBanner": m0,
    "championshipName": MessageLookupByLibrary.simpleMessage("اسم البطولة"),
    "changeLanguage": MessageLookupByLibrary.simpleMessage("تغيير اللغة"),
    "clearSearch": MessageLookupByLibrary.simpleMessage("مسح"),
    "close": MessageLookupByLibrary.simpleMessage("إغلاق"),
    "closeSearch": MessageLookupByLibrary.simpleMessage("إغلاق البحث"),
    "columnSettings": MessageLookupByLibrary.simpleMessage("إعدادات الأعمدة"),
    "confirm": MessageLookupByLibrary.simpleMessage("تأكيد"),
    "confirmDeleteGoal": MessageLookupByLibrary.simpleMessage(
      "هل أنت متأكد أنك تريد حذف هذا الهدف؟",
    ),
    "confirmDeleteMessage": MessageLookupByLibrary.simpleMessage(
      "هل أنت متأكد من أنك تريد الحذف؟",
    ),
    "confirmDeletePlayer": MessageLookupByLibrary.simpleMessage(
      "هل أنت متأكد أنك تريد حذف هذا لاعب ؟",
    ),
    "confirmDeleteTeam": MessageLookupByLibrary.simpleMessage(
      "هل أنت متأكد أنك تريد حذف هذا الفريق؟",
    ),
    "confirmDraw": MessageLookupByLibrary.simpleMessage("تأكيد القرعة"),
    "couldNotFindBothTeams": MessageLookupByLibrary.simpleMessage(
      "تعذر العثور على كلا الفريقين.",
    ),
    "create": MessageLookupByLibrary.simpleMessage("إنشاء"),
    "createNextRound": MessageLookupByLibrary.simpleMessage(
      "إنشاء الدور التالي",
    ),
    "createTournament": MessageLookupByLibrary.simpleMessage("إنشاء بطولة"),
    "decreaseBy": m1,
    "delete": MessageLookupByLibrary.simpleMessage("حذف"),
    "deleteChampionship": MessageLookupByLibrary.simpleMessage("حذف البطولة"),
    "deleteGoal": MessageLookupByLibrary.simpleMessage("حذف الهدف"),
    "deleteGoalFailed": MessageLookupByLibrary.simpleMessage("فشل حذف الهدف."),
    "deleteGoalTitle": MessageLookupByLibrary.simpleMessage("حذف الهدف؟"),
    "deletePlayer": MessageLookupByLibrary.simpleMessage("حذف اللاعب"),
    "deleteTeamTitle": m2,
    "deleteTournamentTitle": m3,
    "drawn": MessageLookupByLibrary.simpleMessage("تعادل"),
    "duplicateTeamName": MessageLookupByLibrary.simpleMessage(
      "يوجد فريق بهذا الاسم في هذه البطولة بالفعل.",
    ),
    "editChampionship": MessageLookupByLibrary.simpleMessage("تعديل البطولة"),
    "editGoal": MessageLookupByLibrary.simpleMessage("تعديل الهدف"),
    "editPlayer": MessageLookupByLibrary.simpleMessage("تعديل لاعب"),
    "editTeam": MessageLookupByLibrary.simpleMessage("تعديل فريق"),
    "editUserName": MessageLookupByLibrary.simpleMessage("تغيير اسمك"),
    "enterChampionshipName": MessageLookupByLibrary.simpleMessage(
      "يرجى إدخال اسم البطولة.",
    ),
    "errorDeleteFailed": MessageLookupByLibrary.simpleMessage(
      "تعذر الحذف. حاول مرة أخرى.",
    ),
    "errorDrawAlreadyConfirmed": MessageLookupByLibrary.simpleMessage(
      "تم تأكيد القرعة بالفعل.",
    ),
    "errorFormatLocked": MessageLookupByLibrary.simpleMessage(
      "لا يمكنك تغيير نظام المباريات بعد إنشاء الجدول.",
    ),
    "errorInvalidDraw": MessageLookupByLibrary.simpleMessage(
      "القرعة لم تعد مطابقة للفرق. يرجى إجراء القرعة من جديد.",
    ),
    "errorLoadFailed": MessageLookupByLibrary.simpleMessage(
      "تعذر تحميل البيانات. حاول مرة أخرى.",
    ),
    "errorMatchFinished": MessageLookupByLibrary.simpleMessage(
      "هذه المباراة منتهية. أعد فتحها لتعديل أهدافها.",
    ),
    "errorNextRoundExists": MessageLookupByLibrary.simpleMessage(
      "الدور التالي موجود بالفعل.",
    ),
    "errorNotFound": MessageLookupByLibrary.simpleMessage(
      "هذا العنصر لم يعد موجودًا. يرجى التحديث.",
    ),
    "errorPlayerNotInTeam": MessageLookupByLibrary.simpleMessage(
      "اللاعب المختار لا ينتمي إلى هذا الفريق.",
    ),
    "errorRoundNotFinished": MessageLookupByLibrary.simpleMessage(
      "يجب إنهاء جميع مباريات هذه الجولة أولًا.",
    ),
    "errorSaveFailed": MessageLookupByLibrary.simpleMessage(
      "تعذر الحفظ. حاول مرة أخرى.",
    ),
    "errorTeamCountNotPowerOfTwo": MessageLookupByLibrary.simpleMessage(
      "تحتاج بطولة خروج المغلوب إلى 2 أو 4 أو 8 أو 16… فرق.",
    ),
    "errorWinnerMissing": MessageLookupByLibrary.simpleMessage(
      "يجب اختيار الفائز في هذه المباراة.",
    ),
    "exportFailed": MessageLookupByLibrary.simpleMessage(
      "فشل التصدير. حاول مرة أخرى.",
    ),
    "exportTournament": MessageLookupByLibrary.simpleMessage("تصدير البطولة"),
    "exporting": MessageLookupByLibrary.simpleMessage("جارٍ التصدير…"),
    "failedGenerateSchedule": MessageLookupByLibrary.simpleMessage(
      "فشل إنشاء جدول المباريات.",
    ),
    "failedToLoadPlayers": MessageLookupByLibrary.simpleMessage(
      "فشل تحميل اللاعبين.",
    ),
    "failedToLoadTeams": MessageLookupByLibrary.simpleMessage(
      "فشل تحميل الفرق.",
    ),
    "failedToSaveGoal": MessageLookupByLibrary.simpleMessage("فشل حفظ الهدف."),
    "finish": MessageLookupByLibrary.simpleMessage("إنهاء"),
    "finishMatchMessage": MessageLookupByLibrary.simpleMessage(
      "ستُحتسب النتيجة في الترتيب وقائمة الهدافين.",
    ),
    "finishMatchTitle": MessageLookupByLibrary.simpleMessage("إنهاء المباراة؟"),
    "finished": MessageLookupByLibrary.simpleMessage("انتهت"),
    "generateDraw": MessageLookupByLibrary.simpleMessage("إنشاء القرعة"),
    "generateSchedule": MessageLookupByLibrary.simpleMessage(
      "إنشاء جدول المباريات",
    ),
    "generating": MessageLookupByLibrary.simpleMessage("جارٍ إنشاء الجدول..."),
    "goalDifference": MessageLookupByLibrary.simpleMessage("الفارق"),
    "goals": MessageLookupByLibrary.simpleMessage("الأهداف"),
    "goalsAgainst": MessageLookupByLibrary.simpleMessage("عليه"),
    "goalsCount": m4,
    "goalsFor": MessageLookupByLibrary.simpleMessage("له"),
    "greetingUser": m5,
    "homeAndAway": MessageLookupByLibrary.simpleMessage("ذهاب وإياب"),
    "homeAndAwayEnglish": MessageLookupByLibrary.simpleMessage("ذهاب وإياب"),
    "increaseBy": m6,
    "invalidMatchId": MessageLookupByLibrary.simpleMessage(
      "معرّف المباراة غير صالح.",
    ),
    "invalidPlayerAge": MessageLookupByLibrary.simpleMessage(
      "يجب أن يكون العمر بين 1 و99.",
    ),
    "knockout": MessageLookupByLibrary.simpleMessage("الإقصاء المباشر"),
    "knockoutDrawPreview": MessageLookupByLibrary.simpleMessage(
      "معاينة قرعة خروج المغلوب",
    ),
    "knockoutTeamCountHint": m7,
    "knockoutTeamCountReady": m8,
    "leader": MessageLookupByLibrary.simpleMessage("المتصدر"),
    "loading": MessageLookupByLibrary.simpleMessage("جارٍ التحميل..."),
    "lost": MessageLookupByLibrary.simpleMessage("خسر"),
    "matchDetails": MessageLookupByLibrary.simpleMessage("تفاصيل المباراة"),
    "matchFinished": MessageLookupByLibrary.simpleMessage("تم إنهاء المباراة."),
    "matchFormat": MessageLookupByLibrary.simpleMessage("نظام المباريات"),
    "matchIdMissing": MessageLookupByLibrary.simpleMessage(
      "معرّف المباراة غير موجود.",
    ),
    "matchReopened": MessageLookupByLibrary.simpleMessage(
      "تمت إعادة فتح المباراة.",
    ),
    "matchStatusNotChanged": MessageLookupByLibrary.simpleMessage(
      "لم تتغير حالة المباراة. يرجى التحديث.",
    ),
    "matches": MessageLookupByLibrary.simpleMessage("المباريات"),
    "matchesCount": m9,
    "matchesPlayed": MessageLookupByLibrary.simpleMessage("المباريات الملعوبة"),
    "minute": MessageLookupByLibrary.simpleMessage("الدقيقة"),
    "nextRoundCreated": MessageLookupByLibrary.simpleMessage(
      "تم إنشاء مباريات الدور التالي بنجاح.",
    ),
    "nextRoundCreationFailed": MessageLookupByLibrary.simpleMessage(
      "تعذر إنشاء الدور التالي.",
    ),
    "nextRoundMessage": MessageLookupByLibrary.simpleMessage(
      "تأهلت الفرق التالية. هل تريد إنشاء هذه المباريات؟",
    ),
    "nextRoundTitle": MessageLookupByLibrary.simpleMessage("الدور التالي"),
    "noGoalsRecordedYet": MessageLookupByLibrary.simpleMessage(
      "لم يتم تسجيل أي أهداف حتى الآن.",
    ),
    "noGoalsScoredYet": MessageLookupByLibrary.simpleMessage(
      "لم يتم تسجيل أي أهداف حتى الآن.",
    ),
    "noMatchesYet": MessageLookupByLibrary.simpleMessage(
      "لا توجد مباريات حتى الآن",
    ),
    "noPlayerMatches": MessageLookupByLibrary.simpleMessage(
      "لا يوجد لاعب يطابق بحثك",
    ),
    "noPlayersYet": MessageLookupByLibrary.simpleMessage(
      "لا يوجد لاعبون حتى الآن",
    ),
    "noStandingsYet": MessageLookupByLibrary.simpleMessage(
      "لا يوجد ترتيب حتى الآن",
    ),
    "noTeamMatches": MessageLookupByLibrary.simpleMessage(
      "لا يوجد فريق يطابق بحثك",
    ),
    "noTeamYet": MessageLookupByLibrary.simpleMessage("لا توجد فرق حتى الآن"),
    "noTournamentYet": MessageLookupByLibrary.simpleMessage(
      "لا توجد بطولات حتى الآن!",
    ),
    "ok": MessageLookupByLibrary.simpleMessage("حسنًا"),
    "onboardingBack": MessageLookupByLibrary.simpleMessage("السابق"),
    "onboardingFormatsBody": MessageLookupByLibrary.simpleMessage(
      "أنشئ دوريًا (ذهابًا فقط أو ذهابًا وإيابًا) أو كأسًا بنظام الإقصاء المباشر. أضف فرقك وسيُنشأ جدول المباريات تلقائيًا.",
    ),
    "onboardingFormatsTitle": MessageLookupByLibrary.simpleMessage(
      "دوريات وكؤوس",
    ),
    "onboardingNameBody": MessageLookupByLibrary.simpleMessage(
      "سنستخدمه للترحيب بك، ويمكنك تغييره لاحقًا من الشاشة الرئيسية.",
    ),
    "onboardingNameTitle": MessageLookupByLibrary.simpleMessage("ما اسمك؟"),
    "onboardingNext": MessageLookupByLibrary.simpleMessage("التالي"),
    "onboardingPageLabel": m10,
    "onboardingSkip": MessageLookupByLibrary.simpleMessage("تخطٍّ"),
    "onboardingStart": MessageLookupByLibrary.simpleMessage("لنبدأ"),
    "onboardingStatsBody": MessageLookupByLibrary.simpleMessage(
      "سجّل النتائج وأسماء الهدافين، ويتحدّث جدول الترتيب وشجرة الأدوار وقائمة الهدافين تلقائيًا.",
    ),
    "onboardingStatsTitle": MessageLookupByLibrary.simpleMessage(
      "النتائج والإحصائيات",
    ),
    "onboardingWelcomeBody": MessageLookupByLibrary.simpleMessage(
      "نظّم بطولات كرة القدم بلمسات قليلة. كل البيانات تبقى على هاتفك والتطبيق يعمل بدون إنترنت.",
    ),
    "onboardingWelcomeTitle": MessageLookupByLibrary.simpleMessage(
      "مرحبًا بك في مدير الدوري",
    ),
    "oneLeg": MessageLookupByLibrary.simpleMessage(
      "مباراة واحدة بين كل فريقين",
    ),
    "pageHomeTitle": MessageLookupByLibrary.simpleMessage("مدير الدوري"),
    "played": MessageLookupByLibrary.simpleMessage("لعب"),
    "player": MessageLookupByLibrary.simpleMessage("اللاعب"),
    "playerAge": m11,
    "playerAgeOptional": MessageLookupByLibrary.simpleMessage(
      "العمر (اختياري)",
    ),
    "playerAgeText": MessageLookupByLibrary.simpleMessage("العمر"),
    "playerHasGoals": MessageLookupByLibrary.simpleMessage(
      "هذا اللاعب لديه أهداف مسجلة، ولا يمكن حذفه.",
    ),
    "playerName": MessageLookupByLibrary.simpleMessage("اسم اللاعب"),
    "playerNameRequired": MessageLookupByLibrary.simpleMessage(
      "اسم اللاعب مطلوب.",
    ),
    "players": MessageLookupByLibrary.simpleMessage("اللاعبون"),
    "playersCount": m12,
    "playersTotal": m13,
    "pleaseSelectPlayer": MessageLookupByLibrary.simpleMessage(
      "يرجى اختيار لاعب.",
    ),
    "pleaseSelectTeam": MessageLookupByLibrary.simpleMessage(
      "يرجى اختيار فريق.",
    ),
    "pleaseTryAgain": MessageLookupByLibrary.simpleMessage(
      "يرجى المحاولة مرة أخرى.",
    ),
    "points": MessageLookupByLibrary.simpleMessage("النقاط"),
    "refresh": MessageLookupByLibrary.simpleMessage("تحديث"),
    "reloadTournaments": MessageLookupByLibrary.simpleMessage(
      "إعادة تحميل البطولات",
    ),
    "reopen": MessageLookupByLibrary.simpleMessage("إعادة فتح"),
    "reopenMatchBeforeAddingGoals": MessageLookupByLibrary.simpleMessage(
      "أعد فتح المباراة قبل إضافة الأهداف.",
    ),
    "reopenMatchMessage": MessageLookupByLibrary.simpleMessage(
      "ستصبح هذه المباراة قابلة للتعديل مرة أخرى.",
    ),
    "reopenMatchTitle": MessageLookupByLibrary.simpleMessage(
      "إعادة فتح المباراة؟",
    ),
    "reopenMatchWithLaterRoundsMessage": MessageLookupByLibrary.simpleMessage(
      "إعادة فتح هذه المباراة ستؤدي إلى حذف جميع المباريات المجدولة في الأدوار اللاحقة، بما في ذلك أهدافها ونتائجها المسجلة. هل تريد المتابعة؟",
    ),
    "reshuffle": MessageLookupByLibrary.simpleMessage("إعادة القرعة"),
    "retry": MessageLookupByLibrary.simpleMessage("إعادة المحاولة"),
    "reviewFirstRound": MessageLookupByLibrary.simpleMessage(
      "راجع مواجهات الجولة الأولى قبل تأكيد القرعة.",
    ),
    "roundCompleted": MessageLookupByLibrary.simpleMessage("مكتملة"),
    "roundFinishedReadyForNext": m14,
    "roundInProgress": MessageLookupByLibrary.simpleMessage("جارية"),
    "roundTitle": m15,
    "roundUpcoming": MessageLookupByLibrary.simpleMessage("قادمة"),
    "saveChanges": MessageLookupByLibrary.simpleMessage("حفظ التغييرات"),
    "saveGoal": MessageLookupByLibrary.simpleMessage("حفظ الهدف"),
    "scheduleAlreadyGenerated": MessageLookupByLibrary.simpleMessage(
      "تم إنشاء جدول المباريات بالفعل",
    ),
    "scheduled": MessageLookupByLibrary.simpleMessage("مجدولة"),
    "searchPlayers": MessageLookupByLibrary.simpleMessage("البحث عن لاعب"),
    "searchTeams": MessageLookupByLibrary.simpleMessage("البحث عن فريق"),
    "searchTeamsHint": MessageLookupByLibrary.simpleMessage(
      "ابحث عن فريق أو رتّب الفرق",
    ),
    "selectPlayer": MessageLookupByLibrary.simpleMessage("اختر لاعبًا"),
    "selectTeamFirst": MessageLookupByLibrary.simpleMessage(
      "اختر فريقًا أولًا",
    ),
    "selectWinnerMessage": MessageLookupByLibrary.simpleMessage(
      "انتهت المباراة بالتعادل. اختر الفريق المتأهل إلى الجولة القادمة.",
    ),
    "selectWinnerTitle": MessageLookupByLibrary.simpleMessage(
      "اختيار الفريق الفائز",
    ),
    "singleRound": MessageLookupByLibrary.simpleMessage("ذهاب فقط"),
    "sortAdded": MessageLookupByLibrary.simpleMessage("حسب ترتيب الإضافة"),
    "sortFewestPlayers": MessageLookupByLibrary.simpleMessage(
      "الأقل لاعبين أولاً",
    ),
    "sortMostPlayers": MessageLookupByLibrary.simpleMessage(
      "الأكثر لاعبين أولاً",
    ),
    "sortTeams": MessageLookupByLibrary.simpleMessage("ترتيب"),
    "standings": MessageLookupByLibrary.simpleMessage("الترتيب"),
    "standingsLegend": MessageLookupByLibrary.simpleMessage(
      "ل: لعب  ف: فاز  ت: تعادل  خ: خسر\nله: أهداف له  عليه: أهداف عليه  ف.أ: فارق الأهداف  ن: النقاط",
    ),
    "standingsTable": MessageLookupByLibrary.simpleMessage("جدول الترتيب"),
    "switchToDarkMode": MessageLookupByLibrary.simpleMessage(
      "التبديل إلى الوضع الداكن",
    ),
    "switchToLightMode": MessageLookupByLibrary.simpleMessage(
      "التبديل إلى الوضع الفاتح",
    ),
    "team": MessageLookupByLibrary.simpleMessage("الفريق"),
    "teamName": MessageLookupByLibrary.simpleMessage("اسم الفريق"),
    "teamNameRequired": MessageLookupByLibrary.simpleMessage(
      "يرجى إدخال اسم الفريق.",
    ),
    "teams": MessageLookupByLibrary.simpleMessage("الفرق"),
    "teamsCount": m16,
    "teamsTapHint": MessageLookupByLibrary.simpleMessage(
      "اضغط على الفريق لعرض لاعبيه",
    ),
    "teamsTotal": m17,
    "topScorerTitle": MessageLookupByLibrary.simpleMessage("متصدر الهدافين"),
    "topScorers": MessageLookupByLibrary.simpleMessage("الهدافون"),
    "tournamentCompleted": MessageLookupByLibrary.simpleMessage(
      "انتهت البطولة!",
    ),
    "tournamentIdMissing": MessageLookupByLibrary.simpleMessage(
      "معرّف البطولة غير موجود.",
    ),
    "tournamentsCount": m18,
    "unexpectedError": MessageLookupByLibrary.simpleMessage(
      "حدث خطأ غير متوقع.",
    ),
    "unknown": MessageLookupByLibrary.simpleMessage("غير معروف"),
    "unknownPlayer": MessageLookupByLibrary.simpleMessage("لاعب غير معروف"),
    "unknownTeam": MessageLookupByLibrary.simpleMessage("فريق غير معروف"),
    "updateGoal": MessageLookupByLibrary.simpleMessage("تحديث الهدف"),
    "updateMatchStatusFailed": MessageLookupByLibrary.simpleMessage(
      "تعذر تحديث حالة المباراة.",
    ),
    "updatePlayerFailed": MessageLookupByLibrary.simpleMessage(
      "تعذر تحديث اللاعب. حاول مجددًا.",
    ),
    "userNameRequired": MessageLookupByLibrary.simpleMessage(
      "يرجى إدخال اسمك.",
    ),
    "vs": MessageLookupByLibrary.simpleMessage("ضد"),
    "won": MessageLookupByLibrary.simpleMessage("فاز"),
    "yourName": MessageLookupByLibrary.simpleMessage("اسمك"),
    "yourTournaments": MessageLookupByLibrary.simpleMessage("بطولاتك"),
  };
}
