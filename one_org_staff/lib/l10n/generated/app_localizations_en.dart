// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get language => 'Language';

  @override
  String get mySchedule => 'My Schedule';

  @override
  String get today => 'Today';

  @override
  String get retry => 'Retry';

  @override
  String get loadLessonsFailed => 'Failed to fetch lessons. Please try again.';

  @override
  String noLessonsOn(String date) {
    return 'You have no lessons on $date.';
  }

  @override
  String nowFor(String duration) {
    return 'Now · $duration';
  }

  @override
  String durationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String durationHours(int hours) {
    return '${hours}h';
  }

  @override
  String durationHoursMinutes(int hours, int minutes) {
    return '${hours}h ${minutes}m';
  }

  @override
  String get substitution => 'Substitution';

  @override
  String get cancelled => 'Cancelled';

  @override
  String get meeting => 'Meeting';

  @override
  String get untitled => 'Untitled';

  @override
  String periodShort(int number) {
    return 'P$number';
  }

  @override
  String get noLessonRecord =>
      'This date has no lesson record to score: it\'s before the published timetable\'s start date, a holiday, or not generated yet.';

  @override
  String get attendance => 'Attendance';

  @override
  String get scores => 'Scores';

  @override
  String get present => 'Present';

  @override
  String get late => 'Late';

  @override
  String get absent => 'Absent';

  @override
  String get excused => 'Excused';

  @override
  String get presentShort => 'P';

  @override
  String get lateShort => 'L';

  @override
  String get absentShort => 'A';

  @override
  String get excusedShort => 'E';

  @override
  String minutesShort(int minutes) {
    return '${minutes}m';
  }

  @override
  String get minutesHint => 'min';

  @override
  String get materials => 'Materials';

  @override
  String get homeworkDone => 'HW done';

  @override
  String get homework => 'HW right';

  @override
  String get activity => 'Activity';

  @override
  String get notes => 'Notes';

  @override
  String get next => 'Next';

  @override
  String get saveAndNext => 'Save & next';

  @override
  String get save => 'Save';

  @override
  String get skip => 'Skip';

  @override
  String get saved => 'Saved';

  @override
  String get attendanceSaved => 'Attendance saved';

  @override
  String get scoresSaved => 'Scores saved';

  @override
  String studentsCount(int count) {
    return '$count students';
  }

  @override
  String addMinutesForLate(int count) {
    return 'Add minutes for $count late';
  }

  @override
  String needFixing(int count) {
    return '$count need fixing';
  }

  @override
  String toSave(int count) {
    return '$count to save';
  }

  @override
  String get fixHighlightedRows => 'Fix the highlighted rows first';

  @override
  String get lessonCancelledBanner =>
      'This lesson was cancelled; its scores are read-only.';

  @override
  String lessonCancelledReasonBanner(String reason) {
    return 'This lesson was cancelled ($reason); its scores are read-only.';
  }

  @override
  String get windowClosedBanner =>
      'Scores can be changed for 3 days after the lesson, and no later than Saturday 18:00. Ask an admin to correct this lesson.';

  @override
  String get noStudents =>
      'No students are enrolled in this class on this date.';

  @override
  String get unsavedTitle => 'Unsaved changes';

  @override
  String get unsavedBody => 'Leave without saving your changes?';

  @override
  String get stay => 'Stay';

  @override
  String get leave => 'Leave';

  @override
  String get commentHint => 'Comment';

  @override
  String get whyBelow40 => 'Why below 40? (required)';

  @override
  String get noteOptional => 'Note (optional with a reason)';

  @override
  String get foldAll => 'Fold all';

  @override
  String get unfoldAll => 'Unfold all';

  @override
  String get uploads => 'Uploads';

  @override
  String get offlinePrepareLessons => 'Prepare lessons for offline use';

  @override
  String get offlinePreparingLessons => 'Preparing lessons for offline use…';

  @override
  String get offlinePackMissing =>
      'Download today and the next school day before going offline.';

  @override
  String offlinePackReady(int count, String date, String time) {
    return 'Offline copy: $count lessons through $date, synced at $time.';
  }

  @override
  String get tryNow => 'Try now';

  @override
  String notAccepted(String reason) {
    return 'Not accepted: $reason';
  }

  @override
  String waitingForConnection(int tries) {
    return 'Waiting for a connection ($tries tries)';
  }

  @override
  String get discard => 'Discard';

  @override
  String get behavior => 'Behavior';

  @override
  String waitingToUpload(int count) {
    return '$count waiting to upload';
  }

  @override
  String notAcceptedCount(int count) {
    return '$count not accepted';
  }

  @override
  String signOutUnsent(int count) {
    return '$count saves are still on this phone and will be lost if you sign out.';
  }

  @override
  String get home => 'Home';

  @override
  String get schedule => 'Schedule';

  @override
  String get classShort => 'Class';

  @override
  String get myClass => 'My Class';

  @override
  String get grades => 'Grades';

  @override
  String get exams => 'Exams';

  @override
  String get timetable => 'Timetable';

  @override
  String get rewards => 'Rewards';

  @override
  String get colleagues => 'Colleagues';

  @override
  String get pointReport => 'Point Report';

  @override
  String get profile => 'Profile';

  @override
  String hiName(String name) {
    return 'Hi, $name';
  }

  @override
  String lessonsExamsCount(int lessons, int exams) {
    return 'Lessons: $lessons · Exams: $exams';
  }

  @override
  String get loadFailed => 'Couldn\'t load. Check your connection.';

  @override
  String get noClassesYet => 'No classes assigned to you yet.';

  @override
  String get noGradesYet => 'No grades yet.';

  @override
  String get all => 'All';

  @override
  String get student => 'Student';

  @override
  String get averageShort => 'Avg';

  @override
  String get examsShort => 'Exams';

  @override
  String get reportStudent => 'Report Student';

  @override
  String get reportShort => 'Report';

  @override
  String get markTab => 'Mark';

  @override
  String get historyTab => 'History';

  @override
  String get statisticsTab => 'Stats';

  @override
  String get stepWho => 'Who';

  @override
  String get stepWhatKind => 'What kind';

  @override
  String get stepWhy => 'Why';

  @override
  String get searchAnyStudent => 'Search any student…';

  @override
  String get otherClass => 'Other class…';

  @override
  String get mine => 'mine';

  @override
  String get selectAll => 'Select all';

  @override
  String get unselectAll => 'Unselect all';

  @override
  String get tapStudentsFirst => 'Tap the students first';

  @override
  String nextWho(String who) {
    return 'Next · $who';
  }

  @override
  String get pickOneAbove => 'Pick one above';

  @override
  String get pickReasonOrComment => 'Pick a reason or write a comment';

  @override
  String saveForWho(String who) {
    return 'Save for $who';
  }

  @override
  String savedForWho(String who) {
    return 'Saved for $who';
  }

  @override
  String get seeInHistory => 'See it in history';

  @override
  String get markMore => 'Mark more';

  @override
  String markMoreIn(String cls) {
    return 'Mark more in $cls';
  }

  @override
  String get back => 'Back';

  @override
  String get positive => 'Positive';

  @override
  String get needsAttention => 'Needs attention';

  @override
  String get positiveDetail => 'Something worth praising';

  @override
  String get negativeDetail => 'Something to work on';

  @override
  String get addCommentOptional => 'Add a comment (optional)';

  @override
  String get noStudentNamed => 'No student with that name.';

  @override
  String get noStudentsInClass => 'No students in this class.';

  @override
  String get loadingStudents => 'Loading students…';

  @override
  String acrossSchool(int count) {
    return '$count across the school';
  }

  @override
  String get studentOrClass => 'Student or class';

  @override
  String get noFilterMatches => 'Nothing matches these filters.';

  @override
  String get noBehaviorMarks => 'No behavior marks yet.';

  @override
  String get from => 'From';

  @override
  String get to => 'To';

  @override
  String get total => 'Total';

  @override
  String get byClass => 'By class';

  @override
  String get byWeek => 'By week';

  @override
  String get commonReasons => 'Common reasons';

  @override
  String get noMarksForPeriod => 'No marks for this period.';

  @override
  String get myPlan => 'My Plan';

  @override
  String get myPoints => 'My Points';

  @override
  String get myFundings => 'My Fundings';

  @override
  String get teachingTools => 'Teaching Tools';

  @override
  String get teachingShort => 'Teaching';

  @override
  String get thisMonth => 'This month';

  @override
  String get last30Days => 'Last 30 days';

  @override
  String get thisYear => 'This year';

  @override
  String get moreFilters => 'More filters';

  @override
  String get allCategories => 'All categories';

  @override
  String historyCount(int count) {
    return 'History ($count)';
  }

  @override
  String inThisPeriod(String amount) {
    return '$amount in this period';
  }

  @override
  String get noPointsYet =>
      'Points you\'re awarded or that are deducted will show up here.';

  @override
  String get nothingInPeriod => 'Nothing in this period.';

  @override
  String get noSavingsYet => 'Your savings will show up here.';

  @override
  String get showAmounts => 'Show amounts';

  @override
  String get hideAmounts => 'Hide amounts';

  @override
  String get currencySom => 'UZS';

  @override
  String get received => 'Received';

  @override
  String get withdrawn => 'Withdrawn';

  @override
  String get balance => 'Balance';

  @override
  String get addMilestone => 'Add milestone';

  @override
  String get editMilestone => 'Edit milestone';

  @override
  String get milestones => 'Milestones';

  @override
  String get noPlanYet =>
      'No plan yet. Break the year into the parts you\'ll work through and mark each one off as you go.';

  @override
  String get noMilestonesWithStatus => 'Nothing with that status.';

  @override
  String get planNotStarted => 'Not started';

  @override
  String get planInProgress => 'In progress';

  @override
  String get planDone => 'Done';

  @override
  String get planPostponed => 'Postponed';

  @override
  String get planCancelled => 'Cancelled';

  @override
  String get overdue => 'Overdue';

  @override
  String get priority => 'Priority';

  @override
  String get priorityLow => 'Low';

  @override
  String get priorityMedium => 'Medium';

  @override
  String get priorityHigh => 'High';

  @override
  String get priorityUrgent => 'Urgent';

  @override
  String get status => 'Status';

  @override
  String get category => 'Category';

  @override
  String get categoryCurriculum => 'Curriculum';

  @override
  String get categoryLesson => 'Lesson';

  @override
  String get categoryExam => 'Exam';

  @override
  String get categoryMeeting => 'Meeting';

  @override
  String get categoryAdministrative => 'Administrative';

  @override
  String get categoryPersonal => 'Personal';

  @override
  String get categoryGeneral => 'General';

  @override
  String get starts => 'Starts';

  @override
  String get ends => 'Ends';

  @override
  String get milestoneTitleHint => 'Title, e.g. Term 1 algebra unit';

  @override
  String get addFiles => 'Add files';

  @override
  String fileTooBig(String name) {
    return '$name is larger than 10 MB';
  }

  @override
  String get milestoneNeedsTitle => 'Give the milestone a title';

  @override
  String get endBeforeStart => 'The end date can\'t come before the start date';

  @override
  String get milestoneAdded => 'Milestone added';

  @override
  String get milestoneUpdated => 'Milestone updated';

  @override
  String get milestoneDeleted => 'Milestone deleted';

  @override
  String get couldNotSaveMilestone => 'Couldn\'t save the milestone';

  @override
  String get couldNotDeleteMilestone => 'Couldn\'t delete the milestone';

  @override
  String get planStatusFailed => 'Couldn\'t update the status';

  @override
  String get deleteMilestoneTitle => 'Delete this milestone?';

  @override
  String deleteMilestoneBody(String agenda) {
    return '\"$agenda\" and its attachments will be removed. This can\'t be undone.';
  }

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get soon => 'Soon';

  @override
  String get teamShuffle => 'Team Shuffle';

  @override
  String get namePicker => 'Name Picker';

  @override
  String get timer => 'Timer';

  @override
  String get participation => 'Participation';

  @override
  String get homeworkCheck => 'Homework Check';

  @override
  String get balancedTeams => 'Balanced Teams';

  @override
  String get seatingPlan => 'Seating Plan';

  @override
  String get done => 'Done';

  @override
  String get absentQuestion => 'Absent?';

  @override
  String get startOver => 'Start over';

  @override
  String get fewerTeams => 'Fewer teams';

  @override
  String get moreTeams => 'More teams';

  @override
  String get roles => 'Roles';

  @override
  String get shuffle => 'Shuffle';

  @override
  String get again => 'Again';

  @override
  String get teamRed => 'Red';

  @override
  String get teamBlue => 'Blue';

  @override
  String get teamGreen => 'Green';

  @override
  String get teamYellow => 'Yellow';

  @override
  String get teamPurple => 'Purple';

  @override
  String get teamOrange => 'Orange';

  @override
  String get teamPink => 'Pink';

  @override
  String get teamTeal => 'Teal';

  @override
  String get roleLeader => 'Leader';

  @override
  String get roleTimekeeper => 'Timekeeper';

  @override
  String get roleRecorder => 'Recorder';

  @override
  String get roleReporter => 'Reporter';

  @override
  String get roleChecker => 'Checker';

  @override
  String get roleEncourager => 'Encourager';

  @override
  String get roleMaterials => 'Materials';

  @override
  String get roleQuestioner => 'Questioner';

  @override
  String get roleHelper => 'Helper';

  @override
  String get oneMinuteLess => 'One minute less';

  @override
  String get oneMinuteMore => 'One minute more';

  @override
  String get pause => 'Pause';

  @override
  String get start => 'Start';

  @override
  String get reset => 'Reset';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get comingSoonBody => 'This part of the app isn\'t ready yet.';

  @override
  String get search => 'Search';

  @override
  String get notifications => 'Notifications';

  @override
  String get searchHint => 'Pages, students, codes…';

  @override
  String get searchPagesHint => 'Search the app…';

  @override
  String get searchSuggested => 'Suggested';

  @override
  String get searchPages => 'Pages';

  @override
  String get searchPeople => 'People';

  @override
  String searchFound(int count) {
    return '$count found';
  }

  @override
  String searchMinChars(int count) {
    return 'Type $count letters to search people';
  }

  @override
  String searchNothing(String query) {
    return 'Nothing found for “$query”';
  }

  @override
  String get searchNothingBody =>
      'Try another spelling, a student code or a page name.';

  @override
  String get searchNothingPagesBody => 'Try another word for the page.';

  @override
  String get searchShowMore => 'Show more';

  @override
  String get searchLeft => 'Left';

  @override
  String searchGrade(int grade) {
    return 'Grade $grade';
  }

  @override
  String get searchFailed => 'Couldn\'t search people.';

  @override
  String colleaguesActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count active colleagues',
      one: '1 active colleague',
    );
    return '$_temp0';
  }

  @override
  String get colleaguesNone => 'No colleagues found.';

  @override
  String get colleaguesNoneMatching => 'No colleagues match your search.';

  @override
  String get colleaguesNoPhone => 'No phone number';

  @override
  String colleaguesCall(String name) {
    return 'Call $name';
  }

  @override
  String colleaguesMessage(String name) {
    return 'Message $name';
  }

  @override
  String get colleaguesCopied => 'Number copied';

  @override
  String get colleaguesCantCall => 'Couldn\'t open the phone app.';

  @override
  String get colleaguesLoadFailed => 'Couldn\'t load colleagues.';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get resetFilters => 'Reset filters';

  @override
  String pointsFor(String date) {
    return 'For $date';
  }

  @override
  String get pointsEdited => 'edited';

  @override
  String get pointsRefreshFailed => 'Couldn\'t refresh your points.';

  @override
  String get pointsWiderPeriod => 'Try a wider period.';

  @override
  String get colleaguesSwipeCall => 'Call';

  @override
  String get colleaguesSwipeMessage => 'Message';

  @override
  String get classStudentsTab => 'Students';

  @override
  String get classGradesTab => 'Grades';

  @override
  String get classBehaviorTab => 'Behavior';

  @override
  String classStudentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count students',
      one: '1 student',
    );
    return '$_temp0';
  }

  @override
  String get classLeft => 'Left';

  @override
  String get classPresent => 'Present';

  @override
  String get classContacts => 'Contacts';

  @override
  String get classNoContacts => 'No contacts yet.';

  @override
  String get classEditContacts => 'Edit contacts';

  @override
  String get classNoStudents => 'No students in this class.';

  @override
  String get classNoHomeroom => 'No class assigned';

  @override
  String get classNoHomeroomBody =>
      'You aren\'t the homeroom teacher of a class this year.';

  @override
  String get classGradesNone => 'No grades yet';

  @override
  String get classGradesFailed => 'Couldn\'t load grades.';

  @override
  String get classDaily => 'Daily';

  @override
  String get classGraded => 'Graded';

  @override
  String get classCatAttend => 'Attend';

  @override
  String get classCatBooks => 'Books';

  @override
  String get classCatHomework => 'HW';

  @override
  String get classCatActive => 'Active';

  @override
  String get classCatNotes => 'Notes';

  @override
  String get classBehaviorFailed => 'Couldn\'t load behavior.';

  @override
  String get classPositive => 'Positive';

  @override
  String get classNeedsAttention => 'Needs attention';

  @override
  String get classNoMarks => 'No marks yet';

  @override
  String get classFilterAll => 'All';

  @override
  String classReports(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reports',
      one: '1 report',
    );
    return '$_temp0';
  }

  @override
  String get classNoMatchingReports => 'No reports match this filter.';

  @override
  String get trendWeek => 'Week';

  @override
  String get trendMonth => 'Month';

  @override
  String get trendAllSubjects => 'All subjects';

  @override
  String get trendStudents => 'Students';

  @override
  String get trendSubjects => 'Subjects';

  @override
  String get trendFailed => 'Couldn\'t load the trend';

  @override
  String get trendFallingFirst => 'Falling first';

  @override
  String get trendRisingFirst => 'Rising first';

  @override
  String gradeWithTeams(String className) {
    return 'Grade $className with these teams';
  }

  @override
  String get annualPlan => 'Annual Plan';

  @override
  String get planGoals => 'Goals';

  @override
  String get annualPlansFailed => 'Couldn\'t load the plans.';

  @override
  String get annualPlansNone =>
      'No annual plans yet. Tap + to make one, or fill it from a .docx.';

  @override
  String get annualPlanNoWeeks => 'This plan has no weeks yet.';

  @override
  String annualPlanGrades(String grades) {
    return 'Grades $grades';
  }

  @override
  String annualPlanClasses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count classes',
      one: '1 class',
    );
    return '$_temp0';
  }

  @override
  String annualPlanWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weeks',
      one: '1 week',
    );
    return '$_temp0';
  }

  @override
  String annualPlanSharedBy(String name) {
    return 'Shared by $name';
  }

  @override
  String get annualPlanShared => 'Shared with your department';

  @override
  String get annualPlanThisWeek => 'This week';

  @override
  String get annualPlanObjectives => 'Objectives';

  @override
  String get annualPlanHomework => 'Homework';

  @override
  String notMarkedCount(int count) {
    return '$count not marked';
  }

  @override
  String get allMarked => 'All marked';

  @override
  String get notMarked => 'not marked';

  @override
  String notFinished(int count) {
    return '$count not finished';
  }

  @override
  String scoreEveryCategory(int count) {
    return 'Score every category for $count student(s) first';
  }

  @override
  String get oldGradingLesson =>
      'this lesson was marked before the new grading, so it uses the old categories';

  @override
  String get profileAccount => 'Account';

  @override
  String get profileApp => 'App';

  @override
  String get profileEmail => 'Email';

  @override
  String get profilePhone => 'Phone';

  @override
  String get profilePassword => 'Password';

  @override
  String get profileSystem => 'Preferences';

  @override
  String get profileSystemHint => 'Language, color, theme';

  @override
  String get profileSuggestions => 'Suggestions';

  @override
  String get profileLogOut => 'Log out';

  @override
  String get profileNotSet => 'Not set';

  @override
  String get profileContactTitle => 'Contact details';

  @override
  String get profileInvalidEmail => 'Enter a valid email address';

  @override
  String get profileInvalidPhone => 'Enter a valid phone number';

  @override
  String get profileContactSaved => 'Contact details updated';

  @override
  String get profileContactFailed => 'Couldn\'t update contact details';

  @override
  String get suggestionsLead =>
      'Ideas, problems, questions — we read every one.';

  @override
  String get suggestionsPrompt => 'What should we improve?';

  @override
  String get suggestionsHint => 'Type your suggestion…';

  @override
  String get suggestionsAnonymous => 'Anonymous';

  @override
  String get suggestionsSend => 'Send';

  @override
  String get suggestionsSentButton => 'Sent';

  @override
  String get suggestionsSent => 'Sent — thank you!';

  @override
  String get suggestionsFailed => 'Could not send. Try again.';

  @override
  String get edit => 'Edit';

  @override
  String get calendar => 'Calendar';

  @override
  String get calToday => 'Today';

  @override
  String get calMonthView => 'Month';

  @override
  String get calScheduleView => 'Schedule';

  @override
  String get calNewEvent => 'New event';

  @override
  String get calEditEvent => 'Edit event';

  @override
  String get calEvents => 'Events';

  @override
  String get calHolidays => 'Holidays';

  @override
  String get calTerms => 'Terms';

  @override
  String get calExams => 'Exams';

  @override
  String get calAllEvents => 'All events';

  @override
  String get calNothingOnDay => 'Nothing on this day';

  @override
  String get calEvent => 'Event';

  @override
  String get calHoliday => 'Holiday';

  @override
  String get calTermStarts => 'Term starts';

  @override
  String get calTermEnds => 'Term ends';

  @override
  String get calExamPeriod => 'Exam period';

  @override
  String get calAllDay => 'All day';

  @override
  String get calCancelled => 'Cancelled';

  @override
  String get calDraft => 'Draft';

  @override
  String get calCancelEvent => 'Cancel event';

  @override
  String get calCancelEventQ => 'Cancel this event?';

  @override
  String get calDeleteEventQ => 'Delete this event?';

  @override
  String get calEventCancelled => 'Event cancelled';

  @override
  String get calEventDeleted => 'Event deleted';

  @override
  String get calChangeFailed => 'Couldn\'t save the change';

  @override
  String get calTitle => 'Title';

  @override
  String get calTitleRequired => 'Enter a title';

  @override
  String get calCategory => 'Category';

  @override
  String get calLocation => 'Location';

  @override
  String get calDescription => 'Description';

  @override
  String get calAudience => 'Who sees it';

  @override
  String get calAddAudience => 'Add';

  @override
  String get calAllStaff => 'All staff';

  @override
  String get calAllStudents => 'All students';

  @override
  String get calGrade => 'Grade';

  @override
  String get calClass => 'Class';

  @override
  String get calRole => 'Role';

  @override
  String get calDepartment => 'Dept';

  @override
  String get calSaveAsDraft => 'Save as draft';

  @override
  String get calNotify => 'Send a notification';

  @override
  String get calCatGeneral => 'General';

  @override
  String get calCatCeremony => 'Ceremony';

  @override
  String get calCatParentMeeting => 'Parent meeting';

  @override
  String get calCatTrip => 'Trip';

  @override
  String get calCatSports => 'Sports';

  @override
  String get calCatCompetition => 'Competition';

  @override
  String get calCatDeadline => 'Deadline';

  @override
  String get calCatStaff => 'Staff';

  @override
  String get calCatOther => 'Other';

  @override
  String get myLessonAnalysis => 'Lesson analysis results';

  @override
  String get myAnalysisShort => 'My Analysis';

  @override
  String get lessonAnalysis => 'Lesson Analysis';

  @override
  String get laNoneYet =>
      'No analyses yet. When one of your lessons is analysed, the results and feedback show up here.';

  @override
  String get laTotalPoints => 'Total points';

  @override
  String get laThisMonth => 'This month';

  @override
  String get laLastMonth => 'Last month';

  @override
  String get laAllTime => 'All time';

  @override
  String get laAnalyses => 'Analyses';

  @override
  String get laLatest => 'Latest';

  @override
  String laNotesCount(int count) {
    return '$count notes';
  }

  @override
  String get laNoNotes => 'No notes';

  @override
  String get laMyDepartment => 'My department';

  @override
  String laAnalysedOf(int analysed, int total) {
    return '$analysed of $total teachers analysed';
  }

  @override
  String laAnalysesCount(int count) {
    return '$count analyses';
  }

  @override
  String get laNotAnalysed => 'Not analysed yet';

  @override
  String get laSortLast => 'Last analysed';

  @override
  String get laSortMost => 'Most points';

  @override
  String get laSortLeast => 'Fewest points';

  @override
  String get laSortName => 'Name';

  @override
  String get laNewAnalysis => 'New analysis';

  @override
  String get laEditAnalysis => 'Edit analysis';

  @override
  String get laDeleteQ => 'Delete this analysis?';

  @override
  String get laDeleteBody => 'Its points are taken back from the teacher.';

  @override
  String get laDeleted => 'Analysis deleted';

  @override
  String get laTeacher => 'Teacher';

  @override
  String get laLesson => 'Lesson';

  @override
  String get laNoLessons =>
      'No lessons in the last 60 days that can be analysed.';

  @override
  String get laAnalysed => 'analysed';

  @override
  String get laPoints => 'Points';

  @override
  String get laNotes => 'Notes';

  @override
  String get laChooseTeacher => 'Choose the teacher';

  @override
  String get laChooseLesson => 'Choose the lesson';

  @override
  String get laPointsWhole => 'Points must be a whole number';

  @override
  String get laSaved => 'Saved';

  @override
  String get laSaveFailed => 'Couldn\'t save the analysis';

  @override
  String get myDepartment => 'My Department';

  @override
  String get deptNone => 'You don\'t lead a department.';

  @override
  String get deptHead => 'Head';

  @override
  String get deptDeputy => 'Deputy';

  @override
  String deptCounts(int subjects, int members) {
    return '$subjects subjects · $members members';
  }

  @override
  String get deptLessons => 'Lessons';

  @override
  String get deptAttendanceTaken => 'Attendance taken';

  @override
  String get deptGradesEntered => 'Grades entered';

  @override
  String get deptGrades => 'Grades';

  @override
  String get deptAvgGrade => 'Avg grade';

  @override
  String get deptAttendance => 'Attendance';

  @override
  String get deptExamAvg => 'Exam avg';

  @override
  String get deptKpi => 'KPI';

  @override
  String get deptTeachers => 'Teachers';

  @override
  String get deptSubjects => 'Subjects';

  @override
  String get deptClasses => 'Classes';

  @override
  String get deptAllClasses => 'All classes';

  @override
  String get deptMeetings => 'Meetings';

  @override
  String get deptMeetingsNone => 'No meetings';

  @override
  String get deptMeetingNew => 'New meeting';

  @override
  String get deptMeetingTitle => 'Title';

  @override
  String get deptMeetingLength => 'Periods';

  @override
  String deptMeetingRemove(String title) {
    return 'Remove \"$title\"?';
  }

  @override
  String get deptMeetingRemoveBody => 'Members are notified.';

  @override
  String deptMeetingClashes(int count) {
    return 'Saved · $count lessons clash';
  }

  @override
  String get deptRemove => 'Remove';

  @override
  String get deptSaveFailed => 'Couldn\'t save';

  @override
  String get deptLabs => 'Labs';

  @override
  String deptLabWeek(String week) {
    return 'Week $week';
  }

  @override
  String get deptLabThisWeek => 'This week';

  @override
  String get deptLabRoom => 'Lab room';

  @override
  String get deptLabOnRequest => 'Classroom, lab on request';

  @override
  String get deptLabPractical => 'Practical in the classroom';

  @override
  String get deptLabNone => 'No lab';

  @override
  String get deptLabEveryWeek => 'Every week';

  @override
  String deptLabWeekOnly(String week) {
    return 'Week $week only';
  }

  @override
  String get deptLabClash => 'Two lessons in the lab room';

  @override
  String get deptLabNoPeriods => 'No periods';

  @override
  String get deptLabNoLessons => 'No lessons';

  @override
  String get deptObjectives => 'Lesson objectives';

  @override
  String deptObjectivesSummary(int weeks, int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks weeks',
      one: '1 week',
    );
    return '$_temp0 · $done/$total covered';
  }

  @override
  String get deptObjectivesNone =>
      'No objectives in their lesson plans for this period';

  @override
  String deptObjectiveTicked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ticked in $count lessons',
      one: 'Ticked in 1 lesson',
    );
    return '$_temp0';
  }

  @override
  String get deptObjectiveNotTicked => 'Not ticked on a lesson yet';

  @override
  String deptGradesShort(String grades) {
    return 'Gr $grades';
  }

  @override
  String get cashier => 'Cashier';

  @override
  String get cashReview => 'Behaviour marks with no reason';

  @override
  String get cashSync => 'Sync grades';

  @override
  String get cashSyncFailed => 'Sync failed';

  @override
  String cashSyncedThrough(String date) {
    return 'Synced through $date';
  }

  @override
  String get cashClasses => 'Classes';

  @override
  String get cashRanking => 'School ranking';

  @override
  String get cashSearch => 'Student name';

  @override
  String get cashAmount => 'Amount';

  @override
  String get cashNote => 'Note';

  @override
  String get cashSpend => 'Spend';

  @override
  String get cashAdd => 'Add';

  @override
  String get cashResetQ => 'Set this balance to \$0?';

  @override
  String get cashResetZero => 'Reset to \$0';

  @override
  String get cashHistory => 'History';

  @override
  String get cashNoHistory => 'No history yet';

  @override
  String get attendanceCheck => 'Attendance';

  @override
  String get attNotMarked => 'Not marked';

  @override
  String get attOnNow => 'On now';

  @override
  String get attMarked => 'Marked';

  @override
  String get attLater => 'Later';

  @override
  String get attNoStudents => 'No students';

  @override
  String get attOnlyMissing => 'Only classes with unmarked lessons';

  @override
  String get attNoLessons => 'No lessons on this day';

  @override
  String get attAbsent => 'Absent';

  @override
  String get attLate => 'Late';

  @override
  String get attStatistics => 'Attendance statistics';

  @override
  String get attThisWeek => 'This week';

  @override
  String get attThisMonth => 'This month';

  @override
  String get attAttendanceRate => 'Attendance rate';

  @override
  String get attPresent => 'Present';

  @override
  String get attExcused => 'Excused';

  @override
  String get attByClass => 'By class';

  @override
  String get attByStudent => 'By student';

  @override
  String get attNoMarks => 'No attendance marks in this period';

  @override
  String get substitutions => 'Substitution';

  @override
  String get subNewAbsence => 'New absence';

  @override
  String get subNone => 'No substitutions in these two weeks';

  @override
  String get subNoLessonsYet =>
      'No lessons arranged yet — tap the absence to cover its lessons.';

  @override
  String subLessonsCount(int count) {
    return '$count lessons';
  }

  @override
  String get subRemove => 'Remove';

  @override
  String get subRemoveQ => 'Remove substitution?';

  @override
  String subRemoveBody(String lesson, String time) {
    return '$lesson at $time goes back to its original teacher. Nobody is notified.';
  }

  @override
  String get subRemoved => 'Substitution removed';

  @override
  String get subCover => 'Cover';

  @override
  String get subMerge => 'Merge';

  @override
  String get subCancel => 'Cancel';

  @override
  String get subNext => 'Next';

  @override
  String get subReasonSick => 'Sick';

  @override
  String get subReasonPersonal => 'Personal';

  @override
  String get subReasonTrip => 'Business trip';

  @override
  String get subReasonTraining => 'Training';

  @override
  String subCoverFor(String name) {
    return 'Cover for $name';
  }

  @override
  String get subNoAffected => 'This absence has no lessons.';

  @override
  String get subArranged => 'Already arranged';

  @override
  String get subPickEach => 'Pick a substitute or a lesson for each one';

  @override
  String get subSaved => 'Covers saved';

  @override
  String get subBusy => 'busy';

  @override
  String get subAbsent => 'absent';

  @override
  String get subUnavailable => 'unavailable';

  @override
  String get subSubject => 'subject';

  @override
  String get subKnowsClass => 'knows class';

  @override
  String subCoversMonth(int count) {
    return '$count covers/mo';
  }

  @override
  String get subSubstitute => 'Substitute';

  @override
  String get subMergeWith => 'Merge with';

  @override
  String get subAssignAnyway => 'Assign anyway';

  @override
  String get staffPoints => 'Staff Points';

  @override
  String get spAward => 'Award points';

  @override
  String get spAwardShort => 'Award';

  @override
  String get spDeduct => 'Deduct';

  @override
  String get spThisWeek => 'This week';

  @override
  String get spThisYear => 'This year';

  @override
  String get spChooseRecipients => 'Choose who';

  @override
  String get spAllTeachers => 'All teachers';

  @override
  String get spNoCategory => 'No category';

  @override
  String get spNoteRequired => 'Write a note';

  @override
  String spSaved(int count) {
    return 'Saved for $count';
  }

  @override
  String spSomeFailed(int count) {
    return '$count couldn\'t be saved';
  }

  @override
  String get fundings => 'Fundings';

  @override
  String get fundNew => 'New funding';

  @override
  String get fundNone => 'No savings yet';

  @override
  String get fundDeposits => 'Deposits';

  @override
  String get fundWithdrawals => 'Withdrawals';

  @override
  String get fundBalance => 'Balance';

  @override
  String get fundDeposit => 'Deposit';

  @override
  String get fundWithdrawal => 'Withdrawal';

  @override
  String get fundPerson => 'Person';

  @override
  String get fundAmountPositive => 'Enter an amount above zero';

  @override
  String get lunchDuty => 'Lunch duty';

  @override
  String get tagLab => 'Lab lesson';

  @override
  String get tagAfter => 'After-school lesson';

  @override
  String get updTitle => 'Updates';

  @override
  String get updNothingNew => 'Nothing new this week';

  @override
  String get updJustNow => 'just now';

  @override
  String updMinutesAgo(int count) {
    return '$count min ago';
  }

  @override
  String updHoursAgo(int count) {
    return '$count h ago';
  }

  @override
  String get updYesterday => 'yesterday';

  @override
  String updDaysAgo(int count) {
    return '$count days ago';
  }

  @override
  String updPoints(String points) {
    return '$points points';
  }

  @override
  String updTakenFrom(String name) {
    return 'Taken from $name';
  }

  @override
  String updAddedTo(String name) {
    return 'Added to $name';
  }

  @override
  String get updUpcomingEvent => 'Coming up';

  @override
  String get updTomorrow => 'tomorrow';

  @override
  String get dombitTooltip => 'Dombit \$ PDF for last week';

  @override
  String get dombitFailed => 'Could not make the PDF';

  @override
  String get updates => 'Updates';

  @override
  String get whatsNewPhotoZoomTitle => 'Tap a photo to enlarge it';

  @override
  String get whatsNewAttendanceTitle => 'Attendance statistics';

  @override
  String get whatsNewAttendanceBody => 'Attendance rates by class and student';

  @override
  String get whatsNewPasskeysTitle => 'Sign in with a passkey';

  @override
  String get whatsNewPasskeysBody =>
      'Use your fingerprint or face instead of a password';

  @override
  String get whatsNewPhotoZoomBody =>
      'Profile photos open full-size everywhere';

  @override
  String get whatsNewGradingTitle => 'New daily grading';

  @override
  String get whatsNewGradingBody =>
      'Five categories, lateness now deducts points';

  @override
  String get myAnalysis => 'My Analysis';

  @override
  String get tourReplay => 'Take the tour';

  @override
  String get tourSkip => 'Skip';

  @override
  String get tourFinish => 'Finish';

  @override
  String tourProgress(int current, int total) {
    return '$current of $total';
  }

  @override
  String tourWelcomeTitle(String name) {
    return 'Welcome, $name!';
  }

  @override
  String get tourWelcomeBody =>
      'Here\'s a one-minute look at the main parts of the app. You can skip it and take it again any time from your Profile.';

  @override
  String get tourScheduleTitle => 'Your day at a glance';

  @override
  String get tourScheduleBody =>
      'Today\'s lessons and meetings, with the one in progress highlighted. Tap it to take attendance and grade the lesson.';

  @override
  String get tourUpdatesTitle => 'Updates';

  @override
  String get tourUpdatesBody =>
      'Your latest points, savings, announcements and upcoming events roll by here. Swipe sideways to flip through them.';

  @override
  String get tourAppsTitle => 'Your apps';

  @override
  String get tourAppsBody =>
      'Every app you can use is here. Tap a tile to open it. Press and hold a tile to rearrange them; your order is saved.';

  @override
  String get tourNotificationsTitle => 'Notifications';

  @override
  String get tourNotificationsBody =>
      'New messages and updates for you land here.';

  @override
  String get tourNavTitle => 'Quick navigation';

  @override
  String get tourNavBody =>
      'Your main apps are always one tap away at the bottom of the screen.';

  @override
  String get tourProfileTitle => 'Your profile';

  @override
  String get tourProfileBody =>
      'Settings, language, theme, suggestions and signing out. You can take this tour again from here.';

  @override
  String get tourDoneTitle => 'You\'re all set!';

  @override
  String get tourDoneBody =>
      'That\'s the tour. Anything new shows up in the Updates card on your Home.';

  @override
  String get whatsNewCalendarTitle => 'Calendar, analyses and more';

  @override
  String get whatsNewCalendarBody =>
      'New on Home: Calendar, My Analysis, My Department for heads, and a guided tour.';

  @override
  String get passkeySignIn => 'Sign in with a passkey';

  @override
  String get passkeyOfferTitle => 'Sign in faster next time';

  @override
  String get passkeyOfferBody =>
      'Add a passkey and next time sign in with Face ID, your fingerprint or your phone\'s passcode instead of a password.';

  @override
  String get passkeyAdd => 'Add a passkey';

  @override
  String get passkeyNotNow => 'Not now';

  @override
  String get passkeyAdded => 'Passkey added';

  @override
  String get passkeyAddFailed => 'Couldn\'t add the passkey. Try again later.';

  @override
  String get passkeyUnavailable =>
      'Passkeys aren\'t available on this phone yet.';

  @override
  String gradedTimesThisWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Graded $count times this week',
      one: 'Graded 1 time this week',
    );
    return '$_temp0';
  }

  @override
  String get behaviorDeleteTooltip => 'Delete entry and linked Dombit points';

  @override
  String get behaviorDeleteTitle => 'Delete behavior entry?';

  @override
  String behaviorDeleteBody(String name) {
    return 'This removes $name\'s behavior comment and any Dombit points linked to it. This can\'t be undone.';
  }

  @override
  String get behaviorDeleteConfirm => 'Delete entry';

  @override
  String get behaviorDeleted => 'Behavior entry deleted.';

  @override
  String behaviorDeletedWithPoints(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Behavior entry and $count linked point records deleted.',
      one: 'Behavior entry and 1 linked point record deleted.',
    );
    return '$_temp0';
  }

  @override
  String get behaviorDeleteFailed => 'Couldn\'t delete this behavior entry.';

  @override
  String get resetGradesTitle => 'Reset grades';

  @override
  String get resetGradesNoActiveYear => 'There is no active academic year.';

  @override
  String get resetGradesSelectClasses => 'Select classes';

  @override
  String get resetGradesSearchClasses => 'Search classes';

  @override
  String get resetGradesAllClasses => 'All classes';

  @override
  String resetGradesClassesSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count classes',
      one: '1 class',
    );
    return '$_temp0';
  }

  @override
  String get resetGradesGraded => 'Graded';

  @override
  String get resetGradesAll => 'All';

  @override
  String get resetGradesSelectAll => 'Select all lessons';

  @override
  String resetGradesSelectedCount(int selected, int total) {
    return '$selected of $total selected';
  }

  @override
  String get resetGradesNothing => 'No lessons to reset on this day.';

  @override
  String get resetGradesNothingGraded => 'No lessons have grades yet.';

  @override
  String resetGradesGradedCount(int count) {
    return '$count graded';
  }

  @override
  String resetGradesConfirmTitle(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Reset $count lessons · $date?',
      one: 'Reset 1 lesson · $date?',
    );
    return '$_temp0';
  }

  @override
  String get resetGradesConfirmBody =>
      'Scores and comments will be cleared. Attendance stays. The reset is logged.';

  @override
  String resetGradesCleared(int count) {
    return '$count grade records cleared.';
  }

  @override
  String get resetGradesFailed => 'Couldn\'t reset grades.';

  @override
  String get resetGradesClearSelection => 'Clear selection';

  @override
  String get resetGradesPreviousDay => 'Previous day';

  @override
  String get resetGradesNextDay => 'Next day';

  @override
  String get laCurrentTerm => 'Current term';

  @override
  String get laTerm => 'Term';

  @override
  String get laObservationType => 'Observation type';

  @override
  String get laRoutine => 'Routine';

  @override
  String get laFormal => 'Formal';

  @override
  String get laFollowUp => 'Follow-up';

  @override
  String get laCommunication => 'Communication';

  @override
  String get laRecommendations => 'Recommendations';

  @override
  String get laAction => 'Action plan';

  @override
  String get laKpiPoints => 'KPI score';

  @override
  String laScoreMissing(int count) {
    return 'Score $count more KPIs before saving.';
  }

  @override
  String get laTeacherToStudent => 'Teacher → student';

  @override
  String get laStudentToTeacher => 'Student → teacher';

  @override
  String get laStudentToStudent => 'Student ↔ student';

  @override
  String get laRecCoverage => 'Reach students at the back and corners';

  @override
  String get laRecBalance => 'Balance teacher and student communication';

  @override
  String get laRecMovement => 'Move around the classroom';

  @override
  String get laRecQuestions => 'Question beyond frequent volunteers';

  @override
  String get laRecQuietStudents => 'Invite quieter students to contribute';

  @override
  String get laRecPeerTalk => 'Use pair or group discussion';

  @override
  String get laRecSeating => 'Review seating and grouping';

  @override
  String get laRecRecheck => 'Recheck less-involved areas next time';

  @override
  String get ppTitle => 'Point periods';

  @override
  String get ppNew => 'New period';

  @override
  String get ppEdit => 'Edit period';

  @override
  String get ppName => 'Name, e.g. Q2 2026-27';

  @override
  String get ppCurrent => 'Current';

  @override
  String get ppOpen => 'Open';

  @override
  String get ppClosed => 'Closed';

  @override
  String get ppClose => 'Close';

  @override
  String get ppReopen => 'Reopen';

  @override
  String get ppCloseBody =>
      'Totals freeze and its points can\'t be changed until it\'s reopened.';

  @override
  String get ppReopenBody =>
      'Frozen totals are dropped; its points can be changed again.';

  @override
  String get ppDeleteBody => 'Only the period goes; its points stay.';

  @override
  String get ppEmpty => 'No periods yet.';

  @override
  String get ppNoPoints => 'No points in this period.';

  @override
  String get ppDone => 'Done';

  @override
  String ppRank(int rank, int outOf) {
    return '#$rank of $outOf';
  }

  @override
  String ppAllTime(String amount) {
    return 'All time $amount';
  }

  @override
  String ppPeriodPoints(String name) {
    return '$name points';
  }

  @override
  String get whatsNewPeriodsTitle => 'Points by period';

  @override
  String get whatsNewPeriodsBody =>
      'Your score starts over each quarter; see your rank and past periods';

  @override
  String get ppThisTerm => 'This term';

  @override
  String get ppWholeTerm => 'Whole term';

  @override
  String ppUntil(String date) {
    return 'Until $date';
  }

  @override
  String get rtTitle => 'Ratings';

  @override
  String get rtColleague => 'Colleague';

  @override
  String get rtStudent => 'Student';

  @override
  String get rtAuthority => 'Authority';

  @override
  String get rtMyScore => 'My score';

  @override
  String get rtNoCycle => 'No open cycle';

  @override
  String get rtRatesNobody => 'Your role doesn\'t rate anyone yet.';

  @override
  String rtProgress(int done, int total) {
    return '$done / $total rated';
  }

  @override
  String rtClosesIn(String title) {
    return '$title closes in';
  }

  @override
  String rtClosed(String title) {
    return '$title has closed';
  }

  @override
  String get rtDays => 'days';

  @override
  String get rtHours => 'hours';

  @override
  String get rtMinutes => 'minutes';

  @override
  String get rtSeconds => 'seconds';

  @override
  String get rtAllRated => 'You\'ve rated everyone: no points off.';

  @override
  String rtPenaltyWarning(int left, int per, int points) {
    String _temp0 = intl.Intl.pluralLogic(
      left,
      locale: localeName,
      other: '$left people',
      one: '1 person',
    );
    return '$_temp0 left to rate. If it closes now, you lose $left × $per = $points points.';
  }

  @override
  String get rtNotRated => 'Not rated';

  @override
  String get rtNobody => 'There\'s nobody you can rate in this cycle.';

  @override
  String get rtRatedEveryone => 'You\'ve rated everyone. Thank you!';

  @override
  String get rtNothingMatches => 'Nothing matches';

  @override
  String get rtNoQuestions => 'This cycle has no categories yet.';

  @override
  String rtSaved(String name) {
    return 'Saved your rating of $name';
  }

  @override
  String get rtSaveFailed => 'Couldn\'t save the rating';

  @override
  String get rtLeaveTitle => 'Leave without submitting?';

  @override
  String get rtLeaveBody => 'The scores you picked here will be lost.';

  @override
  String get rtLeave => 'Leave';

  @override
  String rtQuestionOf(int number, int total) {
    return 'Question $number of $total';
  }

  @override
  String get rtDontKnow => 'I don\'t know';

  @override
  String get rtSubmit => 'Submit';

  @override
  String get rtNoScore => 'No one has rated you yet.';

  @override
  String get rtTotal => 'Total points';

  @override
  String get rtStillOpen => 'Still open';

  @override
  String get rtStanding => 'Standing';

  @override
  String get rtNotRanked => 'Not ranked';

  @override
  String get rtBehind => 'Behind';

  @override
  String rtBehindRank(int rank) {
    return 'Behind #$rank';
  }

  @override
  String get rtFirst => 'You\'re first';

  @override
  String get rtAhead => 'Ahead';

  @override
  String rtAheadRank(int rank) {
    return 'Ahead of #$rank';
  }

  @override
  String rtPenaltyIncluded(int points, int missed, int per) {
    return 'Includes −$points: $missed not rated × $per';
  }

  @override
  String get whatsNewRatingsBody =>
      'Rate your colleagues while a cycle is open, and see your own score';

  @override
  String rtTypeScore(String min, String max) {
    return 'Or type a score, $min to $max';
  }

  @override
  String get updateTitle => 'A new version is available';

  @override
  String get updateBody => 'A new version of Dombit School is out. Update now?';

  @override
  String get updateLater => 'Remind later';

  @override
  String get updateNow => 'Update now';

  @override
  String get profilePasskeys => 'Passkeys';

  @override
  String get passkeysHint =>
      'Sign in with Face ID, your fingerprint or your phone\'s passcode instead of a password.';

  @override
  String get passkeyNone => 'No passkeys yet.';

  @override
  String get passkeyLoadFailed => 'Couldn\'t load your passkeys.';

  @override
  String get passkeyAlreadyHere =>
      'This phone already has a passkey for your account.';

  @override
  String get passkeyRename => 'Rename';

  @override
  String get passkeyNameHint => 'e.g. My phone';

  @override
  String get passkeySave => 'Save';

  @override
  String get passkeyChangeFailed => 'Couldn\'t change the passkey. Try again.';

  @override
  String get passkeyRemoveTitle => 'Remove this passkey?';

  @override
  String get passkeyRemoveBody =>
      'You won\'t be able to sign in with it any more.';

  @override
  String get passkeyRemove => 'Remove';

  @override
  String get passkeyRemoved => 'Passkey removed';

  @override
  String passkeyLimit(int count) {
    return 'You can have up to $count passkeys.';
  }

  @override
  String get passkeySynced => 'Synced';

  @override
  String get passkeyNeverUsed => 'Never used';

  @override
  String passkeyLastUsed(String date) {
    return 'Used $date';
  }

  @override
  String get passkeyUnnamed => 'Passkey';

  @override
  String todayThings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count things today',
      one: '1 thing today',
    );
    return '$_temp0';
  }

  @override
  String get todayGotIt => 'Got it';

  @override
  String get todayOpenSchedule => 'Open schedule';

  @override
  String get todayOpenCalendar => 'Open calendar';

  @override
  String get todayAllDay => 'All day';

  @override
  String get todayEndsToday => 'Ends today';

  @override
  String todayUntil(String date) {
    return 'Until $date';
  }

  @override
  String get profileSecurity => 'Security';

  @override
  String get profileSecurityHint => 'Password and passkeys';

  @override
  String get loginTitle => 'Sign in to OneOrg';

  @override
  String get loginSubtitle => 'Use your staff account';

  @override
  String get loginUsername => 'Username';

  @override
  String get loginPassword => 'Password';

  @override
  String get loginUsernameHint => 'Enter your username';

  @override
  String get loginPasswordHint => 'Enter your password';

  @override
  String get loginSignIn => 'Sign in';

  @override
  String get loginOr => 'or';

  @override
  String get loginShowPassword => 'Show password';

  @override
  String get loginHidePassword => 'Hide password';

  @override
  String get loginUsernameShort => 'Enter at least 3 characters.';

  @override
  String get loginPasswordShort => 'Enter at least 6 characters.';

  @override
  String get prefsDescription => 'Saved on this phone and only affect you.';

  @override
  String get prefsAppearance => 'Appearance';

  @override
  String get prefsAppearanceHint =>
      'Choose the system color used across the whole app.';

  @override
  String get prefsTheme => 'Theme';

  @override
  String get prefsThemeHint => 'Light or dark, and which dark shade to use.';

  @override
  String get prefsLight => 'Light';

  @override
  String get prefsDark => 'Dark';

  @override
  String get prefsDarkShade => 'Dark shade';

  @override
  String get prefsThemes => 'Themes';

  @override
  String get prefsThemesHint =>
      'Pictures, photos and colors. Each theme downloads only when you tap it.';

  @override
  String get packOff => 'Off';

  @override
  String get packRemove => 'Remove';

  @override
  String get packFailed => 'Couldn\'t download the theme';

  @override
  String get packPhoto => 'Photo';

  @override
  String get packPhotoLevel => 'Photo strength';

  @override
  String get packPicture => 'Picture';

  @override
  String get packPattern => 'Pattern';

  @override
  String get packPatternSize => 'Pattern size';

  @override
  String get packColors => 'Colors';

  @override
  String get packColorsPack => 'Theme';

  @override
  String get packColorsMine => 'Mine';

  @override
  String get packGlass => 'See-through pages';

  @override
  String get loginOffline =>
      'No internet connection. Check your connection and try again.';

  @override
  String get homeworkTitle => 'Homework';

  @override
  String get homeworkHint => 'Choose the assignment for students.';

  @override
  String get homeworkPlan => 'Plan';

  @override
  String get homeworkNone => 'No homework';

  @override
  String get homeworkCustom => 'Custom';

  @override
  String get lessonNote => 'Lesson note';

  @override
  String get lessonNoteHint =>
      'Use this for lesson context; put assigned work above.';

  @override
  String get lessonNoteAdded => 'Added';

  @override
  String get lessonNotePlaceholder => 'Add lesson context';

  @override
  String get draftSaved => 'Draft saved';

  @override
  String get draftBadge => 'Draft';

  @override
  String get draftHint =>
      'Draft: fill in homework for most students to send it to reports';

  @override
  String opensAt(String time) {
    return 'Opens at $time';
  }

  @override
  String get testLabel => 'Test';

  @override
  String testOutOf(int max) {
    return 'Out of $max · lesson grade /100';
  }

  @override
  String get testScoresElsewhere =>
      'Test grades are entered on the Tests page and count as a lesson grade out of 100.';

  @override
  String get openTestGrades => 'Open test grades';

  @override
  String get undoTest => 'Undo test';

  @override
  String get undoTestConfirm =>
      'Undo this test? The lesson goes back to daily scores.';

  @override
  String get testUndone => 'Test undone';

  @override
  String get clearForTest => 'Clear them and make this a test?';

  @override
  String get clearForDailyScores => 'Clear them and go back to daily scores?';

  @override
  String get needsConnection => 'Needs a connection';

  @override
  String get ok => 'OK';

  @override
  String unsavedTestChanges(int count) {
    return 'Unsaved changes for $count student(s) will be lost. Continue?';
  }

  @override
  String get testMaxRange => 'Out of 1–1000';

  @override
  String get testNameHint => 'Name (optional)';

  @override
  String get testOutOfLabel => 'Out of';

  @override
  String get testScored => 'Scored';

  @override
  String get testAverage => 'Average';

  @override
  String get takeAttendanceFirst => 'Take attendance on the lesson first';

  @override
  String get testsTitle => 'Tests/Quizzes';

  @override
  String get previousWeek => 'Previous week';

  @override
  String get nextWeek => 'Next week';

  @override
  String get testsHint =>
      'Tap a lesson to make it a test; tap a test to score it. Its score counts as the lesson\'s daily grade.';

  @override
  String get addTest => 'Test';

  @override
  String get newTest => 'New test';

  @override
  String get createTest => 'Create test';

  @override
  String get tagLabReq => 'Classroom, lab on request';

  @override
  String get tagPractical => 'Practical in the classroom';

  @override
  String tagWeek(String week) {
    return 'Week $week';
  }

  @override
  String get requestPoints => 'Request points';

  @override
  String get pointsRequestHint =>
      'An admin must approve this request. It counts only after approval.';

  @override
  String get pointsRequestSent => 'Request sent — waiting for approval';

  @override
  String get pointsPending => 'Pending';

  @override
  String get pointsRejected => 'Rejected';

  @override
  String get pointsApproved => 'Approved';

  @override
  String get negative => 'Negative';

  @override
  String get pointsShort => 'pts';

  @override
  String get pointsReason => 'Reason';

  @override
  String get sendRequest => 'Send request';

  @override
  String get selfReported => 'Self-reported';

  @override
  String get nothingPending => 'Nothing pending';

  @override
  String get approve => 'Approve';

  @override
  String get reject => 'Reject';

  @override
  String autoPenaltyRule(String time, String points) {
    return 'Every day at $time: -$points KPI per lesson that ended with no attendance taken';
  }

  @override
  String get autoPenaltyOn => 'Auto penalty on';

  @override
  String get autoPenaltyOff => 'Auto penalty off';

  @override
  String get cantChangeThis => 'You can\'t change this';

  @override
  String agendaDone(int done, int total) {
    return '$done/$total done';
  }

  @override
  String agendaNext(String text) {
    return 'Next: $text';
  }

  @override
  String get agendaUpNext => 'Up next';

  @override
  String get agendaWholePlan => 'Whole plan';

  @override
  String get agendaUpNextOnly => 'Up next only';

  @override
  String get agendaPlan => 'Plan for this lesson';

  @override
  String get agendaRemove => 'Take off this lesson';

  @override
  String paceBehind(int count) {
    return '$count behind';
  }

  @override
  String paceAhead(int count) {
    return '$count ahead';
  }

  @override
  String get paceOnTrack => 'On track';

  @override
  String get whatsNewAgendaTitle => 'Lesson agenda';

  @override
  String get whatsNewAgendaBody =>
      'Pick objectives from your lesson plan on a lesson, then tick them once covered. The lesson shows if the class is behind or ahead.';

  @override
  String get profileIncomplete => 'Profile incomplete';

  @override
  String get updProfileTitle => 'Complete your profile';

  @override
  String get updProfileWhen => 'Takes a minute';

  @override
  String get tasksDueToday => 'Due today';

  @override
  String get tasksDueThisDay => 'Due this day';

  @override
  String get tasksUpcoming => 'Upcoming tasks';

  @override
  String get taskHigh => 'High';

  @override
  String get taskUpdateFailed => 'Couldn\'t update the task';

  @override
  String get taskCancelled => 'Cancelled';

  @override
  String get taskWaiting => 'Waiting';

  @override
  String get taskSentForConfirmation => 'Sent to your HOD to confirm';

  @override
  String get taskTakenBack => 'Taken back';

  @override
  String get taskAlreadyConfirmed => 'Already confirmed';

  @override
  String taskSentBack(String note) {
    return 'Sent back: $note';
  }

  @override
  String get barTitle => 'Bottom bar';

  @override
  String get barHint =>
      'Hold an app and drag it into the bar, or tap it. Tap a tab to remove it.';

  @override
  String get barRowHint => 'Choose your tabs';

  @override
  String get whatsNewBarTitle => 'Your own bottom bar';

  @override
  String get whatsNewBarBody =>
      'Choose which apps sit between Home and Profile in Profile → Bottom bar.';

  @override
  String get barPickSlot => 'The bar is full: tap the tab to replace.';

  @override
  String get parentsChats => 'Chats with parents';

  @override
  String get chatNone => 'No chats.';

  @override
  String get chatStart => 'No messages yet';

  @override
  String get chatTeacher => 'class teacher';

  @override
  String get chatMother => 'mother';

  @override
  String get chatFather => 'father';

  @override
  String get chatParent => 'parent';

  @override
  String get chatHint => 'Message';

  @override
  String get chatSend => 'Send';

  @override
  String get chatNotSent => 'Not sent.';

  @override
  String get chatTapRetry => 'Tap to send again.';

  @override
  String get chatMute => 'Mute';

  @override
  String get chatUnmute => 'Unmute';

  @override
  String get chatMuted => 'This chat won’t notify you.';

  @override
  String get chatUnmuted => 'This chat will notify you.';

  @override
  String get chatAbout =>
      'The student’s parents and class teachers see this chat. A later class teacher will see these messages too.';

  @override
  String get absenceReports => 'Absences from parents';

  @override
  String get absenceNone => 'Parents haven’t reported any absence.';

  @override
  String get absenceSick => 'Illness';

  @override
  String get absenceFamily => 'Family reasons';

  @override
  String get absenceTravel => 'Travel';

  @override
  String get absenceOther => 'Other';

  @override
  String get absenceConfirm => 'Mark as seen';

  @override
  String absenceSeenBy(String name) {
    return 'Seen by $name';
  }

  @override
  String absenceDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get absenceReportedBy => 'Reported by';

  @override
  String get absenceReportedAt => 'Reported on';

  @override
  String get absenceDates => 'Dates';

  @override
  String get absenceReason => 'Reason';

  @override
  String get absenceNote => 'Parent’s note';

  @override
  String get absenceStatus => 'Class teacher';

  @override
  String get absenceNotSeen => 'Not seen yet';

  @override
  String get absencePhones => 'Phone numbers';

  @override
  String get absenceChat => 'Write to parents';

  @override
  String get chatEmojis => 'Emojis';

  @override
  String get chatKeyboard => 'Keyboard';

  @override
  String get chatPhoto => 'Photo';

  @override
  String get chatCamera => 'Take a photo';

  @override
  String get chatGallery => 'Choose from gallery';

  @override
  String get chatNoPhotoAccess =>
      'Couldn’t open the camera or photos. Allow it in the phone’s settings.';

  @override
  String get planNew => 'New plan';

  @override
  String get planEdit => 'Edit plan';

  @override
  String get planCopy => 'Copy to my plans';

  @override
  String get planShare => 'Share with my department';

  @override
  String get planDelete => 'Delete plan';

  @override
  String get planDeleteConfirm => 'Delete this plan and all its weeks?';

  @override
  String get planDeleted => 'Plan deleted';

  @override
  String get planTitleHint => 'Title';

  @override
  String get planSubject => 'Subject';

  @override
  String get planClasses => 'Classes';

  @override
  String get planNoLessons => 'No lessons in the timetable this year';

  @override
  String get planPickSubject => 'Pick a subject';

  @override
  String get planPickClass => 'Pick a class';

  @override
  String get planAddWeek => 'Add week';

  @override
  String get planUpload => 'Fill from .docx';

  @override
  String get planSample => 'Sample .docx';

  @override
  String planWeeksRead(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weeks read',
      one: '1 week read',
    );
    return '$_temp0';
  }

  @override
  String planUploadReplaces(int count) {
    return 'The file\'s weeks will replace the $count weeks here.';
  }

  @override
  String get planUnit => 'Unit';

  @override
  String get planTopic => 'Topic';

  @override
  String get planOnePerLine => 'One per line';

  @override
  String get planRemoveWeek => 'Remove week';

  @override
  String get planWeekDates => 'Dates';

  @override
  String get planNotSaved => 'Leave without saving?';

  @override
  String planCopyOf(String title) {
    return '$title (copy)';
  }

  @override
  String get googleSignIn => 'Sign in with Google';

  @override
  String get loginGoogleNotLinked =>
      'This Google account isn\'t linked to OneOrg. Sign in with your password, then link Google in Profile → Security.';

  @override
  String get googleSection => 'Google';

  @override
  String get googleLink => 'Link';

  @override
  String get googleLinked => 'Google linked';

  @override
  String get googleLinkFailed => 'Couldn\'t change Google sign-in. Try again.';

  @override
  String get googleLoadFailed => 'Couldn\'t load Google sign-in.';

  @override
  String get googleNotLinkedHint =>
      'Sign in with your Google account instead of a password.';

  @override
  String get googleLinkedHint => 'Linked';

  @override
  String get googleRemoveTitle => 'Remove Google sign-in?';

  @override
  String get googleRemoveBody =>
      'You won\'t be able to sign in with this Google account any more.';

  @override
  String get googleRemoved => 'Google sign-in removed';

  @override
  String get gradeChangeBanner =>
      'Grading has closed: score changes now need approval.';

  @override
  String get gradeChangeReasonHint => 'Reason (optional)';

  @override
  String get gradeChangeRequest => 'Request';

  @override
  String gradeChangeSent(int count) {
    return 'Sent for approval ($count)';
  }

  @override
  String get gradeChangeFailed => 'Could not send the request';

  @override
  String gradeChangePending(int count) {
    return 'Pending ($count)';
  }

  @override
  String get gradeChangeWithdraw => 'Withdraw';

  @override
  String get gradeChangeWithdrawFailed => 'Could not withdraw it';

  @override
  String get lessonSubject => 'Subject';

  @override
  String get lessonSubjectFailed => 'Could not change the subject';

  @override
  String get examStatsAvg => 'Avg';

  @override
  String get examStatsMax => 'Max';

  @override
  String get examStatsMin => 'Min';

  @override
  String get examStatsGraded => 'Graded';

  @override
  String get examStatsClasses => 'Classes of this grade';

  @override
  String examStatsGradeAvg(String pct) {
    return 'Classes of this grade · average $pct';
  }

  @override
  String get classAttendanceTab => 'Attendance';

  @override
  String get classExamsTab => 'Exams';

  @override
  String get classAttendanceToday => 'Today';

  @override
  String get classAttendanceFailed => 'Couldn\'t load attendance.';

  @override
  String get classExamsFailed => 'Couldn\'t load exams.';

  @override
  String get classNoExams => 'No exams yet';

  @override
  String daysShort(int count) {
    return '${count}d';
  }

  @override
  String get studentTraitsTitle => 'Characteristics';

  @override
  String get studentTraitsSearch => 'Search students';

  @override
  String get studentTraitsAll => 'All';

  @override
  String get studentTraitsEmpty => 'No students';

  @override
  String get studentTraitsAdd => 'Add';

  @override
  String get studentTraitsOwn => 'Own characteristic';

  @override
  String get studentTraitsNotes => 'Notes';

  @override
  String get studentTraitsNotSaved => 'Not saved';

  @override
  String get studentTraitsNotDeleted => 'Not deleted';

  @override
  String studentTraitsDeleteTitle(String name) {
    return 'Delete “$name”?';
  }

  @override
  String get sessionsTitle => 'Sessions';

  @override
  String get sessionsDescription =>
      'Devices and browsers signed in to your account. Revoke any you don\'t recognise.';

  @override
  String sessionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sessions',
      one: '1 session',
    );
    return '$_temp0';
  }

  @override
  String sessionsName(int id) {
    return 'Session #$id';
  }

  @override
  String get sessionsThisDevice => 'This device';

  @override
  String get sessionsActive => 'Active';

  @override
  String get sessionsRevoke => 'Revoke';

  @override
  String get sessionsSignOutOthers => 'Sign out others';

  @override
  String get sessionsRefresh => 'Refresh';

  @override
  String get sessionsEmpty => 'No active sessions.';

  @override
  String get sessionsLoadFailed => 'Couldn\'t load sessions.';

  @override
  String get sessionsRevoked => 'Session signed out.';

  @override
  String get sessionsRevokeFailed => 'Couldn\'t sign out the session.';

  @override
  String sessionsOthersSignedOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Signed out $count other sessions.',
      one: 'Signed out 1 other session.',
    );
    return '$_temp0';
  }

  @override
  String get drillAdminTitle => 'Drill alarm';

  @override
  String get drillAdminHint =>
      'Rings every staff phone like an alarm until each person taps I\'m safe or you end the drill.';

  @override
  String get drillSound => 'Sound';

  @override
  String get drillSoundLong => 'Long alarm';

  @override
  String get drillSoundShort => 'Short alarm';

  @override
  String get drillSoundBeep => 'Beep';

  @override
  String get drillMessage => 'Message (optional)';

  @override
  String get drillTestSend => 'Test: ring one person';

  @override
  String get drillTestHint =>
      'Only the person you pick hears it and sees the alarm.';

  @override
  String get drillTestPerson => 'Person';

  @override
  String get drillTestPick => 'Pick someone to ring.';

  @override
  String get drillTestConfirmTitle => 'Start a test drill?';

  @override
  String drillTestConfirmBody(String name) {
    return 'Only $name\'s phone will ring.';
  }

  @override
  String drillTestRunning(String name) {
    return 'Test drill · $name';
  }

  @override
  String get drillStaffFailed => 'Couldn\'t load staff.';

  @override
  String get drillDefaultMessage => 'School drill. Follow the evacuation plan.';

  @override
  String get drillStart => 'Start drill';

  @override
  String get drillStartConfirmTitle => 'Start a school-wide drill?';

  @override
  String get drillStartConfirmBody => 'Every staff phone will ring now.';

  @override
  String get drillStartFailed => 'Couldn\'t start the drill.';

  @override
  String get drillEnd => 'End drill';

  @override
  String get drillEndFailed => 'Couldn\'t end the drill.';

  @override
  String drillRunning(String sound) {
    return 'Drill running · $sound';
  }

  @override
  String drillSafeCount(int safe, int total) {
    return '$safe of $total safe';
  }

  @override
  String get drillNoDevice => 'No phone that can ring';

  @override
  String get drillTitle => 'DRILL';

  @override
  String get drillSafe => 'I\'m safe';

  @override
  String get drillAckFailed => 'Couldn\'t send. Try again.';

  @override
  String get drillDndTitle => 'Drill alarms through Do Not Disturb';

  @override
  String get drillDndHint =>
      'Let school drill alarms ring even when the phone is on Do Not Disturb.';

  @override
  String get profileNudgeTitle => 'Complete your profile:';

  @override
  String get profileNudgePhoto => 'Add a photo';

  @override
  String get profileNudgePhone => 'Add your phone number';

  @override
  String get profileNudgeEmail => 'Add your email';
}
