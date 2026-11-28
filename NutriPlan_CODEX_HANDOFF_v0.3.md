# NutriPlan --- Master Specification / Codex Handoff v0.3

## Сверка на наличните screenshots и новоизвлечен код

Този файл е работна версия за продължаване на съществуващия FlutterFlow
проект. Той не е пълен export на приложението. Данните по-долу са
разделени на потвърдени от видими screenshots и непотвърдени/частични.

## 1. Ново потвърден код от screenshots

### 1.1 `calculateAge`

Видимата сигнатура и код:

``` dart
int calculateAge(DateTime birthDate) {
  // MODIFY CODE ONLY BELOW THIS LINE

  final now = DateTime.now();

  int age = now.year - birthDate.year;

  if (now.month < birthDate.month ||
      (now.month == birthDate.month && now.day < birthDate.day)) {
    age--;
  }

  return age;

  // MODIFY CODE ONLY ABOVE THIS LINE
}
```

Функцията изчислява разликата между календарните години и намалява
резултата с 1, ако рожденият ден за текущата година още не е настъпил.

### 1.2 `calculateBiotinTarget`

Видимата сигнатура и код:

``` dart
double calculateBiotinTarget(
  int age,
  bool isMale,
) {
  // MODIFY CODE ONLY BELOW THIS LINE

  return 30.0;

  // MODIFY CODE ONLY ABOVE THIS LINE
}
```

Параметрите `age` и `isMale` не се използват в показаното тяло. Връща се
константа `30.0`.

### 1.3 `calculateProteinTarget`

``` dart
double calculateProteinTarget(
  double weightKg,
  double proteinFactor,
) {
  // MODIFY CODE ONLY BELOW THIS LINE

  return weightKg * proteinFactor;

  // MODIFY CODE ONLY ABOVE THIS LINE
}
```

### 1.4 `calculateCalorieTarget`

``` dart
double calculateCalorieTarget(
  double maintenanceKcal,
  double goalAdjustment,
) {
  // MODIFY CODE ONLY BELOW THIS LINE

  return maintenanceKcal + goalAdjustment;

  // MODIFY CODE ONLY ABOVE THIS LINE
}
```

### 1.5 `calculateCholineTarget`

``` dart
double calculateCholineTarget(
  int age,
  bool isMale,
) {
  // MODIFY CODE ONLY BELOW THIS LINE

  return isMale ? 550.0 : 425.0;

  // MODIFY CODE ONLY ABOVE THIS LINE
}
```

`age` не се използва в показаното тяло.

### 1.6 `calculateFolateTarget`

``` dart
double calculateFolateTarget(
  int age,
  bool isMale,
) {
  // MODIFY CODE ONLY BELOW THIS LINE

  return 400.0;

  // MODIFY CODE ONLY ABOVE THIS LINE
}
```

`age` и `isMale` не се използват в показаното тяло.

### 1.7 `calculateGoalAdjustment`

Сигнатура:
`double calculateGoalAdjustment(double maintenanceKcal, String goalType)`

Видимото тяло:

``` dart
if (goalType == 'fatLoss') {
  return -0.15 * maintenanceKcal;
} else if (goalType == 'muscleGain') {
  return 0.10 * maintenanceKcal;
} else {
  return 0.0;
}
```

### 1.8 `calculateBMR`

Видимата реализация използва Boolean `isMale`, а не enum `Sex`:

``` dart
double calculateBMR(
  double weightKg,
  double heightCm,
  int age,
  bool isMale,
) {
  if (isMale) {
    return (10 * weightKg) + (6.25 * heightCm) - (5 * age) + 5;
  } else {
    return (10 * weightKg) + (6.25 * heightCm) - (5 * age) - 161;
  }
}
```

Това е съществуващият код, който трябва да бъде запазен при
реконструкцията, преди да се предлага каквато и да е промяна.

## 2. `FoodCard` и `MacroStat` --- допълнителни наблюдения

### `FoodCard`

