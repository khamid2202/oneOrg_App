// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Uzbek (`uz`).
class AppLocalizationsUz extends AppLocalizations {
  AppLocalizationsUz([String locale = 'uz']) : super(locale);

  @override
  String get language => 'Til';

  @override
  String get mySchedule => 'Mening jadvalim';

  @override
  String get today => 'Bugun';

  @override
  String get retry => 'Qayta urinish';

  @override
  String get loadLessonsFailed =>
      'Darslarni yuklab bo‘lmadi. Qayta urinib ko‘ring.';

  @override
  String noLessonsOn(String date) {
    return '$date kuni darsingiz yo‘q.';
  }

  @override
  String nowFor(String duration) {
    return 'Hozir · $duration';
  }

  @override
  String durationMinutes(int minutes) {
    return '$minutes daq';
  }

  @override
  String durationHours(int hours) {
    return '$hours soat';
  }

  @override
  String durationHoursMinutes(int hours, int minutes) {
    return '$hours soat $minutes daq';
  }

  @override
  String get substitution => 'O‘rinbosarlik';

  @override
  String get cancelled => 'Bekor qilingan';

  @override
  String get meeting => 'Yig‘ilish';

  @override
  String get untitled => 'Nomsiz';

  @override
  String periodShort(int number) {
    return '$number-d';
  }

  @override
  String get noLessonRecord =>
      'Bu sanada baholash uchun dars yozuvi yo‘q: e’lon qilingan jadval boshlanishidan oldin, bayram kuni yoki hali yaratilmagan.';

  @override
  String get attendance => 'Davomat';

  @override
  String get scores => 'Baholar';

  @override
  String get present => 'Bor';

  @override
  String get late => 'Kechikdi';

  @override
  String get absent => 'Yo‘q';

  @override
  String get excused => 'Sababli';

  @override
  String get presentShort => 'B';

  @override
  String get lateShort => 'K';

  @override
  String get absentShort => 'Y';

  @override
  String get excusedShort => 'S';

  @override
  String minutesShort(int minutes) {
    return '${minutes}d';
  }

  @override
  String get minutesHint => 'daq';

  @override
  String get materials => 'Daftar';

  @override
  String get homeworkDone => 'Vazifa bor';

  @override
  String get homework => 'To\'g\'ri';

  @override
  String get activity => 'Faollik';

  @override
  String get notes => 'Konspekt';

  @override
  String get next => 'Keyingi';

  @override
  String get saveAndNext => 'Saqlash va keyingi';

  @override
  String get save => 'Saqlash';

  @override
  String get skip => 'O‘tkazib yuborish';

  @override
  String get saved => 'Saqlangan';

  @override
  String get attendanceSaved => 'Davomat saqlandi';

  @override
  String get scoresSaved => 'Baholar saqlandi';

  @override
  String studentsCount(int count) {
    return '$count o‘quvchi';
  }

  @override
  String addMinutesForLate(int count) {
    return '$count kechikkan uchun daqiqa kiriting';
  }

  @override
  String needFixing(int count) {
    return '$count tasini tuzatish kerak';
  }

  @override
  String toSave(int count) {
    return '$count ta saqlanadi';
  }

  @override
  String get fixHighlightedRows => 'Avval belgilangan qatorlarni tuzating';

  @override
  String get lessonCancelledBanner =>
      'Bu dars bekor qilingan; baholarni o‘zgartirib bo‘lmaydi.';

  @override
  String lessonCancelledReasonBanner(String reason) {
    return 'Bu dars bekor qilingan ($reason); baholarni o‘zgartirib bo‘lmaydi.';
  }

  @override
  String get windowClosedBanner =>
      'Baholarni darsdan keyin 3 kun ichida, shanba 18:00 gacha o‘zgartirish mumkin. Tuzatish uchun administratorga murojaat qiling.';

  @override
  String get noStudents => 'Bu sanada sinfda o‘quvchi yo‘q.';

  @override
  String get unsavedTitle => 'Saqlanmagan o‘zgarishlar';

  @override
  String get unsavedBody => 'O‘zgarishlarni saqlamasdan chiqasizmi?';

  @override
  String get stay => 'Qolish';

  @override
  String get leave => 'Chiqish';

  @override
  String get commentHint => 'Izoh';

  @override
  String get whyBelow40 => 'Nega 40 dan past? (majburiy)';

  @override
  String get noteOptional => 'Izoh (sabab tanlansa ixtiyoriy)';

  @override
  String get foldAll => 'Hammasini yig‘ish';

  @override
  String get unfoldAll => 'Hammasini ochish';

  @override
  String get uploads => 'Yuklashlar';

  @override
  String get offlinePrepareLessons =>
      'Darslarni oflayn ishlatish uchun yuklab olish';

  @override
  String get offlinePreparingLessons =>
      'Darslar oflayn foydalanish uchun tayyorlanmoqda…';

  @override
  String get offlinePackMissing =>
      'Internet yo‘q joyga borishdan oldin bugungi va keyingi o‘quv kunini yuklab oling.';

  @override
  String offlinePackReady(int count, String date, String time) {
    return 'Oflayn nusxa: $date gacha $count ta dars, oxirgi sinxronlash $time.';
  }

  @override
  String get tryNow => 'Hozir urinish';

  @override
  String notAccepted(String reason) {
    return 'Qabul qilinmadi: $reason';
  }

  @override
  String waitingForConnection(int tries) {
    return 'Aloqa kutilmoqda ($tries urinish)';
  }

  @override
  String get discard => 'O‘chirish';

  @override
  String get behavior => 'Xulq';

  @override
  String waitingToUpload(int count) {
    return '$count ta yuklanishi kutilmoqda';
  }

  @override
  String notAcceptedCount(int count) {
    return '$count ta qabul qilinmadi';
  }

  @override
  String signOutUnsent(int count) {
    return '$count ta saqlangan ma’lumot hali shu telefonda. Chiqsangiz, ular yo‘qoladi.';
  }

  @override
  String get home => 'Bosh sahifa';

  @override
  String get schedule => 'Jadvalim';

  @override
  String get classShort => 'Sinf';

  @override
  String get myClass => 'Mening sinfim';

  @override
  String get grades => 'Baholar';

  @override
  String get exams => 'Imtihonlar';

  @override
  String get timetable => 'Dars jadvali';

  @override
  String get rewards => 'Mukofotlar';

  @override
  String get colleagues => 'Hamkasblar';

  @override
  String get pointReport => 'Ballar hisoboti';

  @override
  String get profile => 'Profil';

  @override
  String hiName(String name) {
    return 'Salom, $name';
  }

  @override
  String lessonsExamsCount(int lessons, int exams) {
    return 'Darslar: $lessons · Imtihonlar: $exams';
  }

  @override
  String get loadFailed => 'Yuklab boʻlmadi. Internetni tekshiring.';

  @override
  String get noClassesYet => 'Sizga hali sinf biriktirilmagan.';

  @override
  String get noGradesYet => 'Hali baholar yoʻq.';

  @override
  String get all => 'Hammasi';

  @override
  String get student => 'Oʻquvchi';

  @override
  String get averageShort => 'Oʻrt';

  @override
  String get examsShort => 'Imt.';

  @override
  String get reportStudent => 'Oʻquvchi hisoboti';

  @override
  String get reportShort => 'Hisobot';

  @override
  String get markTab => 'Belgilash';

  @override
  String get historyTab => 'Tarix';

  @override
  String get statisticsTab => 'Statistika';

  @override
  String get stepWho => 'Kim';

  @override
  String get stepWhatKind => 'Qanday';

  @override
  String get stepWhy => 'Nima uchun';

  @override
  String get searchAnyStudent => 'Istalgan oʻquvchini qidiring…';

  @override
  String get otherClass => 'Boshqa sinf…';

  @override
  String get mine => 'meniki';

  @override
  String get selectAll => 'Hammasini tanlash';

  @override
  String get unselectAll => 'Tanlovni bekor qilish';

  @override
  String get tapStudentsFirst => 'Avval oʻquvchilarni tanlang';

  @override
  String nextWho(String who) {
    return 'Keyingi · $who';
  }

  @override
  String get pickOneAbove => 'Yuqoridan birini tanlang';

  @override
  String get pickReasonOrComment => 'Sabab tanlang yoki izoh yozing';

  @override
  String saveForWho(String who) {
    return '$who uchun saqlash';
  }

  @override
  String savedForWho(String who) {
    return '$who uchun saqlandi';
  }

  @override
  String get seeInHistory => 'Tarixda koʻrish';

  @override
  String get markMore => 'Yana belgilash';

  @override
  String markMoreIn(String cls) {
    return '$cls sinfida yana belgilash';
  }

  @override
  String get back => 'Orqaga';

  @override
  String get positive => 'Ijobiy';

  @override
  String get needsAttention => 'Eʼtibor kerak';

  @override
  String get positiveDetail => 'Maqtovga loyiq ish';

  @override
  String get negativeDetail => 'Ustida ishlash kerak boʻlgan narsa';

  @override
  String get addCommentOptional => 'Izoh qoʻshing (ixtiyoriy)';

  @override
  String get noStudentNamed => 'Bunday ismli oʻquvchi yoʻq.';

  @override
  String get noStudentsInClass => 'Bu sinfda oʻquvchilar yoʻq.';

  @override
  String get loadingStudents => 'Oʻquvchilar yuklanmoqda…';

  @override
  String acrossSchool(int count) {
    return 'Maktab boʻyicha $count ta';
  }

  @override
  String get studentOrClass => 'Oʻquvchi yoki sinf';

  @override
  String get noFilterMatches => 'Bu filtrlarga mos narsa yoʻq.';

  @override
  String get noBehaviorMarks => 'Hali xulq belgilari yoʻq.';

  @override
  String get from => 'Dan';

  @override
  String get to => 'Gacha';

  @override
  String get total => 'Jami';

  @override
  String get byClass => 'Sinflar boʻyicha';

  @override
  String get byWeek => 'Haftalar boʻyicha';

  @override
  String get commonReasons => 'Koʻp uchraydigan sabablar';

  @override
  String get noMarksForPeriod => 'Bu davr uchun belgilar yoʻq.';

  @override
  String get myPlan => 'Mening rejam';

  @override
  String get myPoints => 'Mening ballarim';

  @override
  String get myFundings => 'Mening jamg‘armam';

