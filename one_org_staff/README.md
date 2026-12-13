# one_org_staff

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Automatic release (Google Play)

Every push to `main` runs `.github/workflows/android-release.yml` (at the top of
the repository): it tests the app, builds it and uploads it to **closed
testing** (track `alpha`). Check it on a phone, then press **Promote release** in
Play Console to send it to all staff. Changes only to docs or `ios/` do not
start it.

The build number is set for you (100 + the run number), so do not upload a build
by hand with a number of 100 or more. Still raise the version name in
`pubspec.yaml` when it should read differently.

### One-time setup

Do this before the workflow reaches `main`; without the secrets it stops with an
error and uploads nothing.

1. **Play Console → Users and permissions:** give the service account that
   releases the parents app access to this app too, with the permission to
   release to testing tracks. Leave production release off.
2. **Play Console → Closed testing:** check the track. The standard one is
   `alpha` to Google; if you created your own, put its name in `track:` in the
   workflow.
3. **GitHub secrets:** from this folder, with a JSON key for that service
   account:

   ```bash
   tool/set_release_secrets.sh path/to/the-key.json
   ```

   Then delete the JSON key, or keep it in the password manager. **Never commit
   it: this repository is public.**