-   Параметри: `name: String`, `portion: String`, `kcal: String`.
-   Името е свързано с `widget.name`.
-   Порцията е свързана с `widget.portion`.
-   Калориите са текстова комбинация `widget.kcal` + `kcal`.
-   Четири визуални стойности са означени `P`, `C`, `F`, `Fib`, със
    шаблони `${p}g`, `${c}g`, `${f}g`, `${fiber}g`.
-   Тези четири променливи не са сред трите показани Component
    Parameters. Източникът им не е установен.
-   Визуалният пример показва `Avocado`, `100g`; това не доказва реално
    свързване към хранителна база.
-   Бутонът `+` се вижда, но действието му не е потвърдено.

### `MacroStat`

Потвърдени параметри: - `color: Color` - `label: String` -
`value: String`

В снимките се вижда използване в `FoodCard`. В една инстанция текстът за
label е свързан към `label`, а стойността --- към `value`. Стилът за
label е видян като `Label Small`, `Semi Bold`, `10 px`,
`Secondary Family`, `Secondary Text`, line height `1.3`.

## 3. `buildMicronutrientTarget` --- видим обхват

Съществуването на функцията и част от параметрите/целевите полета са
видими. В кадъра се различават следните нутриенти: sodium, potassium,
calcium, iron, magnesium, zinc, phosphorus, vitamin A, vitamin C,
vitamin D, vitamin E, vitamin K, thiamin, riboflavin, niacin, vitamin
B6, folate, vitamin B12, pantothenic acid, biotin и choline.

**Не е възможно да се транскрибира пълната функция от кадъра**, защото
дясната част на кода е извън снимката. Не се предполага точният тип на
връщаната структура или стойностите, които не се виждат.

## 4. Снимков архив и статус на прегледа

В Library са открити 69 изображения от работната сесия на 24.11.2026 г.
Те са преглеждани на групи. Не всички кадри са еднакво информативни: има
повторения, общи екрани, настройки на компонент, списъци с функции и
екрани с код.

Този документ отразява видимите и извлечени детайли. Той **не твърди**,
че всяка от 30-те функции е вече преписана дословно, нито че всички 8
страници са документирани на ниво widget/action.

## 5. Приоритет за продължаване

1.  Дословно извличане на кода на всички останали функции, където
    screenshot го показва достатъчно ясно.
2.  Пълна проверка на `buildMicronutrientTarget`.
3.  Описване на всички осем страници --- widget tree, page state,
    параметри, navigation, action flows.
4.  Описване на останалите компоненти и техните параметри.
5.  Проверка на Firebase/Firestore schema, authentication, collections и
    security rules, ако могат да се видят в проекта.
6.  Обединяване на v0.1 и всички addendum-и в един файл
    `NutriPlan_CODEX_HANDOFF.md`.

## 6. Инструкция за Codex

Ти продължаваш съществуващ проект NutriPlan. Не започвай ново приложение
и не приемай, че тази документация е пълен export. Първо провери
файловете, repository, Git историята и текущото състояние на работната
директория, които потребителят ти предостави. Съпостави ги с тази
спецификация. Запази имената на съществуващите страници, компоненти и
функции, освен ако има доказателство, че промяната е необходима.

Не измисляй липсващи backend структури, API endpoints, credentials,
actions или код. Маркирай всяка информация като: - `CONFIRMED` ---
видима в screenshot или реален source файл; - `PARTIAL` --- вижда се
само част от настройката/кода; - `UNKNOWN` --- не е установено; -
`PROPOSED` --- твое предложение за бъдеща имплементация.

Първо възстанови съществуващото състояние. След това предложи план за
надграждане. Не смесвай възстановяване с подобрения.

## 7. Известни технически решения

-   FlutterFlow Custom Function за BMR приема `bool isMale`, не enum
    `Sex`, защото enum аргументът е създавал validation проблеми.
-   При сходни проблеми с FlutterFlow Custom Functions предпочитай
    примитивни типове (`bool`, `String`, `int`, `double`) вместо enum
    параметри.
-   Не променяй нутриционните стойности и формули мълчаливо. Първо
    документирай съществуващото поведение, после отделно предложи
    проверка.
