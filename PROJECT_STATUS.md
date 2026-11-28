# NutriPlan project status

Updated 2026-11-28 after reviewing and building the current workspace. This report records what is present and what is still needed; it does not reconstruct unknown FlutterFlow behavior.

## Startup path

`lib/main.dart` is the only app entry point present. It runs a standalone Flutter shell separate from the recovered FlutterFlow pages. The shell stores its profile/workspace and daily meal plans locally with SharedPreferences. It initializes Firebase only when client configuration is supplied through build-time defines.

Flutter 3.50.1 and Dart 3.14.0 are available at `/Users/macbook/flutter/bin`. Standard `android/`, `ios/` and `web/` platform folders were generated and dependencies resolved. `flutter build web` completed successfully for the demo shell. Native builds are blocked by the local setup: `xcodebuild` resolves only to Command Line Tools and Java reports no runtime; no Android SDK path is configured. The asset folders declared in `pubspec.yaml` exist but contain no files.

The generated native targets still use Flutter template identifiers (`com.example.nutri_plan` and `com.example.nutriPlan`). Choose the production Android application ID and iOS bundle ID before store release; they were not guessed or changed.

## FlutterFlow recovery inventory

The 8 page snippets, 14 component snippets and `lib/flutter_flow/custom_functions.dart` are preserved. A scan of their absolute local Dart imports found 31 unique targets that are not present:

- 8 FlutterFlow utility files, including theme, widgets, navigation helpers and charts.
- 18 component files referenced by the supplied snippets but not included in this workspace.
- 5 routing/backend/auth/schema targets, including `/index.dart`, `/backend/backend.dart`, schema types and auth utilities.

These missing imports explain why the recovered snippets cannot be assembled as the FlutterFlow app. The imported FlutterFlow source and generated models must come from the original export. Empty placeholder files would hide the missing implementation and are intentionally not created.

## Active shell features

- **CONFIRMED:** `lib/main.dart` provides onboarding/profile inputs, daily meal planning, food search and nutrition detail, fridge inventory, training entries, progress views, and profile settings.
- **IMPLEMENTED:** Fridge entries now store a product name, free-form quantity and expiration date. The fridge supports add, edit and delete, sorts dated products by nearest expiration, marks expired/near-due items, and saves through the existing local workspace preferences. Older name-only entries are retained and shown with quantity/date missing until edited.
- **IMPLEMENTED:** Build From My Fridge now offers meal ideas from pairs of existing inventory entries and shows the exact products used. Choosing an idea requires confirmation; the user then enters nutrition manually before saving the meal. No extra ingredients or nutrition values are generated, and inventory quantities are not decremented because recipe amounts are unknown.
- **IMPLEMENTED:** Progress derives daily calories only from dates with saved meals in the local plan data. It shows an empty/insufficient-records message without filling missing days, and weight entries now store kilograms with a selected date in local workspace preferences. Older weight-only strings are retained with no assumed date.
- **IMPLEMENTED (not connected to a live project):** Meal plans, profile, fridge, and weight remain saved locally and now have a Firebase Auth/Firestore sync path keyed to the signed-in UID. Account creation can link an anonymous session, so locally collected data keeps its account identity. First-time local/cloud conflicts require an explicit choice; local data is archived before restoring cloud data, and remote data is versioned before local data replaces it. Later sync compares per-record timestamps. Cloud failures leave the local copy available.
- **IMPLEMENTED:** `firestore.rules` now limits private workspace, daily plans, and immutable backups to their owner UID. Rules are source code only and have not been deployed.
- **CONFIRMED:** Local save functions check the boolean result from `SharedPreferences`; failed workspace writes show an error, and failed meal-plan writes trigger the existing rollback path.
- **CONFIRMED:** On the Plan screen, **Add food to today** and the empty-plan CTA offer food search (name/barcode) or manual entry. The summary labels logged calories/macros and shows a daily calorie goal/remaining amount when profile estimates are available.
- **CONFIRMED:** Progress weight entry rejects blank, non-numeric, non-finite, and non-positive values; the dialog reports invalid input, releases its controller, and removes the optimistic entry if local saving fails.
- **CONFIRMED:** `lib/services/food_data_service.dart` supports barcode lookup through Open Food Facts and common-food search through the `searchCommonFoods` callable. The shell offers manual entry when lookup cannot run.
- **CONFIRMED:** `functions/src/index.ts` implements the callable as an authenticated proxy to USDA FoodData Central, filtering to Foundation and SR Legacy records and returning available calories/macros per 100 g. It rejects malformed JSON and skips malformed food records. `USDA_API_KEY` is configured as a Firebase secret reference; no actual secret value is in this workspace.
- **UNKNOWN / setup required:** The existing Firebase project cannot be identified or inspected from this workspace: no `.firebaserc`, platform Firebase config, or `FIREBASE_*` build defines are present. Email/Password Authentication, a Firestore database, and deployment of the updated rules must be configured in that project before sync can run. Nothing was deployed and app identifiers were not changed.

