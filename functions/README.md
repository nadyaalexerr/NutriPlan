# NutriPlan food search function

`searchCommonFoods` proxies common-food searches to USDA FoodData Central. It
requires an authenticated Firebase user and reads `USDA_API_KEY` from Firebase
Secret Manager. The key is never sent to the Flutter app.

Before a deploy (not done as part of this change):

1. Create/select the Firebase project and enable Anonymous Authentication (the
   app signs a user in anonymously before making a callable request). Enable
   Cloud Functions and billing as required by Firebase/Google Cloud.
2. Install dependencies with `cd functions && npm install` and build with
   `npm run build`.
3. Set the server-side secret with `firebase functions:secrets:set USDA_API_KEY`.
4. Build Flutter with the Firebase client configuration values supplied as
   `--dart-define` values: `FIREBASE_API_KEY`, `FIREBASE_APP_ID`,
   `FIREBASE_MESSAGING_SENDER_ID`, `FIREBASE_PROJECT_ID`, and optionally
   `FIREBASE_AUTH_DOMAIN` / `FIREBASE_STORAGE_BUCKET`. These are client
   configuration values; the USDA key remains only in Secret Manager.
5. Deploy only after the project and secret are configured.

The function filters to Foundation and SR Legacy records and returns only
nutrient values actually supplied by USDA. Missing nutrient values are `null`.