-   Преди промени по проектните файлове направи безопасно копие или
    отделен Git branch.

## 8. Сверка с текущата работна директория (2026-11-28)

Следните части вече присъстват в реалния source файл и допълват
първоначалния recovery snapshot:

- **CONFIRMED:** `lib/main.dart` е самостоятелният app entry point. Той
  съдържа shell за профил, хранителен план, търсене/детайл за храна,
  хладилник, тренировки, прогрес и настройки. Този shell все още е
  отделен от възстановените FlutterFlow страници.
- **CONFIRMED:** Профилът/работното пространство и дневните планове се
  записват локално чрез `SharedPreferences`. Това не е Firebase sync.
- **CONFIRMED:** `lib/services/food_data_service.dart` търси баркодове в
  Open Food Facts и изпраща общо търсене към Firebase callable
  `searchCommonFoods`. Ръчният запис е наличен при недостъпно търсене.
- **CONFIRMED:** `functions/src/index.ts` реализира callable proxy към
  USDA FoodData Central. Той изисква authenticated request, използва
  secret reference `USDA_API_KEY`, филтрира до Foundation и SR Legacy и
  връща наличните калории и макроси на 100 g.
- **UNKNOWN:** Не са намерени Firebase client options или доказателство,
  че проектът, Anonymous Authentication, secret-ът и Cloud Function са
  конфигурирани/deployed.
- **CONFIRMED:** `lib/services/profile_calculations.dart` съдържа
  изчисленията за възраст, BMR, maintenance calories и целева корекция;
  `lib/flutter_flow/custom_functions.dart` ги export-ва за FlutterFlow,
  заедно с останалите запазени функции.

Тази сверка описва наличния код; не потвърждава външната Firebase
конфигурация, произхода на всички нутриционни стойности или пълнотата на
FlutterFlow export-а. Актуалният общ статус е в `PROJECT_STATUS.md`.

## 9. Налични FlutterFlow page snippets — структура и потвърдени преходи

Списъкът е извлечен от осемте файла в `lib/pages/`. Всички показани
конструктори са без page параметри. Всеки widget създава локален
`*_model.dart` чрез `createModel`; тези model файлове не са налични.
Следователно widget tree може да се опише, но state binding-ите и част от
действията не могат да се възстановят напълно.

| Страница | Видимо съдържание в snippet-а | Потвърдено действие/navigation |
| --- | --- | --- |
| `OnboardingProfileSetupWidget` (`/onboardingProfileSetup`) | Заглавка за health profile; цели Build Muscle, Lose Fat, Recomposition, Longevity; хранителен режим; алергии; други полета за профил. Целта се задава локално чрез `_model.selectedGoal`. | Долният CTA прави `pushNamed(DailyMealPlanWidget.routeName)`. Няма видим запис на профила към backend. |
| `DailyMealPlanWidget` (`/dailyMealPlan`) | Дневни цели и макроси; списък с примерни закуски/обяд/снак/вечеря; micronutrient coverage. Датата и храните са литерали в UI. | Има преход към профила и към `BuildFromMyFridgeWidget`. `Add Meal` не показва видима persistence/backend операция. |
| `FoodDatabaseSearchWidget` (`/foodDatabaseSearch`) | Поле за търсене, категории, Recently Searched и Popular Foods с примерни карти. | Видим е преход към профил от header action. В snippet-а не се виждат заявка към хранителна база или свързване към `FoodDataService`. |
| `FoodNutritionDetailWidget` (`/foodNutritionDetail`) | Фиксиран пример Wild Caught Atlantic Salmon, порция 150 g, макроси, минерали и витамини; използва `CachedNetworkImage`. | Back action води към `FoodDatabaseSearchWidget`; долният action води към дневния план. Добавянето към плана не показва видимо записване. |
| `BuildFromMyFridgeWidget` (`/buildFromMyFridge`) | Примерен наличен инвентар, поле за търсене, category chips и suggested ingredients. | Header action води към профил; долният action води към дневния план. Не се вижда генериране на рецепта или backend заявка. |
| `TrainingJournalWidget` (`/trainingJournal`) | Примерна тренировъчна сесия с упражнения, серии, бележки и Recent Workouts. | Header action води към профил. `Add Set` и `Mark Workout Complete` са показани като controls, но snippet-ът не съдържа видима логика за запис. |
| `ProgressTrendsWidget` (`/progressTrends`) | Тегло и chart за месеци, weekly consistency, средни стъпки/тренировки и body measurements; стойностите са статични. | Header action води към профил. `Log Weight` и `Edit` нямат видимо записване в този snippet. |
| `UserProfileHealthSettingsWidget` (`/userProfileHealthSettings`) | Примерен профил, цели и показатели, хранителни предпочитания, алергии, intolerances, здравни съображения и meal preferences. Данните, включително Alexandra Rivera, са статични литерали. | Има преход към дневния план и self `pushNamed` от един header action. `Build My New Plan` няма видима генерация/запис; `Sign Out` не показва auth действие в наличния widget snippet. |

