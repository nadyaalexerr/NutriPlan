# NutriPlan

**Your personalized nutrition and fitness companion.**

NutriPlan brings everyday meal planning, food nutrition lookup, workout logging, and personal progress into one app. The long-term aim is to make nutrition and fitness more personal, practical, and understandable.

This repository contains the working Flutter shell and the recovered FlutterFlow source snippets. The shell is usable for local demos; the recovered FlutterFlow screens still need their missing generated export files before they can run as the original app.

This workspace contains recovered FlutterFlow source snippets and a standalone Flutter shell in `lib/main.dart`. Standard Android, iOS and Web platform scaffolds have been generated with Flutter 3.50.1.

## Project status

- **CONFIRMED:** Eight page source snippets, the supplied component snippets, custom functions, Firestore rules and indexes are present. The original page, component and function names are retained.
- **PARTIAL:** The page/component snippets import generated FlutterFlow models, shared widgets, routing, backend/schema and authentication files that are not present. They are preserved as source material and are not wired into the demo shell.
- **CONFIRMED:** The standalone shell includes profile setup, meal planning, food lookup/detail, fridge inventory, training, progress and profile settings. Data persists on the device through SharedPreferences. A Firebase account sync path exists in source, but it is not connected to a configured or deployed Firebase project.
- **IMPLEMENTED:** The Training Journal records exercise name, sets, reps, optional load and date locally. Older placeholder entries remain visible as legacy entries.
- **CONFIRMED:** Food lookup uses Open Food Facts for barcode search and a Firebase callable for common-food USDA search. USDA lookup requires Firebase setup and a server-side `USDA_API_KEY`; manual food entry remains available.
- **UNKNOWN:** Firebase project configuration/deployment, complete Firestore schema, other backend actions/APIs, verified nutrition coverage beyond the named data sources, and the intended behavior of actions not visible in the recovered FlutterFlow source.

## Backup

Backups made before edits are at `/private/tmp/NutriPlan-backup-2026-11-25` and `/private/tmp/NutriPlan-backup-before-platform-scaffold-2026-11-25`.

## Starting the shell

Flutter 3.50.1 and Dart 3.14.0 are available at `/Users/macbook/flutter/bin`. Android, iOS and Web scaffold files are present, and dependencies were resolved. A Web release build completed successfully:

```sh
flutter run -d chrome
```

The local Training Journal save/reload/delete flow has a widget test:

```sh
flutter test test/training_journal_test.dart
```

## Automated QA

GitHub Actions is configured in `.github/workflows/qa.yml` to run on every push and pull request, nightly, or manually. It checks Dart formatting, runs Flutter analysis and all Flutter tests, builds the Web app, and compiles the Firebase Functions TypeScript. Weekly Dependabot updates are enabled for Flutter packages, Functions packages, and GitHub Actions; their pull requests go through the same QA checks.

For checks before local commits, enable the Git hook once from the project root:

```sh
bash scripts/install-git-hooks.sh
```

The pre-commit hook checks formatting, Flutter analysis, all Flutter tests, and Functions compilation. It does not run the longer Web release build; GitHub Actions runs that after push.

The workflow reports failures but does not silently rewrite or merge code. After a failure, review the failing job and use its log to fix the issue before merging. Fully automatic AI repairs would need a separately configured model credential and guarded pull-request flow; those are not enabled.

Native builds are currently blocked by the machine setup: `xcodebuild` only finds Command Line Tools, not full Xcode, and no Java runtime or Android SDK is configured. Install full Xcode and select it with `xcode-select`, then install an Android SDK and JDK (for example through Android Studio) before building those targets. Keep the existing `lib/` source intact when regenerating platform metadata.

## FlutterFlow source recovery

The recovered FlutterFlow pages and components cannot currently be compiled as a connected application because their generated dependencies are missing. The original snippets remain unchanged under `lib/pages/`, `lib/components/` and `lib/flutter_flow/custom_functions.dart`. Obtain the complete FlutterFlow export to restore those dependencies and actions. Firebase is not initialized; do not add guessed project credentials or collection schemas. The supplied Firestore rules only establish the shown `/users/{document}` access pattern.

See [PROJECT_STATUS.md](PROJECT_STATUS.md) for current implementation status and [NutriPlan_CODEX_HANDOFF_v0.3.md](NutriPlan_CODEX_HANDOFF_v0.3.md) for recovered source observations and unknowns. See `functions/README.md` for the Firebase setup required by USDA search.
