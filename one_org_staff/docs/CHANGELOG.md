# Changelog

Newest first. Every notable change to **this Flutter app** gets an entry here
(see [README.md](README.md) for the convention).

> This file previously held the React staff web app's history — it was copied in
> wholesale along with the shared `docs/staff/` API references and never
> rewritten, so it described `.jsx` files that do not exist in this repo. It was
> replaced on 2026-08-14 with the Dart history below. The `docs/staff/` API docs
> are still shared with the web app on purpose: one backend, one set of endpoint
> docs. `CHANGELOG.md` and `STRUCTURE.md` are this app's alone.

---

## 2026-12-18 — Ask for notifications until they're on

- Like the update offer, the "Turn on notifications?" sheet comes back on
  launch until notifications are allowed; "Not now" waits 24 hours (it used
  to be once per install).
- When the phone blocks them, the sheet and the bell's button open the app's
  notification settings (Android, through a small `oneorg/settings` channel in
  `MainActivity`). Coming back to the app rechecks and registers the phone.
- The sheet scrolls on short screens.

## 2026-12-18 — Phones register for push after signing in

- The app sent its push token once, at start-up, often before anyone was
  signed in; that failed quietly and nothing retried, so the server had no
  phone to push to. Home now sends the token again after every sign-in when
  notifications are allowed.

## 2026-12-18 — Web port: homework photos, own behavior deletes, task reject

- Homework step: add photos (camera or gallery, up to 10) via `POST /homework/images`;
  sent as `attachments` only when changed here, so web-added photos stay. A photo
  alone makes custom homework; removing the last one leaves "none".
- Behavior history: authors can delete their own marks from today
  (`behavior.create`); `behavior.delete` still deletes any.
- Lessons: upcoming department tasks show on every day from today until their
  deadline, above the schedule.
- Department tasks: long-press to reject with a report (`POST /department-tasks/:id/reject`);
  rejected tasks show the reason, and a tap sends them as done again.
- Student edit: a cleared birth date is sent as `null`, not `""`.

---

## 2026-12-18 — Profile photo tests follow /settings/picture

- The picture tests now expect `/settings/picture`, the endpoint the app
  switched to in `c8ab54c`. They still expected `/users/:id/picture`, which
  failed the Android release run.

## 2026-12-17 — A lesson stays a draft until every homework and classwork is graded

- `isGradesDraft` (`lessons/domain/lesson_grading.dart`): any present / late
  student with a score and no homework, or no activity / notes, keeps the
  lesson a draft (was: more than half), so its scores reach reports and
  parents only once everyone is graded. Matches the backend. The Draft hint
  says so.

## 2026-12-16 — Web port: lesson topic, Tomorrow & week, class turnstile, missed KPI items

- **Lesson topic** (lesson screen): the week-topic line is now a picker. Tap
  to choose any topic of the annual plan (opens at this week) or type one
  (`PUT`/`DELETE /lesson-instances/:id/topic`); ✕ clears it. The homework
  options re-load for the chosen topic's week; scores on screen stay
  (`lessons/presentation/lesson_topic.dart`).
- **My Plan → Tomorrow & week**: tomorrow's (Monday after a Saturday) or this
  week's lessons by day, each with its chosen topic or the plan's suggestion,
  and whether homework is set, marked "no homework" or missing; counts at the
  top. Tap opens the lesson (`lesson_plans/week_lessons.dart`).
- **My Class → Attendance**: with a turnstile, a ring and counts of who is at
  school, left or has no pass, a tile per student, today's turnstile log, and
  the in/out time on each row, at school first (`GET /my-class/:id/turnstile`,
  `MyClass/class_turnstile.dart`). Times are school time (UTC+5).
- **Lesson analysis**: each criterion lists its ticked items (✓) and missed
  ones (✗).
- Labels in English, Uzbek and Russian. Tests in `test/web_port_1216_test.dart`
  and `test/my_class_test.dart`.

## 2026-12-15 — Drill alarm removed

- The school-wide drill alarm below is gone: the Home tile, alarm screen,
  drill pushes, the Do Not Disturb setting, the sounds in `res/raw/`, the
  `ACCESS_NOTIFICATION_POLICY` permission, its labels and `test/drill_test.dart`.

## 2026-12-13 — Expired sessions sign out; sign-out can't get stuck

- An expired or ended session now opens the sign-in screen. The server answers
  `/auth/validate` with 400 (not 401) for a dead token, and the app took that
  as "server problem" and stayed signed in, so every page said "Invalid or
  expired token".
- Sign-out gives each step (device-token removal, revoke, clearing offline
  data, deleting the token) a time limit and ignores its failure, so it always
  reaches the sign-in screen.

## 2026-12-13 — School-wide drill alarm

- **Drill alarm** (Home, superadmins only): pick a sound (siren, bell, horn, beep), add a message, and **Start drill** after a confirm. Every staff phone rings until its owner taps **I'm safe** or the drill ends. The page shows who is safe (`n of N safe`), who has no phone that can ring, and **End drill** (`drill/drill_page.dart`, docs/staff/drills.md).
- **Ringing** (Android): the server's data-only push `{type: "drill", sound, message}` rings an insistent alarm-category notification with the chosen sound from `res/raw/drill_*.wav`, app open or closed; `drill_end` silences it (`drill/drill_alarm.dart`, `push_service.dart`).
- **Alarm screen**: full red screen with the message and **I'm safe**. Shown on a drill push, a tap on the alarm, app start and resume (`GET /drills/active`), so a missed push still shows it. It closes itself when the drill ends.
- **Profile → Preferences → Drill alarms through Do Not Disturb** (Android): opens Android's own switch. Uses `ACCESS_NOTIFICATION_POLICY`, which is a normal permission, not special access, on Play.
- Needs the backend `feat/school-drill` branch, and `STAFF_FCM_*` set when the staff app uses its own Firebase project. iOS doesn't ring yet; the alarm screen still shows there when the app opens.
- All labels in English, Uzbek and Russian. Tests in `test/drill_test.dart`.

---

## 2026-12-12 — Web staff changes ported to the app

- **Grading window** closes 3 days after the lesson, but no later than Saturday 18:00 (was 08:00); a Saturday lesson counts toward the next week (`lesson_grading.dart`).
- **Grade change requests**: after the window closes, a graded lesson's scores can still be changed as a request, with an optional reason (`POST /grade-change-requests`). Pending requests show ⏳ on the student's row and in a list under the banner, where each can be withdrawn.
- **Lesson subject picker**: a lesson with more than one subject option shows a picker in the header (`PUT /lesson-instances/:id/subject`).
- **Exam scores**: a % next to each score, coloured by band, and a stats panel under the sheet (average, max, min, graded, band counts, and each class against the grade, from `/exam-results/statistics/by-group`) (`exams/presentation/exam_stats_panel.dart`).
- **My Class → Attendance and Exams tabs** (`MyClass/homeroom_views.dart`, `/my-class/:groupId/attendance` and `/exams`).
- **Characteristics** (`student_traits/student_traits_page.dart`): note what students are like, with ready-made or your own characteristics and notes. Search, class chips, chips coloured by tone; you edit and delete only your own. On Home for `student_traits.create` or `.read_all` (who also sees the authors).
- **Profile → Security → Sessions**: every device signed in to the account, with Revoke and Sign out others (`Profile/sessions_section.dart`, `/auth/account/sessions`).
- **Product tour** is marked seen as soon as it starts, and on the account too (`/settings/tours`, id `staff_app`), so it doesn't come back on another phone.
- All labels in English, Uzbek and Russian. Tests in `test/web_port_1212_test.dart`, `test/lessons_test.dart` and `test/my_class_test.dart`.

---

## 2026-12-12 — Chats with parents and absence reports

- **Version 1.0.14 (build 19)** in `pubspec.yaml`, for this release.
- **Chats with parents** (`features/parents/`): class teachers and parents write to each other about a student, with emojis and photos. A chat can be muted. Needs the server's `/chat` routes.
- **Absences from parents**: what families reported (dates, reason, note), "Mark as seen", and a way to write to the parents from a report.
- New dependency: `image_picker`. iOS asks for the camera and photos only when a photo is sent.
- **Lesson agenda**: plan objectives from any week on a lesson, then mark them done.
- **Bottom bar**: pick and order the tabs between Home and Profile (Profile → Bottom bar).
- **Lessons**: department tasks sit in their own band between lessons.
- **Profile completeness**: a red ! on the Profile tab and a nudge while the photo, phone or email is missing.

