import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_uz.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ru'),
    Locale('uz'),
  ];

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @mySchedule.
  ///
  /// In en, this message translates to:
  /// **'My Schedule'**
  String get mySchedule;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @loadLessonsFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to fetch lessons. Please try again.'**
  String get loadLessonsFailed;

  /// No description provided for @noLessonsOn.
  ///
  /// In en, this message translates to:
  /// **'You have no lessons on {date}.'**
  String noLessonsOn(String date);

  /// No description provided for @nowFor.
  ///
  /// In en, this message translates to:
  /// **'Now · {duration}'**
  String nowFor(String duration);

  /// No description provided for @durationMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String durationMinutes(int minutes);

  /// No description provided for @durationHours.
  ///
  /// In en, this message translates to:
  /// **'{hours}h'**
  String durationHours(int hours);

  /// No description provided for @durationHoursMinutes.
  ///
  /// In en, this message translates to:
  /// **'{hours}h {minutes}m'**
  String durationHoursMinutes(int hours, int minutes);

  /// No description provided for @substitution.
  ///
  /// In en, this message translates to:
  /// **'Substitution'**
  String get substitution;

  /// No description provided for @cancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get cancelled;

  /// No description provided for @meeting.
  ///
  /// In en, this message translates to:
  /// **'Meeting'**
  String get meeting;

  /// No description provided for @untitled.
  ///
  /// In en, this message translates to:
  /// **'Untitled'**
  String get untitled;

  /// No description provided for @periodShort.
  ///
  /// In en, this message translates to:
  /// **'P{number}'**
  String periodShort(int number);

  /// No description provided for @noLessonRecord.
  ///
  /// In en, this message translates to:
  /// **'This date has no lesson record to score: it\'s before the published timetable\'s start date, a holiday, or not generated yet.'**
  String get noLessonRecord;

  /// No description provided for @attendance.
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get attendance;

  /// No description provided for @scores.
  ///
  /// In en, this message translates to:
  /// **'Scores'**
  String get scores;

  /// No description provided for @present.
  ///
  /// In en, this message translates to:
  /// **'Present'**
  String get present;

  /// No description provided for @late.
  ///
  /// In en, this message translates to:
  /// **'Late'**
  String get late;

  /// No description provided for @absent.
  ///
  /// In en, this message translates to:
  /// **'Absent'**
  String get absent;

  /// No description provided for @excused.
  ///
  /// In en, this message translates to:
  /// **'Excused'**
  String get excused;

  /// No description provided for @presentShort.
  ///
  /// In en, this message translates to:
  /// **'P'**
  String get presentShort;

  /// No description provided for @lateShort.
  ///
  /// In en, this message translates to:
  /// **'L'**
  String get lateShort;

  /// No description provided for @absentShort.
  ///
  /// In en, this message translates to:
  /// **'A'**
  String get absentShort;

  /// No description provided for @excusedShort.
  ///
  /// In en, this message translates to:
  /// **'E'**
  String get excusedShort;

  /// No description provided for @minutesShort.
  ///
  /// In en, this message translates to:
  /// **'{minutes}m'**
  String minutesShort(int minutes);

  /// No description provided for @minutesHint.
  ///
  /// In en, this message translates to:
  /// **'min'**
  String get minutesHint;

  /// No description provided for @materials.
  ///
  /// In en, this message translates to:
  /// **'Materials'**
  String get materials;

  /// No description provided for @homeworkDone.
  ///
  /// In en, this message translates to:
  /// **'HW done'**
  String get homeworkDone;

  /// No description provided for @homework.
  ///
  /// In en, this message translates to:
  /// **'HW right'**
  String get homework;

  /// No description provided for @activity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get activity;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @saveAndNext.
  ///
  /// In en, this message translates to:
  /// **'Save & next'**
  String get saveAndNext;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @attendanceSaved.
  ///
  /// In en, this message translates to:
  /// **'Attendance saved'**
  String get attendanceSaved;

  /// No description provided for @scoresSaved.
  ///
  /// In en, this message translates to:
  /// **'Scores saved'**
  String get scoresSaved;

  /// No description provided for @studentsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} students'**
  String studentsCount(int count);

  /// No description provided for @addMinutesForLate.
  ///
  /// In en, this message translates to:
  /// **'Add minutes for {count} late'**
  String addMinutesForLate(int count);

  /// No description provided for @needFixing.
  ///
  /// In en, this message translates to:
  /// **'{count} need fixing'**
  String needFixing(int count);

  /// No description provided for @toSave.
  ///
  /// In en, this message translates to:
  /// **'{count} to save'**
  String toSave(int count);

  /// No description provided for @fixHighlightedRows.
  ///
  /// In en, this message translates to:
  /// **'Fix the highlighted rows first'**
  String get fixHighlightedRows;

  /// No description provided for @lessonCancelledBanner.
  ///
  /// In en, this message translates to:
  /// **'This lesson was cancelled; its scores are read-only.'**
  String get lessonCancelledBanner;

  /// No description provided for @lessonCancelledReasonBanner.
  ///
  /// In en, this message translates to:
  /// **'This lesson was cancelled ({reason}); its scores are read-only.'**
  String lessonCancelledReasonBanner(String reason);

  /// No description provided for @windowClosedBanner.
  ///
  /// In en, this message translates to:
  /// **'Scores can be changed for 3 days after the lesson, and no later than Saturday 18:00. Ask an admin to correct this lesson.'**
  String get windowClosedBanner;

  /// No description provided for @noStudents.
  ///
  /// In en, this message translates to:
  /// **'No students are enrolled in this class on this date.'**
  String get noStudents;

  /// No description provided for @unsavedTitle.
  ///
  /// In en, this message translates to:
  /// **'Unsaved changes'**
  String get unsavedTitle;

  /// No description provided for @unsavedBody.
  ///
  /// In en, this message translates to:
  /// **'Leave without saving your changes?'**
  String get unsavedBody;

  /// No description provided for @stay.
  ///
  /// In en, this message translates to:
  /// **'Stay'**
  String get stay;

  /// No description provided for @leave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get leave;

  /// No description provided for @commentHint.
  ///
  /// In en, this message translates to:
  /// **'Comment'**
  String get commentHint;

  /// No description provided for @whyBelow40.
  ///
  /// In en, this message translates to:
  /// **'Why below 40? (required)'**
  String get whyBelow40;

  /// No description provided for @noteOptional.
  ///
  /// In en, this message translates to:
  /// **'Note (optional with a reason)'**
  String get noteOptional;

  /// No description provided for @foldAll.
  ///
  /// In en, this message translates to:
  /// **'Fold all'**
  String get foldAll;

  /// No description provided for @unfoldAll.
  ///
  /// In en, this message translates to:
  /// **'Unfold all'**
  String get unfoldAll;

  /// No description provided for @uploads.
  ///
  /// In en, this message translates to:
  /// **'Uploads'**
  String get uploads;

  /// No description provided for @offlinePrepareLessons.
  ///
  /// In en, this message translates to:
  /// **'Prepare lessons for offline use'**
  String get offlinePrepareLessons;

  /// No description provided for @offlinePreparingLessons.
  ///
  /// In en, this message translates to:
  /// **'Preparing lessons for offline use…'**
  String get offlinePreparingLessons;

  /// No description provided for @offlinePackMissing.
  ///
  /// In en, this message translates to:
  /// **'Download today and the next school day before going offline.'**
  String get offlinePackMissing;

  /// No description provided for @offlinePackReady.
  ///
  /// In en, this message translates to:
  /// **'Offline copy: {count} lessons through {date}, synced at {time}.'**
  String offlinePackReady(int count, String date, String time);

  /// No description provided for @tryNow.
  ///
  /// In en, this message translates to:
  /// **'Try now'**
  String get tryNow;

  /// No description provided for @notAccepted.
  ///
  /// In en, this message translates to:
  /// **'Not accepted: {reason}'**
  String notAccepted(String reason);

  /// No description provided for @waitingForConnection.
  ///
  /// In en, this message translates to:
  /// **'Waiting for a connection ({tries} tries)'**
  String waitingForConnection(int tries);

  /// No description provided for @discard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discard;

  /// No description provided for @behavior.
  ///
  /// In en, this message translates to:
  /// **'Behavior'**
  String get behavior;

  /// No description provided for @waitingToUpload.
  ///
  /// In en, this message translates to:
  /// **'{count} waiting to upload'**
  String waitingToUpload(int count);

  /// No description provided for @notAcceptedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} not accepted'**
  String notAcceptedCount(int count);

  /// No description provided for @signOutUnsent.
  ///
  /// In en, this message translates to:
  /// **'{count} saves are still on this phone and will be lost if you sign out.'**
  String signOutUnsent(int count);

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @schedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get schedule;

  /// No description provided for @classShort.
  ///
  /// In en, this message translates to:
  /// **'Class'**
  String get classShort;

  /// No description provided for @myClass.
  ///
  /// In en, this message translates to:
  /// **'My Class'**
  String get myClass;

  /// No description provided for @grades.
  ///
  /// In en, this message translates to:
  /// **'Grades'**
  String get grades;

  /// No description provided for @exams.
  ///
  /// In en, this message translates to:
  /// **'Exams'**
  String get exams;

  /// No description provided for @timetable.
  ///
  /// In en, this message translates to:
  /// **'Timetable'**
  String get timetable;

  /// No description provided for @rewards.
  ///
  /// In en, this message translates to:
  /// **'Rewards'**
  String get rewards;

  /// No description provided for @colleagues.
  ///
  /// In en, this message translates to:
  /// **'Colleagues'**
  String get colleagues;

  /// No description provided for @pointReport.
  ///
  /// In en, this message translates to:
  /// **'Point Report'**
  String get pointReport;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @hiName.
  ///
  /// In en, this message translates to:
  /// **'Hi, {name}'**
  String hiName(String name);

  /// No description provided for @lessonsExamsCount.
  ///
  /// In en, this message translates to:
  /// **'Lessons: {lessons} · Exams: {exams}'**
  String lessonsExamsCount(int lessons, int exams);

  /// No description provided for @loadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load. Check your connection.'**
  String get loadFailed;

  /// No description provided for @noClassesYet.
  ///
  /// In en, this message translates to:
  /// **'No classes assigned to you yet.'**
  String get noClassesYet;

  /// No description provided for @noGradesYet.
  ///
  /// In en, this message translates to:
  /// **'No grades yet.'**
  String get noGradesYet;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @student.
  ///
  /// In en, this message translates to:
  /// **'Student'**
  String get student;

  /// No description provided for @averageShort.
  ///
  /// In en, this message translates to:
  /// **'Avg'**
  String get averageShort;

  /// No description provided for @examsShort.
  ///
  /// In en, this message translates to:
  /// **'Exams'**
  String get examsShort;

  /// No description provided for @reportStudent.
  ///
  /// In en, this message translates to:
  /// **'Report Student'**
  String get reportStudent;

  /// No description provided for @reportShort.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get reportShort;

  /// No description provided for @markTab.
  ///
  /// In en, this message translates to:
  /// **'Mark'**
  String get markTab;

  /// No description provided for @historyTab.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get historyTab;

  /// No description provided for @statisticsTab.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get statisticsTab;

  /// No description provided for @stepWho.
  ///
  /// In en, this message translates to:
  /// **'Who'**
  String get stepWho;

  /// No description provided for @stepWhatKind.
  ///
  /// In en, this message translates to:
  /// **'What kind'**
  String get stepWhatKind;

  /// No description provided for @stepWhy.
  ///
  /// In en, this message translates to:
  /// **'Why'**
  String get stepWhy;

  /// No description provided for @searchAnyStudent.
  ///
  /// In en, this message translates to:
  /// **'Search any student…'**
  String get searchAnyStudent;

  /// No description provided for @otherClass.
  ///
  /// In en, this message translates to:
  /// **'Other class…'**
  String get otherClass;

  /// No description provided for @mine.
  ///
  /// In en, this message translates to:
  /// **'mine'**
  String get mine;

  /// No description provided for @selectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get selectAll;

  /// No description provided for @unselectAll.
  ///
  /// In en, this message translates to:
  /// **'Unselect all'**
  String get unselectAll;

  /// No description provided for @tapStudentsFirst.
  ///
  /// In en, this message translates to:
  /// **'Tap the students first'**
  String get tapStudentsFirst;

  /// No description provided for @nextWho.
  ///
  /// In en, this message translates to:
  /// **'Next · {who}'**
  String nextWho(String who);

  /// No description provided for @pickOneAbove.
  ///
  /// In en, this message translates to:
  /// **'Pick one above'**
  String get pickOneAbove;

  /// No description provided for @pickReasonOrComment.
  ///
  /// In en, this message translates to:
  /// **'Pick a reason or write a comment'**
  String get pickReasonOrComment;

  /// No description provided for @saveForWho.
  ///
  /// In en, this message translates to:
  /// **'Save for {who}'**
  String saveForWho(String who);

  /// No description provided for @savedForWho.
  ///
  /// In en, this message translates to:
  /// **'Saved for {who}'**
  String savedForWho(String who);

  /// No description provided for @seeInHistory.
  ///
  /// In en, this message translates to:
  /// **'See it in history'**
  String get seeInHistory;

  /// No description provided for @markMore.
  ///
  /// In en, this message translates to:
  /// **'Mark more'**
  String get markMore;

  /// No description provided for @markMoreIn.
  ///
  /// In en, this message translates to:
  /// **'Mark more in {cls}'**
  String markMoreIn(String cls);

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @positive.
  ///
  /// In en, this message translates to:
  /// **'Positive'**
  String get positive;

  /// No description provided for @needsAttention.
  ///
  /// In en, this message translates to:
  /// **'Needs attention'**
  String get needsAttention;

  /// No description provided for @positiveDetail.
  ///
  /// In en, this message translates to:
  /// **'Something worth praising'**
  String get positiveDetail;

  /// No description provided for @negativeDetail.
  ///
  /// In en, this message translates to:
  /// **'Something to work on'**
  String get negativeDetail;

  /// No description provided for @addCommentOptional.
  ///
  /// In en, this message translates to:
  /// **'Add a comment (optional)'**
  String get addCommentOptional;

  /// No description provided for @noStudentNamed.
  ///
  /// In en, this message translates to:
  /// **'No student with that name.'**
  String get noStudentNamed;

  /// No description provided for @noStudentsInClass.
  ///
  /// In en, this message translates to:
  /// **'No students in this class.'**
  String get noStudentsInClass;

  /// No description provided for @loadingStudents.
  ///
  /// In en, this message translates to:
  /// **'Loading students…'**
  String get loadingStudents;

  /// No description provided for @acrossSchool.
  ///
  /// In en, this message translates to:
  /// **'{count} across the school'**
  String acrossSchool(int count);

  /// No description provided for @studentOrClass.
  ///
  /// In en, this message translates to:
  /// **'Student or class'**
  String get studentOrClass;

  /// No description provided for @noFilterMatches.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches these filters.'**
  String get noFilterMatches;

  /// No description provided for @noBehaviorMarks.
  ///
  /// In en, this message translates to:
  /// **'No behavior marks yet.'**
  String get noBehaviorMarks;

  /// No description provided for @from.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get from;

  /// No description provided for @to.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get to;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @byClass.
  ///
  /// In en, this message translates to:
  /// **'By class'**
  String get byClass;

  /// No description provided for @byWeek.
  ///
  /// In en, this message translates to:
  /// **'By week'**
  String get byWeek;

  /// No description provided for @commonReasons.
  ///
  /// In en, this message translates to:
  /// **'Common reasons'**
  String get commonReasons;

  /// No description provided for @noMarksForPeriod.
  ///
  /// In en, this message translates to:
  /// **'No marks for this period.'**
  String get noMarksForPeriod;

  /// No description provided for @myPlan.
  ///
  /// In en, this message translates to:
  /// **'My Plan'**
  String get myPlan;

  /// No description provided for @myPoints.
  ///
  /// In en, this message translates to:
  /// **'My Points'**
  String get myPoints;

  /// No description provided for @myFundings.
  ///
  /// In en, this message translates to:
  /// **'My Fundings'**
  String get myFundings;

  /// No description provided for @teachingTools.
  ///
  /// In en, this message translates to:
  /// **'Teaching Tools'**
  String get teachingTools;

  /// No description provided for @teachingShort.
  ///
  /// In en, this message translates to:
  /// **'Teaching'**
  String get teachingShort;

  /// No description provided for @thisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get thisMonth;

  /// No description provided for @last30Days.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get last30Days;

  /// No description provided for @thisYear.
  ///
  /// In en, this message translates to:
  /// **'This year'**
  String get thisYear;

  /// No description provided for @moreFilters.
  ///
  /// In en, this message translates to:
  /// **'More filters'**
  String get moreFilters;

  /// No description provided for @allCategories.
  ///
  /// In en, this message translates to:
  /// **'All categories'**
  String get allCategories;

  /// No description provided for @historyCount.
  ///
  /// In en, this message translates to:
  /// **'History ({count})'**
  String historyCount(int count);

  /// No description provided for @inThisPeriod.
  ///
  /// In en, this message translates to:
  /// **'{amount} in this period'**
  String inThisPeriod(String amount);

  /// No description provided for @noPointsYet.
  ///
  /// In en, this message translates to:
  /// **'Points you\'re awarded or that are deducted will show up here.'**
  String get noPointsYet;

  /// No description provided for @nothingInPeriod.
  ///
  /// In en, this message translates to:
  /// **'Nothing in this period.'**
  String get nothingInPeriod;

  /// No description provided for @noSavingsYet.
  ///
  /// In en, this message translates to:
  /// **'Your savings will show up here.'**
  String get noSavingsYet;

  /// No description provided for @showAmounts.
  ///
  /// In en, this message translates to:
  /// **'Show amounts'**
  String get showAmounts;

  /// No description provided for @hideAmounts.
  ///
  /// In en, this message translates to:
  /// **'Hide amounts'**
  String get hideAmounts;

  /// No description provided for @currencySom.
  ///
  /// In en, this message translates to:
  /// **'UZS'**
  String get currencySom;

  /// No description provided for @received.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get received;

  /// No description provided for @withdrawn.
  ///
  /// In en, this message translates to:
  /// **'Withdrawn'**
  String get withdrawn;

  /// No description provided for @balance.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get balance;

  /// No description provided for @addMilestone.
  ///
  /// In en, this message translates to:
  /// **'Add milestone'**
  String get addMilestone;

  /// No description provided for @editMilestone.
  ///
  /// In en, this message translates to:
  /// **'Edit milestone'**
  String get editMilestone;

  /// No description provided for @milestones.
  ///
  /// In en, this message translates to:
  /// **'Milestones'**
  String get milestones;

  /// No description provided for @noPlanYet.
  ///
  /// In en, this message translates to:
  /// **'No plan yet. Break the year into the parts you\'ll work through and mark each one off as you go.'**
  String get noPlanYet;

  /// No description provided for @noMilestonesWithStatus.
  ///
  /// In en, this message translates to:
  /// **'Nothing with that status.'**
  String get noMilestonesWithStatus;

  /// No description provided for @planNotStarted.
  ///
  /// In en, this message translates to:
  /// **'Not started'**
  String get planNotStarted;

  /// No description provided for @planInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get planInProgress;

  /// No description provided for @planDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get planDone;

  /// No description provided for @planPostponed.
  ///
  /// In en, this message translates to:
  /// **'Postponed'**
  String get planPostponed;

  /// No description provided for @planCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get planCancelled;

  /// No description provided for @overdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get overdue;

  /// No description provided for @priority.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get priority;

  /// No description provided for @priorityLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get priorityLow;

  /// No description provided for @priorityMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get priorityMedium;

  /// No description provided for @priorityHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get priorityHigh;

  /// No description provided for @priorityUrgent.
  ///
  /// In en, this message translates to:
  /// **'Urgent'**
  String get priorityUrgent;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @categoryCurriculum.
  ///
  /// In en, this message translates to:
  /// **'Curriculum'**
  String get categoryCurriculum;

  /// No description provided for @categoryLesson.
  ///
  /// In en, this message translates to:
  /// **'Lesson'**
  String get categoryLesson;

  /// No description provided for @categoryExam.
  ///
  /// In en, this message translates to:
  /// **'Exam'**
  String get categoryExam;

  /// No description provided for @categoryMeeting.
  ///
  /// In en, this message translates to:
  /// **'Meeting'**
  String get categoryMeeting;

  /// No description provided for @categoryAdministrative.
  ///
  /// In en, this message translates to:
  /// **'Administrative'**
  String get categoryAdministrative;

  /// No description provided for @categoryPersonal.
  ///
  /// In en, this message translates to:
  /// **'Personal'**
  String get categoryPersonal;

  /// No description provided for @categoryGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get categoryGeneral;

  /// No description provided for @starts.
  ///
  /// In en, this message translates to:
  /// **'Starts'**
  String get starts;

  /// No description provided for @ends.
  ///
  /// In en, this message translates to:
  /// **'Ends'**
  String get ends;

  /// No description provided for @milestoneTitleHint.
  ///
  /// In en, this message translates to:
  /// **'Title, e.g. Term 1 algebra unit'**
  String get milestoneTitleHint;

  /// No description provided for @addFiles.
  ///
  /// In en, this message translates to:
  /// **'Add files'**
  String get addFiles;

  /// No description provided for @fileTooBig.
  ///
  /// In en, this message translates to:
  /// **'{name} is larger than 10 MB'**
  String fileTooBig(String name);

  /// No description provided for @milestoneNeedsTitle.
  ///
  /// In en, this message translates to:
  /// **'Give the milestone a title'**
  String get milestoneNeedsTitle;

  /// No description provided for @endBeforeStart.
  ///
  /// In en, this message translates to:
  /// **'The end date can\'t come before the start date'**
  String get endBeforeStart;

  /// No description provided for @milestoneAdded.
  ///
  /// In en, this message translates to:
  /// **'Milestone added'**
  String get milestoneAdded;

  /// No description provided for @milestoneUpdated.
  ///
  /// In en, this message translates to:
  /// **'Milestone updated'**
  String get milestoneUpdated;

  /// No description provided for @milestoneDeleted.
  ///
  /// In en, this message translates to:
  /// **'Milestone deleted'**
  String get milestoneDeleted;

  /// No description provided for @couldNotSaveMilestone.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the milestone'**
  String get couldNotSaveMilestone;

  /// No description provided for @couldNotDeleteMilestone.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete the milestone'**
  String get couldNotDeleteMilestone;

  /// No description provided for @planStatusFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t update the status'**
  String get planStatusFailed;

  /// No description provided for @deleteMilestoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this milestone?'**
  String get deleteMilestoneTitle;

  /// No description provided for @deleteMilestoneBody.
  ///
  /// In en, this message translates to:
  /// **'\"{agenda}\" and its attachments will be removed. This can\'t be undone.'**
  String deleteMilestoneBody(String agenda);

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @soon.
  ///
  /// In en, this message translates to:
  /// **'Soon'**
  String get soon;

  /// No description provided for @teamShuffle.
  ///
  /// In en, this message translates to:
  /// **'Team Shuffle'**
  String get teamShuffle;

  /// No description provided for @namePicker.
  ///
  /// In en, this message translates to:
  /// **'Name Picker'**
  String get namePicker;

  /// No description provided for @timer.
  ///
  /// In en, this message translates to:
  /// **'Timer'**
  String get timer;

  /// No description provided for @participation.
  ///
  /// In en, this message translates to:
  /// **'Participation'**
  String get participation;

  /// No description provided for @homeworkCheck.
  ///
  /// In en, this message translates to:
  /// **'Homework Check'**
  String get homeworkCheck;

  /// No description provided for @balancedTeams.
  ///
  /// In en, this message translates to:
  /// **'Balanced Teams'**
  String get balancedTeams;

  /// No description provided for @seatingPlan.
  ///
  /// In en, this message translates to:
  /// **'Seating Plan'**
  String get seatingPlan;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @absentQuestion.
  ///
  /// In en, this message translates to:
  /// **'Absent?'**
  String get absentQuestion;

  /// No description provided for @startOver.
  ///
  /// In en, this message translates to:
  /// **'Start over'**
  String get startOver;

  /// No description provided for @fewerTeams.
  ///
  /// In en, this message translates to:
  /// **'Fewer teams'**
  String get fewerTeams;

  /// No description provided for @moreTeams.
  ///
  /// In en, this message translates to:
  /// **'More teams'**
  String get moreTeams;

  /// No description provided for @roles.
  ///
  /// In en, this message translates to:
  /// **'Roles'**
  String get roles;

  /// No description provided for @shuffle.
  ///
  /// In en, this message translates to:
  /// **'Shuffle'**
  String get shuffle;

  /// No description provided for @again.
  ///
  /// In en, this message translates to:
  /// **'Again'**
  String get again;

  /// No description provided for @teamRed.
  ///
  /// In en, this message translates to:
  /// **'Red'**
  String get teamRed;

  /// No description provided for @teamBlue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get teamBlue;

  /// No description provided for @teamGreen.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get teamGreen;

  /// No description provided for @teamYellow.
  ///
  /// In en, this message translates to:
  /// **'Yellow'**
  String get teamYellow;

  /// No description provided for @teamPurple.
  ///
  /// In en, this message translates to:
  /// **'Purple'**
  String get teamPurple;

  /// No description provided for @teamOrange.
  ///
  /// In en, this message translates to:
  /// **'Orange'**
  String get teamOrange;

  /// No description provided for @teamPink.
  ///
  /// In en, this message translates to:
  /// **'Pink'**
  String get teamPink;

  /// No description provided for @teamTeal.
  ///
  /// In en, this message translates to:
  /// **'Teal'**
  String get teamTeal;

  /// No description provided for @roleLeader.
  ///
  /// In en, this message translates to:
  /// **'Leader'**
  String get roleLeader;

  /// No description provided for @roleTimekeeper.
  ///
  /// In en, this message translates to:
  /// **'Timekeeper'**
  String get roleTimekeeper;

  /// No description provided for @roleRecorder.
  ///
  /// In en, this message translates to:
  /// **'Recorder'**
  String get roleRecorder;

  /// No description provided for @roleReporter.
  ///
  /// In en, this message translates to:
  /// **'Reporter'**
  String get roleReporter;

  /// No description provided for @roleChecker.
  ///
  /// In en, this message translates to:
  /// **'Checker'**
  String get roleChecker;

  /// No description provided for @roleEncourager.
  ///
  /// In en, this message translates to:
  /// **'Encourager'**
  String get roleEncourager;

  /// No description provided for @roleMaterials.
  ///
  /// In en, this message translates to:
  /// **'Materials'**
  String get roleMaterials;

  /// No description provided for @roleQuestioner.
  ///
  /// In en, this message translates to:
  /// **'Questioner'**
  String get roleQuestioner;

  /// No description provided for @roleHelper.
  ///
  /// In en, this message translates to:
  /// **'Helper'**
  String get roleHelper;

  /// No description provided for @oneMinuteLess.
  ///
  /// In en, this message translates to:
  /// **'One minute less'**
  String get oneMinuteLess;

  /// No description provided for @oneMinuteMore.
  ///
  /// In en, this message translates to:
  /// **'One minute more'**
  String get oneMinuteMore;

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// No description provided for @comingSoonBody.
  ///
  /// In en, this message translates to:
  /// **'This part of the app isn\'t ready yet.'**
  String get comingSoonBody;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Pages, students, codes…'**
  String get searchHint;

  /// No description provided for @searchPagesHint.
  ///
  /// In en, this message translates to:
  /// **'Search the app…'**
  String get searchPagesHint;

  /// No description provided for @searchSuggested.
  ///
  /// In en, this message translates to:
  /// **'Suggested'**
  String get searchSuggested;

  /// No description provided for @searchPages.
  ///
  /// In en, this message translates to:
  /// **'Pages'**
  String get searchPages;

  /// No description provided for @searchPeople.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get searchPeople;

  /// No description provided for @searchFound.
  ///
  /// In en, this message translates to:
  /// **'{count} found'**
  String searchFound(int count);

  /// No description provided for @searchMinChars.
  ///
  /// In en, this message translates to:
  /// **'Type {count} letters to search people'**
  String searchMinChars(int count);

  /// No description provided for @searchNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing found for “{query}”'**
  String searchNothing(String query);

  /// No description provided for @searchNothingBody.
  ///
  /// In en, this message translates to:
  /// **'Try another spelling, a student code or a page name.'**
  String get searchNothingBody;

  /// No description provided for @searchNothingPagesBody.
  ///
  /// In en, this message translates to:
  /// **'Try another word for the page.'**
  String get searchNothingPagesBody;

  /// No description provided for @searchShowMore.
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get searchShowMore;

  /// No description provided for @searchLeft.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get searchLeft;

  /// No description provided for @searchGrade.
  ///
  /// In en, this message translates to:
  /// **'Grade {grade}'**
  String searchGrade(int grade);

  /// No description provided for @searchFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t search people.'**
  String get searchFailed;

  /// No description provided for @colleaguesActive.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 active colleague} other{{count} active colleagues}}'**
  String colleaguesActive(int count);

  /// No description provided for @colleaguesNone.
  ///
  /// In en, this message translates to:
  /// **'No colleagues found.'**
  String get colleaguesNone;

  /// No description provided for @colleaguesNoneMatching.
  ///
  /// In en, this message translates to:
  /// **'No colleagues match your search.'**
  String get colleaguesNoneMatching;

  /// No description provided for @colleaguesNoPhone.
  ///
  /// In en, this message translates to:
  /// **'No phone number'**
  String get colleaguesNoPhone;

  /// No description provided for @colleaguesCall.
  ///
  /// In en, this message translates to:
  /// **'Call {name}'**
  String colleaguesCall(String name);

  /// No description provided for @colleaguesMessage.
  ///
  /// In en, this message translates to:
  /// **'Message {name}'**
  String colleaguesMessage(String name);

  /// No description provided for @colleaguesCopied.
  ///
  /// In en, this message translates to:
  /// **'Number copied'**
  String get colleaguesCopied;

  /// No description provided for @colleaguesCantCall.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the phone app.'**
  String get colleaguesCantCall;

  /// No description provided for @colleaguesLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load colleagues.'**
  String get colleaguesLoadFailed;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @resetFilters.
  ///
  /// In en, this message translates to:
  /// **'Reset filters'**
  String get resetFilters;

  /// No description provided for @pointsFor.
  ///
  /// In en, this message translates to:
  /// **'For {date}'**
  String pointsFor(String date);

  /// No description provided for @pointsEdited.
  ///
  /// In en, this message translates to:
  /// **'edited'**
  String get pointsEdited;

  /// No description provided for @pointsRefreshFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t refresh your points.'**
  String get pointsRefreshFailed;

  /// No description provided for @pointsWiderPeriod.
  ///
  /// In en, this message translates to:
  /// **'Try a wider period.'**
  String get pointsWiderPeriod;

  /// No description provided for @colleaguesSwipeCall.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get colleaguesSwipeCall;

  /// No description provided for @colleaguesSwipeMessage.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get colleaguesSwipeMessage;

  /// No description provided for @classStudentsTab.
  ///
  /// In en, this message translates to:
  /// **'Students'**
  String get classStudentsTab;

  /// No description provided for @classGradesTab.
  ///
  /// In en, this message translates to:
  /// **'Grades'**
  String get classGradesTab;

  /// No description provided for @classBehaviorTab.
  ///
  /// In en, this message translates to:
  /// **'Behavior'**
  String get classBehaviorTab;

  /// No description provided for @classStudentCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 student} other{{count} students}}'**
  String classStudentCount(int count);

  /// No description provided for @classLeft.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get classLeft;

  /// No description provided for @classPresent.
  ///
  /// In en, this message translates to:
  /// **'Present'**
  String get classPresent;

  /// No description provided for @classContacts.
  ///
  /// In en, this message translates to:
  /// **'Contacts'**
  String get classContacts;

  /// No description provided for @classNoContacts.
  ///
  /// In en, this message translates to:
  /// **'No contacts yet.'**
  String get classNoContacts;

  /// No description provided for @classEditContacts.
  ///
  /// In en, this message translates to:
  /// **'Edit contacts'**
  String get classEditContacts;

  /// No description provided for @classNoStudents.
  ///
  /// In en, this message translates to:
  /// **'No students in this class.'**
  String get classNoStudents;

  /// No description provided for @classNoHomeroom.
  ///
  /// In en, this message translates to:
  /// **'No class assigned'**
  String get classNoHomeroom;

  /// No description provided for @classNoHomeroomBody.
  ///
  /// In en, this message translates to:
  /// **'You aren\'t the homeroom teacher of a class this year.'**
  String get classNoHomeroomBody;

  /// No description provided for @classGradesNone.
  ///
  /// In en, this message translates to:
  /// **'No grades yet'**
  String get classGradesNone;

  /// No description provided for @classGradesFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load grades.'**
  String get classGradesFailed;

  /// No description provided for @classDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get classDaily;

  /// No description provided for @classGraded.
  ///
  /// In en, this message translates to:
  /// **'Graded'**
  String get classGraded;

  /// No description provided for @classCatAttend.
  ///
  /// In en, this message translates to:
  /// **'Attend'**
  String get classCatAttend;

  /// No description provided for @classCatBooks.
  ///
  /// In en, this message translates to:
  /// **'Books'**
  String get classCatBooks;

  /// No description provided for @classCatHomework.
  ///
  /// In en, this message translates to:
  /// **'HW'**
  String get classCatHomework;

  /// No description provided for @classCatActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get classCatActive;

  /// No description provided for @classCatNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get classCatNotes;

  /// No description provided for @classBehaviorFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load behavior.'**
  String get classBehaviorFailed;

  /// No description provided for @classPositive.
  ///
  /// In en, this message translates to:
  /// **'Positive'**
  String get classPositive;

  /// No description provided for @classNeedsAttention.
  ///
  /// In en, this message translates to:
  /// **'Needs attention'**
  String get classNeedsAttention;

  /// No description provided for @classNoMarks.
  ///
  /// In en, this message translates to:
  /// **'No marks yet'**
  String get classNoMarks;

  /// No description provided for @classFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get classFilterAll;

  /// No description provided for @classReports.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 report} other{{count} reports}}'**
  String classReports(int count);

  /// No description provided for @classNoMatchingReports.
  ///
  /// In en, this message translates to:
  /// **'No reports match this filter.'**
  String get classNoMatchingReports;

  /// No description provided for @trendWeek.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get trendWeek;

  /// No description provided for @trendMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get trendMonth;

  /// No description provided for @trendAllSubjects.
  ///
  /// In en, this message translates to:
  /// **'All subjects'**
  String get trendAllSubjects;

  /// No description provided for @trendStudents.
  ///
  /// In en, this message translates to:
  /// **'Students'**
  String get trendStudents;

  /// No description provided for @trendSubjects.
  ///
  /// In en, this message translates to:
  /// **'Subjects'**
  String get trendSubjects;

  /// No description provided for @trendFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the trend'**
  String get trendFailed;

  /// No description provided for @trendFallingFirst.
  ///
  /// In en, this message translates to:
  /// **'Falling first'**
  String get trendFallingFirst;

  /// No description provided for @trendRisingFirst.
  ///
  /// In en, this message translates to:
  /// **'Rising first'**
  String get trendRisingFirst;

  /// No description provided for @gradeWithTeams.
  ///
  /// In en, this message translates to:
  /// **'Grade {className} with these teams'**
  String gradeWithTeams(String className);

  /// No description provided for @annualPlan.
  ///
  /// In en, this message translates to:
  /// **'Annual Plan'**
  String get annualPlan;

  /// No description provided for @planGoals.
  ///
  /// In en, this message translates to:
  /// **'Goals'**
  String get planGoals;

  /// No description provided for @annualPlansFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the plans.'**
  String get annualPlansFailed;

  /// No description provided for @annualPlansNone.
  ///
  /// In en, this message translates to:
  /// **'No annual plans yet. Tap + to make one, or fill it from a .docx.'**
  String get annualPlansNone;

  /// No description provided for @annualPlanNoWeeks.
  ///
  /// In en, this message translates to:
  /// **'This plan has no weeks yet.'**
  String get annualPlanNoWeeks;

  /// No description provided for @annualPlanGrades.
  ///
  /// In en, this message translates to:
  /// **'Grades {grades}'**
  String annualPlanGrades(String grades);

  /// No description provided for @annualPlanClasses.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 class} other{{count} classes}}'**
  String annualPlanClasses(int count);

  /// No description provided for @annualPlanWeeks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 week} other{{count} weeks}}'**
  String annualPlanWeeks(int count);

  /// No description provided for @annualPlanSharedBy.
  ///
  /// In en, this message translates to:
  /// **'Shared by {name}'**
  String annualPlanSharedBy(String name);

  /// No description provided for @annualPlanShared.
  ///
  /// In en, this message translates to:
  /// **'Shared with your department'**
  String get annualPlanShared;

  /// No description provided for @annualPlanThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get annualPlanThisWeek;

  /// No description provided for @annualPlanObjectives.
  ///
  /// In en, this message translates to:
  /// **'Objectives'**
  String get annualPlanObjectives;

  /// No description provided for @annualPlanHomework.
  ///
  /// In en, this message translates to:
  /// **'Homework'**
  String get annualPlanHomework;

  /// No description provided for @notMarkedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} not marked'**
  String notMarkedCount(int count);

  /// No description provided for @allMarked.
  ///
  /// In en, this message translates to:
  /// **'All marked'**
  String get allMarked;

  /// No description provided for @notMarked.
  ///
  /// In en, this message translates to:
  /// **'not marked'**
  String get notMarked;

  /// No description provided for @notFinished.
  ///
  /// In en, this message translates to:
  /// **'{count} not finished'**
  String notFinished(int count);

  /// No description provided for @scoreEveryCategory.
  ///
  /// In en, this message translates to:
  /// **'Score every category for {count} student(s) first'**
  String scoreEveryCategory(int count);

  /// No description provided for @oldGradingLesson.
  ///
  /// In en, this message translates to:
  /// **'this lesson was marked before the new grading, so it uses the old categories'**
  String get oldGradingLesson;

  /// No description provided for @profileAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get profileAccount;

  /// No description provided for @profileApp.
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get profileApp;

  /// No description provided for @profileEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get profileEmail;

  /// No description provided for @profilePhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get profilePhone;

  /// No description provided for @profilePassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get profilePassword;

  /// No description provided for @profileSystem.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get profileSystem;

  /// No description provided for @profileSystemHint.
  ///
  /// In en, this message translates to:
  /// **'Language, color, theme'**
  String get profileSystemHint;

  /// No description provided for @profileSuggestions.
  ///
  /// In en, this message translates to:
  /// **'Suggestions'**
  String get profileSuggestions;

  /// No description provided for @profileLogOut.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get profileLogOut;

  /// No description provided for @profileNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get profileNotSet;

  /// No description provided for @profileContactTitle.
  ///
  /// In en, this message translates to:
  /// **'Contact details'**
  String get profileContactTitle;

  /// No description provided for @profileInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address'**
  String get profileInvalidEmail;

  /// No description provided for @profileInvalidPhone.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid phone number'**
  String get profileInvalidPhone;

  /// No description provided for @profileContactSaved.
  ///
  /// In en, this message translates to:
  /// **'Contact details updated'**
  String get profileContactSaved;

  /// No description provided for @profileContactFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t update contact details'**
  String get profileContactFailed;

  /// No description provided for @suggestionsLead.
  ///
  /// In en, this message translates to:
  /// **'Ideas, problems, questions — we read every one.'**
  String get suggestionsLead;

  /// No description provided for @suggestionsPrompt.
  ///
  /// In en, this message translates to:
  /// **'What should we improve?'**
  String get suggestionsPrompt;

  /// No description provided for @suggestionsHint.
  ///
  /// In en, this message translates to:
  /// **'Type your suggestion…'**
  String get suggestionsHint;

  /// No description provided for @suggestionsAnonymous.
  ///
  /// In en, this message translates to:
  /// **'Anonymous'**
  String get suggestionsAnonymous;

  /// No description provided for @suggestionsSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get suggestionsSend;

  /// No description provided for @suggestionsSentButton.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get suggestionsSentButton;

  /// No description provided for @suggestionsSent.
  ///
  /// In en, this message translates to:
  /// **'Sent — thank you!'**
  String get suggestionsSent;

  /// No description provided for @suggestionsFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not send. Try again.'**
  String get suggestionsFailed;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @calendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get calendar;

  /// No description provided for @calToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get calToday;

  /// No description provided for @calMonthView.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get calMonthView;

  /// No description provided for @calScheduleView.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get calScheduleView;

  /// No description provided for @calNewEvent.
  ///
  /// In en, this message translates to:
  /// **'New event'**
  String get calNewEvent;

  /// No description provided for @calEditEvent.
  ///
  /// In en, this message translates to:
  /// **'Edit event'**
  String get calEditEvent;

  /// No description provided for @calEvents.
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get calEvents;

  /// No description provided for @calHolidays.
  ///
  /// In en, this message translates to:
  /// **'Holidays'**
  String get calHolidays;

  /// No description provided for @calTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms'**
  String get calTerms;

  /// No description provided for @calExams.
  ///
  /// In en, this message translates to:
  /// **'Exams'**
  String get calExams;

  /// No description provided for @calAllEvents.
  ///
  /// In en, this message translates to:
  /// **'All events'**
  String get calAllEvents;

  /// No description provided for @calNothingOnDay.
  ///
  /// In en, this message translates to:
  /// **'Nothing on this day'**
  String get calNothingOnDay;

  /// No description provided for @calEvent.
  ///
  /// In en, this message translates to:
  /// **'Event'**
  String get calEvent;

  /// No description provided for @calHoliday.
  ///
  /// In en, this message translates to:
  /// **'Holiday'**
  String get calHoliday;

  /// No description provided for @calTermStarts.
  ///
  /// In en, this message translates to:
  /// **'Term starts'**
  String get calTermStarts;

  /// No description provided for @calTermEnds.
  ///
  /// In en, this message translates to:
  /// **'Term ends'**
  String get calTermEnds;

  /// No description provided for @calExamPeriod.
  ///
  /// In en, this message translates to:
  /// **'Exam period'**
  String get calExamPeriod;

  /// No description provided for @calAllDay.
  ///
  /// In en, this message translates to:
  /// **'All day'**
  String get calAllDay;

  /// No description provided for @calCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get calCancelled;

  /// No description provided for @calDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get calDraft;

  /// No description provided for @calCancelEvent.
  ///
  /// In en, this message translates to:
  /// **'Cancel event'**
  String get calCancelEvent;

  /// No description provided for @calCancelEventQ.
  ///
  /// In en, this message translates to:
  /// **'Cancel this event?'**
  String get calCancelEventQ;

  /// No description provided for @calDeleteEventQ.
  ///
  /// In en, this message translates to:
  /// **'Delete this event?'**
  String get calDeleteEventQ;

  /// No description provided for @calEventCancelled.
  ///
  /// In en, this message translates to:
  /// **'Event cancelled'**
  String get calEventCancelled;

  /// No description provided for @calEventDeleted.
  ///
  /// In en, this message translates to:
  /// **'Event deleted'**
  String get calEventDeleted;

  /// No description provided for @calChangeFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the change'**
  String get calChangeFailed;

  /// No description provided for @calTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get calTitle;

  /// No description provided for @calTitleRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a title'**
  String get calTitleRequired;

  /// No description provided for @calCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get calCategory;

  /// No description provided for @calLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get calLocation;

  /// No description provided for @calDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get calDescription;

  /// No description provided for @calAudience.
  ///
  /// In en, this message translates to:
  /// **'Who sees it'**
  String get calAudience;

  /// No description provided for @calAddAudience.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get calAddAudience;

  /// No description provided for @calAllStaff.
  ///
  /// In en, this message translates to:
  /// **'All staff'**
  String get calAllStaff;

  /// No description provided for @calAllStudents.
  ///
  /// In en, this message translates to:
  /// **'All students'**
  String get calAllStudents;

  /// No description provided for @calGrade.
  ///
  /// In en, this message translates to:
  /// **'Grade'**
  String get calGrade;

  /// No description provided for @calClass.
  ///
  /// In en, this message translates to:
  /// **'Class'**
  String get calClass;

  /// No description provided for @calRole.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get calRole;

  /// No description provided for @calDepartment.
  ///
  /// In en, this message translates to:
  /// **'Dept'**
  String get calDepartment;

  /// No description provided for @calSaveAsDraft.
  ///
  /// In en, this message translates to:
  /// **'Save as draft'**
  String get calSaveAsDraft;

  /// No description provided for @calNotify.
  ///
  /// In en, this message translates to:
  /// **'Send a notification'**
  String get calNotify;

  /// No description provided for @calCatGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get calCatGeneral;

  /// No description provided for @calCatCeremony.
  ///
  /// In en, this message translates to:
  /// **'Ceremony'**
  String get calCatCeremony;

  /// No description provided for @calCatParentMeeting.
  ///
  /// In en, this message translates to:
  /// **'Parent meeting'**
  String get calCatParentMeeting;

  /// No description provided for @calCatTrip.
  ///
  /// In en, this message translates to:
  /// **'Trip'**
  String get calCatTrip;

  /// No description provided for @calCatSports.
  ///
  /// In en, this message translates to:
  /// **'Sports'**
  String get calCatSports;

  /// No description provided for @calCatCompetition.
  ///
  /// In en, this message translates to:
  /// **'Competition'**
  String get calCatCompetition;

  /// No description provided for @calCatDeadline.
  ///
  /// In en, this message translates to:
  /// **'Deadline'**
  String get calCatDeadline;

  /// No description provided for @calCatStaff.
  ///
  /// In en, this message translates to:
  /// **'Staff'**
  String get calCatStaff;

  /// No description provided for @calCatOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get calCatOther;

  /// No description provided for @myLessonAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Lesson analysis results'**
  String get myLessonAnalysis;

  /// No description provided for @myAnalysisShort.
  ///
  /// In en, this message translates to:
  /// **'My Analysis'**
  String get myAnalysisShort;

  /// No description provided for @lessonAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Lesson Analysis'**
  String get lessonAnalysis;

  /// No description provided for @laNoneYet.
  ///
  /// In en, this message translates to:
  /// **'No analyses yet. When one of your lessons is analysed, the results and feedback show up here.'**
  String get laNoneYet;

  /// No description provided for @laTotalPoints.
  ///
  /// In en, this message translates to:
  /// **'Total points'**
  String get laTotalPoints;

  /// No description provided for @laThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get laThisMonth;

  /// No description provided for @laLastMonth.
  ///
  /// In en, this message translates to:
  /// **'Last month'**
  String get laLastMonth;

  /// No description provided for @laAllTime.
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get laAllTime;

  /// No description provided for @laAnalyses.
  ///
  /// In en, this message translates to:
  /// **'Analyses'**
  String get laAnalyses;

  /// No description provided for @laLatest.
  ///
  /// In en, this message translates to:
  /// **'Latest'**
  String get laLatest;

  /// No description provided for @laNotesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} notes'**
  String laNotesCount(int count);

  /// No description provided for @laNoNotes.
  ///
  /// In en, this message translates to:
  /// **'No notes'**
  String get laNoNotes;

  /// No description provided for @laMyDepartment.
  ///
  /// In en, this message translates to:
  /// **'My department'**
  String get laMyDepartment;

  /// No description provided for @laAnalysedOf.
  ///
  /// In en, this message translates to:
  /// **'{analysed} of {total} teachers analysed'**
  String laAnalysedOf(int analysed, int total);

  /// No description provided for @laAnalysesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} analyses'**
  String laAnalysesCount(int count);

  /// No description provided for @laNotAnalysed.
  ///
  /// In en, this message translates to:
  /// **'Not analysed yet'**
  String get laNotAnalysed;

  /// No description provided for @laSortLast.
  ///
  /// In en, this message translates to:
  /// **'Last analysed'**
  String get laSortLast;

  /// No description provided for @laSortMost.
  ///
  /// In en, this message translates to:
  /// **'Most points'**
  String get laSortMost;

  /// No description provided for @laSortLeast.
  ///
  /// In en, this message translates to:
  /// **'Fewest points'**
  String get laSortLeast;

  /// No description provided for @laSortName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get laSortName;

  /// No description provided for @laNewAnalysis.
  ///
  /// In en, this message translates to:
  /// **'New analysis'**
  String get laNewAnalysis;

  /// No description provided for @laEditAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Edit analysis'**
  String get laEditAnalysis;

  /// No description provided for @laDeleteQ.
  ///
  /// In en, this message translates to:
  /// **'Delete this analysis?'**
  String get laDeleteQ;

  /// No description provided for @laDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Its points are taken back from the teacher.'**
  String get laDeleteBody;

  /// No description provided for @laDeleted.
  ///
  /// In en, this message translates to:
  /// **'Analysis deleted'**
  String get laDeleted;

  /// No description provided for @laTeacher.
  ///
  /// In en, this message translates to:
  /// **'Teacher'**
  String get laTeacher;

  /// No description provided for @laLesson.
  ///
  /// In en, this message translates to:
  /// **'Lesson'**
  String get laLesson;

  /// No description provided for @laNoLessons.
  ///
  /// In en, this message translates to:
  /// **'No lessons in the last 60 days that can be analysed.'**
  String get laNoLessons;

  /// No description provided for @laAnalysed.
  ///
  /// In en, this message translates to:
  /// **'analysed'**
  String get laAnalysed;

  /// No description provided for @laPoints.
  ///
  /// In en, this message translates to:
  /// **'Points'**
  String get laPoints;

  /// No description provided for @laNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get laNotes;

  /// No description provided for @laChooseTeacher.
  ///
  /// In en, this message translates to:
  /// **'Choose the teacher'**
  String get laChooseTeacher;

  /// No description provided for @laChooseLesson.
  ///
  /// In en, this message translates to:
  /// **'Choose the lesson'**
  String get laChooseLesson;

  /// No description provided for @laPointsWhole.
  ///
  /// In en, this message translates to:
  /// **'Points must be a whole number'**
  String get laPointsWhole;

  /// No description provided for @laSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get laSaved;

  /// No description provided for @laSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the analysis'**
  String get laSaveFailed;

  /// No description provided for @myDepartment.
  ///
  /// In en, this message translates to:
  /// **'My Department'**
  String get myDepartment;

  /// No description provided for @deptNone.
  ///
  /// In en, this message translates to:
  /// **'You don\'t lead a department.'**
  String get deptNone;

  /// No description provided for @deptHead.
  ///
  /// In en, this message translates to:
  /// **'Head'**
  String get deptHead;

  /// No description provided for @deptDeputy.
  ///
  /// In en, this message translates to:
  /// **'Deputy'**
  String get deptDeputy;

  /// No description provided for @deptCounts.
  ///
  /// In en, this message translates to:
  /// **'{subjects} subjects · {members} members'**
  String deptCounts(int subjects, int members);

  /// No description provided for @deptLessons.
  ///
  /// In en, this message translates to:
  /// **'Lessons'**
  String get deptLessons;

  /// No description provided for @deptAttendanceTaken.
  ///
  /// In en, this message translates to:
  /// **'Attendance taken'**
  String get deptAttendanceTaken;

  /// No description provided for @deptGradesEntered.
  ///
  /// In en, this message translates to:
  /// **'Grades entered'**
  String get deptGradesEntered;

  /// No description provided for @deptGrades.
  ///
  /// In en, this message translates to:
  /// **'Grades'**
  String get deptGrades;

  /// No description provided for @deptAvgGrade.
  ///
  /// In en, this message translates to:
  /// **'Avg grade'**
  String get deptAvgGrade;

  /// No description provided for @deptAttendance.
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get deptAttendance;

  /// No description provided for @deptExamAvg.
  ///
  /// In en, this message translates to:
  /// **'Exam avg'**
  String get deptExamAvg;

  /// No description provided for @deptKpi.
  ///
  /// In en, this message translates to:
  /// **'KPI'**
  String get deptKpi;

  /// No description provided for @deptTeachers.
  ///
  /// In en, this message translates to:
  /// **'Teachers'**
  String get deptTeachers;

  /// No description provided for @deptSubjects.
  ///
  /// In en, this message translates to:
  /// **'Subjects'**
  String get deptSubjects;

  /// No description provided for @deptClasses.
  ///
  /// In en, this message translates to:
  /// **'Classes'**
  String get deptClasses;

  /// No description provided for @deptAllClasses.
  ///
  /// In en, this message translates to:
  /// **'All classes'**
  String get deptAllClasses;

  /// No description provided for @deptMeetings.
  ///
  /// In en, this message translates to:
  /// **'Meetings'**
  String get deptMeetings;

  /// No description provided for @deptMeetingsNone.
  ///
  /// In en, this message translates to:
  /// **'No meetings'**
  String get deptMeetingsNone;

  /// No description provided for @deptMeetingNew.
  ///
  /// In en, this message translates to:
  /// **'New meeting'**
  String get deptMeetingNew;

  /// No description provided for @deptMeetingTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get deptMeetingTitle;

  /// No description provided for @deptMeetingLength.
  ///
  /// In en, this message translates to:
  /// **'Periods'**
  String get deptMeetingLength;

  /// No description provided for @deptMeetingRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove \"{title}\"?'**
  String deptMeetingRemove(String title);

  /// No description provided for @deptMeetingRemoveBody.
  ///
  /// In en, this message translates to:
  /// **'Members are notified.'**
  String get deptMeetingRemoveBody;

  /// No description provided for @deptMeetingClashes.
  ///
  /// In en, this message translates to:
  /// **'Saved · {count} lessons clash'**
  String deptMeetingClashes(int count);

  /// No description provided for @deptRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get deptRemove;

  /// No description provided for @deptSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save'**
  String get deptSaveFailed;

  /// No description provided for @deptLabs.
  ///
  /// In en, this message translates to:
  /// **'Labs'**
  String get deptLabs;

  /// No description provided for @deptLabWeek.
  ///
  /// In en, this message translates to:
  /// **'Week {week}'**
  String deptLabWeek(String week);

  /// No description provided for @deptLabThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get deptLabThisWeek;

  /// No description provided for @deptLabRoom.
  ///
  /// In en, this message translates to:
  /// **'Lab room'**
  String get deptLabRoom;

  /// No description provided for @deptLabOnRequest.
  ///
  /// In en, this message translates to:
  /// **'Classroom, lab on request'**
  String get deptLabOnRequest;

  /// No description provided for @deptLabPractical.
  ///
  /// In en, this message translates to:
  /// **'Practical in the classroom'**
  String get deptLabPractical;

  /// No description provided for @deptLabNone.
  ///
  /// In en, this message translates to:
  /// **'No lab'**
  String get deptLabNone;

  /// No description provided for @deptLabEveryWeek.
  ///
  /// In en, this message translates to:
  /// **'Every week'**
  String get deptLabEveryWeek;

  /// No description provided for @deptLabWeekOnly.
  ///
  /// In en, this message translates to:
  /// **'Week {week} only'**
  String deptLabWeekOnly(String week);

  /// No description provided for @deptLabClash.
  ///
  /// In en, this message translates to:
  /// **'Two lessons in the lab room'**
  String get deptLabClash;

  /// No description provided for @deptLabNoPeriods.
  ///
  /// In en, this message translates to:
  /// **'No periods'**
  String get deptLabNoPeriods;

  /// No description provided for @deptLabNoLessons.
  ///
  /// In en, this message translates to:
  /// **'No lessons'**
  String get deptLabNoLessons;

  /// No description provided for @deptObjectives.
  ///
  /// In en, this message translates to:
  /// **'Lesson objectives'**
  String get deptObjectives;

  /// No description provided for @deptObjectivesSummary.
  ///
  /// In en, this message translates to:
  /// **'{weeks, plural, =1{1 week} other{{weeks} weeks}} · {done}/{total} covered'**
  String deptObjectivesSummary(int weeks, int done, int total);

  /// No description provided for @deptObjectivesNone.
  ///
  /// In en, this message translates to:
  /// **'No objectives in their lesson plans for this period'**
  String get deptObjectivesNone;

  /// No description provided for @deptObjectiveTicked.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Ticked in 1 lesson} other{Ticked in {count} lessons}}'**
  String deptObjectiveTicked(int count);

  /// No description provided for @deptObjectiveNotTicked.
  ///
  /// In en, this message translates to:
  /// **'Not ticked on a lesson yet'**
  String get deptObjectiveNotTicked;

  /// No description provided for @deptGradesShort.
  ///
  /// In en, this message translates to:
  /// **'Gr {grades}'**
  String deptGradesShort(String grades);

  /// No description provided for @cashier.
  ///
  /// In en, this message translates to:
  /// **'Cashier'**
  String get cashier;

  /// No description provided for @cashReview.
  ///
  /// In en, this message translates to:
  /// **'Behaviour marks with no reason'**
  String get cashReview;

  /// No description provided for @cashSync.
  ///
  /// In en, this message translates to:
  /// **'Sync grades'**
  String get cashSync;

  /// No description provided for @cashSyncFailed.
  ///
  /// In en, this message translates to:
  /// **'Sync failed'**
  String get cashSyncFailed;

  /// No description provided for @cashSyncedThrough.
  ///
  /// In en, this message translates to:
  /// **'Synced through {date}'**
  String cashSyncedThrough(String date);

  /// No description provided for @cashClasses.
  ///
  /// In en, this message translates to:
  /// **'Classes'**
  String get cashClasses;

  /// No description provided for @cashRanking.
  ///
  /// In en, this message translates to:
  /// **'School ranking'**
  String get cashRanking;

  /// No description provided for @cashSearch.
  ///
  /// In en, this message translates to:
  /// **'Student name'**
  String get cashSearch;

  /// No description provided for @cashAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get cashAmount;

  /// No description provided for @cashNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get cashNote;

  /// No description provided for @cashSpend.
  ///
  /// In en, this message translates to:
  /// **'Spend'**
  String get cashSpend;

  /// No description provided for @cashAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get cashAdd;

  /// No description provided for @cashResetQ.
  ///
  /// In en, this message translates to:
  /// **'Set this balance to \$0?'**
  String get cashResetQ;

  /// No description provided for @cashResetZero.
  ///
  /// In en, this message translates to:
  /// **'Reset to \$0'**
  String get cashResetZero;

  /// No description provided for @cashHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get cashHistory;

  /// No description provided for @cashNoHistory.
  ///
  /// In en, this message translates to:
  /// **'No history yet'**
  String get cashNoHistory;

  /// No description provided for @attendanceCheck.
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get attendanceCheck;

  /// No description provided for @attNotMarked.
  ///
  /// In en, this message translates to:
  /// **'Not marked'**
  String get attNotMarked;

  /// No description provided for @attOnNow.
  ///
  /// In en, this message translates to:
  /// **'On now'**
  String get attOnNow;

  /// No description provided for @attMarked.
  ///
  /// In en, this message translates to:
  /// **'Marked'**
  String get attMarked;

  /// No description provided for @attLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get attLater;

  /// No description provided for @attNoStudents.
  ///
  /// In en, this message translates to:
  /// **'No students'**
  String get attNoStudents;

  /// No description provided for @attOnlyMissing.
  ///
  /// In en, this message translates to:
  /// **'Only classes with unmarked lessons'**
  String get attOnlyMissing;

  /// No description provided for @attNoLessons.
  ///
  /// In en, this message translates to:
  /// **'No lessons on this day'**
  String get attNoLessons;

  /// No description provided for @attAbsent.
  ///
  /// In en, this message translates to:
  /// **'Absent'**
  String get attAbsent;

  /// No description provided for @attLate.
  ///
  /// In en, this message translates to:
  /// **'Late'**
  String get attLate;

  /// No description provided for @attStatistics.
  ///
  /// In en, this message translates to:
  /// **'Attendance statistics'**
  String get attStatistics;

  /// No description provided for @attThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get attThisWeek;

  /// No description provided for @attThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get attThisMonth;

  /// No description provided for @attAttendanceRate.
  ///
  /// In en, this message translates to:
  /// **'Attendance rate'**
  String get attAttendanceRate;

  /// No description provided for @attPresent.
  ///
  /// In en, this message translates to:
  /// **'Present'**
  String get attPresent;

  /// No description provided for @attExcused.
  ///
  /// In en, this message translates to:
  /// **'Excused'**
  String get attExcused;

  /// No description provided for @attByClass.
  ///
  /// In en, this message translates to:
  /// **'By class'**
  String get attByClass;

  /// No description provided for @attByStudent.
  ///
  /// In en, this message translates to:
  /// **'By student'**
  String get attByStudent;

  /// No description provided for @attNoMarks.
  ///
  /// In en, this message translates to:
  /// **'No attendance marks in this period'**
  String get attNoMarks;

  /// No description provided for @substitutions.
  ///
  /// In en, this message translates to:
  /// **'Substitution'**
  String get substitutions;

  /// No description provided for @subNewAbsence.
  ///
  /// In en, this message translates to:
  /// **'New absence'**
  String get subNewAbsence;

  /// No description provided for @subNone.
  ///
  /// In en, this message translates to:
  /// **'No substitutions in these two weeks'**
  String get subNone;

  /// No description provided for @subNoLessonsYet.
  ///
  /// In en, this message translates to:
  /// **'No lessons arranged yet — tap the absence to cover its lessons.'**
  String get subNoLessonsYet;

  /// No description provided for @subLessonsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} lessons'**
  String subLessonsCount(int count);

  /// No description provided for @subRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get subRemove;

  /// No description provided for @subRemoveQ.
  ///
  /// In en, this message translates to:
  /// **'Remove substitution?'**
  String get subRemoveQ;

  /// No description provided for @subRemoveBody.
  ///
  /// In en, this message translates to:
  /// **'{lesson} at {time} goes back to its original teacher. Nobody is notified.'**
  String subRemoveBody(String lesson, String time);

  /// No description provided for @subRemoved.
  ///
  /// In en, this message translates to:
  /// **'Substitution removed'**
  String get subRemoved;

  /// No description provided for @subCover.
  ///
  /// In en, this message translates to:
  /// **'Cover'**
  String get subCover;

  /// No description provided for @subMerge.
  ///
  /// In en, this message translates to:
  /// **'Merge'**
  String get subMerge;

  /// No description provided for @subCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get subCancel;

  /// No description provided for @subNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get subNext;

  /// No description provided for @subReasonSick.
  ///
  /// In en, this message translates to:
  /// **'Sick'**
  String get subReasonSick;

  /// No description provided for @subReasonPersonal.
  ///
  /// In en, this message translates to:
  /// **'Personal'**
  String get subReasonPersonal;

  /// No description provided for @subReasonTrip.
  ///
  /// In en, this message translates to:
  /// **'Business trip'**
  String get subReasonTrip;

  /// No description provided for @subReasonTraining.
  ///
  /// In en, this message translates to:
  /// **'Training'**
  String get subReasonTraining;

  /// No description provided for @subCoverFor.
  ///
  /// In en, this message translates to:
  /// **'Cover for {name}'**
  String subCoverFor(String name);

  /// No description provided for @subNoAffected.
  ///
  /// In en, this message translates to:
  /// **'This absence has no lessons.'**
  String get subNoAffected;

  /// No description provided for @subArranged.
  ///
  /// In en, this message translates to:
  /// **'Already arranged'**
  String get subArranged;

  /// No description provided for @subPickEach.
  ///
  /// In en, this message translates to:
  /// **'Pick a substitute or a lesson for each one'**
  String get subPickEach;

  /// No description provided for @subSaved.
  ///
  /// In en, this message translates to:
  /// **'Covers saved'**
  String get subSaved;

  /// No description provided for @subBusy.
  ///
  /// In en, this message translates to:
  /// **'busy'**
  String get subBusy;

  /// No description provided for @subAbsent.
  ///
  /// In en, this message translates to:
  /// **'absent'**
  String get subAbsent;

  /// No description provided for @subUnavailable.
  ///
  /// In en, this message translates to:
  /// **'unavailable'**
  String get subUnavailable;

  /// No description provided for @subSubject.
  ///
  /// In en, this message translates to:
  /// **'subject'**
  String get subSubject;

  /// No description provided for @subKnowsClass.
  ///
  /// In en, this message translates to:
  /// **'knows class'**
  String get subKnowsClass;

  /// No description provided for @subCoversMonth.
  ///
  /// In en, this message translates to:
  /// **'{count} covers/mo'**
  String subCoversMonth(int count);

  /// No description provided for @subSubstitute.
  ///
  /// In en, this message translates to:
  /// **'Substitute'**
  String get subSubstitute;

  /// No description provided for @subMergeWith.
  ///
  /// In en, this message translates to:
  /// **'Merge with'**
  String get subMergeWith;

  /// No description provided for @subAssignAnyway.
  ///
  /// In en, this message translates to:
  /// **'Assign anyway'**
  String get subAssignAnyway;

  /// No description provided for @staffPoints.
  ///
  /// In en, this message translates to:
  /// **'Staff Points'**
  String get staffPoints;

  /// No description provided for @spAward.
  ///
  /// In en, this message translates to:
  /// **'Award points'**
  String get spAward;

  /// No description provided for @spAwardShort.
  ///
  /// In en, this message translates to:
  /// **'Award'**
  String get spAwardShort;

  /// No description provided for @spDeduct.
  ///
  /// In en, this message translates to:
  /// **'Deduct'**
  String get spDeduct;

  /// No description provided for @spThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get spThisWeek;

  /// No description provided for @spThisYear.
  ///
  /// In en, this message translates to:
  /// **'This year'**
  String get spThisYear;

  /// No description provided for @spChooseRecipients.
  ///
  /// In en, this message translates to:
  /// **'Choose who'**
  String get spChooseRecipients;

  /// No description provided for @spAllTeachers.
  ///
  /// In en, this message translates to:
  /// **'All teachers'**
  String get spAllTeachers;

  /// No description provided for @spNoCategory.
  ///
  /// In en, this message translates to:
  /// **'No category'**
  String get spNoCategory;

  /// No description provided for @spNoteRequired.
  ///
  /// In en, this message translates to:
  /// **'Write a note'**
  String get spNoteRequired;

  /// No description provided for @spSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved for {count}'**
  String spSaved(int count);

  /// No description provided for @spSomeFailed.
  ///
  /// In en, this message translates to:
  /// **'{count} couldn\'t be saved'**
  String spSomeFailed(int count);

  /// No description provided for @fundings.
  ///
  /// In en, this message translates to:
  /// **'Fundings'**
  String get fundings;

  /// No description provided for @fundNew.
  ///
  /// In en, this message translates to:
  /// **'New funding'**
  String get fundNew;

  /// No description provided for @fundNone.
  ///
  /// In en, this message translates to:
  /// **'No savings yet'**
  String get fundNone;

  /// No description provided for @fundDeposits.
  ///
  /// In en, this message translates to:
  /// **'Deposits'**
  String get fundDeposits;

  /// No description provided for @fundWithdrawals.
  ///
  /// In en, this message translates to:
  /// **'Withdrawals'**
  String get fundWithdrawals;

  /// No description provided for @fundBalance.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get fundBalance;

  /// No description provided for @fundDeposit.
  ///
  /// In en, this message translates to:
  /// **'Deposit'**
  String get fundDeposit;

  /// No description provided for @fundWithdrawal.
  ///
  /// In en, this message translates to:
  /// **'Withdrawal'**
  String get fundWithdrawal;

  /// No description provided for @fundPerson.
  ///
  /// In en, this message translates to:
  /// **'Person'**
  String get fundPerson;

  /// No description provided for @fundAmountPositive.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount above zero'**
  String get fundAmountPositive;

  /// No description provided for @lunchDuty.
  ///
  /// In en, this message translates to:
  /// **'Lunch duty'**
  String get lunchDuty;

  /// No description provided for @tagLab.
  ///
  /// In en, this message translates to:
  /// **'Lab lesson'**
  String get tagLab;

  /// No description provided for @tagAfter.
  ///
  /// In en, this message translates to:
  /// **'After-school lesson'**
  String get tagAfter;

  /// No description provided for @updTitle.
  ///
  /// In en, this message translates to:
  /// **'Updates'**
  String get updTitle;

  /// No description provided for @updNothingNew.
  ///
  /// In en, this message translates to:
  /// **'Nothing new this week'**
  String get updNothingNew;

  /// No description provided for @updJustNow.
  ///
  /// In en, this message translates to:
  /// **'just now'**
  String get updJustNow;

  /// No description provided for @updMinutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} min ago'**
  String updMinutesAgo(int count);

  /// No description provided for @updHoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} h ago'**
  String updHoursAgo(int count);

  /// No description provided for @updYesterday.
  ///
  /// In en, this message translates to:
  /// **'yesterday'**
  String get updYesterday;

  /// No description provided for @updDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} days ago'**
  String updDaysAgo(int count);

  /// No description provided for @updPoints.
  ///
  /// In en, this message translates to:
  /// **'{points} points'**
  String updPoints(String points);

  /// No description provided for @updTakenFrom.
  ///
  /// In en, this message translates to:
  /// **'Taken from {name}'**
  String updTakenFrom(String name);

  /// No description provided for @updAddedTo.
  ///
  /// In en, this message translates to:
  /// **'Added to {name}'**
  String updAddedTo(String name);

  /// No description provided for @updUpcomingEvent.
  ///
  /// In en, this message translates to:
  /// **'Coming up'**
  String get updUpcomingEvent;

  /// No description provided for @updTomorrow.
  ///
  /// In en, this message translates to:
  /// **'tomorrow'**
  String get updTomorrow;

  /// No description provided for @dombitTooltip.
  ///
  /// In en, this message translates to:
  /// **'Dombit \$ PDF for last week'**
  String get dombitTooltip;

  /// No description provided for @dombitFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not make the PDF'**
  String get dombitFailed;

  /// No description provided for @updates.
  ///
  /// In en, this message translates to:
  /// **'Updates'**
  String get updates;

  /// No description provided for @whatsNewPhotoZoomTitle.
  ///
  /// In en, this message translates to:
  /// **'Tap a photo to enlarge it'**
  String get whatsNewPhotoZoomTitle;

  /// No description provided for @whatsNewAttendanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Attendance statistics'**
  String get whatsNewAttendanceTitle;

  /// No description provided for @whatsNewAttendanceBody.
  ///
  /// In en, this message translates to:
  /// **'Attendance rates by class and student'**
  String get whatsNewAttendanceBody;

  /// No description provided for @whatsNewPasskeysTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with a passkey'**
  String get whatsNewPasskeysTitle;

  /// No description provided for @whatsNewPasskeysBody.
  ///
  /// In en, this message translates to:
  /// **'Use your fingerprint or face instead of a password'**
  String get whatsNewPasskeysBody;

  /// No description provided for @whatsNewPhotoZoomBody.
  ///
  /// In en, this message translates to:
  /// **'Profile photos open full-size everywhere'**
  String get whatsNewPhotoZoomBody;

  /// No description provided for @whatsNewGradingTitle.
  ///
  /// In en, this message translates to:
  /// **'New daily grading'**
  String get whatsNewGradingTitle;

  /// No description provided for @whatsNewGradingBody.
  ///
  /// In en, this message translates to:
  /// **'Five categories, lateness now deducts points'**
  String get whatsNewGradingBody;

  /// No description provided for @myAnalysis.
  ///
  /// In en, this message translates to:
  /// **'My Analysis'**
  String get myAnalysis;

  /// No description provided for @tourReplay.
  ///
  /// In en, this message translates to:
  /// **'Take the tour'**
  String get tourReplay;

  /// No description provided for @tourSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get tourSkip;

  /// No description provided for @tourFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get tourFinish;

  /// No description provided for @tourProgress.
  ///
  /// In en, this message translates to:
  /// **'{current} of {total}'**
  String tourProgress(int current, int total);

  /// No description provided for @tourWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome, {name}!'**
  String tourWelcomeTitle(String name);

  /// No description provided for @tourWelcomeBody.
  ///
  /// In en, this message translates to:
  /// **'Here\'s a one-minute look at the main parts of the app. You can skip it and take it again any time from your Profile.'**
  String get tourWelcomeBody;

  /// No description provided for @tourScheduleTitle.
  ///
  /// In en, this message translates to:
  /// **'Your day at a glance'**
  String get tourScheduleTitle;

  /// No description provided for @tourScheduleBody.
  ///
  /// In en, this message translates to:
  /// **'Today\'s lessons and meetings, with the one in progress highlighted. Tap it to take attendance and grade the lesson.'**
  String get tourScheduleBody;

  /// No description provided for @tourUpdatesTitle.
  ///
  /// In en, this message translates to:
  /// **'Updates'**
  String get tourUpdatesTitle;

  /// No description provided for @tourUpdatesBody.
  ///
  /// In en, this message translates to:
  /// **'Your latest points, savings, announcements and upcoming events roll by here. Swipe sideways to flip through them.'**
  String get tourUpdatesBody;

  /// No description provided for @tourAppsTitle.
  ///
  /// In en, this message translates to:
  /// **'Your apps'**
  String get tourAppsTitle;

  /// No description provided for @tourAppsBody.
  ///
  /// In en, this message translates to:
  /// **'Every app you can use is here. Tap a tile to open it. Press and hold a tile to rearrange them; your order is saved.'**
  String get tourAppsBody;

  /// No description provided for @tourNotificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get tourNotificationsTitle;

  /// No description provided for @tourNotificationsBody.
  ///
  /// In en, this message translates to:
  /// **'New messages and updates for you land here.'**
  String get tourNotificationsBody;

  /// No description provided for @tourNavTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick navigation'**
  String get tourNavTitle;

  /// No description provided for @tourNavBody.
  ///
  /// In en, this message translates to:
  /// **'Your main apps are always one tap away at the bottom of the screen.'**
  String get tourNavBody;

  /// No description provided for @tourProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Your profile'**
  String get tourProfileTitle;

  /// No description provided for @tourProfileBody.
  ///
  /// In en, this message translates to:
  /// **'Settings, language, theme, suggestions and signing out. You can take this tour again from here.'**
  String get tourProfileBody;

  /// No description provided for @tourDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re all set!'**
  String get tourDoneTitle;

  /// No description provided for @tourDoneBody.
  ///
  /// In en, this message translates to:
  /// **'That\'s the tour. Anything new shows up in the Updates card on your Home.'**
  String get tourDoneBody;

  /// No description provided for @whatsNewCalendarTitle.
  ///
  /// In en, this message translates to:
  /// **'Calendar, analyses and more'**
  String get whatsNewCalendarTitle;

  /// No description provided for @whatsNewCalendarBody.
  ///
  /// In en, this message translates to:
  /// **'New on Home: Calendar, My Analysis, My Department for heads, and a guided tour.'**
  String get whatsNewCalendarBody;

  /// No description provided for @passkeySignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in with a passkey'**
  String get passkeySignIn;

  /// No description provided for @passkeyOfferTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in faster next time'**
  String get passkeyOfferTitle;

  /// No description provided for @passkeyOfferBody.
  ///
  /// In en, this message translates to:
  /// **'Add a passkey and next time sign in with Face ID, your fingerprint or your phone\'s passcode instead of a password.'**
  String get passkeyOfferBody;

  /// No description provided for @passkeyAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a passkey'**
  String get passkeyAdd;

  /// No description provided for @passkeyNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get passkeyNotNow;

  /// No description provided for @passkeyAdded.
  ///
  /// In en, this message translates to:
  /// **'Passkey added'**
  String get passkeyAdded;

  /// No description provided for @passkeyAddFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t add the passkey. Try again later.'**
  String get passkeyAddFailed;

  /// No description provided for @passkeyUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Passkeys aren\'t available on this phone yet.'**
  String get passkeyUnavailable;

  /// No description provided for @gradedTimesThisWeek.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Graded 1 time this week} other{Graded {count} times this week}}'**
  String gradedTimesThisWeek(int count);

  /// No description provided for @behaviorDeleteTooltip.
  ///
  /// In en, this message translates to:
  /// **'Delete entry and linked Dombit points'**
  String get behaviorDeleteTooltip;

  /// No description provided for @behaviorDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete behavior entry?'**
  String get behaviorDeleteTitle;

  /// No description provided for @behaviorDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'This removes {name}\'s behavior comment and any Dombit points linked to it. This can\'t be undone.'**
  String behaviorDeleteBody(String name);

  /// No description provided for @behaviorDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete entry'**
  String get behaviorDeleteConfirm;

  /// No description provided for @behaviorDeleted.
  ///
  /// In en, this message translates to:
  /// **'Behavior entry deleted.'**
  String get behaviorDeleted;

  /// No description provided for @behaviorDeletedWithPoints.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Behavior entry and 1 linked point record deleted.} other{Behavior entry and {count} linked point records deleted.}}'**
  String behaviorDeletedWithPoints(int count);

  /// No description provided for @behaviorDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete this behavior entry.'**
  String get behaviorDeleteFailed;

  /// No description provided for @resetGradesTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset grades'**
  String get resetGradesTitle;

  /// No description provided for @resetGradesNoActiveYear.
  ///
  /// In en, this message translates to:
  /// **'There is no active academic year.'**
  String get resetGradesNoActiveYear;

  /// No description provided for @resetGradesSelectClasses.
  ///
  /// In en, this message translates to:
  /// **'Select classes'**
  String get resetGradesSelectClasses;

  /// No description provided for @resetGradesSearchClasses.
  ///
  /// In en, this message translates to:
  /// **'Search classes'**
  String get resetGradesSearchClasses;

  /// No description provided for @resetGradesAllClasses.
  ///
  /// In en, this message translates to:
  /// **'All classes'**
  String get resetGradesAllClasses;

  /// No description provided for @resetGradesClassesSelected.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 class} other{{count} classes}}'**
  String resetGradesClassesSelected(int count);

  /// No description provided for @resetGradesGraded.
  ///
  /// In en, this message translates to:
  /// **'Graded'**
  String get resetGradesGraded;

  /// No description provided for @resetGradesAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get resetGradesAll;

  /// No description provided for @resetGradesSelectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all lessons'**
  String get resetGradesSelectAll;

  /// No description provided for @resetGradesSelectedCount.
  ///
  /// In en, this message translates to:
  /// **'{selected} of {total} selected'**
  String resetGradesSelectedCount(int selected, int total);

  /// No description provided for @resetGradesNothing.
  ///
  /// In en, this message translates to:
  /// **'No lessons to reset on this day.'**
  String get resetGradesNothing;

  /// No description provided for @resetGradesNothingGraded.
  ///
  /// In en, this message translates to:
  /// **'No lessons have grades yet.'**
  String get resetGradesNothingGraded;

  /// No description provided for @resetGradesGradedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} graded'**
  String resetGradesGradedCount(int count);

  /// No description provided for @resetGradesConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Reset 1 lesson · {date}?} other{Reset {count} lessons · {date}?}}'**
  String resetGradesConfirmTitle(int count, String date);

  /// No description provided for @resetGradesConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Scores and comments will be cleared. Attendance stays. The reset is logged.'**
  String get resetGradesConfirmBody;

  /// No description provided for @resetGradesCleared.
  ///
  /// In en, this message translates to:
  /// **'{count} grade records cleared.'**
  String resetGradesCleared(int count);

  /// No description provided for @resetGradesFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reset grades.'**
  String get resetGradesFailed;

  /// No description provided for @resetGradesClearSelection.
  ///
  /// In en, this message translates to:
  /// **'Clear selection'**
  String get resetGradesClearSelection;

  /// No description provided for @resetGradesPreviousDay.
  ///
  /// In en, this message translates to:
  /// **'Previous day'**
  String get resetGradesPreviousDay;

  /// No description provided for @resetGradesNextDay.
  ///
  /// In en, this message translates to:
  /// **'Next day'**
  String get resetGradesNextDay;

  /// No description provided for @laCurrentTerm.
  ///
  /// In en, this message translates to:
  /// **'Current term'**
  String get laCurrentTerm;

  /// No description provided for @laTerm.
  ///
  /// In en, this message translates to:
  /// **'Term'**
  String get laTerm;

  /// No description provided for @laObservationType.
  ///
  /// In en, this message translates to:
  /// **'Observation type'**
  String get laObservationType;

  /// No description provided for @laRoutine.
  ///
  /// In en, this message translates to:
  /// **'Routine'**
  String get laRoutine;

  /// No description provided for @laFormal.
  ///
  /// In en, this message translates to:
  /// **'Formal'**
  String get laFormal;

  /// No description provided for @laFollowUp.
  ///
  /// In en, this message translates to:
  /// **'Follow-up'**
  String get laFollowUp;

  /// No description provided for @laCommunication.
  ///
  /// In en, this message translates to:
  /// **'Communication'**
  String get laCommunication;

  /// No description provided for @laRecommendations.
  ///
  /// In en, this message translates to:
  /// **'Recommendations'**
  String get laRecommendations;

  /// No description provided for @laAction.
  ///
  /// In en, this message translates to:
  /// **'Action plan'**
  String get laAction;

  /// No description provided for @laKpiPoints.
  ///
  /// In en, this message translates to:
  /// **'KPI score'**
  String get laKpiPoints;

  /// No description provided for @laScoreMissing.
  ///
  /// In en, this message translates to:
  /// **'Score {count} more KPIs before saving.'**
  String laScoreMissing(int count);

  /// No description provided for @laTeacherToStudent.
  ///
  /// In en, this message translates to:
  /// **'Teacher → student'**
  String get laTeacherToStudent;

  /// No description provided for @laStudentToTeacher.
  ///
  /// In en, this message translates to:
  /// **'Student → teacher'**
  String get laStudentToTeacher;

  /// No description provided for @laStudentToStudent.
  ///
  /// In en, this message translates to:
  /// **'Student ↔ student'**
  String get laStudentToStudent;

  /// No description provided for @laRecCoverage.
  ///
  /// In en, this message translates to:
  /// **'Reach students at the back and corners'**
  String get laRecCoverage;

  /// No description provided for @laRecBalance.
  ///
  /// In en, this message translates to:
  /// **'Balance teacher and student communication'**
  String get laRecBalance;

  /// No description provided for @laRecMovement.
  ///
  /// In en, this message translates to:
  /// **'Move around the classroom'**
  String get laRecMovement;

  /// No description provided for @laRecQuestions.
  ///
  /// In en, this message translates to:
  /// **'Question beyond frequent volunteers'**
  String get laRecQuestions;

  /// No description provided for @laRecQuietStudents.
  ///
  /// In en, this message translates to:
  /// **'Invite quieter students to contribute'**
  String get laRecQuietStudents;

  /// No description provided for @laRecPeerTalk.
  ///
  /// In en, this message translates to:
  /// **'Use pair or group discussion'**
  String get laRecPeerTalk;

  /// No description provided for @laRecSeating.
  ///
  /// In en, this message translates to:
  /// **'Review seating and grouping'**
  String get laRecSeating;

  /// No description provided for @laRecRecheck.
  ///
  /// In en, this message translates to:
  /// **'Recheck less-involved areas next time'**
  String get laRecRecheck;

  /// No description provided for @ppTitle.
  ///
  /// In en, this message translates to:
  /// **'Point periods'**
  String get ppTitle;

  /// No description provided for @ppNew.
  ///
  /// In en, this message translates to:
  /// **'New period'**
  String get ppNew;

  /// No description provided for @ppEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit period'**
  String get ppEdit;

  /// No description provided for @ppName.
  ///
  /// In en, this message translates to:
  /// **'Name, e.g. Q2 2026-27'**
  String get ppName;

  /// No description provided for @ppCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get ppCurrent;

  /// No description provided for @ppOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get ppOpen;

  /// No description provided for @ppClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get ppClosed;

  /// No description provided for @ppClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get ppClose;

  /// No description provided for @ppReopen.
  ///
  /// In en, this message translates to:
  /// **'Reopen'**
  String get ppReopen;

  /// No description provided for @ppCloseBody.
  ///
  /// In en, this message translates to:
  /// **'Totals freeze and its points can\'t be changed until it\'s reopened.'**
  String get ppCloseBody;

  /// No description provided for @ppReopenBody.
  ///
  /// In en, this message translates to:
  /// **'Frozen totals are dropped; its points can be changed again.'**
  String get ppReopenBody;

  /// No description provided for @ppDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Only the period goes; its points stay.'**
  String get ppDeleteBody;

  /// No description provided for @ppEmpty.
  ///
  /// In en, this message translates to:
  /// **'No periods yet.'**
  String get ppEmpty;

  /// No description provided for @ppNoPoints.
  ///
  /// In en, this message translates to:
  /// **'No points in this period.'**
  String get ppNoPoints;

  /// No description provided for @ppDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get ppDone;

  /// No description provided for @ppRank.
  ///
  /// In en, this message translates to:
  /// **'#{rank} of {outOf}'**
  String ppRank(int rank, int outOf);

  /// No description provided for @ppAllTime.
  ///
  /// In en, this message translates to:
  /// **'All time {amount}'**
  String ppAllTime(String amount);

  /// No description provided for @ppPeriodPoints.
  ///
  /// In en, this message translates to:
  /// **'{name} points'**
  String ppPeriodPoints(String name);

  /// No description provided for @whatsNewPeriodsTitle.
  ///
  /// In en, this message translates to:
  /// **'Points by period'**
  String get whatsNewPeriodsTitle;

  /// No description provided for @whatsNewPeriodsBody.
  ///
  /// In en, this message translates to:
  /// **'Your score starts over each quarter; see your rank and past periods'**
  String get whatsNewPeriodsBody;

  /// No description provided for @ppThisTerm.
  ///
  /// In en, this message translates to:
  /// **'This term'**
  String get ppThisTerm;

  /// No description provided for @ppWholeTerm.
  ///
  /// In en, this message translates to:
  /// **'Whole term'**
  String get ppWholeTerm;

  /// No description provided for @ppUntil.
  ///
  /// In en, this message translates to:
  /// **'Until {date}'**
  String ppUntil(String date);

  /// No description provided for @rtTitle.
  ///
  /// In en, this message translates to:
  /// **'Ratings'**
  String get rtTitle;

  /// No description provided for @rtColleague.
  ///
  /// In en, this message translates to:
  /// **'Colleague'**
  String get rtColleague;

  /// No description provided for @rtStudent.
  ///
  /// In en, this message translates to:
  /// **'Student'**
  String get rtStudent;

  /// No description provided for @rtAuthority.
  ///
  /// In en, this message translates to:
  /// **'Authority'**
  String get rtAuthority;

  /// No description provided for @rtMyScore.
  ///
  /// In en, this message translates to:
  /// **'My score'**
  String get rtMyScore;

  /// No description provided for @rtNoCycle.
  ///
  /// In en, this message translates to:
  /// **'No open cycle'**
  String get rtNoCycle;

  /// No description provided for @rtRatesNobody.
  ///
  /// In en, this message translates to:
  /// **'Your role doesn\'t rate anyone yet.'**
  String get rtRatesNobody;

  /// No description provided for @rtProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} / {total} rated'**
  String rtProgress(int done, int total);

  /// No description provided for @rtClosesIn.
  ///
  /// In en, this message translates to:
  /// **'{title} closes in'**
  String rtClosesIn(String title);

  /// No description provided for @rtClosed.
  ///
  /// In en, this message translates to:
  /// **'{title} has closed'**
  String rtClosed(String title);

  /// No description provided for @rtDays.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get rtDays;

  /// No description provided for @rtHours.
  ///
  /// In en, this message translates to:
  /// **'hours'**
  String get rtHours;

  /// No description provided for @rtMinutes.
  ///
  /// In en, this message translates to:
  /// **'minutes'**
  String get rtMinutes;

  /// No description provided for @rtSeconds.
  ///
  /// In en, this message translates to:
  /// **'seconds'**
  String get rtSeconds;

  /// No description provided for @rtAllRated.
  ///
  /// In en, this message translates to:
  /// **'You\'ve rated everyone: no points off.'**
  String get rtAllRated;

  /// No description provided for @rtPenaltyWarning.
  ///
  /// In en, this message translates to:
  /// **'{left, plural, =1{1 person} other{{left} people}} left to rate. If it closes now, you lose {left} × {per} = {points} points.'**
  String rtPenaltyWarning(int left, int per, int points);

  /// No description provided for @rtNotRated.
  ///
  /// In en, this message translates to:
  /// **'Not rated'**
  String get rtNotRated;

  /// No description provided for @rtNobody.
  ///
  /// In en, this message translates to:
  /// **'There\'s nobody you can rate in this cycle.'**
  String get rtNobody;

  /// No description provided for @rtRatedEveryone.
  ///
  /// In en, this message translates to:
  /// **'You\'ve rated everyone. Thank you!'**
  String get rtRatedEveryone;

  /// No description provided for @rtNothingMatches.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches'**
  String get rtNothingMatches;

  /// No description provided for @rtNoQuestions.
  ///
  /// In en, this message translates to:
  /// **'This cycle has no categories yet.'**
  String get rtNoQuestions;

  /// No description provided for @rtSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved your rating of {name}'**
  String rtSaved(String name);

  /// No description provided for @rtSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the rating'**
  String get rtSaveFailed;

  /// No description provided for @rtLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave without submitting?'**
  String get rtLeaveTitle;

  /// No description provided for @rtLeaveBody.
  ///
  /// In en, this message translates to:
  /// **'The scores you picked here will be lost.'**
  String get rtLeaveBody;

  /// No description provided for @rtLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get rtLeave;

  /// No description provided for @rtQuestionOf.
  ///
  /// In en, this message translates to:
  /// **'Question {number} of {total}'**
  String rtQuestionOf(int number, int total);

  /// No description provided for @rtDontKnow.
  ///
  /// In en, this message translates to:
  /// **'I don\'t know'**
  String get rtDontKnow;

  /// No description provided for @rtSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get rtSubmit;

  /// No description provided for @rtNoScore.
  ///
  /// In en, this message translates to:
  /// **'No one has rated you yet.'**
  String get rtNoScore;

  /// No description provided for @rtTotal.
  ///
  /// In en, this message translates to:
  /// **'Total points'**
  String get rtTotal;

  /// No description provided for @rtStillOpen.
  ///
  /// In en, this message translates to:
  /// **'Still open'**
  String get rtStillOpen;

  /// No description provided for @rtStanding.
  ///
  /// In en, this message translates to:
  /// **'Standing'**
  String get rtStanding;

  /// No description provided for @rtNotRanked.
  ///
  /// In en, this message translates to:
  /// **'Not ranked'**
  String get rtNotRanked;

  /// No description provided for @rtBehind.
  ///
  /// In en, this message translates to:
  /// **'Behind'**
  String get rtBehind;

  /// No description provided for @rtBehindRank.
  ///
  /// In en, this message translates to:
  /// **'Behind #{rank}'**
  String rtBehindRank(int rank);

  /// No description provided for @rtFirst.
  ///
  /// In en, this message translates to:
  /// **'You\'re first'**
  String get rtFirst;

  /// No description provided for @rtAhead.
  ///
  /// In en, this message translates to:
  /// **'Ahead'**
  String get rtAhead;

  /// No description provided for @rtAheadRank.
  ///
  /// In en, this message translates to:
  /// **'Ahead of #{rank}'**
  String rtAheadRank(int rank);

  /// No description provided for @rtPenaltyIncluded.
  ///
  /// In en, this message translates to:
  /// **'Includes −{points}: {missed} not rated × {per}'**
  String rtPenaltyIncluded(int points, int missed, int per);

  /// No description provided for @whatsNewRatingsBody.
  ///
  /// In en, this message translates to:
  /// **'Rate your colleagues while a cycle is open, and see your own score'**
  String get whatsNewRatingsBody;

  /// No description provided for @rtTypeScore.
  ///
  /// In en, this message translates to:
  /// **'Or type a score, {min} to {max}'**
  String rtTypeScore(String min, String max);

  /// No description provided for @updateTitle.
  ///
  /// In en, this message translates to:
  /// **'A new version is available'**
  String get updateTitle;

  /// No description provided for @updateBody.
  ///
  /// In en, this message translates to:
  /// **'A new version of Dombit School is out. Update now?'**
  String get updateBody;

  /// No description provided for @updateLater.
  ///
  /// In en, this message translates to:
  /// **'Remind later'**
  String get updateLater;

  /// No description provided for @updateNow.
  ///
  /// In en, this message translates to:
  /// **'Update now'**
  String get updateNow;

  /// No description provided for @profilePasskeys.
  ///
  /// In en, this message translates to:
  /// **'Passkeys'**
  String get profilePasskeys;

  /// No description provided for @passkeysHint.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Face ID, your fingerprint or your phone\'s passcode instead of a password.'**
  String get passkeysHint;

  /// No description provided for @passkeyNone.
  ///
  /// In en, this message translates to:
  /// **'No passkeys yet.'**
  String get passkeyNone;

  /// No description provided for @passkeyLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your passkeys.'**
  String get passkeyLoadFailed;

  /// No description provided for @passkeyAlreadyHere.
  ///
  /// In en, this message translates to:
  /// **'This phone already has a passkey for your account.'**
  String get passkeyAlreadyHere;

  /// No description provided for @passkeyRename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get passkeyRename;

  /// No description provided for @passkeyNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. My phone'**
  String get passkeyNameHint;

  /// No description provided for @passkeySave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get passkeySave;

  /// No description provided for @passkeyChangeFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t change the passkey. Try again.'**
  String get passkeyChangeFailed;

  /// No description provided for @passkeyRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove this passkey?'**
  String get passkeyRemoveTitle;

  /// No description provided for @passkeyRemoveBody.
  ///
  /// In en, this message translates to:
  /// **'You won\'t be able to sign in with it any more.'**
  String get passkeyRemoveBody;

  /// No description provided for @passkeyRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get passkeyRemove;

  /// No description provided for @passkeyRemoved.
  ///
  /// In en, this message translates to:
  /// **'Passkey removed'**
  String get passkeyRemoved;

  /// No description provided for @passkeyLimit.
  ///
  /// In en, this message translates to:
  /// **'You can have up to {count} passkeys.'**
  String passkeyLimit(int count);

  /// No description provided for @passkeySynced.
  ///
  /// In en, this message translates to:
  /// **'Synced'**
  String get passkeySynced;

  /// No description provided for @passkeyNeverUsed.
  ///
  /// In en, this message translates to:
  /// **'Never used'**
  String get passkeyNeverUsed;

  /// No description provided for @passkeyLastUsed.
  ///
  /// In en, this message translates to:
  /// **'Used {date}'**
  String passkeyLastUsed(String date);

  /// No description provided for @passkeyUnnamed.
  ///
  /// In en, this message translates to:
  /// **'Passkey'**
  String get passkeyUnnamed;

  /// No description provided for @todayThings.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 thing today} other{{count} things today}}'**
  String todayThings(int count);

  /// No description provided for @todayGotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get todayGotIt;

  /// No description provided for @todayOpenSchedule.
  ///
  /// In en, this message translates to:
  /// **'Open schedule'**
  String get todayOpenSchedule;

  /// No description provided for @todayOpenCalendar.
  ///
  /// In en, this message translates to:
  /// **'Open calendar'**
  String get todayOpenCalendar;

  /// No description provided for @todayAllDay.
  ///
  /// In en, this message translates to:
  /// **'All day'**
  String get todayAllDay;

  /// No description provided for @todayEndsToday.
  ///
  /// In en, this message translates to:
  /// **'Ends today'**
  String get todayEndsToday;

  /// No description provided for @todayUntil.
  ///
  /// In en, this message translates to:
  /// **'Until {date}'**
  String todayUntil(String date);

  /// No description provided for @profileSecurity.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get profileSecurity;

  /// No description provided for @profileSecurityHint.
  ///
  /// In en, this message translates to:
  /// **'Password and passkeys'**
  String get profileSecurityHint;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to OneOrg'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Use your staff account'**
  String get loginSubtitle;

  /// No description provided for @loginUsername.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get loginUsername;

  /// No description provided for @loginPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get loginPassword;

  /// No description provided for @loginUsernameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your username'**
  String get loginUsernameHint;

  /// No description provided for @loginPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get loginPasswordHint;

  /// No description provided for @loginSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginSignIn;

  /// No description provided for @loginOr.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get loginOr;

  /// No description provided for @loginShowPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get loginShowPassword;

  /// No description provided for @loginHidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get loginHidePassword;

  /// No description provided for @loginUsernameShort.
  ///
  /// In en, this message translates to:
  /// **'Enter at least 3 characters.'**
  String get loginUsernameShort;

  /// No description provided for @loginPasswordShort.
  ///
  /// In en, this message translates to:
  /// **'Enter at least 6 characters.'**
  String get loginPasswordShort;

  /// No description provided for @prefsDescription.
  ///
  /// In en, this message translates to:
  /// **'Saved on this phone and only affect you.'**
  String get prefsDescription;

  /// No description provided for @prefsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get prefsAppearance;

  /// No description provided for @prefsAppearanceHint.
  ///
  /// In en, this message translates to:
  /// **'Choose the system color used across the whole app.'**
  String get prefsAppearanceHint;

  /// No description provided for @prefsTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get prefsTheme;

  /// No description provided for @prefsThemeHint.
  ///
  /// In en, this message translates to:
  /// **'Light or dark, and which dark shade to use.'**
  String get prefsThemeHint;

  /// No description provided for @prefsLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get prefsLight;

  /// No description provided for @prefsDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get prefsDark;

  /// No description provided for @prefsDarkShade.
  ///
  /// In en, this message translates to:
  /// **'Dark shade'**
  String get prefsDarkShade;

  /// No description provided for @prefsThemes.
  ///
  /// In en, this message translates to:
  /// **'Themes'**
  String get prefsThemes;

  /// No description provided for @prefsThemesHint.
  ///
  /// In en, this message translates to:
  /// **'Pictures, photos and colors. Each theme downloads only when you tap it.'**
  String get prefsThemesHint;

  /// No description provided for @packOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get packOff;

  /// No description provided for @packRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get packRemove;

  /// No description provided for @packFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t download the theme'**
  String get packFailed;

  /// No description provided for @packPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get packPhoto;

  /// No description provided for @packPhotoLevel.
  ///
  /// In en, this message translates to:
  /// **'Photo strength'**
  String get packPhotoLevel;

  /// No description provided for @packPicture.
  ///
  /// In en, this message translates to:
  /// **'Picture'**
  String get packPicture;

  /// No description provided for @packPattern.
  ///
  /// In en, this message translates to:
  /// **'Pattern'**
  String get packPattern;

  /// No description provided for @packPatternSize.
  ///
  /// In en, this message translates to:
  /// **'Pattern size'**
  String get packPatternSize;

  /// No description provided for @packColors.
  ///
  /// In en, this message translates to:
  /// **'Colors'**
  String get packColors;

  /// No description provided for @packColorsPack.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get packColorsPack;

  /// No description provided for @packColorsMine.
  ///
  /// In en, this message translates to:
  /// **'Mine'**
  String get packColorsMine;

  /// No description provided for @packGlass.
  ///
  /// In en, this message translates to:
  /// **'See-through pages'**
  String get packGlass;

  /// No description provided for @loginOffline.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Check your connection and try again.'**
  String get loginOffline;

  /// No description provided for @homeworkTitle.
  ///
  /// In en, this message translates to:
  /// **'Homework'**
  String get homeworkTitle;

  /// No description provided for @homeworkHint.
  ///
  /// In en, this message translates to:
  /// **'Choose the assignment for students.'**
  String get homeworkHint;

  /// No description provided for @homeworkPlan.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get homeworkPlan;

  /// No description provided for @homeworkNone.
  ///
  /// In en, this message translates to:
  /// **'No homework'**
  String get homeworkNone;

  /// No description provided for @homeworkCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get homeworkCustom;

  /// No description provided for @lessonNote.
  ///
  /// In en, this message translates to:
  /// **'Lesson note'**
  String get lessonNote;

  /// No description provided for @lessonNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Use this for lesson context; put assigned work above.'**
  String get lessonNoteHint;

  /// No description provided for @lessonNoteAdded.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get lessonNoteAdded;

  /// No description provided for @lessonNotePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Add lesson context'**
  String get lessonNotePlaceholder;

  /// No description provided for @draftSaved.
  ///
  /// In en, this message translates to:
  /// **'Draft saved'**
  String get draftSaved;

  /// No description provided for @draftBadge.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get draftBadge;

  /// No description provided for @draftHint.
  ///
  /// In en, this message translates to:
  /// **'Draft: fill in homework for most students to send it to reports'**
  String get draftHint;

  /// No description provided for @opensAt.
  ///
  /// In en, this message translates to:
  /// **'Opens at {time}'**
  String opensAt(String time);

  /// No description provided for @testLabel.
  ///
  /// In en, this message translates to:
  /// **'Test'**
  String get testLabel;

  /// No description provided for @testOutOf.
  ///
  /// In en, this message translates to:
  /// **'Out of {max} · lesson grade /100'**
  String testOutOf(int max);

  /// No description provided for @testScoresElsewhere.
  ///
  /// In en, this message translates to:
  /// **'Test grades are entered on the Tests page and count as a lesson grade out of 100.'**
  String get testScoresElsewhere;

  /// No description provided for @openTestGrades.
  ///
  /// In en, this message translates to:
  /// **'Open test grades'**
  String get openTestGrades;

  /// No description provided for @undoTest.
  ///
  /// In en, this message translates to:
  /// **'Undo test'**
  String get undoTest;

  /// No description provided for @undoTestConfirm.
  ///
  /// In en, this message translates to:
  /// **'Undo this test? The lesson goes back to daily scores.'**
  String get undoTestConfirm;

  /// No description provided for @testUndone.
  ///
  /// In en, this message translates to:
  /// **'Test undone'**
  String get testUndone;

  /// No description provided for @clearForTest.
  ///
  /// In en, this message translates to:
  /// **'Clear them and make this a test?'**
  String get clearForTest;

  /// No description provided for @clearForDailyScores.
  ///
  /// In en, this message translates to:
  /// **'Clear them and go back to daily scores?'**
  String get clearForDailyScores;

  /// No description provided for @needsConnection.
  ///
  /// In en, this message translates to:
  /// **'Needs a connection'**
  String get needsConnection;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @unsavedTestChanges.
  ///
  /// In en, this message translates to:
  /// **'Unsaved changes for {count} student(s) will be lost. Continue?'**
  String unsavedTestChanges(int count);

  /// No description provided for @testMaxRange.
  ///
  /// In en, this message translates to:
  /// **'Out of 1–1000'**
  String get testMaxRange;

  /// No description provided for @testNameHint.
  ///
  /// In en, this message translates to:
  /// **'Name (optional)'**
  String get testNameHint;

  /// No description provided for @testOutOfLabel.
  ///
  /// In en, this message translates to:
  /// **'Out of'**
  String get testOutOfLabel;

  /// No description provided for @testScored.
  ///
  /// In en, this message translates to:
  /// **'Scored'**
  String get testScored;

  /// No description provided for @testAverage.
  ///
  /// In en, this message translates to:
  /// **'Average'**
  String get testAverage;

  /// No description provided for @takeAttendanceFirst.
  ///
  /// In en, this message translates to:
  /// **'Take attendance on the lesson first'**
  String get takeAttendanceFirst;

  /// No description provided for @testsTitle.
  ///
  /// In en, this message translates to:
  /// **'Tests/Quizzes'**
  String get testsTitle;

  /// No description provided for @previousWeek.
  ///
  /// In en, this message translates to:
  /// **'Previous week'**
  String get previousWeek;

  /// No description provided for @nextWeek.
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get nextWeek;

  /// No description provided for @testsHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a lesson to make it a test; tap a test to score it. Its score counts as the lesson\'s daily grade.'**
  String get testsHint;

  /// No description provided for @addTest.
  ///
  /// In en, this message translates to:
  /// **'Test'**
  String get addTest;

  /// No description provided for @newTest.
  ///
  /// In en, this message translates to:
  /// **'New test'**
  String get newTest;

  /// No description provided for @createTest.
  ///
  /// In en, this message translates to:
  /// **'Create test'**
  String get createTest;

  /// No description provided for @tagLabReq.
  ///
  /// In en, this message translates to:
  /// **'Classroom, lab on request'**
  String get tagLabReq;

  /// No description provided for @tagPractical.
  ///
  /// In en, this message translates to:
  /// **'Practical in the classroom'**
  String get tagPractical;

  /// No description provided for @tagWeek.
  ///
  /// In en, this message translates to:
  /// **'Week {week}'**
  String tagWeek(String week);

  /// No description provided for @requestPoints.
  ///
  /// In en, this message translates to:
  /// **'Request points'**
  String get requestPoints;

  /// No description provided for @pointsRequestHint.
  ///
  /// In en, this message translates to:
  /// **'An admin must approve this request. It counts only after approval.'**
  String get pointsRequestHint;

  /// No description provided for @pointsRequestSent.
  ///
  /// In en, this message translates to:
  /// **'Request sent — waiting for approval'**
  String get pointsRequestSent;

  /// No description provided for @pointsPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get pointsPending;

  /// No description provided for @pointsRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get pointsRejected;

  /// No description provided for @pointsApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get pointsApproved;

  /// No description provided for @negative.
  ///
  /// In en, this message translates to:
  /// **'Negative'**
  String get negative;

  /// No description provided for @pointsShort.
  ///
  /// In en, this message translates to:
  /// **'pts'**
  String get pointsShort;

  /// No description provided for @pointsReason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get pointsReason;

  /// No description provided for @sendRequest.
  ///
  /// In en, this message translates to:
  /// **'Send request'**
  String get sendRequest;

  /// No description provided for @selfReported.
  ///
  /// In en, this message translates to:
  /// **'Self-reported'**
  String get selfReported;

  /// No description provided for @nothingPending.
  ///
  /// In en, this message translates to:
  /// **'Nothing pending'**
  String get nothingPending;

  /// No description provided for @approve.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get approve;

  /// No description provided for @reject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get reject;

  /// No description provided for @autoPenaltyRule.
  ///
  /// In en, this message translates to:
  /// **'Every day at {time}: -{points} KPI per lesson that ended with no attendance taken'**
  String autoPenaltyRule(String time, String points);

  /// No description provided for @autoPenaltyOn.
  ///
  /// In en, this message translates to:
  /// **'Auto penalty on'**
  String get autoPenaltyOn;

  /// No description provided for @autoPenaltyOff.
  ///
  /// In en, this message translates to:
  /// **'Auto penalty off'**
  String get autoPenaltyOff;

  /// No description provided for @cantChangeThis.
  ///
  /// In en, this message translates to:
  /// **'You can\'t change this'**
  String get cantChangeThis;

  /// No description provided for @agendaDone.
  ///
  /// In en, this message translates to:
  /// **'{done}/{total} done'**
  String agendaDone(int done, int total);

  /// No description provided for @agendaNext.
  ///
  /// In en, this message translates to:
  /// **'Next: {text}'**
  String agendaNext(String text);

  /// No description provided for @agendaUpNext.
  ///
  /// In en, this message translates to:
  /// **'Up next'**
  String get agendaUpNext;

  /// No description provided for @agendaWholePlan.
  ///
  /// In en, this message translates to:
  /// **'Whole plan'**
  String get agendaWholePlan;

  /// No description provided for @agendaUpNextOnly.
  ///
  /// In en, this message translates to:
  /// **'Up next only'**
  String get agendaUpNextOnly;

  /// No description provided for @agendaPlan.
  ///
  /// In en, this message translates to:
  /// **'Plan for this lesson'**
  String get agendaPlan;

  /// No description provided for @agendaRemove.
  ///
  /// In en, this message translates to:
  /// **'Take off this lesson'**
  String get agendaRemove;

  /// No description provided for @paceBehind.
  ///
  /// In en, this message translates to:
  /// **'{count} behind'**
  String paceBehind(int count);

  /// No description provided for @paceAhead.
  ///
  /// In en, this message translates to:
  /// **'{count} ahead'**
  String paceAhead(int count);

  /// No description provided for @paceOnTrack.
  ///
  /// In en, this message translates to:
  /// **'On track'**
  String get paceOnTrack;

  /// No description provided for @whatsNewAgendaTitle.
  ///
  /// In en, this message translates to:
  /// **'Lesson agenda'**
  String get whatsNewAgendaTitle;

  /// No description provided for @whatsNewAgendaBody.
  ///
  /// In en, this message translates to:
  /// **'Pick objectives from your lesson plan on a lesson, then tick them once covered. The lesson shows if the class is behind or ahead.'**
  String get whatsNewAgendaBody;

  /// No description provided for @profileIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Profile incomplete'**
  String get profileIncomplete;

  /// No description provided for @updProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Complete your profile'**
  String get updProfileTitle;

  /// No description provided for @updProfileWhen.
  ///
  /// In en, this message translates to:
  /// **'Takes a minute'**
  String get updProfileWhen;

  /// No description provided for @tasksDueToday.
  ///
  /// In en, this message translates to:
  /// **'Due today'**
  String get tasksDueToday;

  /// No description provided for @tasksDueThisDay.
  ///
  /// In en, this message translates to:
  /// **'Due this day'**
  String get tasksDueThisDay;

  /// No description provided for @tasksUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming tasks'**
  String get tasksUpcoming;

  /// No description provided for @taskHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get taskHigh;

  /// No description provided for @taskUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t update the task'**
  String get taskUpdateFailed;

  /// No description provided for @taskCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get taskCancelled;

  /// No description provided for @taskWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get taskWaiting;

  /// No description provided for @taskSentForConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Sent to your HOD to confirm'**
  String get taskSentForConfirmation;

  /// No description provided for @taskTakenBack.
  ///
  /// In en, this message translates to:
  /// **'Taken back'**
  String get taskTakenBack;

  /// No description provided for @taskAlreadyConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Already confirmed'**
  String get taskAlreadyConfirmed;

  /// No description provided for @taskSentBack.
  ///
  /// In en, this message translates to:
  /// **'Sent back: {note}'**
  String taskSentBack(String note);

  /// No description provided for @barTitle.
  ///
  /// In en, this message translates to:
  /// **'Bottom bar'**
  String get barTitle;

  /// No description provided for @barHint.
  ///
  /// In en, this message translates to:
  /// **'Hold an app and drag it into the bar, or tap it. Tap a tab to remove it.'**
  String get barHint;

  /// No description provided for @barRowHint.
  ///
  /// In en, this message translates to:
  /// **'Choose your tabs'**
  String get barRowHint;

  /// No description provided for @whatsNewBarTitle.
  ///
  /// In en, this message translates to:
  /// **'Your own bottom bar'**
  String get whatsNewBarTitle;

  /// No description provided for @whatsNewBarBody.
  ///
  /// In en, this message translates to:
  /// **'Choose which apps sit between Home and Profile in Profile → Bottom bar.'**
  String get whatsNewBarBody;

  /// No description provided for @barPickSlot.
  ///
  /// In en, this message translates to:
  /// **'The bar is full: tap the tab to replace.'**
  String get barPickSlot;

  /// No description provided for @parentsChats.
  ///
  /// In en, this message translates to:
  /// **'Chats with parents'**
  String get parentsChats;

  /// No description provided for @chatNone.
  ///
  /// In en, this message translates to:
  /// **'No chats.'**
  String get chatNone;

  /// No description provided for @chatStart.
  ///
  /// In en, this message translates to:
  /// **'No messages yet'**
  String get chatStart;

  /// No description provided for @chatTeacher.
  ///
  /// In en, this message translates to:
  /// **'class teacher'**
  String get chatTeacher;

  /// No description provided for @chatMother.
  ///
  /// In en, this message translates to:
  /// **'mother'**
  String get chatMother;

  /// No description provided for @chatFather.
  ///
  /// In en, this message translates to:
  /// **'father'**
  String get chatFather;

  /// No description provided for @chatParent.
  ///
  /// In en, this message translates to:
  /// **'parent'**
  String get chatParent;

  /// No description provided for @chatHint.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get chatHint;

  /// No description provided for @chatSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get chatSend;

  /// No description provided for @chatNotSent.
  ///
  /// In en, this message translates to:
  /// **'Not sent.'**
  String get chatNotSent;

  /// No description provided for @chatTapRetry.
  ///
  /// In en, this message translates to:
  /// **'Tap to send again.'**
  String get chatTapRetry;

  /// No description provided for @chatMute.
  ///
  /// In en, this message translates to:
  /// **'Mute'**
  String get chatMute;

  /// No description provided for @chatUnmute.
  ///
  /// In en, this message translates to:
  /// **'Unmute'**
  String get chatUnmute;

  /// No description provided for @chatMuted.
  ///
  /// In en, this message translates to:
  /// **'This chat won’t notify you.'**
  String get chatMuted;

  /// No description provided for @chatUnmuted.
  ///
  /// In en, this message translates to:
  /// **'This chat will notify you.'**
  String get chatUnmuted;

  /// No description provided for @chatAbout.
  ///
  /// In en, this message translates to:
  /// **'The student’s parents and class teachers see this chat. A later class teacher will see these messages too.'**
  String get chatAbout;

  /// No description provided for @absenceReports.
  ///
  /// In en, this message translates to:
  /// **'Absences from parents'**
  String get absenceReports;

  /// No description provided for @absenceNone.
  ///
  /// In en, this message translates to:
  /// **'Parents haven’t reported any absence.'**
  String get absenceNone;

  /// No description provided for @absenceSick.
  ///
  /// In en, this message translates to:
  /// **'Illness'**
  String get absenceSick;

  /// No description provided for @absenceFamily.
  ///
  /// In en, this message translates to:
  /// **'Family reasons'**
  String get absenceFamily;

  /// No description provided for @absenceTravel.
  ///
  /// In en, this message translates to:
  /// **'Travel'**
  String get absenceTravel;

  /// No description provided for @absenceOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get absenceOther;

  /// No description provided for @absenceConfirm.
  ///
  /// In en, this message translates to:
  /// **'Mark as seen'**
  String get absenceConfirm;

  /// No description provided for @absenceSeenBy.
  ///
  /// In en, this message translates to:
  /// **'Seen by {name}'**
  String absenceSeenBy(String name);

  /// No description provided for @absenceDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String absenceDays(int count);

  /// No description provided for @absenceReportedBy.
  ///
  /// In en, this message translates to:
  /// **'Reported by'**
  String get absenceReportedBy;

  /// No description provided for @absenceReportedAt.
  ///
  /// In en, this message translates to:
  /// **'Reported on'**
  String get absenceReportedAt;

  /// No description provided for @absenceDates.
  ///
  /// In en, this message translates to:
  /// **'Dates'**
  String get absenceDates;

  /// No description provided for @absenceReason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get absenceReason;

  /// No description provided for @absenceNote.
  ///
  /// In en, this message translates to:
  /// **'Parent’s note'**
  String get absenceNote;

  /// No description provided for @absenceStatus.
  ///
  /// In en, this message translates to:
  /// **'Class teacher'**
  String get absenceStatus;

  /// No description provided for @absenceNotSeen.
  ///
  /// In en, this message translates to:
  /// **'Not seen yet'**
  String get absenceNotSeen;

  /// No description provided for @absencePhones.
  ///
  /// In en, this message translates to:
  /// **'Phone numbers'**
  String get absencePhones;

  /// No description provided for @absenceChat.
  ///
  /// In en, this message translates to:
  /// **'Write to parents'**
  String get absenceChat;

  /// No description provided for @chatEmojis.
  ///
  /// In en, this message translates to:
  /// **'Emojis'**
  String get chatEmojis;

  /// No description provided for @chatKeyboard.
  ///
  /// In en, this message translates to:
  /// **'Keyboard'**
  String get chatKeyboard;

  /// No description provided for @chatPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get chatPhoto;

  /// No description provided for @chatCamera.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get chatCamera;

  /// No description provided for @chatGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get chatGallery;

  /// No description provided for @chatNoPhotoAccess.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t open the camera or photos. Allow it in the phone’s settings.'**
  String get chatNoPhotoAccess;

  /// No description provided for @planNew.
  ///
  /// In en, this message translates to:
  /// **'New plan'**
  String get planNew;

  /// No description provided for @planEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit plan'**
  String get planEdit;

  /// No description provided for @planCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy to my plans'**
  String get planCopy;

  /// No description provided for @planShare.
  ///
  /// In en, this message translates to:
  /// **'Share with my department'**
  String get planShare;

  /// No description provided for @planDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete plan'**
  String get planDelete;

  /// No description provided for @planDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this plan and all its weeks?'**
  String get planDeleteConfirm;

  /// No description provided for @planDeleted.
  ///
  /// In en, this message translates to:
  /// **'Plan deleted'**
  String get planDeleted;

  /// No description provided for @planTitleHint.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get planTitleHint;

  /// No description provided for @planSubject.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get planSubject;

  /// No description provided for @planClasses.
  ///
  /// In en, this message translates to:
  /// **'Classes'**
  String get planClasses;

  /// No description provided for @planNoLessons.
  ///
  /// In en, this message translates to:
  /// **'No lessons in the timetable this year'**
  String get planNoLessons;

  /// No description provided for @planPickSubject.
  ///
  /// In en, this message translates to:
  /// **'Pick a subject'**
  String get planPickSubject;

  /// No description provided for @planPickClass.
  ///
  /// In en, this message translates to:
  /// **'Pick a class'**
  String get planPickClass;

  /// No description provided for @planAddWeek.
  ///
  /// In en, this message translates to:
  /// **'Add week'**
  String get planAddWeek;

  /// No description provided for @planUpload.
  ///
  /// In en, this message translates to:
  /// **'Fill from .docx'**
  String get planUpload;

  /// No description provided for @planSample.
  ///
  /// In en, this message translates to:
  /// **'Sample .docx'**
  String get planSample;

  /// No description provided for @planWeeksRead.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 week read} other{{count} weeks read}}'**
  String planWeeksRead(int count);

  /// No description provided for @planUploadReplaces.
  ///
  /// In en, this message translates to:
  /// **'The file\'s weeks will replace the {count} weeks here.'**
  String planUploadReplaces(int count);

  /// No description provided for @planUnit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get planUnit;

  /// No description provided for @planTopic.
  ///
  /// In en, this message translates to:
  /// **'Topic'**
  String get planTopic;

  /// No description provided for @planOnePerLine.
  ///
  /// In en, this message translates to:
  /// **'One per line'**
  String get planOnePerLine;

  /// No description provided for @planRemoveWeek.
  ///
  /// In en, this message translates to:
  /// **'Remove week'**
  String get planRemoveWeek;

  /// No description provided for @planWeekDates.
  ///
  /// In en, this message translates to:
  /// **'Dates'**
  String get planWeekDates;

  /// No description provided for @planNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Leave without saving?'**
  String get planNotSaved;

  /// No description provided for @planCopyOf.
  ///
  /// In en, this message translates to:
  /// **'{title} (copy)'**
  String planCopyOf(String title);

  /// No description provided for @googleSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google'**
  String get googleSignIn;

  /// No description provided for @loginGoogleNotLinked.
  ///
  /// In en, this message translates to:
  /// **'This Google account isn\'t linked to OneOrg. Sign in with your password, then link Google in Profile → Security.'**
  String get loginGoogleNotLinked;

  /// No description provided for @googleSection.
  ///
  /// In en, this message translates to:
  /// **'Google'**
  String get googleSection;

  /// No description provided for @googleLink.
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get googleLink;

  /// No description provided for @googleLinked.
  ///
  /// In en, this message translates to:
  /// **'Google linked'**
  String get googleLinked;

  /// No description provided for @googleLinkFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t change Google sign-in. Try again.'**
  String get googleLinkFailed;

  /// No description provided for @googleLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load Google sign-in.'**
  String get googleLoadFailed;

  /// No description provided for @googleNotLinkedHint.
  ///
  /// In en, this message translates to:
  /// **'Sign in with your Google account instead of a password.'**
  String get googleNotLinkedHint;

  /// No description provided for @googleLinkedHint.
  ///
  /// In en, this message translates to:
  /// **'Linked'**
  String get googleLinkedHint;

  /// No description provided for @googleRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove Google sign-in?'**
  String get googleRemoveTitle;

  /// No description provided for @googleRemoveBody.
  ///
  /// In en, this message translates to:
  /// **'You won\'t be able to sign in with this Google account any more.'**
  String get googleRemoveBody;

  /// No description provided for @googleRemoved.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in removed'**
  String get googleRemoved;

  /// No description provided for @gradeChangeBanner.
  ///
  /// In en, this message translates to:
  /// **'Grading has closed: score changes now need approval.'**
  String get gradeChangeBanner;

  /// No description provided for @gradeChangeReasonHint.
  ///
  /// In en, this message translates to:
  /// **'Reason (optional)'**
  String get gradeChangeReasonHint;

  /// No description provided for @gradeChangeRequest.
  ///
  /// In en, this message translates to:
  /// **'Request'**
  String get gradeChangeRequest;

  /// No description provided for @gradeChangeSent.
  ///
  /// In en, this message translates to:
  /// **'Sent for approval ({count})'**
  String gradeChangeSent(int count);

  /// No description provided for @gradeChangeFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not send the request'**
  String get gradeChangeFailed;

  /// No description provided for @gradeChangePending.
  ///
  /// In en, this message translates to:
  /// **'Pending ({count})'**
  String gradeChangePending(int count);

  /// No description provided for @gradeChangeWithdraw.
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
  String get gradeChangeWithdraw;

  /// No description provided for @gradeChangeWithdrawFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not withdraw it'**
  String get gradeChangeWithdrawFailed;

  /// No description provided for @lessonSubject.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get lessonSubject;

  /// No description provided for @lessonSubjectFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not change the subject'**
  String get lessonSubjectFailed;

  /// No description provided for @examStatsAvg.
  ///
  /// In en, this message translates to:
  /// **'Avg'**
  String get examStatsAvg;

  /// No description provided for @examStatsMax.
  ///
  /// In en, this message translates to:
  /// **'Max'**
  String get examStatsMax;

  /// No description provided for @examStatsMin.
  ///
  /// In en, this message translates to:
  /// **'Min'**
  String get examStatsMin;

  /// No description provided for @examStatsGraded.
  ///
  /// In en, this message translates to:
  /// **'Graded'**
  String get examStatsGraded;

  /// No description provided for @examStatsClasses.
  ///
  /// In en, this message translates to:
  /// **'Classes of this grade'**
  String get examStatsClasses;

  /// No description provided for @examStatsGradeAvg.
  ///
  /// In en, this message translates to:
  /// **'Classes of this grade · average {pct}'**
  String examStatsGradeAvg(String pct);

  /// No description provided for @classAttendanceTab.
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get classAttendanceTab;

  /// No description provided for @classExamsTab.
  ///
  /// In en, this message translates to:
  /// **'Exams'**
  String get classExamsTab;

  /// No description provided for @classAttendanceToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get classAttendanceToday;

  /// No description provided for @classAttendanceFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load attendance.'**
  String get classAttendanceFailed;

  /// No description provided for @classExamsFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load exams.'**
  String get classExamsFailed;

  /// No description provided for @classNoExams.
  ///
  /// In en, this message translates to:
  /// **'No exams yet'**
  String get classNoExams;

  /// No description provided for @daysShort.
  ///
  /// In en, this message translates to:
  /// **'{count}d'**
  String daysShort(int count);

  /// No description provided for @studentTraitsTitle.
  ///
  /// In en, this message translates to:
  /// **'Characteristics'**
  String get studentTraitsTitle;

  /// No description provided for @studentTraitsSearch.
  ///
  /// In en, this message translates to:
  /// **'Search students'**
  String get studentTraitsSearch;

  /// No description provided for @studentTraitsAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get studentTraitsAll;

  /// No description provided for @studentTraitsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No students'**
  String get studentTraitsEmpty;

  /// No description provided for @studentTraitsAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get studentTraitsAdd;

  /// No description provided for @studentTraitsOwn.
  ///
  /// In en, this message translates to:
  /// **'Own characteristic'**
  String get studentTraitsOwn;

  /// No description provided for @studentTraitsNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get studentTraitsNotes;

  /// No description provided for @studentTraitsNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Not saved'**
  String get studentTraitsNotSaved;

  /// No description provided for @studentTraitsNotDeleted.
  ///
  /// In en, this message translates to:
  /// **'Not deleted'**
  String get studentTraitsNotDeleted;

  /// No description provided for @studentTraitsDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete “{name}”?'**
  String studentTraitsDeleteTitle(String name);

  /// No description provided for @sessionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Sessions'**
  String get sessionsTitle;

  /// No description provided for @sessionsDescription.
  ///
  /// In en, this message translates to:
  /// **'Devices and browsers signed in to your account. Revoke any you don\'t recognise.'**
  String get sessionsDescription;

  /// No description provided for @sessionsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 session} other{{count} sessions}}'**
  String sessionsCount(int count);

  /// No description provided for @sessionsName.
  ///
  /// In en, this message translates to:
  /// **'Session #{id}'**
  String sessionsName(int id);

  /// No description provided for @sessionsThisDevice.
  ///
  /// In en, this message translates to:
  /// **'This device'**
  String get sessionsThisDevice;

  /// No description provided for @sessionsActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get sessionsActive;

  /// No description provided for @sessionsRevoke.
  ///
  /// In en, this message translates to:
  /// **'Revoke'**
  String get sessionsRevoke;

  /// No description provided for @sessionsSignOutOthers.
  ///
  /// In en, this message translates to:
  /// **'Sign out others'**
  String get sessionsSignOutOthers;

  /// No description provided for @sessionsRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get sessionsRefresh;

  /// No description provided for @sessionsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No active sessions.'**
  String get sessionsEmpty;

  /// No description provided for @sessionsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load sessions.'**
  String get sessionsLoadFailed;

  /// No description provided for @sessionsRevoked.
  ///
  /// In en, this message translates to:
  /// **'Session signed out.'**
  String get sessionsRevoked;

  /// No description provided for @sessionsRevokeFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t sign out the session.'**
  String get sessionsRevokeFailed;

  /// No description provided for @sessionsOthersSignedOut.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Signed out 1 other session.} other{Signed out {count} other sessions.}}'**
  String sessionsOthersSignedOut(int count);

  /// No description provided for @drillAdminTitle.
  ///
  /// In en, this message translates to:
  /// **'Drill alarm'**
  String get drillAdminTitle;

  /// No description provided for @drillAdminHint.
  ///
  /// In en, this message translates to:
  /// **'Rings every staff phone like an alarm until each person taps I\'m safe or you end the drill.'**
  String get drillAdminHint;

  /// No description provided for @drillSound.
  ///
  /// In en, this message translates to:
  /// **'Sound'**
  String get drillSound;

  /// No description provided for @drillSoundLong.
  ///
  /// In en, this message translates to:
  /// **'Long alarm'**
  String get drillSoundLong;

  /// No description provided for @drillSoundShort.
  ///
  /// In en, this message translates to:
  /// **'Short alarm'**
  String get drillSoundShort;

  /// No description provided for @drillSoundBeep.
  ///
  /// In en, this message translates to:
  /// **'Beep'**
  String get drillSoundBeep;

  /// No description provided for @drillMessage.
  ///
  /// In en, this message translates to:
  /// **'Message (optional)'**
  String get drillMessage;

  /// No description provided for @drillTestSend.
  ///
  /// In en, this message translates to:
  /// **'Test: ring one person'**
  String get drillTestSend;

  /// No description provided for @drillTestHint.
  ///
  /// In en, this message translates to:
  /// **'Only the person you pick hears it and sees the alarm.'**
  String get drillTestHint;

  /// No description provided for @drillTestPerson.
  ///
  /// In en, this message translates to:
  /// **'Person'**
  String get drillTestPerson;

  /// No description provided for @drillTestPick.
  ///
  /// In en, this message translates to:
  /// **'Pick someone to ring.'**
  String get drillTestPick;

  /// No description provided for @drillTestConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Start a test drill?'**
  String get drillTestConfirmTitle;

  /// No description provided for @drillTestConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Only {name}\'s phone will ring.'**
  String drillTestConfirmBody(String name);

  /// No description provided for @drillTestRunning.
  ///
  /// In en, this message translates to:
  /// **'Test drill · {name}'**
  String drillTestRunning(String name);

  /// No description provided for @drillStaffFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load staff.'**
  String get drillStaffFailed;

  /// No description provided for @drillDefaultMessage.
  ///
  /// In en, this message translates to:
  /// **'School drill. Follow the evacuation plan.'**
  String get drillDefaultMessage;

  /// No description provided for @drillStart.
  ///
  /// In en, this message translates to:
  /// **'Start drill'**
  String get drillStart;

  /// No description provided for @drillStartConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Start a school-wide drill?'**
  String get drillStartConfirmTitle;

  /// No description provided for @drillStartConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Every staff phone will ring now.'**
  String get drillStartConfirmBody;

  /// No description provided for @drillStartFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t start the drill.'**
  String get drillStartFailed;

  /// No description provided for @drillEnd.
  ///
  /// In en, this message translates to:
  /// **'End drill'**
  String get drillEnd;

  /// No description provided for @drillEndFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t end the drill.'**
  String get drillEndFailed;

  /// No description provided for @drillRunning.
  ///
  /// In en, this message translates to:
  /// **'Drill running · {sound}'**
  String drillRunning(String sound);

  /// No description provided for @drillSafeCount.
  ///
  /// In en, this message translates to:
  /// **'{safe} of {total} safe'**
  String drillSafeCount(int safe, int total);

  /// No description provided for @drillNoDevice.
  ///
  /// In en, this message translates to:
  /// **'No phone that can ring'**
  String get drillNoDevice;

  /// No description provided for @drillTitle.
  ///
  /// In en, this message translates to:
  /// **'DRILL'**
  String get drillTitle;

  /// No description provided for @drillSafe.
  ///
  /// In en, this message translates to:
  /// **'I\'m safe'**
  String get drillSafe;

  /// No description provided for @drillAckFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send. Try again.'**
  String get drillAckFailed;

  /// No description provided for @drillDndTitle.
  ///
  /// In en, this message translates to:
  /// **'Drill alarms through Do Not Disturb'**
  String get drillDndTitle;

  /// No description provided for @drillDndHint.
  ///
  /// In en, this message translates to:
  /// **'Let school drill alarms ring even when the phone is on Do Not Disturb.'**
  String get drillDndHint;

  /// No description provided for @profileNudgeTitle.
  ///
  /// In en, this message translates to:
  /// **'Complete your profile:'**
  String get profileNudgeTitle;

  /// No description provided for @profileNudgePhoto.
  ///
  /// In en, this message translates to:
  /// **'Add a photo'**
  String get profileNudgePhoto;

  /// No description provided for @profileNudgePhone.
  ///
  /// In en, this message translates to:
  /// **'Add your phone number'**
  String get profileNudgePhone;

  /// No description provided for @profileNudgeEmail.
  ///
  /// In en, this message translates to:
  /// **'Add your email'**
  String get profileNudgeEmail;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ru', 'uz'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ru':
      return AppLocalizationsRu();
    case 'uz':
      return AppLocalizationsUz();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
