import { initializeApp } from "firebase-admin/app";
import { defineSecret } from "firebase-functions/params";
import { HttpsError, onCall } from "firebase-functions/v2/https";

initializeApp();

const usdaApiKey = defineSecret("USDA_API_KEY");
const USDA_SEARCH_URL = "https://api.nal.usda.gov/fdc/v1/foods/search";
const ALLOWED_DATA_TYPES = ["Foundation", "SR Legacy"];

type UsdaNutrient = {
  nutrientNumber?: string;
  value?: number;
};

type UsdaFood = {
  fdcId?: number;
  description?: string;
  brandName?: string;
  dataType?: string;
  foodNutrients?: UsdaNutrient[];
};

function nutrientValue(food: UsdaFood, number: string): number | null {
  const value = (Array.isArray(food.foodNutrients) ? food.foodNutrients : [])
    .find((item) => item != null && item.nutrientNumber === number)?.value;
  return typeof value === "number" && Number.isFinite(value) && value >= 0 ? value : null;
}

export const searchCommonFoods = onCall(
  { region: "us-central1", secrets: [usdaApiKey], timeoutSeconds: 20 },
  async (request) => {
    if (!request.auth) {
      throw new HttpsError("unauthenticated", "Sign in is required for food search.");
    }

    const query = typeof request.data?.query === "string" ? request.data.query.trim() : "";
    if (query.length < 2 || query.length > 100) {
      throw new HttpsError("invalid-argument", "Query must be between 2 and 100 characters.");
    }

    const url = new URL(USDA_SEARCH_URL);
    url.searchParams.set("api_key", usdaApiKey.value());
    url.searchParams.set("query", query);
    url.searchParams.set("pageSize", "10");
    for (const dataType of ALLOWED_DATA_TYPES) {
      url.searchParams.append("dataType", dataType);
    }

    let response: Response;
    try {
      response = await fetch(url, { headers: { Accept: "application/json" } });
    } catch {
      throw new HttpsError("unavailable", "USDA FoodData Central could not be reached.");
    }
    if (!response.ok) {
      const code = response.status === 429 || response.status >= 500 ? "unavailable" : "internal";
      throw new HttpsError(code, `USDA FoodData Central returned HTTP ${response.status}.`);
    }

    let payload: { foods?: unknown };
    try {
      payload = (await response.json()) as { foods?: unknown };
    } catch {
      throw new HttpsError("unavailable", "USDA FoodData Central returned an invalid response.");
    }

    const rawFoods = Array.isArray(payload?.foods) ? payload.foods : [];
    const foods = rawFoods.flatMap((rawFood) => {
      if (rawFood == null || typeof rawFood !== "object" || Array.isArray(rawFood)) {
        return [];
      }
      const food = rawFood as UsdaFood;
      const name = typeof food.description === "string" ? food.description.trim() : "";
      if (typeof food.fdcId !== "number" || !Number.isFinite(food.fdcId) || !name) {
        return [];
      }
      return [{
        id: String(food.fdcId),
        name,
        brand: typeof food.brandName === "string" ? food.brandName : null,
        source: `USDA FoodData Central${typeof food.dataType === "string" ? ` · ${food.dataType}` : ""}`,
        // USDA reports these values per 100 g for the selected common-food data types.
        calories: nutrientValue(food, "208"),
        protein: nutrientValue(food, "203"),
        carbohydrates: nutrientValue(food, "205"),
        fat: nutrientValue(food, "204"),
      }];
    });
    return { foods };
  },
);