---

## 2026-12-08 — Sign in with Google

- **Sign in with Google** on the login screen, under "or" above the passkey button, like the web's Google button (`google_sign_in` 7, `auth/data/google_auth_service.dart`). The ID token goes to `POST /auth/google` with `uses_bearer_token`. A Google account that isn't linked (and whose verified email doesn't match exactly one staff account) gets "This Google account isn't linked…", which says how to link it.
- **Profile → Security → Google** (`Profile/google_link_section.dart`): see the linked Google email, **Link** a Google account, or **Remove** it after asking (`/auth/account/sign-in-methods`, `POST`/`DELETE /auth/account/google`).
- **On for Android.** The Android OAuth clients come from the dombit-international-school Firebase project (the Play app signing, upload and debug SHA-1s are on the `com.oneorg.staff` app), and the token is made out to that project's web client (`GoogleSignInConfig._serverDefault`). The backend accepts it only once that ID is added to `GOOGLE_CLIENT_ID` (a comma list, next to the web's own).
- **iOS is off** until an iOS OAuth client exists: set `_iosDefault` (or `--dart-define=GOOGLE_IOS_CLIENT_ID=…`) and add its reversed form as a URL scheme in `ios/Runner/Info.plist` (`CFBundleURLTypes`) in the same change. Without the scheme Google's SDK stops the app on tap.
- All labels in English, Uzbek and Russian. Tests in `test/google_sign_in_test.dart`.

---

## 2026-12-07 — Make and edit annual plans in the app

- **Version 1.0.13 (build 18)** in `pubspec.yaml`, for this release.
- **Annual Plan** (My Plan) can now make, edit, delete, share and copy plans, not only read them, from the web's `LessonPlans` (`lesson_plans/plan_editor.dart`, docs/staff/lesson-plans.md). Each is offered by its key: `lesson_plans.create`, `.update`, `.delete`.
- **New plan**: the subject and classes come from your published timetable (`GET /lesson-plans/teaching`); picking a subject selects all its classes, and tapping a class narrows the plan to those classes. Title, "Share with my department", and weeks with number, dates (a range picker), topic, unit, objectives and homework (one per line). "Add week" continues a week on with the same unit.
- **Fill from .docx**: pick a `.docx` and its weeks replace the ones on screen (`POST /lesson-plans/parse`), asking first when there are weeks already. **Sample .docx** downloads the year's template (`GET /lesson-plans/template`) to the share sheet.
- On a plan: **Edit** for your own, **Copy to my plans** for a colleague's shared plan (a new plan on your own classes, not shared). Delete asks first; leaving with unsaved changes asks too.
- `ApiClient.postFile` (multipart) and `getBytes` (a download with its file name).
- Not ported: the admin side (`lesson_plans.manage`): picking another teacher and any subject or grade. The app always plans for you.

---

## 2026-12-05 — Merged with the 1.0.12 web port

- Version **1.0.12 (build 17)**. The 2026-12-04 web port (below) also brought its own theme packs, greeting and today reminder; one of each is kept: the Preferences → Themes packs (`theme_packs.dart`, with pattern and picture), `greeting.dart`, and the reminder that lists lessons and calendar. Its `pack_backdrop.dart` and `theme_packs_view.dart` are gone; every route already paints the pack, so pages no longer wrap themselves in `PackBackdrop`.
- Pack fixes found on device: the morning reminder sheet is solid under see-through cards (`AppColors.solidCard`); the tab bar is frosted under a pack so labels don't sit on the tiles; the pack photo now shows behind Schedule, Class, Timetable and Profile (the swipe-back layer is solid only while it slides).
- Preferences pickers (colour swatches, dark shade, pack photos, pack cards) mark the choice with a tick instead of a ring; the other options are dimmed (shared `SelectedTick`).

---

## 2026-12-05 — Preferences like the web, with theme packs

- Profile → System is now **Preferences**, in the web's order and in en/ru/uz: Language, Appearance (colour), Theme (Light/Dark + dark shade), Themes.
- **Themes** (`lib/app/theme_packs.dart`, `theme_packs_section.dart`): the web's packs, downloaded from `https://oneorg.uz/theme-packs/` on tap and kept on the phone (same storage names as the web). Options as on the web: photo and its strength, corner picture, see-through cards and how much, pattern strength and size, pack or own colours. Picking a colour under a pack switches it to "Mine".
- A pack paints every page: each route gets its own backdrop (`PackPageTransitionsBuilder`), scaffolds go see-through, and `AppColors.page` replaces `scaffoldBackgroundColor` wherever a solid page colour is needed. The chosen photo is kept on the phone, so it shows offline.
- New dependency: `flutter_svg` (pattern and pictures).
- Login: when the phone can't reach the server (no connection or a timeout), it says "No internet connection…" in the user's language instead of "Unable to sign in right now." Wrong passwords still show the server's message.

---

## 2026-12-04 — Login, greeting, today's reminder, passkeys in Profile

- Login is laid out like the web's: the logo, "Sign in to OneOrg", labelled fields, a show-password eye. "Sign in with a passkey" (under "or") shows only once a passkey is known on this phone: added or used here, or found on the account at sign-in (`passkey_on_device`).
- Home greets like the web (`greeting.dart`, lines from the web's `greetings.json` in `greeting_catalog.dart`): time of day, Navruz, holidays, Eid, terms, exams, welcome back, long time no see.
- The first time the app opens (or comes back) on a day, today's lessons and calendar pop up, once per user and branch (`today_reminder.dart`, the web's `TodayReminderModal`). Nothing shows on an empty day.
- Profile → Security holds password change and passkeys together: list, add, rename, remove (up to 10).
- Email and Phone each open their own edit sheet.

---

## 2026-12-04 — In-app updates

- When the app opens or comes back, it asks Google Play for a newer version (`in_app_update`, `lib/app/app_updates.dart`, the same as the parents app). "Update now" runs Play's full-screen update; "Remind later" waits 24 hours. A failed update opens the Play page. Android installs from Play only; nothing shows elsewhere, and any failure is silent.

---

## 2026-12-04 — Homework step, test days, self-reported points and the web's latest

Ported from the web app (2026-11-27 to 12-04).

- **Grading sheet step 3: Homework.** One tap on this week's plan homework (the first one is suggested), "No homework", or custom text, plus a folding lesson note (`homework_step.dart`). Taps save at once and typing after a pause, through the outbox (`UploadKind.homework`), so it works offline.
- **Plan objectives** fold out under the header as a checklist ("Objectives 2/4"); ticks save through the outbox (`UploadKind.objectives`).
- **Draft grades.** A lesson where most scored students have no homework is a draft: a badge on the sheet, "Saved as draft" after saving, and an amber icon on Schedule and Home's recent grades.
- **Marking opens 10 minutes before the start** ("Opens at 08:20"), as the server now enforces.
- **Test days and a Tests page** (Home tile and search, teachers): a week of lessons, "+ Test" to make one with a name and an "Out of" max, then one score per student with the % (`tests_page.dart`, `test_scoring_page.dart`). On the sheet, a test day shows Test in place of Scores; Undo test returns to daily scores. Switching asks first when it would clear scores (409).
- **Bulk scores**: long-press a category in the scores legend to give everyone one value.
- **Lab tags**: lab lessons are tinted; new `lab_req` and `practical` tags; Week A / B labs show their week.
- **Branch on lessons**: a teacher whose day spans two branches sees the branch name on each lesson card.
- **Request points** on My Points: ask for points about yourself with a note; rows show Pending / Rejected, and only approved points count. **Staff Points** has an inbox of pending requests to approve or reject (`user_points.update`).
- **Home greeting** follows the web's: by time of day, holidays, terms and exams of the past week, and "long time no see". The `firstDay` greeting isn't ported (the profile has no `created_at`).
- **Today reminder**: the first opening each day (per branch) lists what is on your calendar today, with "Open calendar" (`today_reminder.dart`).
- **Attendance reminders** in Notifications open the lesson's sheet.
- **Attendance Tracker**: the automatic "No attendance" penalty switch in the header; `attendance.auto_penalty` flips it, everyone else sees its state.
- My Class history no longer shows who wrote each mark, as on the web.
- Not ported (web only for now): Home app folders, the merged multi-branch timetable, and admin-only screens.
- All labels in English, Uzbek and Russian. Tests in `test/web_port_1204_test.dart`.

---