## Backend and nutrition data

- **CONFIRMED:** Firestore rules include owner-only paths for `/users/{uid}/private/workspace`, `/mealPlans/{date}`, and immutable `/backups/{version}` records. A separate legacy `/users/{document}` owner rule remains.
- **UNKNOWN:** Firebase project options, authentication setup, complete document schema, all other collections, API/backend actions and the source or verification of food nutrition data.
- **CONFIRMED:** The handoff transcribes selected custom-function behavior. Keep those formulas intact until the source is checked and any revisions are explicitly discussed.

## Next concrete recovery input

`flutter build web` completed successfully on 2026-11-28, and `npm run build` completed successfully in `functions/`. Native builds remain blocked by the local Xcode/JDK/Android SDK setup described above.

## Food search and add flow check (2026-11-28)

- **CONFIRMED:** In Safari on the live debug preview (`127.0.0.1:7357`), barcode `3017620422003` returned Nutella from Open Food Facts. The result and detail screen displayed the source and nutrition values per 100 g.
- **CONFIRMED:** A 30 g portion previewed as 161.7 kcal, 1.9 g protein, 17.3 g carbohydrates and 9.3 g fat; adding it placed those values in today's plan. The entry remained after page reload, then was removed after the verification.
- **CONFIRMED:** Searching `apple` by name displayed “USDA search needs Firebase app configuration. Manual entry is available.” The direct manual-entry button remained visible and opened the food form.
- **UNKNOWN / external setup required:** Name search uses the USDA callable but cannot succeed until real Firebase client configuration, Anonymous Authentication and the deployed callable/secret are available. No credentials or project IDs were found in this workspace.
- **CONFIRMED:** The app was left on the Food screen with the name-search fallback visible. The latest source is served by the restarted local Flutter web preview.

Obtain the complete FlutterFlow export, including generated `backend/`, `auth/`, `flutter_flow/`, `index.dart`, referenced components, and the real Firebase configuration. Then compare it with the preserved snippets before wiring those pages into app startup. To enable the current USDA search path, configure the actual Firebase client values, enable Anonymous Authentication, set `USDA_API_KEY` in Secret Manager, and deploy the callable; see `functions/README.md`. These external project settings are not present in the workspace and have not been assumed.

## Main-screen review and training journal update (2026-11-28)

- **IMPLEMENTED:** The Training Journal now records exercise name, sets, reps, optional load in kg, and date. Entries sort newest-first, can be deleted, and persist with the local workspace. Failed local persistence rolls back the in-memory add/delete.
- **BACKWARD COMPATIBILITY:** Older training strings are still loaded and displayed as legacy entries without invented exercise details; those entries can be deleted from the screen.
- **VISUALLY CHECKED:** The latest local Web build rendered in Edge. I reviewed the Plan, Fridge, Training Journal, Progress, and Profile & Goals screens. Empty states and the training form rendered. Submitting the training form with an empty exercise name showed the expected validation message. I opened the fridge form but cancelled without entering fabricated inventory. I did not enter profile or weight data.
- **WIDGET-TESTED:** `test/training_journal_test.dart` creates a temporary training entry, checks the saved SharedPreferences JSON, recreates the app and verifies the entry reloads, then deletes it and verifies the saved list is empty. The test passed. The test uses mock local preferences and does not change the user's browser/device data.
- **CLEANUP:** The old disposable apple-juice entry from an earlier manual UI check was deleted through the app; the Plan returned to zero meals/calories.
- **BUILD CHECK:** `flutter build web` and `npm run build` in `functions/` succeeded after the training change. `flutter analyze` found no errors; it reports one remaining info-level deprecation from the Flutter Material import. No deployment was performed.
- **NOT YET VERIFIED END-TO-END:** Firebase sync, cloud rules deployment, and the live USDA callable remain unconfigured/unverified. The live browser could not be clicked through automation in this pass; the training save/reload/delete behavior was verified with a Flutter widget test.

