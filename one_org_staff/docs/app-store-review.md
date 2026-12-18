# App Store submission pack: Dombit School (iOS)

App Store Connect app: **Dombit School**, bundle `com.oneorg.staff`, team `26HFU5FKH2`,
Apple ID 6849071205, SKU `oneorg-staff`.

Our earlier app (Dombit Student App) was held under **Guideline 2.1 – Information
Needed**. Apple asked for a screen recording, test devices, a description, login
details, external services and regional notes. Everything below answers that up
front, so review can finish in one pass.

## Before you press "Add for Review"

- [ ] **Demo account**: a staff login on production that works for weeks.
  - It needs a teacher role with lessons today/this week, a homeroom class,
    and some students and behavior history.
  - Don't tie it to a real person's data, and don't change its password during review.
  - Type the username and password into **App Review Information → Sign-In
    Information** yourself.
- [ ] **Screen recording** on a real iPhone, latest iOS. Start it from the home screen
  launching the app, then: log in → today's lessons → open a lesson → attendance
  and grades → homework with a photo (shows the camera/photos prompt) → behavior
  → My Class → notifications → profile → log out. Attach it in **App Review
  Information → Attachment**.
- [ ] **Privacy Policy URL**: a real public page (Apple checks it loads). `oneorg.uz/privacy`
  currently just shows the homepage. A draft is at the bottom of this file.
- [ ] **Support URL**: a page with a contact email or phone.
- [ ] **Screenshots**: iPhone 6.9" (1320×2868 or 1290×2796), 3–10 of them, showing
  the app *in use* (not the login screen). This build is iPhone-only, so no iPad
  screenshots are needed.
- [ ] **Build**: pick build **1.0.14 (20)**, not (19). Build 20 hides passkey setup on iOS,
  declares no special encryption, is iPhone-only and has clearer camera/photo prompts.
- [ ] Test build 20 through TestFlight on a real iPhone before submitting.

## App Review Information → Notes (paste this)

```
Dombit School is the staff app of Dombit International School (Tashkent, Uzbekistan).
It is used only by the school's teachers and staff; there is no public sign-up.
Staff accounts are created by the school administration, so the app has no
account registration or in-app account deletion: when someone leaves the school,
the administration deactivates their account and their data is removed on request
(contact in the privacy policy).

1. Screen recording: attached (recorded on <iPhone model>, iOS <version>).

2. Tested on: <e.g. iPhone 15 (iOS 26.2), iPhone 12 (iOS 18.6)>, plus the iOS
   Simulator (iPhone 17 Pro, iOS 26.3).

3. What it does / audience: teachers take attendance, enter grades, set homework
   (text or photos), record behavior, see their timetable and tasks, and message
   parents of their students. The audience is the school's employees. It replaces
   paper registers and the staff website on phones.

4. How to use: sign in with the demo account above. The home screen shows today's
   lessons; tap a lesson to take attendance and grades, then set homework.
   "My Class" shows the homeroom class. Behavior, notifications and profile are in
   the bottom menu.

5. External services: our own backend API (api.oneorg.uz) for all data and sign-in;
   Firebase Cloud Messaging (Google) for notifications; Cloudflare R2 for photo
   storage. No ads, no analytics, no tracking, no payments, no AI services.

6. Regions: the app works the same in every region. Content is in English, Uzbek
   and Russian.

7. Regulation: none. It is an internal school tool; no third-party protected content.

No in-app purchases. No user-generated content is shared publicly: messages go
only between a teacher and the parents of that teacher's students.
```

Fill in the `<…>` parts from the device you record on.

## App Information

- **Name**: Dombit School · **Subtitle**: Staff app for teachers
- **Category**: Education (secondary: Productivity)
- **Content rights**: no third-party content
- **Age rating**: answer *None* to everything. Parent messaging is not open chat
  with strangers, so "Unrestricted web access" and "User-generated content" are
  *No*. This gives 4+.
- **Pricing**: Free. **Availability**: all countries is fine (it's useless without
  a staff login). Or limit it to Uzbekistan.

### Description

```
Dombit School is the staff app for teachers and staff of Dombit International School.

• Today's lessons and the week ahead, with tasks from your department
• Attendance, grades and lesson topics in a few taps, even offline
• Homework as text or photos, sent to students and parents
• Behavior reports and history
• My Class: attendance, gate entries and insights for homeroom teachers
• Messages with the parents of your students
• Notifications for announcements and reminders

Sign in with the staff account the school gave you. Available in English, Uzbek and Russian.
```

**Keywords**: `school,teacher,attendance,grades,homework,gradebook,lessons,timetable,class,staff`

**Promotional text** (optional): `Attendance, grades and homework for Dombit teachers.`

## App Privacy (the "nutrition label")

Tracking: **No**. Collected, all *linked to the user*, *not used for tracking*,
for **App Functionality** only:

| Data type | What it is |
|---|---|
| Contact Info → Name, Email, Phone | staff profile |
| User Content → Photos | profile photo, homework photos, chat photos |
| User Content → Other user content | grades, attendance, behavior notes, messages |
| Identifiers → User ID | staff account ID |
| Identifiers → Device ID | push token (Firebase Cloud Messaging) |

Not collected: location, health, financial, browsing, search, contacts, diagnostics.

## Known gaps (not blockers)

- **iOS push notifications** don't work yet. They need an APNs key uploaded to Firebase
  and the Push Notifications capability turned on. Don't claim push in the review notes
  until that's done.
- **iOS passkeys** are hidden. Turning them on needs the Associated Domains capability
  and `26HFU5FKH2.com.oneorg.staff` in `oneorg.uz/.well-known/apple-app-site-association`.
- The login screen says "Sign in to OneOrg" while the store name is Dombit School.
  That's fine, but matching names reads better to a reviewer.
- Launch image is Flutter's default (plain); fine for review.

## Draft privacy policy (publish at a public URL)

```
Dombit School – Privacy Policy
Last updated: 18 December 2026

Dombit School ("the app") is provided by Dombit International School, Tashkent,
Uzbekistan, for its teachers and staff. Only people with a staff account issued by
the school can use it.

What we collect: your name, username, email and phone number; your profile photo;
the school records you enter (attendance, grades, homework including photos,
behavior notes, lesson topics, tasks) and messages you send to parents; and a
notification token for your device.

How we use it: only to run the app and the school's records. We do not sell data,
show ads, or track you across other apps or websites.

Who processes it: our own servers; Google Firebase Cloud Messaging to deliver
notifications; Cloudflare to store photos.

Camera and photos: used only when you choose to take or pick a photo.

Retention and deletion: records are kept as long as the school needs them. When you
leave the school, your account is deactivated. To ask for your personal data to be
deleted or exported, contact <email>.

Contact: <email>, <phone>.
```