  @override
  String get teachingTools => 'Dars vositalari';

  @override
  String get teachingShort => 'Dars';

  @override
  String get thisMonth => 'Shu oy';

  @override
  String get last30Days => 'Oxirgi 30 kun';

  @override
  String get thisYear => 'Shu yil';

  @override
  String get moreFilters => 'Boshqa filtrlar';

  @override
  String get allCategories => 'Barcha toifalar';

  @override
  String historyCount(int count) {
    return 'Tarix ($count)';
  }

  @override
  String inThisPeriod(String amount) {
    return 'Shu davrda $amount';
  }

  @override
  String get noPointsYet =>
      'Sizga berilgan yoki olib tashlangan ballar shu yerda ko‘rinadi.';

  @override
  String get nothingInPeriod => 'Bu davrda hech narsa yo‘q.';

  @override
  String get noSavingsYet => 'Jamg‘armangiz shu yerda ko‘rinadi.';

  @override
  String get showAmounts => 'Summalarni ko‘rsatish';

  @override
  String get hideAmounts => 'Summalarni yashirish';

  @override
  String get currencySom => 'so‘m';

  @override
  String get received => 'Kirim';

  @override
  String get withdrawn => 'Chiqim';

  @override
  String get balance => 'Qoldiq';

  @override
  String get addMilestone => 'Bosqich qo‘shish';

  @override
  String get editMilestone => 'Bosqichni tahrirlash';

  @override
  String get milestones => 'Bosqichlar';

  @override
  String get noPlanYet =>
      'Hali reja yo‘q. Yilni bosqichlarga bo‘ling va bajarganingizni belgilab boring.';

  @override
  String get noMilestonesWithStatus => 'Bu holatda hech narsa yo‘q.';

  @override
  String get planNotStarted => 'Boshlanmagan';

  @override
  String get planInProgress => 'Jarayonda';

  @override
  String get planDone => 'Bajarildi';

  @override
  String get planPostponed => 'Qoldirildi';

  @override
  String get planCancelled => 'Bekor qilindi';

  @override
  String get overdue => 'Muddati o‘tgan';

  @override
  String get priority => 'Muhimlik';

  @override
  String get priorityLow => 'Past';

  @override
  String get priorityMedium => 'O‘rtacha';

  @override
  String get priorityHigh => 'Yuqori';

  @override
  String get priorityUrgent => 'Shoshilinch';

  @override
  String get status => 'Holat';

  @override
  String get category => 'Toifa';

  @override
  String get categoryCurriculum => 'O‘quv dasturi';

  @override
  String get categoryLesson => 'Dars';

  @override
  String get categoryExam => 'Imtihon';

  @override
  String get categoryMeeting => 'Yig‘ilish';

  @override
  String get categoryAdministrative => 'Ma’muriy';

  @override
  String get categoryPersonal => 'Shaxsiy';

  @override
  String get categoryGeneral => 'Umumiy';

  @override
  String get starts => 'Boshlanishi';

  @override
  String get ends => 'Tugashi';

  @override
  String get milestoneTitleHint => 'Sarlavha, masalan: 1-chorak algebra';

  @override
  String get addFiles => 'Fayl qo‘shish';

  @override
  String fileTooBig(String name) {
    return '$name hajmi 10 MB dan katta';
  }

  @override
  String get milestoneNeedsTitle => 'Bosqichga sarlavha bering';

  @override
  String get endBeforeStart =>
      'Tugash sanasi boshlanishidan oldin bo‘lishi mumkin emas';

  @override
  String get milestoneAdded => 'Bosqich qo‘shildi';

  @override
  String get milestoneUpdated => 'Bosqich yangilandi';

  @override
  String get milestoneDeleted => 'Bosqich o‘chirildi';

  @override
  String get couldNotSaveMilestone => 'Bosqichni saqlab bo‘lmadi';

  @override
  String get couldNotDeleteMilestone => 'Bosqichni o‘chirib bo‘lmadi';

  @override
  String get planStatusFailed => 'Holatni yangilab bo‘lmadi';

  @override
  String get deleteMilestoneTitle => 'Bu bosqich o‘chirilsinmi?';

  @override
  String deleteMilestoneBody(String agenda) {
    return '\"$agenda\" va uning fayllari o‘chiriladi. Buni qaytarib bo‘lmaydi.';
  }

  @override
  String get cancel => 'Bekor qilish';

  @override
  String get delete => 'O‘chirish';

  @override
  String get soon => 'Tez orada';

  @override
  String get teamShuffle => 'Jamoalarga bo‘lish';

  @override
  String get namePicker => 'Ism tanlash';

  @override
  String get timer => 'Taymer';

  @override
  String get participation => 'Faollik';

  @override
  String get homeworkCheck => 'Uy vazifasi';

  @override
  String get balancedTeams => 'Teng jamoalar';

  @override
  String get seatingPlan => 'O‘tirish rejasi';

  @override
  String get done => 'Tayyor';

  @override
  String get absentQuestion => 'Kim yo‘q?';

  @override
  String get startOver => 'Qaytadan';

  @override
  String get fewerTeams => 'Kamroq jamoa';

  @override
  String get moreTeams => 'Ko‘proq jamoa';

  @override
  String get roles => 'Rollar';

  @override
  String get shuffle => 'Bo‘lish';

  @override
  String get again => 'Yana';

  @override
  String get teamRed => 'Qizil';

  @override
  String get teamBlue => 'Ko‘k';

  @override
  String get teamGreen => 'Yashil';

  @override
  String get teamYellow => 'Sariq';

  @override
  String get teamPurple => 'Binafsha';

  @override
  String get teamOrange => 'To‘q sariq';

  @override
  String get teamPink => 'Pushti';

  @override
  String get teamTeal => 'Moviy';

  @override
  String get roleLeader => 'Sardor';

  @override
  String get roleTimekeeper => 'Vaqt nazoratchisi';

  @override
  String get roleRecorder => 'Kotib';

  @override
  String get roleReporter => 'Taqdimotchi';

  @override
  String get roleChecker => 'Tekshiruvchi';

  @override
  String get roleEncourager => 'Ruhlantiruvchi';

  @override
  String get roleMaterials => 'Materiallar';

  @override
  String get roleQuestioner => 'Savol beruvchi';

  @override
  String get roleHelper => 'Yordamchi';

  @override
  String get oneMinuteLess => 'Bir daqiqa kam';

  @override
  String get oneMinuteMore => 'Bir daqiqa ko‘p';

  @override
  String get pause => 'Pauza';

  @override
  String get start => 'Boshlash';

  @override
  String get reset => 'Qayta o‘rnatish';

  @override
  String get comingSoon => 'Tez orada';

  @override
  String get comingSoonBody => 'Ilovaning bu qismi hali tayyor emas.';

  @override
  String get search => 'Qidirish';

  @override
  String get notifications => 'Bildirishnomalar';

  @override
  String get searchHint => 'Sahifalar, o‘quvchilar, kodlar…';

  @override
  String get searchPagesHint => 'Ilovadan qidirish…';

  @override
  String get searchSuggested => 'Tavsiya';

  @override
  String get searchPages => 'Sahifalar';

  @override
  String get searchPeople => 'Odamlar';

  @override
  String searchFound(int count) {
    return '$count ta topildi';
  }

  @override
  String searchMinChars(int count) {
    return 'Odamlarni qidirish uchun $count ta harf yozing';
  }

  @override
  String searchNothing(String query) {
    return '“$query” bo‘yicha hech narsa topilmadi';
  }

  @override
  String get searchNothingBody =>
      'Boshqacha yozib ko‘ring, o‘quvchi kodi yoki sahifa nomini kiriting.';

  @override
  String get searchNothingPagesBody =>
      'Sahifa uchun boshqa so‘z yozib ko‘ring.';

  @override
  String get searchShowMore => 'Yana ko‘rsatish';

  @override
  String get searchLeft => 'Ketgan';

  @override
  String searchGrade(int grade) {
    return '$grade-sinf';
  }

  @override
  String get searchFailed => 'Odamlarni qidirib bo‘lmadi.';

  @override
  String colleaguesActive(int count) {
    return '$count ta faol hamkasb';
  }

  @override
  String get colleaguesNone => 'Hamkasblar topilmadi.';

  @override
  String get colleaguesNoneMatching => 'Qidiruv bo‘yicha hamkasb topilmadi.';

  @override
  String get colleaguesNoPhone => 'Telefon raqami yo‘q';

  @override
  String colleaguesCall(String name) {
    return '${name}ga qo‘ng‘iroq';
  }

  @override
  String colleaguesMessage(String name) {
    return '${name}ga SMS';
  }

  @override
  String get colleaguesCopied => 'Raqam nusxalandi';

  @override
  String get colleaguesCantCall => 'Telefon ilovasini ochib bo‘lmadi.';

  @override
  String get colleaguesLoadFailed => 'Hamkasblarni yuklab bo‘lmadi.';

  @override
  String get clearSearch => 'Qidiruvni tozalash';

  @override
  String get resetFilters => 'Filtrlarni tozalash';

  @override
  String pointsFor(String date) {
    return '$date uchun';
  }

  @override
  String get pointsEdited => 'tahrirlangan';

  @override
  String get pointsRefreshFailed => 'Ballarni yangilab bo‘lmadi.';

  @override
  String get pointsWiderPeriod => 'Kengroq davrni tanlang.';

  @override
  String get colleaguesSwipeCall => 'Qo‘ng‘iroq';

  @override
  String get colleaguesSwipeMessage => 'Xabar';

  @override
  String get classStudentsTab => 'O‘quvchilar';

  @override
  String get classGradesTab => 'Baholar';

  @override
  String get classBehaviorTab => 'Xulq';

  @override
  String classStudentCount(int count) {
    return '$count o‘quvchi';
  }

  @override
  String get classLeft => 'Ketgan';

  @override
  String get classPresent => 'O‘qiydi';

  @override
  String get classContacts => 'Kontaktlar';

  @override
  String get classNoContacts => 'Hali kontaktlar yo‘q.';

  @override
  String get classEditContacts => 'Kontaktlarni tahrirlash';

  @override
  String get classNoStudents => 'Bu sinfda o‘quvchilar yo‘q.';

  @override
  String get classNoHomeroom => 'Sinf biriktirilmagan';

  @override
  String get classNoHomeroomBody =>
      'Bu yil siz hech bir sinfning sinf rahbari emassiz.';