## 2026-12-04 — Department meetings, lab week and objective ticks

- **Meetings** tile on My Department (`department_meetings.dart`), from the web's `DepartmentMeetings`: the department's weekly meetings with day, time and how many teachers attend. Heads and deputies (`can_edit`) add, change and remove them (title, Mon–Sat, start period, 1–4 periods) through `/departments/:id/meetings`. Members get notified by the server; a save that clashes with lessons says how many.
- **Labs** tile for science departments (`department_labs.dart`), from `DepartmentLabs`: a Mon–Fri × period grid of the lab-room, lab-on-request and practical lessons for Week A or B (this week marked), tinted by teacher, with a count per mode, a teacher filter and a red ring where two lessons share the lab room. Tapping a period lists its lessons. Heads set each one's mode, week (every / A / B) and "+ after", saved with `PATCH /departments/:id/labs`.
- **Objective ticks**: tapping a teacher's card opens their lesson-plan objectives for the year, latest week first (`member_objectives.dart`, `GET /departments/:id/members/:userId/objectives`). Each line shows whether a lesson ticked it and how many, with a covered count on top.
- All labels in English, Uzbek and Russian.

---

## 2026-12-03 — Back goes one step at a time

- Android's back button stepped out of the whole tab (often to Schedule) from a student's profile, any Exams step and their inner pages. `TabBackHandler` now covers them, and works on pushed pages too (a student opened from search).
- Grading sheet: back on Scores returns to Attendance; the arrow and Skip still leave. Ratings: back goes to the previous question.
- Swiping in from the edge undoes a page's own step before going Home. Discarding exam scores with the arrow asks once, not twice.
- Ratings: the typed score is a full-width field; initials readable in dark mode.

---

## 2026-12-02 — Staff ratings

- **Ratings** (`lib/features/ratings/`), a Home tile and search entry for everyone: a countdown per open cycle with the missed-rating penalty warning, My score, and a card per kind the person rates in (`ratings.rate_as_*`). Colleague and authority cycles open a grid of people (rated ones sink and can't be reopened), then one question at a time: score buttons move on by themselves, a slider when a category has no set points, a typed score, and "I don't know" to leave a question out.
- **My score**: the latest cycle of each kind added up, rank and gaps from `/my-ratings/standing`, and the points of each kind with any penalty.
- Cycles and categories are managed on the web. Student (class) voting isn't built on either.
- `ApiClient.put`. What's new entry. All labels in English, Uzbek and Russian.

---

## 2026-11-28 — Lesson plans, grade trend, team grading and class history

- **Version 1.0.11 (build 16)** in `pubspec.yaml`, for this release.
- **Week topics on lessons**: `plan_week` from `/my-lessons` and `/lesson-instances/:id` shows as "W6 Adding fractions" next to the subject on Home's today card and the Schedule cards, and with its unit under the grading sheet's header (`PlanWeek`, `plan_week_badge.dart`).
- **Annual Plan** in My Plan, for people with `lesson_plans.read`: an Annual Plan / Goals tab bar like the web's My Plans. It lists your plans for the active year and colleagues' plans shared with your department ("Shared by …"); one opens week by week (dates, topic, unit, objectives, homework) and scrolls to this week. Plans are made, uploaded and edited on the web; the app reads them (`lesson_plans/annual_plans.dart`).
- **Grade trend in My Class → Grades**, from `/lesson-grades/statistics/trend`: the class average and its change, Week / Month, a subject filter, a chart of the class (and the student you pick), and each student or subject with a sparkline and change, falling first. Tapping a student shows their subjects; tapping a subject filters by it (`grade_trend_panel.dart`). It hides until the class has daily scores.
- **Full behaviour history in My Class → Behavior**: every report with time, reason and comment, and who reported it, filtered by All / Positive / Needs attention. The Mark button is gone from there, as on the web; marking stays on the Behavior screen.
- **Team Shuffle knows the class on now**: today's current lesson's class is listed first with a green dot and picked on open. After shuffling it, "Grade 7B with these teams" opens that lesson's grading sheet with students grouped by team and a team-coloured edge on each row, in both steps.
- Fixed the offline cache test, which still expected the old 60-entry limit.
- All new labels in English, Uzbek and Russian.

---

## 2026-11-24 — Offline-ready lesson packs

- Released as **1.0.10 (build 15)**.
- On sign-in, the app prepares today and the next day with lessons for offline use: schedule, bell periods, student rosters, current attendance and grades, student photos, and behavior reasons. The pack is saved for the selected branch and cleared on sign-out with the rest of the offline data.
- Schedule shows the pack's lesson count and last sync time, and has a button to refresh it before entering an area without internet. The local GET cache keeps 200 responses so the prepared lessons survive normal app use.
- Attendance and grade changes continue to save to the on-device outbox and sync in order when the connection returns.
- New labels are in English, Uzbek and Russian.

---

## 2026-11-24 — Reset Grades and current-term lesson analysis

- Released as **1.0.9 (build 13)**.
- **Reset grades on mobile** for users with `lesson_grades.delete` and `lesson_instances.read`. Choose a date, search and filter classes, show only graded lessons or all lessons, select by period or individually, then review the affected lessons before resetting. Attendance stays; each reset is logged by the backend.
- **Lesson analysis follows the current academic term** on the overview and each teacher's timeline, with earlier started terms, this month and all-time filters. New observations can select a term and a lesson from that term.
- **KPI observation form** scores each weighted criterion from 1–5, tracks checklist items and notes, calculates the weighted score out of 50, and includes observation type, communication, recommendations and an action plan. Existing hand-scored analyses keep their old edit form.
- **Attendance board** shows absence and late counts on completed lesson cells, matching the web.
- **Choice exams** combine the same choice subject across parallel classes during creation and scoring. Existing per-class exams with the same score scale share one tile, while each student's result is saved to the exam for their class.
- All new labels are in English, Uzbek and Russian.

---

## 2026-11-23 — Exam scoring fix and web updates since 1.0.7

- **Exam results saved by person**: the backend keys exam results by `person_id` and rejects `student_id`, so saving scores failed and the results already saved came back empty. `ExamResult` / `ExamResultDraft` now carry `personId`, and the grading view keys every row by the student's person id.
- **Shared and subgroup exams in Score the exam**, as in the web's `ExamsOfClasses`: you see an exam for each class the timetable has you teaching its subject to, as teacher or co-teacher (`additional_teachers`), whoever created it. One tile per class; the heading reads "Your Exams". For a subgroup lesson only that subgroup's students (from `/group-divisions/:id`) can be scored; the rest show "Not in your group". `examTargets()` in `score_exam_view.dart`; `TimetableLesson` gains `subgroupId`, `divisionId`, `additionalTeacherIds` and `isTaughtBy`.
- **Graded N times this week** on Schedule lesson cards, from `graded_lessons_this_week` on `/my-lessons`, for graded lessons that aren't cancelled, lunch duty or a substitution you're covering. The day is drawn at 1.9 px a minute when any card shows it, so the extra line fits. Ungraded lessons (`is_graded: false`) lose the grades icon.
- **Delete a behaviour mark** from the student's history, for people with `behavior.delete` (the cashier): confirm, then `DELETE /behavior/marks/:id`; the toast says how many points came off.
- **Point Report opens on a single day** instead of the week; a mode you picked before is still remembered.
- All new labels in English, Uzbek and Russian.

## 2026-11-19 — Home and schedule polish from the web

- Released as **1.0.7 (build 9)**, together with the web pages entry below.
- **Updates card** on Home (`landing/presentation/updates_card.dart`), under today's lessons: points you got, money in or out of your funds (last 14 days), notifications and events in the next week. It rolls every 5 s, pauses after a touch, swipes, and a tap opens the matching page.
- **Lesson countdown**: while one of today's lessons (or lunch duty) is on, the Schedule tab in the bottom bar shows the time left in red ("12:05"), as on the web. Meetings don't count (`lessonCountdown` in `next_lesson_day.dart`; `BottomMenuItem.labelColor`).
- **Schedule page on a time scale**, like the web's `DaySchedule`: every bell period drawn at 1.15 px a minute whether or not you teach it, your lessons laid over them (overlapping ones side by side), a red now line with the time that the page scrolls to when today opens, lunch duty in violet and meetings in amber. `layoutDay` replaces `buildDayRows`; slots too short for their text clip instead of overflowing.
- **Lesson tags and lunch duty**: `tags` and `is_lunch_duty` from `/my-lessons`. Lab and after-school lessons get a small tag on Home and in Lessons; a lunch-duty slot reads "Lunch duty" and doesn't open a lesson.
- **Photos in the Scores step**: each row starts with the student's photo (tap to enlarge; initials when there is none). The grades sheet carries no photo, so `getSheet` reads it from the classes' `/students` lists, best effort. The name now has its own line at 13 pt and the status / late / make-up / thumbs sit under it at 11 pt, so a status no longer cuts the name off.
- **Colour per score column** in grading: Materials, Homework done, Homework, Activity and Notes each have their own hue in the legend, the collapsed numbers and the quick-value buttons.
- **Weekly Dombit $ PDF** in My Class: a button in the class header builds last week's report from `/cashier/class-report/:groupId` (students by DIS number only, balance and week's grades / behaviour / spending, then every negative mark) and opens the share sheet (`MyClass/dombit_pdf.dart`). It needs the `pdf` package; DejaVu Sans (Cyrillic) and the D logo are bundled under `assets/pdf/`. `image` is held at 4.10.x because 4.11 needs a newer `archive` than `pdf` allows. Cashier routes exist on production only, so the button fails on dev-api.
- All new labels in English, Uzbek and Russian.