Това са наблюдения върху наличните snippets, а не доказателство за
поведение във FlutterFlow редактора. За възстановяване на реалните actions
и page state са нужни съответните model/generated files или пълният export.

## 10. Налични component snippets — параметри

Това са 14-те component widget файла, които реално присъстват в
`lib/components/`. Параметрите по-долу са от widget constructor-и.
Липсващите `*_model.dart` файлове ограничават проверката на локалния state;
посочените default стойности са UI defaults, не реални потребителски данни.

| Компонент | Видими параметри |
| --- | --- |
| `AllergyItemWidget` | `active: bool` (default `true`), `label: String` (default `Peanuts`) |
| `ButtonWidget` | `icon`, `iconPresent`, `iconEnd`, `iconEndPresent`, `content`, `variant`, `size`, `fullWidth`, `loading`, `disabled` |
| `FoodCardWidget` | `name`, `portion`, `kcal` (defaults `Avocado`, `100g`, `160`) |
| `GoalCardWidget` | `selected`, `icon`, `label`, `desc` (defaults `true`, `Build Muscle`, `Increase lean mass and strength`) |
| `HistoryCardWidget` | `name`, `date`, `volume` (sample defaults `Upper Body Push`, `Yesterday, 4:30 PM`, `4,250 lb`) |
| `InventoryItemWidget` | `isAdded`, `iconName`, `title`, `category` (sample defaults `true`, `Chicken Breast`, `Protein • 250g`) |
| `MealCardWidget` | `img`, `type`, `title`, `cals` (sample defaults include BREAKFAST, Greek Yogurt & Berry Parfait, 420) |
| `MeasurementCardWidget` | `label`, `value`, `unit` (defaults `Waist`, `68.5`, `cm`) |
| `PieChartWidget` | `centerValue`, visibility flags, `centerLabel`, comma-separated `data`/`labels`/`colors`, `animate`, `startAngle`, `variant`, `size`, `legend`, `legendValue`, `ring`, `gap` |
| `ProgressMetricWidget` | `label`, `value`, `positive`, `delta` (sample defaults `Current`, `64.2 kg`, `true`, `-0.4 kg`) |
| `SetRowWidget` | `label`, `weight`, `reps`, `isDone` (sample defaults `Set 1`, `45`, `12`, `true`) |
| `SettingTileWidget` | `isCritical`, `icon`, `label`, `value` |
| `SliderWidget` | `label`, visibility flags, `description`, `valueLabel`, `step`, `divisions`, `valuePercentage`, `color`, `variant`, `disabled`, `showTicks` |
| `TextFieldWidget` | `label`, visibility flags, `helper`, `leadingIcon`/`trailingIcon` and visibility flags, `hint`, `value`, `onChange`, `onSubmit`, `variant`, `error` |

`FoodCardWidget` screenshots/specification mention four macro display values
(`p`, `c`, `f`, `fiber`) that are not constructor parameters in this source.
Their source remains **UNKNOWN**. Другите 18 referenced component files,
както и тези model файлове, не са включени в workspace-а.