## Plan presentation and date behavior (2026-11-28)

- **IMPLEMENTED:** Main theme uses the user-specified colors exactly: pistachio green `#9E9548` for the background, nut white `#D5B58B` for surfaces and cards, and pistachio purple `#67363B` for the nutrition summary, primary buttons, outlines, and selected navigation. Text colors preserve contrast.
- **IMPLEMENTED:** Plan nutrition heading, calorie caption, and add-food action now follow the selected date instead of continuing to say “today” for past dates.
- **WIDGET-TESTED:** Date navigation switches the Plan labels to the selected day and back; the new test and the existing training persistence test both pass.
- **VISUALLY CHECKED:** Web preview confirmed the exact green, nut-white and purple palette, plus both Today/past-date labels at a mobile viewport.
- **BUILD CHECK:** `flutter build web` succeeds. `flutter analyze` reports no errors and one info-level Material API deprecation.

## Progress history range (2026-11-28)

- **IMPLEMENTED:** Calories by day can be filtered to the last 7 days, last 30 days, or all saved history. Days with no meal records are still omitted; weight history remains unchanged by the calorie filter.
- **WIDGET-TESTED:** Seeded local-only records verify the 7-day view hides a 14-day-old record and the 30-day/all-time views include it.
- **LAYOUT FIX:** The new narrow-screen Progress test exposed a weight-history header overflow; the title now contracts safely beside the Log weight button.
- **VISUALLY CHECKED:** All three range choices and empty states render at a mobile viewport.
- **BUILD CHECK:** All three widget tests pass, Web build succeeds, and analyze reports no errors with one existing info-level Material API deprecation.

## Bropella font (pending asset)

- The workspace contains no Bropella font file. The user will provide a licensed `.ttf` or `.otf` asset before it is bundled. Bropella is a commercial display font; use an App license for embedding it in the distributed app.

## Food search field surfaces (2026-11-28)

- **IMPLEMENTED:** Food name and barcode search fields now have an explicit nut-white `#D5B58B` fill and a purple focus border, matching the chosen palette.
- **WIDGET-TESTED:** A new test checks both Food Database inputs use the nut-white fill. All four widget tests pass.
- **VISUALLY CHECKED:** The live Web preview shows both search fields cream-colored against the pistachio-green screen.
- **BUILD CHECK:** Web build succeeds; analyze reports no errors and one info-level Material API deprecation.

## Food data service checks and fallback message (2026-11-28)

- **FIXED:** Unexpected name-search errors now identify Open Food Facts as the unavailable service and retain the manual-entry option. The request already had a 15-second timeout; no timeout change was needed.
- **TESTED:** Added mocked HTTP tests for barcode nutrition mapping, name-search result filtering and product nutrition retrieval, missing nutrition values staying unknown, and invalid barcodes being rejected without a request.
- **CHECKS:** All five widget/service test files pass. `flutter build web` succeeds. `flutter analyze` reports no errors, but exits with one info-level notice because this Flutter SDK deprecates `package:flutter/material.dart` in favor of the not-yet-added `material_ui` package.

## Continuous QA (2026-11-29)

- **ADDED:** `.github/workflows/qa.yml` runs on every push and pull request, nightly, and on manual dispatch. It checks formatting, analyzes Flutter/Dart code, runs all Flutter tests, builds Web release, and compiles Firebase Functions.
- **ADDED:** Dependabot checks Flutter, Functions npm, and GitHub Actions dependencies weekly; generated pull requests run the same CI checks.
- **ADDED:** `.githooks/pre-commit` plus `scripts/install-git-hooks.sh` can run format, analysis, Flutter tests, and Functions compilation before a local commit. The hook path could not be enabled in this sandbox because Git config writes are restricted; run `bash scripts/install-git-hooks.sh` from the project root in a local terminal if desired.
- **VERIFIED:** Local formatting, Flutter analysis (one non-fatal info notice), all five tests, Web release build, and Functions TypeScript compilation succeeded.
- **PUBLISHING:** The current local Git checkout has no configured GitHub remote, so the workflow and hook are committed locally but not yet confirmed on GitHub. No GitHub Actions run has been observed yet.
- **LIMIT:** CI detects and reports failures; it does not automatically rewrite code. AI-generated repair PRs need an AI API credential and write permissions that are not configured.