## 2026-11-19 — Web pages brought over: Calendar, Lesson Analysis, My Department, admin tools

Nine pages from the web that the app didn't have. Each opens over the shell with a back arrow, from a Home tile or search, and only for people the web shows it to (`AppAccess`).

- **Calendar** (everyone): month grid with dots, the day's items under it, Events / Holidays / Terms / Exams filters and, with `calendar_events.read`, "All events". With the `calendar_events.*` keys: new event (dates, all-day or timed, category, place, audience, draft, notify), edit, cancel and delete. Holidays and terms are shown but still managed on the web.
- **Lesson analysis results** (teachers): your own analyses by month, with totals and every note.
- **Lesson Analysis** (`lesson_observations.*`): every teacher with how often they were analysed and the points, by period; heads can narrow it to their department. A teacher opens their timeline with edit and delete; **New analysis** picks the teacher, one of their last 60 days of lessons (ones you already analysed are greyed), points and a note per criterion. Criteria are still managed on the web.
- **My Department** (`departments.read`): the summary tiles and per-teacher / subject / class figures from `/departments/:id/statistics`, with a class filter and sorting; `read_all` holders pick any department.
- **Substitution** (`substitutions.create`): two weeks by day with absences and arrangements; **New absence** → cover each lesson (substitute from `/substitutions/suggest`, merge or cancel, "Assign anyway" on a clash); edit and remove.
- **Attendance** (`attendance.update`): the Today board — every class's periods coloured not marked / on now / marked / later, a "missing only" switch, any day, refreshed every 3 minutes. "By class" and "No Attendance" stay on the web.
- **Cashier** (`cashier.*`): balances by class or school ranking, search, and per student spend / add / reset to $0 with the history; grades sync and the behaviour-marks review.
- **Staff Points** (`user_points.*`): totals per person for the week / month / year, award or deduct for one or many (all teachers in one tap), and each person's history.
- **Fundings** (`fundings.*`): balances per person in UZS or USD, school totals, new deposit or withdrawal, and each person's savings.
- Also: the dark/light toggle sits next to the bell, as on the web.
- New code: `shared/api_client.dart` (plain JSON client), `shared/staff_context.dart` (API, profile, year, staff roster), `shared/sub_page.dart`. All new labels are in English, Uzbek and Russian.

## 2026-11-17 — Profile matches the web's phone Settings

- **Profile** follows the web's `MobileView.jsx`:
  - **The card:** photo, name, @username and role chips, and a branch row for people at more than one branch. It opens the same sheet as Home.
  - **Account:** Email and Phone with a pencil, then Password.
  - **App:** System (language, color, dark mode), then Suggestions.
  - **Log out** sits on its own row, still behind the confirm dialog.
- **Sub-screens:** Password, System and Suggestions each open as their own screen with a back arrow. The system back gesture returns to the list first.
- **Email and phone** are read and saved through `GET`/`PATCH /settings/profile`, which needs only a session. The edit sheet checks the format the way the web does and shows the server's own refusal, e.g. "Email is already taken".
- **Suggestions** replaces the Telegram help card. Like the web, it sends `POST /suggestions` with an Anonymous option, once 3 letters are typed.
- **Removed:** the Profile / Password / Help / System tabs and the Personal Information and Account Details cards.
- The new labels are in English, Uzbek and Russian.

## 2026-11-17 — Profile photos open full-size

- Tapping an avatar in My Class, Colleagues, Rewards or Profile opens the photo full-screen (`shared/photo_viewer.dart`). Pinch zooms, and tapping outside or ✕ closes it. The avatar's tap wins over its row, so the row doesn't open. Without a photo the row keeps the tap.
- **Your own photo** (`EditableAvatar`) can be uploaded or removed. **Remove photo** only shows when there is one, the avatar is read from `picture_url`, and a failed upload or removal shows the API's own reason.

## 2026-11-17 — Grading sheet: no prefill, header checkboxes

- Nothing is prefilled any more. Checkboxes in the column headers mark everyone Present or Absent, or fill one category for everyone. Unticking puts back the server's value.
- Every category defaults to full marks (activity included), so a full row is 100.
- A comment is only required once every category is scored. Partly graded rows save as they are instead of blocking Save.
- Leaving a sheet with edits asks first. An untouched sheet doesn't ask.
- A closed lesson nobody graded shows no score, and coming back from a lesson reloads the day.

## 2026-11-16 — Daily score v2

The school's new scoring, in `lessons/domain/lesson_grading.dart` (`fieldsFor` / `startFor` / `quickValuesFor`). It needs the backend's v2, which is on dev only so far.

- **Attendance:** on time gives 0. Late takes off −20 × minutes ÷ 45, so 45 minutes or more costs −20. Absent or excused gives no score.
- **Five teacher categories:** materials 20, homework brought 10 (new, `homework_done_score`), homework accuracy 30 (`homework_score`), activity 20, notes 20, for 100 in all.
- **Quick values:** 20/15/10/5/0, homework brought 10/5/0, accuracy 30/25/20/15/10/0.
- **Old lessons:** rows with `grading_version: 1` keep the old scoring, every category out of 20.
- **Late students:** a late student needs their minutes chosen before moving on to Scores. Only late students send minutes.
- **Translations:** the new labels are in English, Uzbek and Russian.
- **Open on the backend:** ungraded rows saved before the switch are still v1, so they can't take "homework brought" yet. Upgrading them is a follow-up for the backend.

## 2026-11-12 — Rewards hidden everywhere

- **Rewards** is switched off: no Home tile, no search hit, and `AppAccess.allows(AppItem.rewards)` is `false` for everyone, so nothing opens it. The page and its code stay; switching it back on is the one line in `app_items.dart` plus the search entry.
- Released as **1.0.6 (build 8)**.

## 2026-11-11 — My Class matches the web

- **My Class** now has the web's layout. A slim card shows the class and how many students are enrolled now. Under it are three tabs: **Students / Grades / Behavior**.
- **Students:** each row shows the photo, the name with the code under it, a green dot (or a **Left** badge) and a phone button with the number of contacts. Students who left come last, on a tinted row. Tapping a row opens the profile.
- **The phone button** lists the contacts, each with a call button. **Edit contacts** opens the profile's Guardians tab.
- **Grades:**
  - The class average next to the Edupage average, the daily average, and how many students have grades.
  - A bar of the 85+/70+/50+/<50 bands, where tapping a band filters the students.
  - Every subject's average, the five daily categories, and each student's score.
  - The figures come from `/lesson-grades/statistics/imported`, `/statistics` and `/statistics/by-student`. Any one of them can fail and the rest still show.
- **Behavior:**
  - Positive and needs-attention counts, and the students who have marks.
  - The last three marks, with a link to show all of them.
  - A **Mark** button opens the Behavior screen. It only shows for people who can open that screen.
  - Marks come from `/behavior/marks?className=9B`.
- **Removed:** the year picker, the Info / Status / Contacts tabs and the search box. The page always shows this year's class, as on the web.
- Released as 1.0.5 (build 7).

## 2026-11-11 — Store builds use the production API

