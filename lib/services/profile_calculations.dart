/// Calculations moved from the FlutterFlow custom-functions file so the active
/// app can reuse them without importing unavailable generated backend types.
int calculateAge(DateTime birthDate) {
  final now = DateTime.now();
  var age = now.year - birthDate.year;
  if (now.month < birthDate.month ||
      (now.month == birthDate.month && now.day < birthDate.day)) {
    age--;
  }
  return age;
}

double calculateBMR(double weightKg, double heightCm, int age, bool isMale) {
  if (isMale) {
    return (10 * weightKg) + (6.25 * heightCm) - (5 * age) + 5;
  }
  return (10 * weightKg) + (6.25 * heightCm) - (5 * age) - 161;
}

double calculateMaintenanceCalories(double bmr, double activityFactor) =>
    bmr * activityFactor;

double calculateCalorieTarget(double maintenanceKcal, double goalAdjustment) =>
    maintenanceKcal + goalAdjustment;

double calculateGoalAdjustment(double maintenanceKcal, String goalType) {
  if (goalType == 'fatLoss') return -0.15 * maintenanceKcal;
  if (goalType == 'muscleGain') return 0.10 * maintenanceKcal;
  return 0.0;
}