  @override
  String get classGradesNone => 'Hali baholar yo‘q';

  @override
  String get classGradesFailed => 'Baholarni yuklab bo‘lmadi.';

  @override
  String get classDaily => 'Kunlik';

  @override
  String get classGraded => 'Baholangan';

  @override
  String get classCatAttend => 'Davomat';

  @override
  String get classCatBooks => 'Kitob';

  @override
  String get classCatHomework => 'UV';

  @override
  String get classCatActive => 'Faollik';

  @override
  String get classCatNotes => 'Daftar';

  @override
  String get classBehaviorFailed => 'Xulqni yuklab bo‘lmadi.';

  @override
  String get classPositive => 'Ijobiy';

  @override
  String get classNeedsAttention => 'E’tibor kerak';

  @override
  String get classNoMarks => 'Hali belgilar yo‘q';

  @override
  String get classFilterAll => 'Hammasi';

  @override
  String classReports(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ta yozuv',
    );
    return '$_temp0';
  }

  @override
  String get classNoMatchingReports => 'Bu filtrga mos yozuv yo‘q.';

  @override
  String get trendWeek => 'Hafta';

  @override
  String get trendMonth => 'Oy';

  @override
  String get trendAllSubjects => 'Barcha fanlar';

  @override
  String get trendStudents => 'O‘quvchilar';

  @override
  String get trendSubjects => 'Fanlar';

  @override
  String get trendFailed => 'Dinamikani yuklab bo‘lmadi';

  @override
  String get trendFallingFirst => 'Avval pasayganlar';

  @override
  String get trendRisingFirst => 'Avval o‘sganlar';

  @override
  String gradeWithTeams(String className) {
    return '$className sinfini shu jamoalar bilan baholash';
  }

  @override
  String get annualPlan => 'Yillik reja';

  @override
  String get planGoals => 'Maqsadlar';

  @override
  String get annualPlansFailed => 'Rejalarni yuklab bo‘lmadi.';

  @override
  String get annualPlansNone =>
      'Hali yillik reja yo‘q. Yangisini tuzish uchun + ni bosing yoki .docx fayldan to‘ldiring.';

  @override
  String get annualPlanNoWeeks => 'Bu rejada hali haftalar yo‘q.';

  @override
  String annualPlanGrades(String grades) {
    return '$grades-sinflar';
  }

  @override
  String annualPlanClasses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ta sinf',
    );
    return '$_temp0';
  }

  @override
  String annualPlanWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hafta',
    );
    return '$_temp0';
  }

  @override
  String annualPlanSharedBy(String name) {
    return '$name ulashgan';
  }

  @override
  String get annualPlanShared => 'Kafedrangiz bilan ulashilgan';

  @override
  String get annualPlanThisWeek => 'Shu hafta';

  @override
  String get annualPlanObjectives => 'Maqsadlar';

  @override
  String get annualPlanHomework => 'Uy vazifasi';

  @override
  String notMarkedCount(int count) {
    return '$count ta belgilanmagan';
  }

  @override
  String get allMarked => 'Hammasi belgilandi';

  @override
  String get notMarked => 'belgilanmagan';

  @override
  String notFinished(int count) {
    return '$count ta tugallanmagan';
  }

  @override
  String scoreEveryCategory(int count) {
    return 'Avval $count ta oʻquvchining barcha toifalarini baholang';
  }

  @override
  String get oldGradingLesson =>
      'bu dars yangi baholashdan oldin belgilangan, shuning uchun eski toifalar ishlaydi';

  @override
  String get profileAccount => 'Hisob';

  @override
  String get profileApp => 'Ilova';

  @override
  String get profileEmail => 'Email';

  @override
  String get profilePhone => 'Telefon';

  @override
  String get profilePassword => 'Parol';

  @override
  String get profileSystem => 'Sozlamalar';

  @override
  String get profileSystemHint => 'Til, rang, mavzu';

  @override
  String get profileSuggestions => 'Takliflar';

  @override
  String get profileLogOut => 'Chiqish';

  @override
  String get profileNotSet => 'Kiritilmagan';

  @override
  String get profileContactTitle => 'Aloqa ma\'lumotlari';

  @override
  String get profileInvalidEmail => 'To\'g\'ri email kiriting';

  @override
  String get profileInvalidPhone => 'To\'g\'ri telefon raqam kiriting';

  @override
  String get profileContactSaved => 'Aloqa ma\'lumotlari yangilandi';

  @override
  String get profileContactFailed => 'Aloqa ma\'lumotlarini yangilab bo\'lmadi';

  @override
  String get suggestionsLead =>
      'G\'oyalar, muammolar, savollar — har birini o\'qiymiz.';

  @override
  String get suggestionsPrompt => 'Nimani yaxshilashimiz kerak?';

  @override
  String get suggestionsHint => 'Taklifingizni yozing…';

  @override
  String get suggestionsAnonymous => 'Anonim';

  @override
  String get suggestionsSend => 'Yuborish';

  @override
  String get suggestionsSentButton => 'Yuborildi';

  @override
  String get suggestionsSent => 'Yuborildi — rahmat!';

  @override
  String get suggestionsFailed => 'Yuborib bo\'lmadi. Qayta urinib ko\'ring.';

  @override
  String get edit => 'Tahrirlash';

  @override
  String get calendar => 'Kalendar';

  @override
  String get calToday => 'Bugun';

  @override
  String get calMonthView => 'Oy';

  @override
  String get calScheduleView => 'Roʻyxat';

  @override
  String get calNewEvent => 'Yangi tadbir';

  @override
  String get calEditEvent => 'Tadbirni tahrirlash';

  @override
  String get calEvents => 'Tadbirlar';

  @override
  String get calHolidays => 'Bayramlar';

  @override
  String get calTerms => 'Choraklar';

  @override
  String get calExams => 'Imtihonlar';

  @override
  String get calAllEvents => 'Barcha tadbirlar';

  @override
  String get calNothingOnDay => 'Bu kunda hech narsa yo\'q';

  @override
  String get calEvent => 'Tadbir';

  @override
  String get calHoliday => 'Bayram';

  @override
  String get calTermStarts => 'Chorak boshlanadi';

  @override
  String get calTermEnds => 'Chorak tugaydi';

  @override
  String get calExamPeriod => 'Imtihon davri';

  @override
  String get calAllDay => 'Kun bo\'yi';

  @override
  String get calCancelled => 'Bekor qilingan';

  @override
  String get calDraft => 'Qoralama';

  @override
  String get calCancelEvent => 'Tadbirni bekor qilish';

  @override
  String get calCancelEventQ => 'Tadbir bekor qilinsinmi?';

  @override
  String get calDeleteEventQ => 'Tadbir o\'chirilsinmi?';

  @override
  String get calEventCancelled => 'Tadbir bekor qilindi';

  @override
  String get calEventDeleted => 'Tadbir o\'chirildi';

  @override
  String get calChangeFailed => 'O\'zgarishni saqlab bo\'lmadi';

  @override
  String get calTitle => 'Nomi';

  @override
  String get calTitleRequired => 'Nomini kiriting';

  @override
  String get calCategory => 'Turkum';

  @override
  String get calLocation => 'Joy';

  @override
  String get calDescription => 'Tavsif';

  @override
  String get calAudience => 'Kimlar ko\'radi';

  @override
  String get calAddAudience => 'Qo\'shish';

  @override
  String get calAllStaff => 'Barcha xodimlar';

  @override
  String get calAllStudents => 'Barcha o\'quvchilar';

  @override
  String get calGrade => 'Sinf darajasi';

  @override
  String get calClass => 'Sinf';

  @override
  String get calRole => 'Rol';

  @override
  String get calDepartment => 'Kafedra';

  @override
  String get calSaveAsDraft => 'Qoralama sifatida saqlash';

  @override
  String get calNotify => 'Bildirishnoma yuborish';

  @override
  String get calCatGeneral => 'Umumiy';

  @override
  String get calCatCeremony => 'Marosim';

  @override
  String get calCatParentMeeting => 'Ota-onalar yig\'ilishi';

  @override
  String get calCatTrip => 'Sayohat';

  @override
  String get calCatSports => 'Sport';

  @override
  String get calCatCompetition => 'Musobaqa';

  @override
  String get calCatDeadline => 'Muddat';

  @override
  String get calCatStaff => 'Xodimlar';

  @override
  String get calCatOther => 'Boshqa';

  @override
  String get myLessonAnalysis => 'Dars tahlili natijalari';

  @override
  String get myAnalysisShort => 'Tahlilim';

  @override
  String get lessonAnalysis => 'Dars tahlili';

  @override
  String get laNoneYet =>
      'Hozircha tahlil yo\'q. Darsingiz tahlil qilinganda natijalar shu yerda chiqadi.';

  @override
  String get laTotalPoints => 'Jami ballar';

  @override
  String get laThisMonth => 'Shu oy';

  @override
  String get laLastMonth => 'O\'tgan oy';

  @override
  String get laAllTime => 'Butun vaqt';

  @override
  String get laAnalyses => 'Tahlillar';

  @override
  String get laLatest => 'Oxirgisi';

  @override
  String laNotesCount(int count) {
    return '$count ta izoh';
  }

  @override
  String get laNoNotes => 'Izoh yo\'q';

  @override
  String get laMyDepartment => 'Kafedram';

  @override
  String laAnalysedOf(int analysed, int total) {
    return '$total o\'qituvchidan $analysed tasi tahlil qilingan';
  }

  @override
  String laAnalysesCount(int count) {
    return '$count ta tahlil';
  }

  @override
  String get laNotAnalysed => 'Hali tahlil qilinmagan';

  @override
  String get laSortLast => 'Oxirgi tahlil';

  @override
  String get laSortMost => 'Eng ko\'p ball';

  @override
  String get laSortLeast => 'Eng kam ball';

  @override
  String get laSortName => 'Ism';

  @override
  String get laNewAnalysis => 'Yangi tahlil';

  @override
  String get laEditAnalysis => 'Tahlilni tahrirlash';

  @override
  String get laDeleteQ => 'Tahlil o\'chirilsinmi?';

  @override
  String get laDeleteBody => 'Uning ballari o\'qituvchidan qaytarib olinadi.';

  @override
  String get laDeleted => 'Tahlil o\'chirildi';

  @override
  String get laTeacher => 'O\'qituvchi';

  @override
  String get laLesson => 'Dars';

  @override
  String get laNoLessons => 'So\'nggi 60 kunda tahlil qilinadigan dars yo\'q.';

  @override
  String get laAnalysed => 'tahlil qilingan';

  @override
  String get laPoints => 'Ballar';

  @override
  String get laNotes => 'Izohlar';

  @override
  String get laChooseTeacher => 'O\'qituvchini tanlang';

  @override
  String get laChooseLesson => 'Darsni tanlang';

  @override
  String get laPointsWhole => 'Ball butun son bo\'lishi kerak';

  @override
  String get laSaved => 'Saqlandi';

  @override
  String get laSaveFailed => 'Tahlilni saqlab bo\'lmadi';

  @override
  String get myDepartment => 'Kafedram';

  @override
  String get deptNone => 'Siz kafedra rahbari emassiz.';

  @override
  String get deptHead => 'Rahbar';

  @override
  String get deptDeputy => 'O\'rinbosar';

  @override
  String deptCounts(int subjects, int members) {
    return '$subjects ta fan · $members ta a\'zo';
  }

  @override
  String get deptLessons => 'Darslar';

  @override
  String get deptAttendanceTaken => 'Davomat olingan';

  @override
  String get deptGradesEntered => 'Baholar kiritilgan';

  @override
  String get deptGrades => 'Baholar';

  @override
  String get deptAvgGrade => 'O\'rtacha baho';

  @override
  String get deptAttendance => 'Davomat';

  @override
  String get deptExamAvg => 'Imtihon o\'rtachasi';

  @override
  String get deptKpi => 'KPI';

  @override
  String get deptTeachers => 'O\'qituvchilar';

  @override
  String get deptSubjects => 'Fanlar';

  @override
  String get deptClasses => 'Sinflar';

  @override
  String get deptAllClasses => 'Barcha sinflar';

  @override
  String get deptMeetings => 'Yig\'ilishlar';

  @override
  String get deptMeetingsNone => 'Yig\'ilishlar yo\'q';

  @override
  String get deptMeetingNew => 'Yangi yig\'ilish';

  @override
  String get deptMeetingTitle => 'Nomi';

  @override
  String get deptMeetingLength => 'Darslar soni';

  @override
  String deptMeetingRemove(String title) {
    return '\"$title\" o\'chirilsinmi?';
  }

  @override
  String get deptMeetingRemoveBody => 'A\'zolarga xabar boradi.';

  @override
  String deptMeetingClashes(int count) {
    return 'Saqlandi · $count ta dars to\'qnashadi';
  }

  @override
  String get deptRemove => 'O\'chirish';

  @override
  String get deptSaveFailed => 'Saqlab bo\'lmadi';

  @override
  String get deptLabs => 'Laboratoriya';

  @override
  String deptLabWeek(String week) {
    return '$week-hafta';
  }

  @override
  String get deptLabThisWeek => 'Shu hafta';

  @override
  String get deptLabRoom => 'Laboratoriya xonasi';

  @override
  String get deptLabOnRequest => 'Sinfxona, jihoz so\'rov bo\'yicha';

  @override
  String get deptLabPractical => 'Sinfxonada amaliy mashg\'ulot';

  @override
  String get deptLabNone => 'Laboratoriyasiz';

  @override
  String get deptLabEveryWeek => 'Har hafta';

  @override
  String deptLabWeekOnly(String week) {
    return 'Faqat $week-hafta';
  }

  @override
  String get deptLabClash => 'Laboratoriya xonasida ikki dars';

  @override
  String get deptLabNoPeriods => 'Darslar vaqti yo\'q';

  @override
  String get deptLabNoLessons => 'Darslar yo\'q';

  @override
  String get deptObjectives => 'Dars maqsadlari';

  @override
  String deptObjectivesSummary(int weeks, int done, int total) {
    return '$weeks hafta · $done/$total bajarildi';
  }

  @override
  String get deptObjectivesNone => 'Bu davrda dars rejalarida maqsadlar yo\'q';

  @override
  String deptObjectiveTicked(int count) {
    return '$count ta darsda belgilangan';
  }

  @override
  String get deptObjectiveNotTicked => 'Hali darsda belgilanmagan';

  @override
  String deptGradesShort(String grades) {
    return '$grades-sinf';
  }

  @override
  String get cashier => 'Kassa';

  @override
  String get cashReview => 'Sababsiz xulq belgilari';

  @override
  String get cashSync => 'Baholarni sinxronlash';

  @override
  String get cashSyncFailed => 'Sinxronlab bo\'lmadi';

  @override
  String cashSyncedThrough(String date) {
    return '$date gacha sinxronlangan';
  }

  @override
  String get cashClasses => 'Sinflar';

  @override
  String get cashRanking => 'Maktab reytingi';

  @override
  String get cashSearch => 'O\'quvchi ismi';

  @override
  String get cashAmount => 'Miqdor';

  @override
  String get cashNote => 'Izoh';

  @override
  String get cashSpend => 'Sarflash';

  @override
  String get cashAdd => 'Qo\'shish';

  @override
  String get cashResetQ => 'Balans \$0 ga tushirilsinmi?';

  @override
  String get cashResetZero => '\$0 ga tushirish';

  @override
  String get cashHistory => 'Tarix';

  @override
  String get cashNoHistory => 'Hali tarix yo\'q';

  @override
  String get attendanceCheck => 'Davomat';

  @override
  String get attNotMarked => 'Belgilanmagan';

  @override
  String get attOnNow => 'Hozir';

  @override
  String get attMarked => 'Belgilangan';

  @override
  String get attLater => 'Keyinroq';

  @override
  String get attNoStudents => 'O\'quvchi yo\'q';

  @override
  String get attOnlyMissing => 'Faqat belgilanmagan darsli sinflar';

  @override
  String get attNoLessons => 'Bu kunda dars yo\'q';

  @override
  String get attAbsent => 'Kelmagan';

  @override
  String get attLate => 'Kechikkan';

  @override
  String get attStatistics => 'Davomat statistikasi';

  @override
  String get attThisWeek => 'Shu hafta';

  @override
  String get attThisMonth => 'Shu oy';

  @override
  String get attAttendanceRate => 'Davomat foizi';

  @override
  String get attPresent => 'Qatnashgan';

  @override
  String get attExcused => 'Uzrli';

  @override
  String get attByClass => 'Sinflar bo‘yicha';

  @override
  String get attByStudent => 'O‘quvchilar bo‘yicha';

  @override
  String get attNoMarks => 'Bu davrda davomat belgilanmagan';

  @override
  String get substitutions => 'Almashtirish';

  @override
  String get subNewAbsence => 'Yangi yo\'qlik';

  @override
  String get subNone => 'Bu ikki haftada almashtirish yo\'q';

  @override
  String get subNoLessonsYet =>
      'Hali dars belgilanmagan — darslarni almashtirish uchun yo\'qlikni bosing.';

  @override
  String subLessonsCount(int count) {
    return '$count ta dars';
  }

  @override
  String get subRemove => 'Olib tashlash';

  @override
  String get subRemoveQ => 'Almashtirish olib tashlansinmi?';

  @override
  String subRemoveBody(String lesson, String time) {
    return '$time dagi $lesson asl o\'qituvchisiga qaytadi. Hech kimga xabar berilmaydi.';
  }

  @override
  String get subRemoved => 'Almashtirish olib tashlandi';

  @override
  String get subCover => 'Almashtirish';

  @override
  String get subMerge => 'Birlashtirish';

  @override
  String get subCancel => 'Bekor qilish';

  @override
  String get subNext => 'Keyingi';

  @override
  String get subReasonSick => 'Kasal';

  @override
  String get subReasonPersonal => 'Shaxsiy';

  @override
  String get subReasonTrip => 'Xizmat safari';

  @override
  String get subReasonTraining => 'O\'quv';

  @override
  String subCoverFor(String name) {
    return '$name o\'rniga';
  }

  @override
  String get subNoAffected => 'Bu yo\'qlikda dars yo\'q.';

  @override
  String get subArranged => 'Allaqachon belgilangan';

  @override
  String get subPickEach => 'Har biriga o\'rinbosar yoki dars tanlang';

  @override
  String get subSaved => 'Almashtirishlar saqlandi';

  @override
  String get subBusy => 'band';

  @override
  String get subAbsent => 'yo\'q';

  @override
  String get subUnavailable => 'mavjud emas';

  @override
  String get subSubject => 'fan';

  @override
  String get subKnowsClass => 'sinfni biladi';

  @override
  String subCoversMonth(int count) {
    return 'oyiga $count ta';
  }

  @override
  String get subSubstitute => 'O\'rinbosar';

  @override
  String get subMergeWith => 'Qaysi dars bilan';

  @override
  String get subAssignAnyway => 'Baribir tayinlash';

  @override
  String get staffPoints => 'Xodim ballari';

  @override
  String get spAward => 'Ball berish';

  @override
  String get spAwardShort => 'Berish';

  @override
  String get spDeduct => 'Ayirish';

  @override
  String get spThisWeek => 'Shu hafta';

  @override
  String get spThisYear => 'Shu yil';

  @override
  String get spChooseRecipients => 'Kimga ekanini tanlang';

  @override
  String get spAllTeachers => 'Barcha o\'qituvchilar';

  @override
  String get spNoCategory => 'Turkumsiz';

  @override
  String get spNoteRequired => 'Izoh yozing';

  @override
  String spSaved(int count) {
    return '$count kishiga saqlandi';
  }

  @override
  String spSomeFailed(int count) {
    return '$count tasini saqlab bo\'lmadi';
  }

  @override
  String get fundings => 'Jamg\'armalar';

  @override
  String get fundNew => 'Yangi yozuv';

  @override
  String get fundNone => 'Hali jamg\'arma yo\'q';

  @override
  String get fundDeposits => 'Kirimlar';

  @override
  String get fundWithdrawals => 'Chiqimlar';

  @override
  String get fundBalance => 'Balans';

  @override
  String get fundDeposit => 'Kirim';

  @override
  String get fundWithdrawal => 'Chiqim';

  @override
  String get fundPerson => 'Xodim';

  @override
  String get fundAmountPositive => 'Noldan katta miqdor kiriting';

  @override
  String get lunchDuty => 'Tushlik navbatchiligi';

  @override
  String get tagLab => 'Laboratoriya darsi';

  @override
  String get tagAfter => 'Darsdan keyingi dars';

  @override
  String get updTitle => 'Yangiliklar';

  @override
  String get updNothingNew => 'Bu hafta yangilik yo‘q';

  @override
  String get updJustNow => 'hozirgina';

  @override
  String updMinutesAgo(int count) {
    return '$count daqiqa oldin';
  }

  @override
  String updHoursAgo(int count) {
    return '$count soat oldin';
  }

  @override
  String get updYesterday => 'kecha';

  @override
  String updDaysAgo(int count) {
    return '$count kun oldin';
  }

  @override
  String updPoints(String points) {
    return '$points ball';
  }

  @override
  String updTakenFrom(String name) {
    return '$name dan olindi';
  }

  @override
  String updAddedTo(String name) {
    return '$name ga qo‘shildi';
  }

  @override
  String get updUpcomingEvent => 'Yaqinda';

  @override
  String get updTomorrow => 'ertaga';

  @override
  String get dombitTooltip => 'O‘tgan hafta uchun Dombit \$ PDF';

  @override
  String get dombitFailed => 'PDF tayyorlab bo‘lmadi';

  @override
  String get updates => 'Yangiliklar';

  @override
  String get whatsNewPhotoZoomTitle => 'Kattalashtirish uchun rasmga bosing';

  @override
  String get whatsNewAttendanceTitle => 'Davomat statistikasi';

  @override
  String get whatsNewAttendanceBody =>
      'Sinflar va o‘quvchilar bo‘yicha davomat';

  @override
  String get whatsNewPasskeysTitle => 'Kirish kaliti bilan kiring';

  @override
  String get whatsNewPasskeysBody =>
      'Parol o‘rniga barmoq izi yoki yuzingizdan foydalaning';

  @override
  String get whatsNewPhotoZoomBody => 'Profil rasmlari toʻliq ochiladi';

  @override
  String get whatsNewGradingTitle => 'Yangi kundalik baholash';

  @override
  String get whatsNewGradingBody => 'Besh toifa, kechikish ball ayiradi';

  @override
  String get myAnalysis => 'Tahlillarim';

  @override
  String get tourReplay => 'Turni ko\'rish';

  @override
  String get tourSkip => 'O\'tkazib yuborish';

  @override
  String get tourFinish => 'Tugatish';

  @override
  String tourProgress(int current, int total) {
    return '$current / $total';
  }

  @override
  String tourWelcomeTitle(String name) {
    return 'Xush kelibsiz, $name!';
  }

  @override
  String get tourWelcomeBody =>
      'Ilovaning asosiy bo\'limlari bilan bir daqiqalik tanishuv. Uni o\'tkazib yuborib, istalgan vaqtda Profildan qayta ko\'rishingiz mumkin.';

  @override
  String get tourScheduleTitle => 'Kuningiz bir qarashda';

  @override
  String get tourScheduleBody =>
      'Bugungi darslar va yig\'ilishlar, hozirgi dars ajratib ko\'rsatilgan. Davomat va baholash uchun bosing.';

  @override
  String get tourUpdatesTitle => 'Yangiliklar';

  @override
  String get tourUpdatesBody =>
      'So\'nggi ballaringiz, jamg\'armalar, e\'lonlar va yaqin tadbirlar shu yerda almashib turadi. Varaqlash uchun yon tomonga suring.';

  @override
  String get tourAppsTitle => 'Ilovalaringiz';

  @override
  String get tourAppsBody =>
      'Sizga ochiq barcha ilovalar shu yerda. Ochish uchun plitkani bosing. Tartibini o\'zgartirish uchun plitkani bosib turing; tartib saqlanadi.';

  @override
  String get tourNotificationsTitle => 'Bildirishnomalar';

  @override
  String get tourNotificationsBody =>
      'Sizga kelgan yangi xabarlar va yangiliklar shu yerda.';

  @override
  String get tourNavTitle => 'Tez o\'tish';

  @override
  String get tourNavBody => 'Asosiy ilovalar doim ekran pastida, bir bosishda.';

  @override
  String get tourProfileTitle => 'Profilingiz';

  @override
  String get tourProfileBody =>
      'Sozlamalar, til, mavzu, takliflar va chiqish. Bu turni shu yerdan qayta ko\'rishingiz mumkin.';

  @override
  String get tourDoneTitle => 'Hammasi tayyor!';

  @override
  String get tourDoneBody =>
      'Tur shu bilan tugadi. Yangiliklar bosh sahifadagi Yangiliklar kartasida chiqadi.';

  @override
  String get whatsNewCalendarTitle => 'Taqvim, tahlillar va boshqalar';

  @override
  String get whatsNewCalendarBody =>
      'Bosh sahifada yangi: Taqvim, Tahlillarim, rahbarlar uchun Kafedram va tanishuv turi.';

  @override
  String get passkeySignIn => 'Passkey bilan kirish';

  @override
  String get passkeyOfferTitle => 'Keyingi safar tezroq kiring';

  @override
  String get passkeyOfferBody =>
      'Passkey qoʻshing va keyingi safar parol kiritmasdan Face ID, barmoq izi yoki telefon kodi bilan kiring.';

  @override
  String get passkeyAdd => 'Passkey qoʻshish';

  @override
  String get passkeyNotNow => 'Hozir emas';

  @override
  String get passkeyAdded => 'Passkey qoʻshildi';

  @override
  String get passkeyAddFailed =>
      'Passkey qoʻshib boʻlmadi. Keyinroq qayta urinib koʻring.';

  @override
  String get passkeyUnavailable => 'Bu telefonda passkey hozircha ishlamaydi.';

  @override
  String gradedTimesThisWeek(int count) {
    return 'Bu hafta $count marta baholangan';
  }

  @override
  String get behaviorDeleteTooltip =>
      'Yozuv va unga bog‘liq Dombit ballarini o‘chirish';

  @override
  String get behaviorDeleteTitle => 'Xulq yozuvi o‘chirilsinmi?';

  @override
  String behaviorDeleteBody(String name) {
    return 'Bu $name xulq yozuvini va unga bog‘liq Dombit ballarini o‘chiradi. Qaytarib bo‘lmaydi.';
  }

  @override
  String get behaviorDeleteConfirm => 'O‘chirish';

  @override
  String get behaviorDeleted => 'Xulq yozuvi o‘chirildi.';

  @override
  String behaviorDeletedWithPoints(int count) {
    return 'Xulq yozuvi va $count ta bog‘liq ball o‘chirildi.';
  }

  @override
  String get behaviorDeleteFailed => 'Bu yozuvni o‘chirib bo‘lmadi.';

  @override
  String get resetGradesTitle => 'Baholarni tiklash';

  @override
  String get resetGradesNoActiveYear => 'Faol o‘quv yili mavjud emas.';

  @override
  String get resetGradesSelectClasses => 'Sinflarni tanlang';

  @override
  String get resetGradesSearchClasses => 'Sinflarni qidirish';

  @override
  String get resetGradesAllClasses => 'Barcha sinflar';

  @override
  String resetGradesClassesSelected(int count) {
    return '$count ta sinf';
  }

  @override
  String get resetGradesGraded => 'Baholangan';

  @override
  String get resetGradesAll => 'Barchasi';

  @override
  String get resetGradesSelectAll => 'Barcha darslarni tanlash';

  @override
  String resetGradesSelectedCount(int selected, int total) {
    return '$total tadan $selected tasi tanlandi';
  }

  @override
  String get resetGradesNothing =>
      'Bu kunda baholarni tiklash uchun dars yo‘q.';

  @override
  String get resetGradesNothingGraded => 'Hali baholangan darslar yo‘q.';

  @override
  String resetGradesGradedCount(int count) {
    return '$count ta baholangan';
  }

  @override
  String resetGradesConfirmTitle(int count, String date) {
    return '$date kuni $count ta dars bahosi tiklansinmi?';
  }

  @override
  String get resetGradesConfirmBody =>
      'Baholar va izohlar tozalanadi. Davomat saqlanadi. Amal qayd etiladi.';

  @override
  String resetGradesCleared(int count) {
    return '$count ta baho yozuvi tozalandi.';
  }

  @override
  String get resetGradesFailed => 'Baholarni tiklab bo‘lmadi.';

  @override
  String get resetGradesClearSelection => 'Tanlovni tozalash';

  @override
  String get resetGradesPreviousDay => 'Oldingi kun';

  @override
  String get resetGradesNextDay => 'Keyingi kun';

  @override
  String get laCurrentTerm => 'Joriy chorak';

  @override
  String get laTerm => 'Chorak';

  @override
  String get laObservationType => 'Kuzatuv turi';

  @override
  String get laRoutine => 'Oddiy';

  @override
  String get laFormal => 'Rasmiy';

  @override
  String get laFollowUp => 'Qayta kuzatuv';

  @override
  String get laCommunication => 'Muloqot';

  @override
  String get laRecommendations => 'Tavsiyalar';

  @override
  String get laAction => 'Amaliy reja';

  @override
  String get laKpiPoints => 'KPI natijasi';

  @override
  String laScoreMissing(int count) {
    return 'Saqlashdan oldin yana $count ta KPIga baho bering.';
  }

  @override
  String get laTeacherToStudent => 'O‘qituvchidan o‘quvchiga';

  @override
  String get laStudentToTeacher => 'O‘quvchidan o‘qituvchiga';

  @override
  String get laStudentToStudent => 'O‘quvchilar o‘rtasida';

  @override
  String get laRecCoverage =>
      'Orqa va chetdagi o‘quvchilarga ham e’tibor bering';

  @override
  String get laRecBalance => 'O‘qituvchi va o‘quvchi muloqotini muvozanatlang';

  @override
  String get laRecMovement => 'Sinf bo‘ylab harakatlaning';

  @override
  String get laRecQuestions =>
      'Faqat faol o‘quvchilarga emas, boshqalarga ham savol bering';

  @override
  String get laRecQuietStudents =>
      'Kam gapiradigan o‘quvchilarni ham jalb qiling';

  @override
  String get laRecPeerTalk => 'Juftlik yoki guruh muhokamasidan foydalaning';

  @override
  String get laRecSeating => 'O‘tirish tartibi va guruhlarni ko‘rib chiqing';

  @override
  String get laRecRecheck =>
      'Keyingi kuzatuvda kam qatnashganlarni qayta tekshiring';

  @override
  String get ppTitle => 'Ball davrlari';

  @override
  String get ppNew => 'Yangi davr';

  @override
  String get ppEdit => 'Davrni tahrirlash';

  @override
  String get ppName => 'Nomi, masalan 2026-27 2-chorak';

  @override
  String get ppCurrent => 'Joriy';

  @override
  String get ppOpen => 'Ochiq';

  @override
  String get ppClosed => 'Yopilgan';

  @override
  String get ppClose => 'Yopish';

  @override
  String get ppReopen => 'Qayta ochish';

  @override
  String get ppCloseBody =>
      'Jami ballar saqlanadi va davr qayta ochilmaguncha uning ballarini o‘zgartirib bo‘lmaydi.';

  @override
  String get ppReopenBody =>
      'Saqlangan jamilar o‘chiriladi; ballarni yana o‘zgartirish mumkin.';

  @override
  String get ppDeleteBody => 'Faqat davr o‘chadi; ballar qoladi.';

  @override
  String get ppEmpty => 'Hali davrlar yo‘q.';

  @override
  String get ppNoPoints => 'Bu davrda ball yo‘q.';

  @override
  String get ppDone => 'Bajarildi';

  @override
  String ppRank(int rank, int outOf) {
    return '$outOf tadan $rank-o‘rin';
  }

  @override
  String ppAllTime(String amount) {
    return 'Jami $amount';
  }

  @override
  String ppPeriodPoints(String name) {
    return '$name ballari';
  }

  @override
  String get whatsNewPeriodsTitle => 'Ballar davrlar bo‘yicha';

  @override
  String get whatsNewPeriodsBody =>
      'Ballaringiz har chorakda yangidan boshlanadi; o‘rningiz va oldingi davrlarni ko‘ring';

  @override
  String get ppThisTerm => 'Shu chorak';

  @override
  String get ppWholeTerm => 'Butun chorak';

  @override
  String ppUntil(String date) {
    return '$date gacha';
  }

  @override
  String get rtTitle => 'Reyting';

  @override
  String get rtColleague => 'Hamkasblar';

  @override
  String get rtStudent => 'O‘quvchilar';

  @override
  String get rtAuthority => 'Rahbariyat';

  @override
  String get rtMyScore => 'Mening ballim';

  @override
  String get rtNoCycle => 'Ochiq sikl yo‘q';

  @override
  String get rtRatesNobody =>
      'Sizning rolingiz hozircha hech kimni baholamaydi.';

  @override
  String rtProgress(int done, int total) {
    return '$done / $total baholandi';
  }

  @override
  String rtClosesIn(String title) {
    return '$title yopilishiga qoldi';
  }

  @override
  String rtClosed(String title) {
    return '$title yopildi';
  }

  @override
  String get rtDays => 'kun';

  @override
  String get rtHours => 'soat';

  @override
  String get rtMinutes => 'daqiqa';

  @override
  String get rtSeconds => 'soniya';

  @override
  String get rtAllRated => 'Hammani baholadingiz: ball ayirilmaydi.';

  @override
  String rtPenaltyWarning(int left, int per, int points) {
    return 'Yana $left kishini baholash kerak. Hozir yopilsa, $left × $per = $points ball yo‘qotasiz.';
  }

  @override
  String get rtNotRated => 'Baholanmagan';

  @override
  String get rtNobody => 'Bu siklda baholaydigan odam yo‘q.';

  @override
  String get rtRatedEveryone => 'Hammani baholadingiz. Rahmat!';

  @override
  String get rtNothingMatches => 'Hech narsa topilmadi';

  @override
  String get rtNoQuestions => 'Bu siklda hali toifalar yo‘q.';

  @override
  String rtSaved(String name) {
    return 'Baho saqlandi: $name';
  }

  @override
  String get rtSaveFailed => 'Bahoni saqlab bo‘lmadi';

  @override
  String get rtLeaveTitle => 'Yubormasdan chiqasizmi?';

  @override
  String get rtLeaveBody => 'Tanlangan baholar saqlanmaydi.';

  @override
  String get rtLeave => 'Chiqish';

  @override
  String rtQuestionOf(int number, int total) {
    return '$total tadan $number-savol';
  }

  @override
  String get rtDontKnow => 'Bilmayman';

  @override
  String get rtSubmit => 'Yuborish';

  @override
  String get rtNoScore => 'Sizni hali hech kim baholamagan.';

  @override
  String get rtTotal => 'Jami ball';

  @override
  String get rtStillOpen => 'Hali ochiq';

  @override
  String get rtStanding => 'O‘rin';

  @override
  String get rtNotRanked => 'O‘rin yo‘q';

  @override
  String get rtBehind => 'Ortda';

  @override
  String rtBehindRank(int rank) {
    return '$rank-o‘ringacha';
  }

  @override
  String get rtFirst => 'Siz birinchisiz';

  @override
  String get rtAhead => 'Oldinda';

  @override
  String rtAheadRank(int rank) {
    return '$rank-o‘rindan oldinda';
  }

  @override
  String rtPenaltyIncluded(int points, int missed, int per) {
    return '−$points bilan: $missed baholanmagan × $per';
  }

  @override
  String get whatsNewRatingsBody =>
      'Sikl ochiq paytda hamkasblaringizni baholang va o‘z ballingizni ko‘ring';

  @override
  String rtTypeScore(String min, String max) {
    return 'Yoki ball yozing: $min dan $max gacha';
  }

  @override
  String get updateTitle => 'Yangi versiya mavjud';

  @override
  String get updateBody =>
      'Dombit School ilovasining yangi versiyasi chiqdi. Hozir yangilaysizmi?';

  @override
  String get updateLater => 'Keyinroq eslatish';

  @override
  String get updateNow => 'Hozir yangilash';

  @override
  String get profilePasskeys => 'Kirish kalitlari';

  @override
  String get passkeysHint =>
      'Parol o\'rniga Face ID, barmoq izi yoki telefon kodi bilan kiring.';

  @override
  String get passkeyNone => 'Hali kirish kalitlari yo\'q.';

  @override
  String get passkeyLoadFailed => 'Kirish kalitlarini yuklab bo\'lmadi.';

  @override
  String get passkeyAlreadyHere =>
      'Bu telefonda hisobingiz uchun kirish kaliti allaqachon bor.';

  @override
  String get passkeyRename => 'Nomini o\'zgartirish';

  @override
  String get passkeyNameHint => 'masalan, Telefonim';

  @override
  String get passkeySave => 'Saqlash';

  @override
  String get passkeyChangeFailed =>
      'Kalitni o\'zgartirib bo\'lmadi. Qayta urinib ko\'ring.';

  @override
  String get passkeyRemoveTitle => 'Bu kalit o\'chirilsinmi?';

  @override
  String get passkeyRemoveBody => 'Endi u bilan kira olmaysiz.';

  @override
  String get passkeyRemove => 'O\'chirish';

  @override
  String get passkeyRemoved => 'Kirish kaliti o\'chirildi';

  @override
  String passkeyLimit(int count) {
    return 'Ko\'pi bilan $count ta kalit qo\'shish mumkin.';
  }

  @override
  String get passkeySynced => 'Sinxronlangan';

  @override
  String get passkeyNeverUsed => 'Ishlatilmagan';

  @override
  String passkeyLastUsed(String date) {
    return '$date ishlatilgan';
  }

  @override
  String get passkeyUnnamed => 'Kirish kaliti';

  @override
  String todayThings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bugun $count ta ish',
    );
    return '$_temp0';
  }

  @override
  String get todayGotIt => 'Tushunarli';

  @override
  String get todayOpenSchedule => 'Jadvalni ochish';

  @override
  String get todayOpenCalendar => 'Kalendarni ochish';

  @override
  String get todayAllDay => 'Kun bo\'yi';

  @override
  String get todayEndsToday => 'Bugun tugaydi';

  @override
  String todayUntil(String date) {
    return '$date gacha';
  }

  @override
  String get profileSecurity => 'Xavfsizlik';

  @override
  String get profileSecurityHint => 'Parol va kirish kalitlari';

  @override
  String get loginTitle => 'OneOrgʼga kirish';

  @override
  String get loginSubtitle => 'Xodim hisobingiz bilan kiring';

  @override
  String get loginUsername => 'Foydalanuvchi nomi';

  @override
  String get loginPassword => 'Parol';

  @override
  String get loginUsernameHint => 'Foydalanuvchi nomini kiriting';

  @override
  String get loginPasswordHint => 'Parolni kiriting';

  @override
  String get loginSignIn => 'Kirish';

  @override
  String get loginOr => 'yoki';

  @override
  String get loginShowPassword => 'Parolni ko\'rsatish';

  @override
  String get loginHidePassword => 'Parolni yashirish';

  @override
  String get loginUsernameShort => 'Kamida 3 ta belgi kiriting.';

  @override
  String get loginPasswordShort => 'Kamida 6 ta belgi kiriting.';

  @override
  String get prefsDescription =>
      'Shu telefonda saqlanadi va faqat sizga taʼsir qiladi.';

  @override
  String get prefsAppearance => 'Koʻrinish';

  @override
  String get prefsAppearanceHint =>
      'Butun ilovada ishlatiladigan asosiy rangni tanlang.';

  @override
  String get prefsTheme => 'Mavzu';

  @override
  String get prefsThemeHint =>
      'Yorugʻ yoki tungi rejim va qaysi tungi ohang ishlatilishi.';

  @override
  String get prefsLight => 'Yorugʻ';

  @override
  String get prefsDark => 'Tungi';

  @override
  String get prefsDarkShade => 'Tungi ohang';

  @override
  String get prefsThemes => 'Mavzular';

  @override
  String get prefsThemesHint =>
      'Rasmlar, fotosuratlar va ranglar. Mavzu faqat bosganingizda yuklanadi.';

  @override
  String get packOff => 'O\'chiq';

  @override
  String get packRemove => 'O\'chirish';

  @override
  String get packFailed => 'Mavzuni yuklab bo\'lmadi';

  @override
  String get packPhoto => 'Foto';

  @override
  String get packPhotoLevel => 'Foto kuchi';

  @override
  String get packPicture => 'Rasm';

  @override
  String get packPattern => 'Naqsh';

  @override
  String get packPatternSize => 'Naqsh o\'lchami';

  @override
  String get packColors => 'Ranglar';

  @override
  String get packColorsPack => 'Mavzu';

  @override
  String get packColorsMine => 'Meniki';

  @override
  String get packGlass => 'Shaffof sahifalar';

  @override
  String get loginOffline =>
      'Internet aloqasi yo\'q. Ulanishni tekshirib, qayta urinib ko\'ring.';

  @override
  String get homeworkTitle => 'Uy vazifasi';

  @override
  String get homeworkHint => 'O‘quvchilar uchun vazifani tanlang.';

  @override
  String get homeworkPlan => 'Reja';

  @override
  String get homeworkNone => 'Vazifa yo‘q';

  @override
  String get homeworkCustom => 'O‘zim yozaman';

  @override
  String get lessonNote => 'Dars izohi';

  @override
  String get lessonNoteHint => 'Dars haqida izoh; vazifani yuqorida bering.';

  @override
  String get lessonNoteAdded => 'Qo‘shilgan';

  @override
  String get lessonNotePlaceholder => 'Dars haqida yozing';

  @override
  String get draftSaved => 'Qoralama saqlandi';

  @override
  String get draftBadge => 'Qoralama';

  @override
  String get draftHint =>
      'Qoralama: hisobotlarga tushishi uchun ko‘pchilikning uy vazifasini baholang';

  @override
  String opensAt(String time) {
    return '$time da ochiladi';
  }

  @override
  String get testLabel => 'Test';

  @override
  String testOutOf(int max) {
    return '$max balldan · dars bahosi /100';
  }

  @override
  String get testScoresElsewhere =>
      'Test ballari Testlar sahifasida kiritiladi va 100 ballik dars bahosi hisoblanadi.';

  @override
  String get openTestGrades => 'Test ballarini ochish';

  @override
  String get undoTest => 'Testni bekor qilish';

  @override
  String get undoTestConfirm =>
      'Test bekor qilinsinmi? Dars kundalik baholarga qaytadi.';

  @override
  String get testUndone => 'Test bekor qilindi';

  @override
  String get clearForTest => 'Ular o‘chirilib, test qilinsinmi?';

  @override
  String get clearForDailyScores =>
      'Ular o‘chirilib, kundalik baholarga qaytilsinmi?';

  @override
  String get needsConnection => 'Internet kerak';

  @override
  String get ok => 'OK';

  @override
  String unsavedTestChanges(int count) {
    return '$count o‘quvchining saqlanmagan o‘zgarishlari yo‘qoladi. Davom etilsinmi?';
  }

  @override
  String get testMaxRange => '1–1000 oralig‘ida';

  @override
  String get testNameHint => 'Nomi (ixtiyoriy)';

  @override
  String get testOutOfLabel => 'Necha balldan';

  @override
  String get testScored => 'Baholangan';

  @override
  String get testAverage => 'O‘rtacha';

  @override
  String get takeAttendanceFirst => 'Avval darsda davomatni belgilang';

  @override
  String get testsTitle => 'Testlar';

  @override
  String get previousWeek => 'Oldingi hafta';

  @override
  String get nextWeek => 'Keyingi hafta';

  @override
  String get testsHint =>
      'Darsni test qilish uchun bosing; ball qo‘yish uchun testni bosing. Test bali darsning kundalik bahosi bo‘ladi.';

  @override
  String get addTest => 'Test';

  @override
  String get newTest => 'Yangi test';

  @override
  String get createTest => 'Test yaratish';

  @override
  String get tagLabReq => 'Sinfxona, laboratoriya so‘rov bo‘yicha';

  @override
  String get tagPractical => 'Sinfxonada amaliy mashg‘ulot';

  @override
  String tagWeek(String week) {
    return '$week-hafta';
  }

  @override
  String get requestPoints => 'Ball so‘rash';

  @override
  String get pointsRequestHint =>
      'So‘rovni admin tasdiqlashi kerak. Faqat tasdiqlangach hisoblanadi.';

  @override
  String get pointsRequestSent => 'So‘rov yuborildi — tasdiq kutilmoqda';

  @override
  String get pointsPending => 'Kutilmoqda';

  @override
  String get pointsRejected => 'Rad etilgan';

  @override
  String get pointsApproved => 'Tasdiqlangan';

  @override
  String get negative => 'Salbiy';

  @override
  String get pointsShort => 'ball';

  @override
  String get pointsReason => 'Sabab';

  @override
  String get sendRequest => 'So‘rov yuborish';

  @override
  String get selfReported => 'O‘zi so‘ragan';

  @override
  String get nothingPending => 'Kutilayotgan so‘rov yo‘q';

  @override
  String get approve => 'Tasdiqlash';

  @override
  String get reject => 'Rad etish';

  @override
  String autoPenaltyRule(String time, String points) {
    return 'Har kuni soat $time da: davomat olinmay tugagan har bir dars uchun -$points KPI';
  }

  @override
  String get autoPenaltyOn => 'Avtomatik jarima yoqildi';

  @override
  String get autoPenaltyOff => 'Avtomatik jarima o\'chirildi';

  @override
  String get cantChangeThis => 'Siz buni o\'zgartira olmaysiz';

  @override
  String agendaDone(int done, int total) {
    return '$done/$total bajarildi';
  }

  @override
  String agendaNext(String text) {
    return 'Keyingi: $text';
  }

  @override
  String get agendaUpNext => 'Keyingilar';

  @override
  String get agendaWholePlan => 'Butun reja';

  @override
  String get agendaUpNextOnly => 'Faqat keyingilar';

  @override
  String get agendaPlan => 'Darsga rejalash';

  @override
  String get agendaRemove => 'Darsdan olib tashlash';

  @override
  String paceBehind(int count) {
    return '$count ta orqada';
  }

  @override
  String paceAhead(int count) {
    return '$count ta oldinda';
  }

  @override
  String get paceOnTrack => 'Reja bo\'yicha';

  @override
  String get whatsNewAgendaTitle => 'Dars rejasi';

  @override
  String get whatsNewAgendaBody =>
      'Darsda dars rejangizdan maqsadlarni tanlang va o\'tilgach belgilang. Dars sinf orqadami yoki oldindami, ko\'rsatadi.';

  @override
  String get profileIncomplete => 'Profil toʻliq emas';

  @override
  String get updProfileTitle => 'Profilingizni toʻldiring';

  @override
  String get updProfileWhen => 'Bir daqiqa oladi';

  @override
  String get tasksDueToday => 'Bugun muddati';

  @override
  String get tasksDueThisDay => 'Shu kuni muddati';

  @override
  String get tasksUpcoming => 'Kelgusi vazifalar';

  @override
  String get taskHigh => 'Muhim';

  @override
  String get taskUpdateFailed => 'Vazifani yangilab bo\'lmadi';

  @override
  String get taskCancelled => 'Bekor qilindi';

  @override
  String get taskWaiting => 'Kutilmoqda';

  @override
  String get taskSentForConfirmation => 'Tasdiqlash uchun rahbarga yuborildi';

  @override
  String get taskTakenBack => 'Qaytarib olindi';

  @override
  String get taskAlreadyConfirmed => 'Allaqachon tasdiqlangan';

  @override
  String taskSentBack(String note) {
    return 'Qaytarildi: $note';
  }

  @override
  String get barTitle => 'Pastki panel';

  @override
  String get barHint =>
      'Bo‘limni bosib turib panelga suring yoki ustiga bosing. Olib tashlash uchun paneldagi bo‘limni bosing.';

  @override
  String get barRowHint => 'Bo‘limlarni tanlang';

  @override
  String get whatsNewBarTitle => 'O‘zingizning pastki panelingiz';

  @override
  String get whatsNewBarBody =>
      'Bosh sahifa va Profil orasida qaysi bo‘limlar turishini tanlang: Profil → Pastki panel.';

  @override
  String get barPickSlot => 'Panel to‘lgan: almashtiriladigan bo‘limni bosing.';

  @override
  String get parentsChats => 'Ota-onalar bilan yozishma';

  @override
  String get chatNone => 'Yozishmalar yoʻq.';

  @override
  String get chatStart => 'Hali xabar yoʻq';

  @override
  String get chatTeacher => 'sinf rahbari';

  @override
  String get chatMother => 'onasi';

  @override
  String get chatFather => 'otasi';

  @override
  String get chatParent => 'ota-ona';

  @override
  String get chatHint => 'Xabar';

  @override
  String get chatSend => 'Yuborish';

  @override
  String get chatNotSent => 'Yuborilmadi.';

  @override
  String get chatTapRetry => 'Qayta yuborish uchun bosing.';

  @override
  String get chatMute => 'Bildirishnomani oʻchirish';

  @override
  String get chatUnmute => 'Bildirishnomani yoqish';

  @override
  String get chatMuted => 'Bu yozishmadan bildirishnoma kelmaydi.';

  @override
  String get chatUnmuted => 'Bu yozishmadan bildirishnoma keladi.';

  @override
  String get chatAbout =>
      'Bu yozishmani oʻquvchining ota-onasi va sinf rahbarlari koʻradi. Keyingi sinf rahbari ham shu xabarlarni koʻradi.';

  @override
  String get absenceReports => 'Kelmaydigan oʻquvchilar';

  @override
  String get absenceNone => 'Ota-onalar hech narsa xabar qilmagan.';

  @override
  String get absenceSick => 'Kasallik';

  @override
  String get absenceFamily => 'Oilaviy sabab';

  @override
  String get absenceTravel => 'Safar';

  @override
  String get absenceOther => 'Boshqa';

  @override
  String get absenceConfirm => 'Koʻrdim';

  @override
  String absenceSeenBy(String name) {
    return 'Koʻrdi: $name';
  }

  @override
  String absenceDays(int count) {
    return '$count kun';
  }

  @override
  String get absenceReportedBy => 'Xabar bergan';

  @override
  String get absenceReportedAt => 'Xabar vaqti';

  @override
  String get absenceDates => 'Sana';

  @override
  String get absenceReason => 'Sabab';

  @override
  String get absenceNote => 'Ota-ona izohi';

  @override
  String get absenceStatus => 'Sinf rahbari';

  @override
  String get absenceNotSeen => 'Hali koʻrmagan';

  @override
  String get absencePhones => 'Telefon raqamlari';

  @override
  String get absenceChat => 'Ota-onaga yozish';

  @override
  String get chatEmojis => 'Emojilar';

  @override
  String get chatKeyboard => 'Klaviatura';

  @override
  String get chatPhoto => 'Rasm';

  @override
  String get chatCamera => 'Suratga olish';

  @override
  String get chatGallery => 'Galereyadan tanlash';

  @override
  String get chatNoPhotoAccess =>
      'Kamera yoki rasmlar ochilmadi. Telefon sozlamalarida ruxsat bering.';

  @override
  String get planNew => 'Yangi reja';

  @override
  String get planEdit => 'Rejani tahrirlash';

  @override
  String get planCopy => 'Rejalarimga nusxalash';

  @override
  String get planShare => 'Kafedram bilan ulashish';

  @override
  String get planDelete => 'Rejani o‘chirish';

  @override
  String get planDeleteConfirm =>
      'Bu reja va uning barcha haftalari o‘chirilsinmi?';

  @override
  String get planDeleted => 'Reja o‘chirildi';

  @override
  String get planTitleHint => 'Sarlavha';

  @override
  String get planSubject => 'Fan';

  @override
  String get planClasses => 'Sinflar';

  @override
  String get planNoLessons => 'Bu yil jadvalda darslar yo‘q';

  @override
  String get planPickSubject => 'Fanni tanlang';

  @override
  String get planPickClass => 'Sinfni tanlang';

  @override
  String get planAddWeek => 'Hafta qo‘shish';

  @override
  String get planUpload => '.docx dan to‘ldirish';

  @override
  String get planSample => 'Namuna .docx';

  @override
  String planWeeksRead(int count) {
    return '$count ta hafta o‘qildi';
  }

  @override
  String planUploadReplaces(int count) {
    return 'Fayldagi haftalar bu yerdagi $count ta haftaning o‘rnini egallaydi.';
  }

  @override
  String get planUnit => 'Bo‘lim';

  @override
  String get planTopic => 'Mavzu';

  @override
  String get planOnePerLine => 'Har qatorda bittadan';

  @override
  String get planRemoveWeek => 'Haftani olib tashlash';

  @override
  String get planWeekDates => 'Sanalar';

  @override
  String get planNotSaved => 'Saqlamasdan chiqilsinmi?';

  @override
  String planCopyOf(String title) {
    return '$title (nusxa)';
  }

  @override
  String get googleSignIn => 'Google orqali kirish';

  @override
  String get loginGoogleNotLinked =>
      'Bu Google hisobi OneOrg\'ga bog\'lanmagan. Parol bilan kiring, so\'ng Profil → Xavfsizlik bo\'limida Google\'ni bog\'lang.';

  @override
  String get googleSection => 'Google';

  @override
  String get googleLink => 'Bog\'lash';

  @override
  String get googleLinked => 'Google bog\'landi';

  @override
  String get googleLinkFailed =>
      'Google orqali kirishni o\'zgartirib bo\'lmadi. Qayta urinib ko\'ring.';

  @override
  String get googleLoadFailed =>
      'Google orqali kirish ma\'lumotini yuklab bo\'lmadi.';

  @override
  String get googleNotLinkedHint =>
      'Parol o\'rniga Google hisobingiz bilan kiring.';

  @override
  String get googleLinkedHint => 'Bog\'langan';

  @override
  String get googleRemoveTitle => 'Google orqali kirish olib tashlansinmi?';

  @override
  String get googleRemoveBody => 'Endi bu Google hisobi bilan kira olmaysiz.';

  @override
  String get googleRemoved => 'Google orqali kirish olib tashlandi';

  @override
  String get gradeChangeBanner =>
      'Baholash yopildi: baholarni o‘zgartirish endi tasdiqlashni talab qiladi.';

  @override
  String get gradeChangeReasonHint => 'Sabab (ixtiyoriy)';

  @override
  String get gradeChangeRequest => 'So‘rov';

  @override
  String gradeChangeSent(int count) {
    return 'Tasdiqlashga yuborildi ($count)';
  }

  @override
  String get gradeChangeFailed => 'So‘rovni yuborib bo‘lmadi';

  @override
  String gradeChangePending(int count) {
    return 'Kutilmoqda ($count)';
  }

  @override
  String get gradeChangeWithdraw => 'Qaytarib olish';

  @override
  String get gradeChangeWithdrawFailed => 'Qaytarib olib bo‘lmadi';

  @override
  String get lessonSubject => 'Fan';

  @override
  String get lessonSubjectFailed => 'Fanni o‘zgartirib bo‘lmadi';

  @override
  String get examStatsAvg => 'O‘rtacha';

  @override
  String get examStatsMax => 'Eng yuqori';

  @override
  String get examStatsMin => 'Eng past';

  @override
  String get examStatsGraded => 'Baholangan';

  @override
  String get examStatsClasses => 'Shu sinf darajasidagi sinflar';

  @override
  String examStatsGradeAvg(String pct) {
    return 'Shu sinf darajasidagi sinflar · o‘rtacha $pct';
  }

  @override
  String get classAttendanceTab => 'Davomat';

  @override
  String get classExamsTab => 'Imtihonlar';

  @override
  String get classAttendanceToday => 'Bugun';

  @override
  String get classAttendanceFailed => 'Davomatni yuklab bo‘lmadi.';

  @override
  String get classExamsFailed => 'Imtihonlarni yuklab bo‘lmadi.';

  @override
  String get classNoExams => 'Hali imtihonlar yo‘q';

  @override
  String daysShort(int count) {
    return '$count kun';
  }

  @override
  String get studentTraitsTitle => 'Xususiyatlar';

  @override
  String get studentTraitsSearch => 'O‘quvchini qidirish';

  @override
  String get studentTraitsAll => 'Hammasi';

  @override
  String get studentTraitsEmpty => 'O‘quvchilar yo‘q';

  @override
  String get studentTraitsAdd => 'Qo‘shish';

  @override
  String get studentTraitsOwn => 'O‘z xususiyatingiz';

  @override
  String get studentTraitsNotes => 'Izohlar';

  @override
  String get studentTraitsNotSaved => 'Saqlanmadi';

  @override
  String get studentTraitsNotDeleted => 'O‘chirilmadi';

  @override
  String studentTraitsDeleteTitle(String name) {
    return '“$name” o‘chirilsinmi?';
  }

  @override
  String get sessionsTitle => 'Seanslar';

  @override
  String get sessionsDescription =>
      'Hisobingizga kirgan qurilmalar va brauzerlar. Tanimaganlaringizni bekor qiling.';

  @override
  String sessionsCount(int count) {
    return '$count ta seans';
  }

  @override
  String sessionsName(int id) {
    return 'Seans #$id';
  }

  @override
  String get sessionsThisDevice => 'Shu qurilma';

  @override
  String get sessionsActive => 'Faol';

  @override
  String get sessionsRevoke => 'Bekor qilish';

  @override
  String get sessionsSignOutOthers => 'Boshqalaridan chiqish';

  @override
  String get sessionsRefresh => 'Yangilash';

  @override
  String get sessionsEmpty => 'Faol seanslar yo‘q.';

  @override
  String get sessionsLoadFailed => 'Seanslarni yuklab bo‘lmadi.';

  @override
  String get sessionsRevoked => 'Seansdan chiqildi.';

  @override
  String get sessionsRevokeFailed => 'Seansdan chiqib bo‘lmadi.';

  @override
  String sessionsOthersSignedOut(int count) {
    return '$count ta boshqa seansdan chiqildi.';
  }

  @override
  String get drillAdminTitle => 'Mashq signali';

  @override
  String get drillAdminHint =>
      'Har bir xodim «Men xavfsizman» ni bosmaguncha yoki siz mashqni tugatmaguningizcha barcha telefonlar signal chaladi.';

  @override
  String get drillSound => 'Ovoz';

  @override
  String get drillSoundLong => 'Uzun signal';

  @override
  String get drillSoundShort => 'Qisqa signal';

  @override
  String get drillSoundBeep => 'Signal';

  @override
  String get drillMessage => 'Xabar (ixtiyoriy)';

  @override
  String get drillTestSend => 'Sinov: bitta odamga yuborish';

  @override
  String get drillTestHint =>
      'Faqat siz tanlagan odam eshitadi va signalni ko‘radi.';

  @override
  String get drillTestPerson => 'Xodim';

  @override
  String get drillTestPick => 'Kimga yuborishni tanlang.';

  @override
  String get drillTestConfirmTitle => 'Sinov mashqi boshlansinmi?';

  @override
  String drillTestConfirmBody(String name) {
    return 'Faqat $name telefoni jiringlaydi.';
  }

  @override
  String drillTestRunning(String name) {
    return 'Sinov mashqi · $name';
  }

  @override
  String get drillStaffFailed => 'Xodimlarni yuklab bo‘lmadi.';

  @override
  String get drillDefaultMessage =>
      'Maktab mashqi. Evakuatsiya rejasiga amal qiling.';

  @override
  String get drillStart => 'Mashqni boshlash';

  @override
  String get drillStartConfirmTitle =>
      'Butun maktab bo‘ylab mashq boshlansinmi?';

  @override
  String get drillStartConfirmBody =>
      'Barcha xodimlarning telefonlari hozir jiringlaydi.';

  @override
  String get drillStartFailed => 'Mashqni boshlab bo‘lmadi.';

  @override
  String get drillEnd => 'Mashqni tugatish';

  @override
  String get drillEndFailed => 'Mashqni tugatib bo‘lmadi.';

  @override
  String drillRunning(String sound) {
    return 'Mashq davom etmoqda · $sound';
  }

  @override
  String drillSafeCount(int safe, int total) {
    return '$total dan $safe xavfsiz';
  }

  @override
  String get drillNoDevice => 'Jiringlaydigan telefoni yo‘q';

  @override
  String get drillTitle => 'MASHQ';

  @override
  String get drillSafe => 'Men xavfsizman';

  @override
  String get drillAckFailed => 'Yuborib bo‘lmadi. Qayta urining.';

  @override
  String get drillDndTitle => '«Bezovta qilmang» rejimida ham mashq signali';

  @override
  String get drillDndHint =>
      'Telefon «Bezovta qilmang» rejimida bo‘lsa ham maktab mashqi signali jiringlasin.';

  @override
  String get profileNudgeTitle => 'Profilingizni toʻldiring:';

  @override
  String get profileNudgePhoto => 'Rasm qoʻshing';

  @override
  String get profileNudgePhone => 'Telefon raqamingizni qoʻshing';

  @override
  String get profileNudgeEmail => 'Emailingizni qoʻshing';
}