- Release builds (`flutter build appbundle` / `ipa`) now talk to `https://api.oneorg.uz`, which reports `"environment":"production"`. `flutter run` and tests stay on `https://dev-api.oneorg.uz`. `--dart-define=API_BASE_URL=…` still overrides both.
- Production has its own data and accounts. A teacher signs in with their production login, not a dev one.
- Version raised to 1.0.4 (build 6). Play Console had already used build 5.

## 2026-11-11 — My Points polish; Colleagues swipe to call or text

- **My Points** history is grouped by month, newest first, and each month heading shows that month's net.
- A row says **"For 1 Oct"** when the points count for a different day than the one they were added on, and **"edited"** when someone changed them later. The web shows the same.
- Pulling the history down reloads it. A failed reload keeps the list and says so.
- The filter panel has **Reset filters**, which clears the period and the category together. My Fundings gets it too.
- `/user-points` and `/fundings` are filtered by branch, so their offline copy is now kept for each branch. Before, a branch switch with no connection could show the other branch's points.
- **Colleagues:** swiping a row right calls the person and swiping it left texts them. The row springs back either way, and a person with no number can't be swiped.
- **Colleagues:** an open row is now one rounded tint with no borders, and the number sits under the name. The A–Z index counts each row's 1px divider, so letter jumps no longer drift.

## 2026-11-11 — Colleagues polish

- **Colleagues** speaks English, Uzbek and Russian. Every label, count, tooltip and message on the page was English-only before.
- The last list is kept on the phone for each branch, so numbers can still be found with no connection. It's wiped on sign-out with the rest of the offline data.
- Pulling the list down reloads it. The list stays on screen while it does, and a failed reload keeps it and says so.
- Holding a phone number copies it.
- Switching branch reloads the page, since each branch has its own staff.

## 2026-11-11 — Global search; My Plan switched off

- **Search** opens from the magnifier in the Home header, as the phone version of the web's ⌘K search. Screens are matched on the phone by their names in English, Uzbek and Russian, plus other words people use for them, so "davomat" finds My Schedule whatever language the app is in. Only screens this person can open are offered.
- People come from `/persons?search=` (name or code) after two letters, 25 at a time with Show more. A "Left" badge comes from the latest enrollment in `/students?q=`. As on the web, only accounts holding a `persons.*` or `students.*` key search people, and a 403 hides that part.
- Tapping a person opens the same student profile My Class uses, with the newest enrollment's class. Someone with no enrollment still opens, without a class.
- **My Plan** now shows "Coming soon" when opened. The page and its tests stay in the code for later, and search doesn't offer it.

## 2026-11-11 — My Plan, My Points, My Fundings and Teaching Tools

- **My Plan** follows the web page: milestone counts, overall completion, a sideways milestone track, status filters and the list. Tapping a status changes it right away and puts it back if the server refuses. Tapping a row edits it, with dates, status, priority, category, notes, attachments and delete. A new milestone starts the day after the latest one and runs for a month. The plan is scoped to the active academic year.
- **My Points** shows the all-time balance and a history that can be narrowed by period or category.
- **My Fundings** shows one card per category and currency, never one total across them, and a statement with the balance after each row. The eye hides every amount and is remembered on the phone.
- These three always send the signed-in person's own `user_id`. Without it, an account allowed to see everyone's records would get the whole school's.
- **Teaching Tools** has Team Shuffle (avoids last time's pairs, rotates roles), Name Picker (everyone gets one turn per round) and Timer. Participation, Homework Check, Balanced Teams and Seating Plan are shown as coming soon. Team history stays on the phone.
- Home has four new tiles. Teaching Tools needs the teacher role or the behavior permission; the other three are open to any staff account.

## 2026-11-11 — My gradebooks and Report Student

- **My gradebooks**: the Grades card on Home opens the class, subject and month table the web has, with pinned names, daily averages and exams as percents. A row on the card opens that class and subject.
- **Report Student**: the full behavior page, with Mark (who, what kind, why), History and Statistics. Marks go through the upload queue, so they work with no connection, and more than 50 students are split into several requests.
- Regular teachers with the behavior permission get Report in the middle of the phone bar. It is also the first small tile on Home.

## 2026-11-11 — Home and phone bar follow the web

Home is rebuilt after the web's `TeacherHome`, and what each person sees now
comes from their permissions.

- `AppUserProfile` reads `permissions` from `/users/me`, with `isAdmin`,
  `isTeacher` and `hasAnyPermission` (`admin` is a wildcard). Null means the API
  did not send them, which is different from holding none.
- `AppAccess` (`landing/domain/app_items.dart`) holds the rules of the web's
  `navigationConfig.jsx` for the pages this app has. Rewards needs a `points.*`
  key, as on the web, so a regular teacher without one no longer sees it.
- `TeacherHome` — a greeting, today's lessons with a red "now" line, My Class
  and Grades cards, and small tiles for the rest. The Grades card reads
  `/lesson-grades/gradebook/recent` and gets its link with the gradebook page.
- `NextLessonDayLoader` — the first day within a week that has lessons; from
  16:30 a finished day gives way to the next. Tapping the card opens that day.
- `BottomMenu` is docked like the web's: Home, Schedule, Class, Profile for a
  regular teacher, a colour per app, and a red dot on Home for unread
  notifications. Colleagues moved to a Home tile. Report joins with its page.
- The theme toggle and avatar left Home; both are on Profile.
- The last `/users/me` answer stays on the phone, so name and permissions
  survive a lost connection. A 401 is never answered from the phone.

## 2026-11-11 — Lessons work without a connection

Attendance, scores and behavior marks no longer wait for the network, matching
the web's `shared/offline/outbox.js`.

- `LessonsOutbox` — saves go to the phone first and upload oldest first, so
  attendance goes before the scores that need it. A newer save of the same kind
  for the same lesson merges while it waits. No answer, 5xx, 401, 408 or 429
  retries after 3s, 10s, 30s, then every 60s; any other refusal is kept with the
  server's reason until discarded. It is also retried on returning to the app.
- `OfflineCache` — the last good day, sheet, behavior list and bell schedule stay
  on the phone (newest 60) so a lesson already opened still opens offline.
- `withWaitingSaves` lays saves still on the phone over the sheet, so reopening
  a lesson shows them. Once a lesson's saves have uploaded it reloads from the
  server, unless the teacher has started editing again.
- `UploadsPill` / `showUploadsSheet` — a pill above the bottom menu and a status
  on the sheet while anything waits or was refused.
- Starting with no connection or a 5xx no longer signs the teacher out. Only a
  rejected token does. Sign-out clears the queue and the cache, and warns first
  if anything hasn't uploaded.

---

## 2026-11-11 — Lessons: the web's teaching day

The Lessons tab now works like the web's My Schedule: open a lesson, mark
attendance, then score those who came. Lesson points are gone from this tab.

- `features/lessons/` — new, named like the web. `HttpLessonsRepository` lays
  `/timetable/my-lessons` records over `/my-lessons`, and reads across branches
  so a teacher can open a lesson at any campus they work at.
- `LessonsPage` — one line per bell period, with the day picker, Now highlight,
  substitutions, cancelled lessons, teacher meetings and choice lessons side by
  side. Without a bell schedule it falls back to ten 45-minute periods.
- `GradingSheetPage` — Attendance then Scores. Same rules as the web's
  `gradingUtils.js`: four categories of 0–20, a comment required below 40,
  make-up scores displayed, editing closed 3 days after the lesson and never
  later than Saturday 08:00. Going to Scores saves attendance first.
- Behavior marks live in a row's comment box, save at once and aren't locked by
  the grading window.
- Removed `MyLessons/my_lessons.dart`, `MyLessons/lesson_points.dart` and
  `AuthController.loadPointsForGroupAndDate`. The points repository stays because
  other features use it.
- English, Uzbek and Russian (`lib/l10n`, `LanguageController`, picker under
  Profile > System). Only the Lessons screens are translated so far.
- Saves go straight to the network. The offline outbox is the next phase.
- Added `lesson-instances.md`, `lesson-grades.md`, `bell-schedules.md` and
  refreshed `my-lessons.md` in `docs/staff/` from the backend's copies.

---

## 2026-11-11 — Branches: one campus at a time

Without `X-Branch-Id`, a teacher assigned to several branches read all of them
mixed together, and class names like "7-A" repeat across branches.

- `features/branches/` — new. `BranchHttpClient` wraps the client all the
  repositories share, so it stamps the header in one place. `/users/me`,
  `/branches/my`, `/auth/*` and `/notifications*` are personal and stay
  unstamped.
- `BranchGate` (inside `AuthGate`) holds the dashboard back until
  `GET /branches/my` has resolved the branch: the saved one if still offered,
  else the oldest active. If that call fails, a saved branch is used; with none
  saved the teacher gets Retry and Sign out. A 404 means the API predates
  branches, and the app runs without a header.
- `BranchSwitcher` — one line under the name on the dashboard, opening a bottom
  sheet. Hidden for teachers with one branch. It lives only on the dashboard,
  where nothing is branch-scoped, and every other tab loads when it mounts, so
  a switch leaves no stale screen.
- **The Lessons tab deliberately sends no header** (`acrossBranches`):
  `/timetable/my-lessons` covers every branch the teacher works at, so a lesson
  at the other campus has to load its roster and save points without being
  limited to the selected branch. Same approach as the web app.
- A 403 "access to this branch" (deactivated, or the teacher was removed) drops
  the selection and resolves it again, at most once per 10 seconds.
- `docs/staff/branches.md` — copied from the backend docs. The other
  `docs/staff/` files have not been re-synced.
- `test/branches_test.dart` — new.

## 2026-08-20 — Push: Firebase config files removed from git

GitHub secret scanning flagged the Android and iOS Firebase API keys after
`google-services.json` and `GoogleService-Info.plist` were committed to this
public repo (`12a5262`).

- Both files are now gitignored and untracked (`git rm --cached`); they remain
  on disk, so local builds are unaffected.
- `.gitignore` — the two paths, with a note on why.
- `docs/PUSH_SETUP.md` — rewritten section: where to download the files, and
  the two consequences of them being untracked. A fresh clone **will not build
  for iOS**, because `Runner.xcodeproj` still references the plist and Xcode
  fails on the missing input; Android degrades quietly instead, since the
  Gradle plugin is applied conditionally. CI, when there is one, will need them
  injected.
- **This does not undo the leak, and does not remove the need to restrict the
  keys.** Both are still in history at `12a5262` and are compiled into every
  shipped binary, so a history rewrite would not reach them either. The doc
  keeps the full restriction procedure — application + API restriction per key,
  all three signing fingerprints including the Play-managed one.
- Verified not exposed: `android/key.properties` is gitignored and untracked,
  no `.jks`/`.keystore`/`.p8`/`.p12` is in the repo, and the FCM server
  credentials live on the backend rather than in either config file. App
  signing and push-sending are both unaffected.

## 2026-08-20 — Notifications: fix the prompt being spent before it could be shown

Reported as "no notification when the app is closed". The immediate cause was
that neither Firebase config file was in the build, so push had never been on
at all — but chasing it turned up two things in the code that would have kept
it off even after the config landed.

- `features/notifications/presentation/notification_permission_sheet.dart` —
  the gate marked the once-per-install prompt as *seen* whenever it had nothing
  to ask, and `PushPermission.unavailable` counted as nothing to ask. So every
  run without `google-services.json` quietly burned the flag; dropping the
  config in afterwards would find the prompt already spent, and short of
  reinstalling there was no way to reach the OS dialog. `unavailable` now
  returns without persisting anything. Regression test asserts `promptSeen`
  stays false in that state.
- The decline snackbar pointed at a Profile control that was never built. The
  real way back is the banner at the top of the inbox, so it says that now.
- `features/notifications/application/push_service.dart` — added
  `handleBackgroundMessage`, registered via
  `FirebaseMessaging.onBackgroundMessage`. Previously listed as a known gap on
  the reasoning that `POST /notifications/send` produces alert pushes, which
  the OS draws itself. That holds, and the handler returns immediately for any
  message carrying a `notification` block rather than drawing a second copy —
  but if the backend ever sends **data-only**, the old code showed nothing at
  all with the app closed, which is precisely the reported symptom. Now those
  get drawn from `data['title']`/`data['body']`. Everything in the handler is
  wrapped: an uncaught error on a background isolate is a crash with no app on
  screen to explain it.
- Foreground and background paths now share `PushService._androidDetails`, so a
  push looks the same however it was drawn.
- `PushService.debugSetPermission` (`@visibleForTesting`) — the permission
  branches otherwise need a real Firebase app and a real OS answer behind them.
- `docs/PUSH_SETUP.md` — new "If nothing arrives with the app closed" section,
  ordered by what actually catches people: missing config, then no registered
  device (`devices_targeted: 0` from `/notifications/send` proves it), then
  APNs, then OEM battery management, then force-stop.
- `test/notifications_test.dart` — 25 cases now. Also mocks `SharedPreferences`
  globally: without a mock store the real plugin call never completes and the
  tests that touch the prompt flag hang for ten minutes instead of failing.

## 2026-08-20 — Notifications: an inbox, push, and an ask before the OS prompt

The app had no notifications at all — no dependency, no permission handling,
nothing — while the backend has had a full notifications API the whole time
(`docs/staff/notifications.md`, newly mirrored into this repo) and the React
staff web app has been reading it since August. This closes that gap and adds
the piece the web app skipped: real push.

- `features/notifications/domain/notifications_repository.dart` — new.
  `AppNotification`, `NotificationPage`, and the repository interface covering
  the six inbox endpoints plus the two device-token calls.
- `features/notifications/data/http_notifications_repository.dart` — new. Same
  shape as the other `Http…` repositories: tolerates a `data` wrapper, lifts
  the server's `message` into an `AuthFailure`.
- `features/notifications/application/notifications_controller.dart` — new.
  Badge and list state. There is no realtime transport on this API, so the
  unread count is polled every 60s; the timer only runs in the foreground and
  an `AppLifecycleListener` refreshes on resume, so a backgrounded app costs
  nothing. Mark-as-read is optimistic, with the next poll as the fallback.
- `features/notifications/application/push_service.dart` — new. Firebase init,
  the permission request, FCM token registration against
  `POST /notifications/device-token`, token-refresh re-registration, and a
  local notification for pushes that land while the app is open (Android draws
  nothing for those; iOS does it itself via the foreground presentation
  options). Unregisters the device on sign-out, through a new
  `AuthController.onBeforeSignOut` hook — the DELETE needs the session token,
  which `signOut` was clearing first.
- **Every step degrades rather than throws.** With no `google-services.json` /
  `GoogleService-Info.plist` in the build, `Firebase.initializeApp` fails, the
  service settles on `PushPermission.unavailable`, and the REST inbox carries
  on unaffected. `flutter build apk --debug` passes today, with no Firebase
  project wired up.
- `features/notifications/presentation/notification_permission_sheet.dart` —
  new. The app asks in its own words before the OS dialog appears. The iOS
  prompt is a one-shot — decline it and only a trip to Settings undoes that —
  so firing it cold at launch spends the single chance on someone who has no
  idea what they are agreeing to. The sheet lists what the notifications are
  for, and only then calls `requestPermission()`. Shown once per install
  (persisted in `SharedPreferences`), after sign-in rather than before, and
  deliberately not dismissible by tapping away: a stray tap would otherwise
  count as a decline for good.
- `features/notifications/presentation/notifications_page.dart` — new. The
  inbox: paginated list, pull-to-refresh, mark-all-read, and a banner offering
  to turn push on for anyone who declined. It scrolls itself, like Colleagues
  and Rewards.
- `features/notifications/presentation/notification_bell.dart` — new. Bell with
  the unread badge, in the dashboard header beside the theme toggle. Tapping it
  opens the inbox as tab 9; a tapped push opens it too, including from a cold
  start, which the shell collects through
  `PushService.consumeOpenInboxRequest()` once it mounts.
- Native config: `POST_NOTIFICATIONS` and the default FCM channel id in
  `AndroidManifest.xml`, core-library desugaring for
  `flutter_local_notifications`, and the Google Services Gradle plugin applied
  **only when `google-services.json` exists** — it hard-fails the build
  otherwise — mirroring how the release signing config falls back to debug with
  no keystore. On iOS: `remote-notification` background mode, a
  `Runner.entitlements` ready for the Push Notifications capability, and the
  deployment target raised 13.0 → 15.0, which `firebase_core` 4.x requires.
  **This drops iOS 13 and 14.**
- `docs/PUSH_SETUP.md` — new. The Firebase-side steps that cannot be done from
  the repo. Push stays dark until those are done; the inbox does not.
- Tests: `test/notifications_test.dart`, 21 cases across the repository (URL
  and body shapes for all eight endpoints), the controller (optimistic
  updates, badge arithmetic, error text), the bell, the inbox, and the
  permission sheet.

## 2026-08-20 — Dashboard: the grey wash around every card is gone

In light mode each Quick Access card had a soft grey band hugging its edges,
worst along the left and bottom, which made the cards read as smudged rather
than as clean white cards on a tinted page.

- `features/landing/presentation/landing_page.dart` — `_DashboardListTile`
  painted its background, border and `boxShadow` from an `Ink` *inside* a
  `Material`. A `Material` clips its ink layer to its own bounds
  (`_RenderInkFeatures.paint` does `canvas.clipRect(Offset.zero & size)`), and
  that layer is where `Ink` draws. So the drop shadow could not reach outside
  the card: the outer half of the blur was clipped away and the inner half
  stayed, painted under a fill that is 90% opaque and therefore shows it
  through. A shadow meant to fall *outside* the card was being drawn *inside*
  it.
- The decoration moved onto the enclosing `AnimatedContainer`, which is an
  ordinary `DecoratedBox` and is not clipped; `Material` + `InkWell` stay for
  the ripple, with the padding they used to get from `Ink`. Side benefit: the
  border colour now animates with the press state, which it could not do on a
  plain `Ink`.
- How it was pinned down: the shadow was temporarily recoloured opaque red and
  the dashboard rendered in a browser preview. The whole card went pink —
  proving the shadow was being painted under the fill — and the red stopped
  dead at the card's bounds instead of blurring past them, proving the clip.
- Worth knowing for next time: `flutter test`'s renderer does not draw
  `BoxShadow` blur at all. A 40%-black shadow with `blurRadius: 12` sampled
  clean background one pixel outside the box. Shadow and blur work has to be
  checked on a real engine; widget tests will happily show nothing wrong.
- No other `Ink` in the app carries a `boxShadow`, so this was the only
  instance.

## 2026-08-20 — Landing: the page you leave no longer bleeds through the dashboard

Swiping back to the dashboard showed the page being left over the top of it for
a moment before settling, as if it had reloaded behind the transition. Only the
dashboard did it noticeably.

- `features/landing/presentation/landing_page.dart` — the shell's
  `AnimatedSwitcher` cross-faded the outgoing page over 220ms, stacked
  underneath the incoming one. Tabs paint no background of their own — the
  gradient behind them belongs to the shell — so for those 220ms the old page
  was *visible through* the new one. Fixed with a constant
  `reverseDuration: Duration.zero`, which drops the outgoing page at once.
- Why the existing `_returningViaSwipe` guard did not already cover this:
  `AnimatedSwitcher` hands an entry its durations when the entry is created and
  never revisits them (`_addEntryForNewChild`; `didUpdateWidget` only
  propagates a changed `transitionBuilder`). The conditional `duration` was in
  force when the *incoming* page was built, so it only ever shortened the fade
  in — the outgoing page still left on the 220ms it was created with. Hence a
  constant rather than another conditional.
- Why the dashboard specifically: going home, the ghost is a dense page showing
  through a sparse one. Going the other way it is a sparse dashboard showing
  through a dense page, which is much harder to see.
- Regression test: `test/landing_swap_test.dart` walks the real shell through
  the gesture and fails on any frame where the outgoing page is painted back at
  rest while the dashboard is up. The frames it records draw the distinction
  that matters — both pages on screen *while the swipe plays out* is the
  gesture working, and is allowed.

## 2026-08-20 — Landing: header keeps its name across a remount

Found while chasing the bleed-through above, and a real defect on its own,
though not the one that was reported.

- `features/landing/presentation/landing_page.dart` — the header's
  `FutureBuilder` always opens a fresh subscription in the waiting state, even
  on a future that completed long ago, so every remount painted one frame of
  "Staff Member" and a placeholder avatar before the real name arrived. Going
  back home remounts the dashboard twice — once as the page revealed under the
  drag, once as the page the shell swaps in — so it blinked twice.
- The resolved profile is now kept in `_profile` and passed as `initialData`,
  so a remount paints the real name on its first frame.
- Regression test: `test/landing_swipe_back_test.dart`.
- Ruled out along the way: the swipe detector zeroing its controller right
  after `onSwipeBack`. In isolation the reset lands in the same build as the
  caller's `setState` and never paints — a frame-by-frame test showed no
  difference, so `swipe_back_detector.dart` was left alone. What made the
  outgoing page linger was the switcher holding it, above.

## 2026-08-19 — Rewards: award and deduct points in bulk

Ported the web's `features/rewards` ("Points Studio") page. Same job — find
students, select any number, apply one amount to all of them — with a layout
built for a phone rather than the web's two-column directory-beside-a-panel,
which collapses into one very long scroll at mobile width.

- `features/rewards/presentation/rewards_page.dart` — new. The directory owns
  the screen; the award controls live in a bottom sheet raised by a selection
  bar, so picking students and setting an amount are two separate full-width
  steps. Title and filters scroll away with the list instead of being pinned,
  which is what left room for four students at a time in the first draft.
- The sheet keeps the web's quick-amount presets (+1, +5, +10, −5) and adds a
  −/+ stepper, a date picker, a reason field, a live "Adding 5 pts × 2
  students" summary, and a CTA tinted green or red by the sign.
- `MyLessons/lesson_points_repository.dart` — `StudentEntry` now carries
  `groupId` and `classPair`, read from `group_id` / the attached `group`. A
  school-wide search has no single group to fall back on and a point row must
  be filed against one.
- Two new repository methods: `getAllStudents` pages through `/students`
  (`limit` caps at 100, so a local name filter would otherwise miss anyone past
  page one), and `getPointTotalsByStudent` reads
  `/student-points/statistics/by-student` for the balances shown on each row.
  Both take an optional `groupId`: one class, or the whole school.
- Rosters are cached per scope, so extra keystrokes filter in memory. Nothing is
  fetched until a class is chosen or a name is typed, matching the web.
- Wired into the home dashboard as its own tab; like Colleagues it owns its
  scrolling.

## 2026-08-14 — Profile: tabs reuse the shared `UnderlineTabs`

The Profile page had its own tab control — a horizontally scrolling row of pill
chips — so it looked like a different component from the My Class student modal,
which already used the shared bar.

- `features/Profile/profilepage.dart` — the Profile / Password / Help / System
  tabs now build `UnderlineTabs<ProfileTab>`; deleted the page-local
  `_TabSelector` and `_TabChip` (~95 lines).
- Two side effects of the swap: the tabs divide the width evenly instead of
  scrolling, and the active tint comes from `colorScheme.primary`, so the bar
  follows the accent chosen in Settings. The old chips had hardcoded blues.

## 2026-08-14 — Point report: column chooser, saved filters, timetable subjects

Brought the report the rest of the way to the web's behaviour.

- `features/point_report/presentation/column_picker.dart` (new) — the
  three-dots chooser, next to the date-mode selector. Search box, `selected/total`
  count, checkbox per column, Select all / Clear all. Toggles apply live.
- `features/point_report/domain/point_report_repository.dart` — `PointReportColumn`
  and `PointReportColumns`: the option list (`no`, `id`, `name`, `pr-week`,
  `attendance` covering Late **and** Absent, `subject:<name>`, `total`), plus
  `reconcile`, which folds newly-available subjects into an existing choice.
- **`Ism/Familya` is hidden by default**, matching the web — these tables get
  shared with parents.
- `features/point_report/data/point_report_preferences.dart` (new) — class, date
  mode and column choice persist across visits via `shared_preferences`. The
  **hidden** columns are stored rather than the shown ones, so a subject added to
  next week's timetable appears by default instead of being silently missing.
- Columns now come from the class timetable, so a subject taught this week gets
  an (empty) column even before anyone scores a point in it. Subjects that have
  points but no timetable slot are unioned in, so data is never hidden; lessons
  for other classes are filtered out by `groupId`.
- The share button moved up beside the page title.
- **Fix:** the timetable fetch was guarded with `.catchError(...)`, whose callback
  is bound to the future's *static* type — against a `Future<Never>` it threw a
  `TypeError` instead of recovering, failing the whole report. Replaced with
  try/catch.

## 2026-08-14 — Point report: rendered as a table, exportable as an image

Replaced the expanding-row list with the web's actual grid, and made it
shareable so teachers can send it to parents.

- `features/point_report/presentation/point_report_table.dart` (new) —
  `No. | ID | Ism/Familya | Pr-week | Late | Absent | …one per subject… | Total`,
  fixed column widths, sortable by name or total (ties fall back to the other
  column). `Good` instead of a bare `0` for a clean attendance record; a blank —
  not `0` — where a student has no points in a subject.
- `features/point_report/presentation/point_report_page.dart` — captures the
  table to PNG at 3× and hands it to the OS share sheet (`share_plus`, added).
  Filename mirrors the web's, e.g. `point-report-10-a-aug-10-2026-aug-16-2026.png`.
- The `RepaintBoundary` sits **inside** the horizontal scroll view, wrapping the
  full-width table, so the capture contains every column rather than only what is
  on screen — an ancestor's clip does not apply to a boundary's own layer.
- The exported copy uses a pinned light palette and drops the sort arrows: a
  teacher on True Black would otherwise send parents a black-on-black table, and
  an arrow in a static image implies it can be re-sorted.
- **Fix:** header and body rows used `CrossAxisAlignment.stretch` inside an
  unbounded column, throwing `BoxConstraints forces an infinite height`. Wrapped
  each row in `IntrinsicHeight`.
- **Fix:** every cell rendered without gridlines. The border lived on a parent
  `DecoratedBox` and the fill on a child `Container`, so the child painted over
  the line. Both now live in one `BoxDecoration`, and cells carry only `right` +
  `bottom` borders (the table container supplies top/left) so neighbours share a
  single line instead of drawing 2px doubles — `border-collapse` by hand.

## 2026-08-14 — Point report (new feature)

Port of the web's `features/point-report`, opened from a dashboard row.

- `features/point_report/domain/point_report_repository.dart` (new) —
  `StudentPoint`, `DateRange` and `PointReport.aggregate`, as plain Dart so the
  arithmetic is testable without pumping a widget. Matches the web on: Mon–Sun
  weeks, homework/performance read as substrings of the free-text `reason`,
  uncategorised points counting toward a subject total but no bucket, attendance
  penalties (`lateness`/`absence`/`excused`) sitting outside any subject, and the
  previous-week comparison.
- `features/point_report/data/http_point_report_repository.dart` (new) —
  `GET /student-points`, paginated. Unlike the web, which pulls every point a
  group has ever had and filters in the browser, this sends `start_date`/`end_date`
  covering the previous week through the period end — one span serving both
  windows.
- `features/auth/application/auth_controller.dart` — `loadPointsForReport`.
- **Fix:** `FutureBuilder` subscribes a frame after the future is created, so a
  fast failure had no listener when it rejected and Flutter reported it as an
  *unhandled async error*. The future now claims its own error immediately.

## 2026-08-14 — Colleagues (new feature)

Port of the web's Colleagues page, with a bottom-navbar button.

- `features/colleagues/{domain,data,presentation}/` (new) — built in the shape
  `STRUCTURE.md` targets, with its **own** repository rather than being added to
  the already-overloaded `LessonPointsRepository`.
- Active staff only, sorted by name, grouped under A–Z headings; search across
  name, username, phone and email. Rows show the name only and expand in place to
  reveal the number and a Call button — no detail screen. The `tel:` target
  strips formatting, which dialers choke on.
- `features/landing/presentation/landing_page.dart` — Colleagues added to the
  navbar and the dashboard.

## 2026-08-14 — Navigation: dashboard rows, and a shorter navbar

- Dashboard items are full-width list rows (tinted icon square, title, chevron)
  instead of a 1-up/2-up tile grid.
- The Profile and Sign Out cards are gone; the header avatar opens the profile,
  and signing out lives on the profile page behind its confirmation.
- Tapping the header avatar opens the photo full size in a zoomable lightbox.
- Timetable came off the navbar; it, My Class and the point report open from
  dashboard rows. Navbar is now Home, Lessons, Colleagues, Profile.
- Tab indices are named constants (`_colleaguesTab`, `_profileTab`, …) rather
  than bare integers. They have been renumbered twice now, and a wrong number
  silently points a button at the wrong page.

## 2026-08-14 — Theme: selectable accent colour and dark flavours

The app had no theme layer — `ThemeData` was built inline in `app.dart` and
features hardcoded their colours, so nothing could be recoloured centrally.

- `app/theme.dart` (new) — the palette ported hex-for-hex from the web's
  `shared/theme/ThemeContext.jsx`: the same 8 accents and 3 dark flavours
  (Slate / Dark gray / True black). `buildAppTheme()` seeds the `ColorScheme`
  from the accent and pins `primary` to the exact colour; an `AppColors` theme
  extension carries what `ColorScheme` has no slot for (`softBg`, `softText`,
  `border`, `ring`, `gradient`, `card`, `line`, `mutedText`).
- `app/theme_controller.dart` (new) — persists to `shared_preferences` under the
  **same keys** as the web (`system_accent`, `system_theme_mode`,
  `system_dark_variant`). Preferences survive sign-out; they are a device
  setting, and the login screen snapping back to purple reads as a bug.
- `features/Profile/profilepage.dart` — the System tab gained the accent swatch
  row with a live preview strip, and dark-flavour cards drawn as miniatures of
  the app in that shade. Picking a flavour does **not** turn dark mode on, as on
  the web.
- **All 18 feature files migrated** off hardcoded neutrals and brand blues onto
  `appColorsOf(context)` — 122 call sites. Remaining literals are semantic
  (status green/amber/rose, destructive red, the dashboard's category tints, the
  nav bar's glass gradient and shadows).
- **Fix:** the first pass read the extension with `Theme.of(context).extension<AppColors>()!`,
  which throws under a bare `MaterialApp` or a `Theme` override in a dialog.
  `appColorsOf` falls back to the default accent at the ambient brightness.

## 2026-08-14 — Fixes: swipe-back, avatar persistence, sign-out confirmation

- `app/swipe_back_detector.dart`, `features/MyClass/my_class.dart` — a left-edge
  swipe went to the dashboard from anywhere instead of back one page. My Class's
  detector sat inside `Padding(fromLTRB(20, …))`, so a drag starting at the real
  screen edge never reached it and the landing shell's detector took every one.
  The recognizer now lives in an edge strip pinned to `left: 0`, and the page
  padding moved inside the detector, so nested detectors resolve innermost-first.
  Also dropped a `globalPosition` check that would have broken the swipe entirely
  on tablets, where the centred page starts well past `edgeWidth`.
- `features/auth/domain/auth_repository.dart` — an uploaded profile photo showed
  once and then vanished. `AppUserProfile.fromJson` looked for `avatar`/`photo`/
  `image` but never **`picture_url`**, which is what the API returns
  (`docs/staff/users.md`), so the next `/users/me` load blanked it. The upload
  itself was always working.
- `features/landing/presentation/landing_page.dart` — the Profile page's Sign out
  button was wired straight to `controller.signOut`; it now goes through the same
  confirmation dialog the dashboard card had.

## 2026-08-14 — Docs: `STRUCTURE.md` rewritten for Flutter

`STRUCTURE.md` was the React app's, opening "This is a React + Vite role-based
app" and proposing renames for `Hooks/` and `UseContext.jsx`. Replaced with the
Dart structure, its real problems (mixed folder casing, `TimeTable.dart` as the
lone PascalCase file, layering applied only to `auth/`, and
`LessonPointsRepository` as a 682-line god repository owning students, groups,
academic years, guardians, documents, contacts and person pictures alongside
points) and a migration order.

---

## 2026-08-13 — My Class: student profile modal, avatars, shared tabs

Committed as `2ace396`. 92 files.

- `features/MyClass/` — `student_info_view.dart`, `guardians_tab.dart`,
  `documents_tab.dart` and `document_viewer.dart` (new): the student modal with
  Profile / Guardians / Documents tabs. `student_people_sync.dart` (new) keeps
  guardians and contacts in step. Replaced `contact_form.dart` and
  `student_detail_view.dart`.
- `features/Profile/avatar_cropper.dart`, `shared/editable_avatar.dart` (new) —
  profile picture upload with cropping.
- `shared/underline_tabs.dart` (new) — the tab bar the student modal uses.
- `test/` — `my_class_test.dart`, `avatar_cropper_test.dart`,
  `profile_picture_test.dart`, `student_people_sync_test.dart`,
  `underline_tabs_test.dart`.

## 2026-08-10 — Repository import

Committed as `a02887a`. 214 files, ~17k lines: the app as it then stood (auth,
landing, My Class, My Lessons, Timetable, Profile, bottom bar) plus the Windows
runner. The code predates this commit; it was not under version control before.
