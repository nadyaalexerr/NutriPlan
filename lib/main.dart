import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'services/profile_calculations.dart';
import 'services/firebase_bootstrap.dart';
import 'services/firebase_data_sync_service.dart';
import 'services/food_data_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeFirebaseIfConfigured();
  runApp(const NutriPlanApp());
}

const _pistachio = Color(0xFF9E9548);
const _nutWhite = Color(0xFFD5B58B);
const _pistachioPurple = Color(0xFF67363B);

class NutriPlanApp extends StatelessWidget {
  const NutriPlanApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'NutriPlan',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: _pistachio).copyWith(
            primary: _pistachioPurple,
            onPrimary: Colors.white,
            primaryContainer: _pistachioPurple,
            onPrimaryContainer: Colors.white,
            secondary: _pistachio,
            onSecondary: const Color(0xFF2B281F),
            secondaryContainer: _pistachio,
            onSecondaryContainer: const Color(0xFF2B281F),
            tertiary: _nutWhite,
            onTertiary: const Color(0xFF2B281F),
            tertiaryContainer: _nutWhite,
            onTertiaryContainer: const Color(0xFF2B281F),
            surface: _nutWhite,
            surfaceContainerLow: _nutWhite,
            surfaceContainer: _nutWhite,
            onSurface: const Color(0xFF2B281F),
            onSurfaceVariant: _pistachioPurple,
            outline: _pistachioPurple,
            outlineVariant: _pistachioPurple,
          ),
          scaffoldBackgroundColor: _pistachio,
          appBarTheme: const AppBarTheme(
            backgroundColor: _pistachio,
            foregroundColor: Color(0xFF2B281F),
          ),
          navigationBarTheme: NavigationBarThemeData(
            backgroundColor: _nutWhite,
            indicatorColor: _pistachioPurple,
            iconTheme: WidgetStateProperty.resolveWith(
              (states) => IconThemeData(
                color: states.contains(WidgetState.selected)
                    ? Colors.white
                    : _pistachioPurple,
              ),
            ),
            labelTextStyle: WidgetStateProperty.resolveWith(
              (states) => TextStyle(
                color: states.contains(WidgetState.selected)
                    ? _pistachioPurple
                    : _pistachioPurple,
                fontWeight: states.contains(WidgetState.selected)
                    ? FontWeight.w700
                    : FontWeight.w500,
              ),
            ),
          ),
        ),
        home: const NutriPlanHome(),
      );
}

enum Screen {
  onboarding,
  plan,
  food,
  fridge,
  training,
  progress,
  detail,
  profile
}

class InventoryItem {
  const InventoryItem({
    required this.id,
    required this.name,
    this.quantity,
    this.expirationDate,
  });

  final String id;
  final String name;
  final String? quantity;
  final DateTime? expirationDate;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'quantity': quantity,
        'expirationDate': expirationDate?.toIso8601String(),
      };

  factory InventoryItem.fromJson(Map<String, dynamic> json) => InventoryItem(
        id: json['id']?.toString() ?? '',
        name: json['name']?.toString() ?? '',
        quantity: json['quantity']?.toString(),
        expirationDate: DateTime.tryParse(
          json['expirationDate']?.toString() ?? '',
        ),
      );
}

class FridgeMealSuggestion {
  const FridgeMealSuggestion({required this.name, required this.ingredients});

  final String name;
  final List<InventoryItem> ingredients;
}

class WeightEntry {
  const WeightEntry({
    required this.id,
    required this.kilograms,
    this.date,
  });

  final String id;
  final double kilograms;
  final DateTime? date;

  Map<String, dynamic> toJson() => {
        'id': id,
        'kilograms': kilograms,
        'date': date?.toIso8601String(),
      };

  factory WeightEntry.fromJson(Map<String, dynamic> json) => WeightEntry(
        id: json['id']?.toString() ?? '',
        kilograms: (json['kilograms'] as num).toDouble(),
        date: DateTime.tryParse(json['date']?.toString() ?? ''),
      );

  static WeightEntry? fromLegacy(String raw, int index) {
    final match = RegExp(r'(\d+(?:[.,]\d+)?)').firstMatch(raw);
    final value = match == null
        ? null
        : double.tryParse(match.group(1)!.replaceAll(',', '.'));
    if (value == null || !value.isFinite || value <= 0) return null;
    return WeightEntry(
      id: 'legacy-weight-$index',
      kilograms: value,
    );
  }
}

class TrainingEntry {
  const TrainingEntry({
    required this.id,
    required this.exercise,
    required this.sets,
    required this.reps,
    required this.date,
    this.weightKg,
  });

  final String id;
  final String exercise;
  final int sets;
  final int reps;
  final DateTime date;
  final double? weightKg;

  Map<String, dynamic> toJson() => {
        'id': id,
        'exercise': exercise,
        'sets': sets,
        'reps': reps,
        'date': date.toIso8601String(),
        'weightKg': weightKg,
      };

  factory TrainingEntry.fromJson(Map<String, dynamic> json) => TrainingEntry(
        id: json['id']?.toString() ?? '',
        exercise: json['exercise']?.toString() ?? '',
        sets: (json['sets'] as num).toInt(),
        reps: (json['reps'] as num).toInt(),
        date: DateTime.tryParse(json['date']?.toString() ?? '') ??
            DateUtils.dateOnly(DateTime.now()),
        weightKg: (json['weightKg'] as num?)?.toDouble(),
      );
}

class MealEntry {
  const MealEntry({
    required this.name,
    required this.calories,
    required this.protein,
    required this.carbohydrates,
    required this.fat,
    this.portionGrams,
  });

  final String name;
  final double calories;
  final double protein;
  final double carbohydrates;
  final double fat;
  final double? portionGrams;

  Map<String, dynamic> toJson() => {
        'name': name,
        'calories': calories,
        'protein': protein,
        'carbohydrates': carbohydrates,
        'fat': fat,
        'portionGrams': portionGrams,
      };

  factory MealEntry.fromJson(Map<String, dynamic> json) => MealEntry(
        name: json['name'] as String,
        calories: (json['calories'] as num).toDouble(),
        protein: (json['protein'] as num).toDouble(),
        carbohydrates: (json['carbohydrates'] as num).toDouble(),
        fat: (json['fat'] as num).toDouble(),
        portionGrams: (json['portionGrams'] as num?)?.toDouble(),
      );
}

class NutriPlanHome extends StatefulWidget {
  const NutriPlanHome({super.key});
  @override
  State<NutriPlanHome> createState() => _NutriPlanHomeState();
}

class _NutriPlanHomeState extends State<NutriPlanHome> {
  static const _activityFactors = <String, double>{
    'sedentary': 1.2,
    'light': 1.375,
    'moderate': 1.55,
    'veryActive': 1.725,
    'extraActive': 1.9,
  };
  static const _activityLabels = <String, String>{
    'sedentary': 'Sedentary · little or no exercise',
    'light': 'Light · exercise 1–2 days/week',
    'moderate': 'Moderate · exercise 3–5 days/week',
    'veryActive': 'Very active · exercise 6–7 days/week',
    'extraActive': 'Extra active · hard exercise/physical job',
  };
  static const _goalOptions = [
    'Build Muscle',
    'Lose Fat',
    'Recomposition',
    'Longevity',
  ];

  Screen screen = Screen.onboarding;
  Screen previous = Screen.food;
  String goal = 'Build Muscle';
  String diet = 'Omnivore';
  DateTime? _birthDate;
  String? _gender;
  String? _activityLevel;
  double? _heightCm;
  double? _weightKg;
  final _profileHeightController = TextEditingController();
  final _profileWeightController = TextEditingController();
  final _profileFormKey = GlobalKey<FormState>();
  FoodDataResult? selectedProduct;
  final _foodData = FoodDataService();
  final _barcodeController = TextEditingController();
  bool _foodSearching = false;
  bool _foodSearchPerformed = false;
  String? _foodSearchError;
  List<FoodDataResult> _foodResults = [];
  String? _portionError;
  final allergies = <String>{};
  static const _mealPlanStorageKey = 'nutriplan_daily_meals_v2';
  static const _legacyMealPlanStorageKey = 'nutriplan_daily_meals_v1';
  static const _workspaceStorageKey = 'nutriplan_workspace_v1';
  static const _workspaceUpdatedAtKey = 'nutriplan_workspace_updated_at_v1';
  static const _mealPlanUpdatedAtKey = 'nutriplan_meal_plan_updated_at_v1';
  static const _cloudOwnerUidKey = 'nutriplan_cloud_owner_uid_v1';
  final Map<String, List<MealEntry>> _plans = {};
  DateTime _selectedDate = DateUtils.dateOnly(DateTime.now());
  int _progressRangeDays = 7;
  bool _planLoading = true;
  final inventory = <InventoryItem>[];
  final trainingEntries = <TrainingEntry>[];
  final legacyTrainingEntries = <String>[];
  final weights = <WeightEntry>[];
  final search = TextEditingController();
  final _portionController = TextEditingController(text: '100');
  late final _cloudSync = FirebaseDataSyncService();
  bool _cloudSyncing = false;
  String _cloudSyncMessage = 'Sign in to back up and sync across devices.';

  String _dayKey(DateTime date) => '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  String get _selectedDayKey => _dayKey(_selectedDate);

  List<MealEntry> get plan =>
      _plans.putIfAbsent(_selectedDayKey, () => <MealEntry>[]);

  @override
  void initState() {
    super.initState();
    _loadPlan();
  }

  @override
  void dispose() {
    _foodData.dispose();
    search.dispose();
    _portionController.dispose();
    _barcodeController.dispose();
    _profileHeightController.dispose();
    _profileWeightController.dispose();
    super.dispose();
  }

  Future<void> _loadPlan() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final saved = preferences.getString(_mealPlanStorageKey);
      if (saved != null) {
        final decoded = jsonDecode(saved);
        if (decoded is Map) {
          for (final entry in decoded.entries) {
            final items = entry.value as List<dynamic>;
            _plans[entry.key as String] = items
                .map((item) => MealEntry.fromJson(
                      Map<String, dynamic>.from(item as Map),
                    ))
                .toList();
          }
        }
      } else {
        final legacy = preferences.getString(_legacyMealPlanStorageKey);
        if (legacy != null) {
          final meals = (jsonDecode(legacy) as List<dynamic>)
              .map((item) => MealEntry.fromJson(
                    Map<String, dynamic>.from(item as Map),
                  ))
              .toList();
          _plans[_selectedDayKey] = meals;
        }
      }
      final savedWorkspace = preferences.getString(_workspaceStorageKey);
      final workspace = savedWorkspace == null
          ? <String, dynamic>{}
          : Map<String, dynamic>.from(jsonDecode(savedWorkspace) as Map);
      final storedHeight = workspace['heightCm'];
      final storedWeight = workspace['weightKg'];
      if (!mounted) return;
      setState(() {
        goal = workspace['goal'] as String? ?? goal;
        final storedBirthDate = workspace['birthDate'] as String?;
        _birthDate =
            storedBirthDate == null ? null : DateTime.tryParse(storedBirthDate);
        _heightCm = storedHeight is num ? storedHeight.toDouble() : null;
        _weightKg = storedWeight is num ? storedWeight.toDouble() : null;
        _profileHeightController.text =
            _heightCm == null ? '' : _amount(_heightCm!);
        _profileWeightController.text =
            _weightKg == null ? '' : _amount(_weightKg!);
        _gender = workspace['gender'] as String?;
        _activityLevel = workspace['activityLevel'] as String?;
        diet = workspace['diet'] as String? ?? diet;
        allergies
          ..clear()
          ..addAll((workspace['allergies'] as List<dynamic>? ?? const [])
              .whereType<String>());
        inventory
          ..clear()
          ..addAll((workspace['inventory'] as List<dynamic>? ?? const [])
              .whereType<Map>()
              .map((item) => InventoryItem.fromJson(
                    Map<String, dynamic>.from(item),
                  ))
              .where((item) => item.name.trim().isNotEmpty));
        final legacyInventory =
            (workspace['inventory'] as List<dynamic>? ?? const [])
                .whereType<String>()
                .map((name) => name.trim())
                .where((name) => name.isNotEmpty)
                .toList();
        for (final (index, name) in legacyInventory.indexed) {
          inventory.add(InventoryItem(
            id: 'legacy-$index-${name.hashCode}',
            name: name,
          ));
        }
        _loadTrainingEntries(workspace['sets'] as List<dynamic>? ?? const []);
        final savedWeights =
            workspace['weights'] as List<dynamic>? ?? const <dynamic>[];
        weights
          ..clear()
          ..addAll(savedWeights
              .whereType<Map>()
              .map((item) => WeightEntry.fromJson(
                    Map<String, dynamic>.from(item),
                  ))
              .where(
                  (entry) => entry.kilograms.isFinite && entry.kilograms > 0))
          ..addAll(savedWeights.indexed
              .where((entry) => entry.$2 is String)
              .map((entry) => WeightEntry.fromLegacy(
                    entry.$2 as String,
                    entry.$1,
                  ))
              .whereType<WeightEntry>());
        _planLoading = false;
      });
      final user = Firebase.apps.isEmpty
          ? null
          : await FirebaseAuth.instance.authStateChanges().first;
      if (user != null && !user.isAnonymous) {
        await _syncAccountData(userInitiated: false);
      }
    } catch (_) {
      if (mounted) setState(() => _planLoading = false);
    }
  }

  Future<bool> _persistWorkspace() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final updatedAt = DateTime.now().toUtc().toIso8601String();
      final workspace = _workspaceData();
      final saved = await preferences.setString(
        _workspaceStorageKey,
        jsonEncode(workspace),
      );
      if (!saved) throw StateError('SharedPreferences did not save workspace.');
      await preferences.setString(_workspaceUpdatedAtKey, updatedAt);
      await _pushWorkspaceIfLinked(workspace, updatedAt);
      return saved;
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not save your changes locally.')),
        );
      }
      return false;
    }
  }

  Future<void> _persistPlan() async {
    final preferences = await SharedPreferences.getInstance();
    final updatedAt = DateTime.now().toUtc().toIso8601String();
    final saved = await preferences.setString(
      _mealPlanStorageKey,
      jsonEncode(_localMealPlans()),
    );
    if (!saved) throw StateError('SharedPreferences did not save meal plan.');
    final timestamps = <String, dynamic>{};
    final old = preferences.getString(_mealPlanUpdatedAtKey);
    if (old != null) {
      try {
        timestamps.addAll(Map<String, dynamic>.from(jsonDecode(old) as Map));
      } catch (_) {}
    }
    timestamps[_selectedDayKey] = updatedAt;
    await preferences.setString(_mealPlanUpdatedAtKey, jsonEncode(timestamps));
    await _pushPlanIfLinked(_selectedDayKey, updatedAt);
  }

  Map<String, dynamic> _workspaceData() => {
        'goal': goal,
        'birthDate': _birthDate?.toIso8601String(),
        'heightCm': _heightCm,
        'weightKg': _weightKg,
        'gender': _gender,
        'activityLevel': _activityLevel,
        'diet': diet,
        'allergies': allergies.toList(),
        'inventory': inventory.map((item) => item.toJson()).toList(),
        'sets': [
          ...trainingEntries.map((entry) => entry.toJson()),
          ...legacyTrainingEntries,
        ],
        'weights': weights.map((entry) => entry.toJson()).toList(),
      };

  Map<String, List<Map<String, dynamic>>> _localMealPlans() => {
        for (final entry in _plans.entries)
          entry.key: entry.value.map((meal) => meal.toJson()).toList(),
      };

  Future<void> _pushWorkspaceIfLinked(
      Map<String, dynamic> data, String at) async {
    if (Firebase.apps.isEmpty) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || user.isAnonymous) return;
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getString(_cloudOwnerUidKey) != user.uid) return;
    try {
      await _cloudSync.writeWorkspace(user.uid, data, at);
      if (mounted) {
        setState(() => _cloudSyncMessage = 'Saved on this device and synced.');
      }
    } catch (_) {
      _setSyncMessage('Saved on this device; cloud sync is pending.');
    }
  }

  Future<void> _pushPlanIfLinked(String day, String at) async {
    if (Firebase.apps.isEmpty) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || user.isAnonymous) return;
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getString(_cloudOwnerUidKey) != user.uid) return;
    try {
      await _cloudSync.writeMealPlan(
          user.uid, day, _localMealPlans()[day] ?? const [], at);
      if (mounted) {
        setState(() => _cloudSyncMessage = 'Saved on this device and synced.');
      }
    } catch (_) {
      _setSyncMessage('Saved on this device; cloud sync is pending.');
    }
  }

  void _setSyncMessage(String message) {
    if (mounted) setState(() => _cloudSyncMessage = message);
  }

  Future<void> _syncAccountData({required bool userInitiated}) async {
    if (Firebase.apps.isEmpty) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || user.isAnonymous) return;
    if (mounted) {
      setState(() {
        _cloudSyncing = true;
        _cloudSyncMessage = 'Syncing your private data…';
      });
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      final owner = prefs.getString(_cloudOwnerUidKey);
      final localPlans = _localMealPlans();
      final localWorkspaceRaw = prefs.getString(_workspaceStorageKey);
      final localWorkspace = localWorkspaceRaw == null
          ? null
          : Map<String, dynamic>.from(jsonDecode(localWorkspaceRaw) as Map);
      final remote = await _cloudSync.readSnapshot(user.uid);
      if (owner != null && owner != user.uid) {
        if (!userInitiated || !mounted) {
          _setSyncMessage(
              'This device is linked to another account. Choose Sync now to switch safely.');
          return;
        }
        final switchAccount = await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
                  title: const Text('Switch synced account?'),
                  content: const Text(
                      'The current account’s data stays in its cloud account. This device will load the signed-in account’s data. Your current local copy will be kept as an on-device archive.'),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Cancel')),
                    FilledButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Switch'))
                  ],
                ));
        if (switchAccount != true) return;
        await prefs.setString(
            'nutriplan_archive_${DateTime.now().toUtc().microsecondsSinceEpoch}',
            jsonEncode({'workspace': localWorkspace, 'plans': localPlans}));
        await _applyCloudSnapshot(prefs, remote);
        await prefs.setString(_cloudOwnerUidKey, user.uid);
        _setSyncMessage(
            'Switched account. Current device data was archived locally.');
        return;
      }
      final localHasData = (localWorkspace?.isNotEmpty ?? false) ||
          localPlans.values.any((items) => items.isNotEmpty);
      if (owner == null && localHasData && remote.hasData) {
        if (!userInitiated || !mounted) {
          _setSyncMessage(
              'Local and cloud data both exist. Choose Sync now to review before combining them.');
          return;
        }
        final choice = await showDialog<String>(
            context: context,
            builder: (context) => AlertDialog(
                  title: const Text('Choose which data to keep'),
                  content: const Text(
                      'This device and this account both have data. You can restore the cloud copy, or back up the cloud copy first and upload this device’s data.'),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(context, 'cancel'),
                        child: const Text('Cancel')),
                    TextButton(
                        onPressed: () => Navigator.pop(context, 'cloud'),
                        child: const Text('Use cloud copy')),
                    FilledButton(
                        onPressed: () => Navigator.pop(context, 'device'),
                        child: const Text('Back up device'))
                  ],
                ));
        if (choice == 'cloud') {
          await _archiveLocal(prefs, localWorkspace, localPlans);
          await _applyCloudSnapshot(prefs, remote);
        } else if (choice == 'device') {
          await _cloudSync.createBackup(user.uid, remote);
          await _uploadLocal(user.uid, prefs, localWorkspace, localPlans);
        } else {
          return;
        }
        await prefs.setString(_cloudOwnerUidKey, user.uid);
        _setSyncMessage('Sync complete.');
        return;
      }
      if (!remote.hasData) {
        await _uploadLocal(user.uid, prefs, localWorkspace, localPlans);
      } else if (owner == null) {
        await _applyCloudSnapshot(prefs, remote);
      } else {
        await _mergeSnapshots(
            user.uid, prefs, remote, localWorkspace, localPlans);
      }
      await prefs.setString(_cloudOwnerUidKey, user.uid);
      _setSyncMessage('Private data synced successfully.');
    } catch (_) {
      _setSyncMessage(
          'Could not sync now. Your local data is still saved; try again later.');
    } finally {
      if (mounted) setState(() => _cloudSyncing = false);
    }
  }

  Future<void> _archiveLocal(
      SharedPreferences prefs,
      Map<String, dynamic>? workspace,
      Map<String, List<Map<String, dynamic>>> plans) async {
    await prefs.setString(
        'nutriplan_archive_${DateTime.now().toUtc().microsecondsSinceEpoch}',
        jsonEncode({'workspace': workspace, 'plans': plans}));
  }

  Future<void> _uploadLocal(
      String uid,
      SharedPreferences prefs,
      Map<String, dynamic>? workspace,
      Map<String, List<Map<String, dynamic>>> plans) async {
    final now = DateTime.now().toUtc().toIso8601String();
    await _cloudSync.writeWorkspace(uid, workspace ?? _workspaceData(),
        prefs.getString(_workspaceUpdatedAtKey) ?? now);
    final raw = prefs.getString(_mealPlanUpdatedAtKey);
    Map<String, dynamic> timestamps = {};
    if (raw != null) {
      try {
        timestamps = Map<String, dynamic>.from(jsonDecode(raw) as Map);
      } catch (_) {}
    }
    for (final entry in plans.entries) {
      await _cloudSync.writeMealPlan(uid, entry.key, entry.value,
          timestamps[entry.key]?.toString() ?? now);
    }
  }

  Future<void> _applyCloudSnapshot(
      SharedPreferences prefs, FirebaseDataSnapshot snapshot) async {
    if (snapshot.workspace != null) {
      await prefs.setString(
          _workspaceStorageKey, jsonEncode(snapshot.workspace));
      await prefs.setString(
          _workspaceUpdatedAtKey, snapshot.workspaceUpdatedAt ?? '');
      if (mounted) setState(() => _hydrateWorkspace(snapshot.workspace!));
    }
    final planTimestamps = <String, String>{};
    if (snapshot.mealPlans.isNotEmpty) {
      for (final entry in snapshot.mealPlans.entries) {
        _plans[entry.key] =
            entry.value.map((meal) => MealEntry.fromJson(meal)).toList();
        planTimestamps[entry.key] = snapshot.mealPlanUpdatedAt[entry.key] ?? '';
      }
      await prefs.setString(
          _mealPlanStorageKey, jsonEncode(snapshot.mealPlans));
      await prefs.setString(_mealPlanUpdatedAtKey, jsonEncode(planTimestamps));
      if (mounted) setState(() {});
    }
  }

  Future<void> _mergeSnapshots(
      String uid,
      SharedPreferences prefs,
      FirebaseDataSnapshot remote,
      Map<String, dynamic>? localWorkspace,
      Map<String, List<Map<String, dynamic>>> localPlans) async {
    var backupNeeded = false;
    final localWorkspaceAt = prefs.getString(_workspaceUpdatedAtKey) ?? '';
    final raw = prefs.getString(_mealPlanUpdatedAtKey);
    Map<String, dynamic> localTimes = {};
    if (raw != null) {
      try {
        localTimes = Map<String, dynamic>.from(jsonDecode(raw) as Map);
      } catch (_) {}
    }
    backupNeeded = (localWorkspace != null &&
            remote.workspace != null &&
            localWorkspaceAt.compareTo(remote.workspaceUpdatedAt ?? '') > 0) ||
        localPlans.keys.any((day) =>
            remote.mealPlans.containsKey(day) &&
            (localTimes[day]?.toString() ?? '')
                    .compareTo(remote.mealPlanUpdatedAt[day] ?? '') >
                0);
    if (backupNeeded) await _cloudSync.createBackup(uid, remote);
    if (localWorkspace != null) {
      if (localWorkspaceAt.compareTo(remote.workspaceUpdatedAt ?? '') > 0) {
        await _cloudSync.writeWorkspace(uid, localWorkspace, localWorkspaceAt);
      } else if (remote.workspace != null) {
        await prefs.setString(
            _workspaceStorageKey, jsonEncode(remote.workspace));
        await prefs.setString(
            _workspaceUpdatedAtKey, remote.workspaceUpdatedAt ?? '');
        if (mounted) setState(() => _hydrateWorkspace(remote.workspace!));
      }
    }
    final mergedPlans = <String, List<Map<String, dynamic>>>{
      ...remote.mealPlans
    };
    final mergedTimes = <String, String>{...remote.mealPlanUpdatedAt};
    for (final day in {...localPlans.keys, ...remote.mealPlans.keys}) {
      final localAt = localTimes[day]?.toString() ?? '';
      final remoteAt = remote.mealPlanUpdatedAt[day] ?? '';
      if (localAt.compareTo(remoteAt) > 0) {
        final data = localPlans[day] ?? const [];
        await _cloudSync.writeMealPlan(uid, day, data, localAt);
        mergedPlans[day] = data;
        mergedTimes[day] = localAt;
      }
    }
    for (final entry in mergedPlans.entries) {
      _plans[entry.key] =
          entry.value.map((meal) => MealEntry.fromJson(meal)).toList();
    }
    await prefs.setString(_mealPlanStorageKey, jsonEncode(mergedPlans));
    await prefs.setString(_mealPlanUpdatedAtKey, jsonEncode(mergedTimes));
    if (mounted) setState(() {});
  }

  void _hydrateWorkspace(Map<String, dynamic> workspace) {
    goal = workspace['goal'] as String? ?? goal;
    _birthDate = DateTime.tryParse(workspace['birthDate']?.toString() ?? '');
    _heightCm = (workspace['heightCm'] as num?)?.toDouble();
    _weightKg = (workspace['weightKg'] as num?)?.toDouble();
    _profileHeightController.text =
        _heightCm == null ? '' : _amount(_heightCm!);
    _profileWeightController.text =
        _weightKg == null ? '' : _amount(_weightKg!);
    _gender = workspace['gender'] as String?;
    _activityLevel = workspace['activityLevel'] as String?;
    diet = workspace['diet'] as String? ?? diet;
    allergies
      ..clear()
      ..addAll((workspace['allergies'] as List<dynamic>? ?? const [])
          .whereType<String>());
    inventory
      ..clear()
      ..addAll((workspace['inventory'] as List<dynamic>? ?? const [])
          .whereType<Map>()
          .map((e) => InventoryItem.fromJson(Map<String, dynamic>.from(e))));
    _loadTrainingEntries(workspace['sets'] as List<dynamic>? ?? const []);
    weights
      ..clear()
      ..addAll((workspace['weights'] as List<dynamic>? ?? const [])
          .whereType<Map>()
          .map((e) => WeightEntry.fromJson(Map<String, dynamic>.from(e)))
          .where((e) => e.kilograms.isFinite && e.kilograms > 0));
  }

  void _loadTrainingEntries(List<dynamic> savedEntries) {
    trainingEntries
      ..clear()
      ..addAll(savedEntries
          .whereType<Map>()
          .map((entry) => TrainingEntry.fromJson(
                Map<String, dynamic>.from(entry),
              ))
          .where((entry) =>
              entry.exercise.trim().isNotEmpty &&
              entry.sets > 0 &&
              entry.reps > 0 &&
              (entry.weightKg == null ||
                  (entry.weightKg!.isFinite && entry.weightKg! >= 0))));
    legacyTrainingEntries
      ..clear()
      ..addAll(savedEntries.whereType<String>());
  }

  Future<void> _saveMeal(MealEntry meal, {int? index}) async {
    final dayPlan = plan;
    final previous = index == null ? null : dayPlan[index];
    setState(() {
      if (index == null) {
        dayPlan.add(meal);
      } else {
        dayPlan[index] = meal;
      }
    });
    try {
      await _persistPlan();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        if (index == null) {
          dayPlan.removeLast();
        } else {
          dayPlan[index] = previous!;
        }
      });
      rethrow;
    }
  }

  Future<void> _deleteMeal(int index) async {
    final dayPlan = plan;
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete meal?'),
        content: Text('Remove “${dayPlan[index].name}” from this day’s plan?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (shouldDelete != true) return;
    final removed = dayPlan.removeAt(index);
    setState(() {});
    try {
      await _persistPlan();
    } catch (_) {
      if (!mounted) return;
      setState(() => dayPlan.insert(index, removed));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save the updated meal plan.')),
      );
    }
  }

  Future<bool> _openMealForm({
    int? index,
    String? initialName,
    Map<String, double?>? initialNutrition,
    double? initialPortionGrams,
  }) async {
    final existing = index == null ? null : plan[index];
    final meal = await showDialog<MealEntry>(
      context: context,
      builder: (context) => _MealFormDialog(
        meal: existing,
        initialName: initialName,
        initialNutrition: initialNutrition,
        initialPortionGrams: initialPortionGrams,
      ),
    );
    if (meal == null || !mounted) return false;
    try {
      await _saveMeal(meal, index: index);
      return true;
    } catch (_) {
      if (!mounted) return false;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save the meal locally.')),
      );
      return false;
    }
  }

  String _amount(double value) => value == value.roundToDouble()
      ? value.toStringAsFixed(0)
      : value.toStringAsFixed(1);

  int get navIndex => switch (screen) {
        Screen.food || Screen.detail => 1,
        Screen.fridge => 2,
        Screen.training => 3,
        Screen.progress => 4,
        _ => 0,
      };

  @override
  Widget build(BuildContext context) {
    final nav = [
      Screen.plan,
      Screen.food,
      Screen.fridge,
      Screen.training,
      Screen.progress
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(switch (screen) {
          Screen.onboarding => 'Your Health Profile',
          Screen.plan => 'Daily Meal Plan',
          Screen.food => 'Food Database',
          Screen.fridge => 'Build From My Fridge',
          Screen.training => 'Training Journal',
          Screen.progress => 'Progress & Trends',
          Screen.detail => selectedProduct?.name ?? 'Food details',
          Screen.profile => 'Profile & Goals',
        }),
        actions: [
          IconButton(
              tooltip: 'Profile & Goals',
              onPressed: () => setState(() => screen = Screen.profile),
              icon: const Icon(Icons.account_circle_outlined))
        ],
      ),
      body: SafeArea(child: _body()),
      bottomNavigationBar: {Screen.onboarding, Screen.detail, Screen.profile}
              .contains(screen)
          ? null
          : NavigationBar(
              selectedIndex: navIndex,
              onDestinationSelected: (i) => setState(() => screen = nav[i]),
              destinations: const [
                NavigationDestination(
                    icon: Icon(Icons.restaurant_menu), label: 'Plan'),
                NavigationDestination(icon: Icon(Icons.search), label: 'Food'),
                NavigationDestination(
                    icon: Icon(Icons.kitchen), label: 'Fridge'),
                NavigationDestination(
                    icon: Icon(Icons.fitness_center), label: 'Train'),
                NavigationDestination(
                    icon: Icon(Icons.insights), label: 'Progress'),
              ],
            ),
    );
  }

  Widget _body() => switch (screen) {
        Screen.onboarding => _onboarding(),
        Screen.plan => _plan(),
        Screen.food => _food(),
        Screen.fridge => _fridge(),
        Screen.training => _training(),
        Screen.progress => _progress(),
        Screen.detail => _detail(),
        Screen.profile => _profile(),
      };

  Widget _page(List<Widget> children) => LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 700;
          return ListView(
            padding: EdgeInsets.symmetric(
              horizontal: wide ? 48 : 20,
              vertical: 24,
            ),
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 920),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: children,
                  ),
                ),
              ),
            ],
          );
        },
      );
  Widget _heading(String title, String subtitle) => Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title,
            style: const TextStyle(fontSize: 25, fontWeight: FontWeight.bold)),
        const SizedBox(height: 5),
        Text(subtitle)
      ]));
  Widget _card(List<Widget> children) => Card(
      child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children)));

  Widget _onboarding() => _page([
        _heading('Your Health Profile',
            'Personalize NutriPlan to your unique needs.'),
        const Text('What is your primary goal?',
            style: TextStyle(fontWeight: FontWeight.bold)),
        RadioGroup<String>(
          groupValue: goal,
          onChanged: (value) {
            if (value == null) return;
            setState(() => goal = value);
            _persistWorkspace();
          },
          child: Column(
            children: [
              for (final item in [
                'Build Muscle',
                'Lose Fat',
                'Recomposition',
                'Longevity',
              ])
                Card(
                  child: RadioListTile<String>(
                    value: item,
                    title: Text(item),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const Text('Dietary Pattern',
            style: TextStyle(fontWeight: FontWeight.bold)),
        Wrap(spacing: 8, children: [
          for (final item in [
            'Omnivore',
            'Vegetarian',
            'Vegan',
            'Pescetarian',
            'Keto',
            'Paleo'
          ])
            ChoiceChip(
                label: Text(item),
                selected: diet == item,
                onSelected: (_) {
                  setState(() => diet = item);
                  _persistWorkspace();
                })
        ]),
        const SizedBox(height: 18),
        const Text('Hard Allergy Exclusions'),
        Wrap(spacing: 8, children: [
          for (final item in [
            'Peanuts',
            'Shellfish',
            'Tree Nuts',
            'Dairy',
            'Soy',
            'Gluten'
          ])
            FilterChip(
                label: Text(item),
                selected: allergies.contains(item),
                onSelected: (yes) {
                  setState(
                      () => yes ? allergies.add(item) : allergies.remove(item));
                  _persistWorkspace();
                })
        ]),
        const SizedBox(height: 12),
        const Text('Consult a doctor before starting any new diet.'),
        const SizedBox(height: 16),
        FilledButton(
            onPressed: () => setState(() => screen = Screen.plan),
            child: const Text('Build My Plan')),
      ]);

  bool get _isToday => DateUtils.isSameDay(_selectedDate, DateTime.now());

  String get _selectedDateLabel {
    const weekdays = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    final date = '${weekdays[_selectedDate.weekday - 1]}, '
        '${_selectedDate.day} ${months[_selectedDate.month - 1]} '
        '${_selectedDate.year}';
    return _isToday ? 'Today · $date' : date;
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) {
      setState(() => _selectedDate = DateUtils.dateOnly(picked));
    }
  }

  Widget _dateNavigator() {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.outlineVariant.withAlpha(120)),
      ),
      child: Row(
        children: [
          IconButton.filledTonal(
            tooltip: 'Previous day',
            onPressed: () => setState(
              () => _selectedDate = DateTime(
                _selectedDate.year,
                _selectedDate.month,
                _selectedDate.day - 1,
              ),
            ),
            icon: const Icon(Icons.chevron_left),
          ),
          Expanded(
            child: TextButton.icon(
              onPressed: _pickDate,
              icon: const Icon(Icons.calendar_month_outlined),
              label: Text(
                _selectedDateLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
          ),
          IconButton.filledTonal(
            tooltip: 'Next day',
            onPressed: () => setState(
              () => _selectedDate = DateTime(
                _selectedDate.year,
                _selectedDate.month,
                _selectedDate.day + 1,
              ),
            ),
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
    );
  }

  Widget _plan() {
    final colors = Theme.of(context).colorScheme;
    final calories = plan.fold<double>(0, (sum, meal) => sum + meal.calories);
    final protein = plan.fold<double>(0, (sum, meal) => sum + meal.protein);
    final carbohydrates =
        plan.fold<double>(0, (sum, meal) => sum + meal.carbohydrates);
    final fat = plan.fold<double>(0, (sum, meal) => sum + meal.fat);
    final calorieTarget = _profileCalorieTarget;
    final remainingCalories =
        calorieTarget == null ? null : calorieTarget - calories;

    return _page([
      _dateNavigator(),
      Container(
        decoration: BoxDecoration(
          color: colors.primary,
          borderRadius: BorderRadius.circular(26),
        ),
        child: Stack(
          children: [
            PositionedDirectional(
              top: -36,
              end: -24,
              child: Icon(
                Icons.eco_outlined,
                size: 160,
                color: colors.onPrimary.withAlpha(18),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: colors.onPrimary.withAlpha(30),
                        child: Icon(Icons.local_fire_department_outlined,
                            color: colors.onPrimary, size: 21),
                      ),
                      const SizedBox(width: 11),
                      Expanded(
                        child: Text(
                          _isToday ? 'TODAY’S NUTRITION' : 'DAILY NUTRITION',
                          style:
                              Theme.of(context).textTheme.labelLarge?.copyWith(
                                    color: colors.onPrimary.withAlpha(220),
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1.1,
                                  ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 11, vertical: 6),
                        decoration: BoxDecoration(
                          color: colors.onPrimary.withAlpha(28),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${plan.length} ${plan.length == 1 ? 'meal' : 'meals'}',
                          style:
                              Theme.of(context).textTheme.labelMedium?.copyWith(
                                    color: colors.onPrimary,
                                    fontWeight: FontWeight.w700,
                                  ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        _amount(calories),
                        style:
                            Theme.of(context).textTheme.displaySmall?.copyWith(
                                  color: colors.onPrimary,
                                  fontWeight: FontWeight.w800,
                                  height: 1,
                                ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(left: 9, bottom: 5),
                        child: Text(
                          'kcal logged',
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(color: colors.onPrimary),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      Expanded(
                        child: _macroSummary('Protein', protein, colors),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _macroSummary('Carbs', carbohydrates, colors),
                      ),
                      const SizedBox(width: 8),
                      Expanded(child: _macroSummary('Fat', fat, colors)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      Card(
        elevation: 0,
        color: colors.surfaceContainerLow,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: calorieTarget == null
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Daily calorie goal',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            )),
                    const SizedBox(height: 4),
                    const Text(
                      'Complete your adult profile to see an approximate daily target.',
                    ),
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: TextButton.icon(
                        onPressed: () =>
                            setState(() => screen = Screen.profile),
                        icon: const Icon(Icons.person_outline),
                        label: const Text('Set up profile'),
                      ),
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Daily calorie goal',
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                        Text('Approximate',
                            style: Theme.of(context).textTheme.labelSmall),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          remainingCalories! >= 0
                              ? '${_amount(remainingCalories)} left'
                              : '${_amount(remainingCalories.abs())} over',
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(width: 8),
                        Text('of ${_amount(calorieTarget)} kcal'),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: (calories / calorieTarget).clamp(0.0, 1.0),
                        minHeight: 10,
                        backgroundColor: colors.surfaceContainerHighest,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${_amount(calories)} kcal logged '
                      '${_isToday ? 'today' : 'for this day'}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
        ),
      ),
      const SizedBox(height: 20),
      SizedBox(
        width: double.infinity,
        child: FilledButton.icon(
          onPressed: _planLoading ? null : _chooseMealEntryMethod,
          icon: const Icon(Icons.add),
          label: Text(_isToday ? 'Add food today' : 'Add food for this day'),
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
      ),
      const SizedBox(height: 24),
      Text(
        'Meals (${plan.length})',
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
      ),
      const SizedBox(height: 8),
      if (_planLoading)
        const Card(
          child: Padding(
            padding: EdgeInsets.all(28),
            child: Center(child: CircularProgressIndicator()),
          ),
        )
      else if (plan.isEmpty)
        Card(
          elevation: 0,
          color: colors.surfaceContainerLow,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: Column(
              children: [
                Icon(Icons.restaurant_outlined,
                    size: 30, color: colors.secondary),
                const SizedBox(height: 10),
                Text(
                  'No meals logged for this day',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Add a meal to see your daily nutrition here.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: _planLoading ? null : _chooseMealEntryMethod,
                  icon: const Icon(Icons.add),
                  label: const Text('Add your first meal'),
                ),
              ],
            ),
          ),
        ),
      for (var index = 0; index < plan.length; index++)
        Card(
          elevation: 0,
          color: colors.surfaceContainerLow,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          child: ListTile(
            contentPadding: const EdgeInsetsDirectional.fromSTEB(16, 6, 8, 6),
            title: Text(
              '${plan[index].name}${plan[index].portionGrams == null ? '' : ' · ${_amount(plan[index].portionGrams!)} g'}',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 5),
              child: Text(
                '${_amount(plan[index].calories)} kcal  ·  '
                'P ${_amount(plan[index].protein)} g  ·  '
                'C ${_amount(plan[index].carbohydrates)} g  ·  '
                'F ${_amount(plan[index].fat)} g',
              ),
            ),
            trailing: PopupMenuButton<String>(
              tooltip: 'Meal actions',
              onSelected: _planLoading
                  ? null
                  : (action) {
                      if (action == 'edit') {
                        _openMealForm(index: index);
                      } else if (action == 'delete') {
                        _deleteMeal(index);
                      }
                    },
              itemBuilder: (context) => const [
                PopupMenuItem(
                  value: 'edit',
                  child: ListTile(
                    leading: Icon(Icons.edit_outlined),
                    title: Text('Edit'),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: ListTile(
                    leading: Icon(Icons.delete_outline),
                    title: Text('Delete'),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ],
            ),
          ),
        ),
      const SizedBox(height: 8),
      OutlinedButton.icon(
        onPressed: () => setState(() => screen = Screen.fridge),
        icon: const Icon(Icons.kitchen_outlined),
        label: const Text('Build from my fridge'),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    ]);
  }

  Widget _macroSummary(String label, double value, ColorScheme colors) =>
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: colors.onPrimary.withAlpha(25),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: colors.onPrimary.withAlpha(210),
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              '${_amount(value)} g',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: colors.onPrimary,
                    fontWeight: FontWeight.w800,
                  ),
            ),
          ],
        ),
      );

  Future<void> _searchCommonFoods() async {
    final terms = search.text.trim();
    if (terms.length < 2) {
      setState(() {
        _foodSearchPerformed = true;
        _foodSearchError = 'Enter at least two characters to search.';
        _foodResults = [];
      });
      return;
    }

    setState(() {
      _foodSearching = true;
      _foodSearchPerformed = true;
      _foodSearchError = null;
      _foodResults = [];
    });

    try {
      final products = await _foodData.searchCommonFoods(terms);
      if (!mounted) return;
      setState(() => _foodResults = products);
    } on FoodDataServiceException catch (error) {
      if (!mounted) return;
      setState(() => _foodSearchError = error.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _foodSearchError =
          'Could not reach Open Food Facts. Check your connection. Manual entry is available.');
    } finally {
      if (mounted) setState(() => _foodSearching = false);
    }
  }

  Future<void> _searchBarcode() async {
    setState(() {
      _foodSearching = true;
      _foodSearchPerformed = true;
      _foodSearchError = null;
      _foodResults = [];
    });
    try {
      final products =
          await _foodData.searchPackagedByBarcode(_barcodeController.text);
      if (mounted) setState(() => _foodResults = products);
    } on FoodDataServiceException catch (error) {
      if (mounted) setState(() => _foodSearchError = error.message);
    } catch (_) {
      if (mounted) {
        setState(() => _foodSearchError =
            'Could not reach Open Food Facts. Check your connection. Manual entry is available.');
      }
    } finally {
      if (mounted) setState(() => _foodSearching = false);
    }
  }

  String _per100gSummary(FoodDataResult product) =>
      'Per 100 g · ${_nutritionText(product.calories, 'kcal')} · '
      'P ${_nutritionText(product.protein, 'g')} · '
      'C ${_nutritionText(product.carbohydrates, 'g')} · '
      'F ${_nutritionText(product.fat, 'g')}';

  String _nutritionText(double? value, String unit) =>
      value == null ? 'Not available' : '${_amount(value)} $unit';

  Widget _food() => _page([
        _heading('Food Database', 'Search common foods or packaged products.'),
        Text('Search by name · USDA FoodData Central / Open Food Facts',
            style: Theme.of(context).textTheme.titleSmall),
        TextField(
          controller: search,
          textInputAction: TextInputAction.search,
          onSubmitted: (_) => _searchCommonFoods(),
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search),
            hintText: 'Search foods like apple or rice',
            filled: true,
            fillColor: _nutWhite,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: _pistachioPurple, width: 2),
            ),
            suffixIcon: IconButton(
              tooltip: 'Search foods by name',
              onPressed: _foodSearching ? null : _searchCommonFoods,
              icon: const Icon(Icons.arrow_forward),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text('Packaged products · Open Food Facts API v3',
            style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 4),
        TextField(
          controller: _barcodeController,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.search,
          onSubmitted: (_) => _searchBarcode(),
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.qr_code_2),
            hintText: 'Enter product barcode',
            filled: true,
            fillColor: _nutWhite,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: _pistachioPurple, width: 2),
            ),
            suffixIcon: IconButton(
              tooltip: 'Search barcode',
              onPressed: _foodSearching ? null : _searchBarcode,
              icon: const Icon(Icons.arrow_forward),
            ),
          ),
        ),
        const SizedBox(height: 8),
        const Text(
            'Nutrition is shown per 100 g when available. Choose a result for portion values.'),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: _foodSearching ? null : _openManualMeal,
            icon: const Icon(Icons.edit_outlined),
            label: const Text('Enter food manually'),
          ),
        ),
        const SizedBox(height: 12),
        if (_foodSearching)
          const Padding(
            padding: EdgeInsets.all(28),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (_foodSearchError != null)
          _foodSearchNotice(
            _foodSearchError!,
            actionLabel: 'Enter food manually',
            onAction: _openManualMeal,
          )
        else if (_foodSearchPerformed &&
            _foodResults.isEmpty &&
            _foodSearchError == null)
          _foodSearchNotice(
            'No foods found. You can add this food manually.',
            actionLabel: 'Enter food manually',
            onAction: _openManualMeal,
          )
        else
          for (final product in _foodResults)
            Card(
              elevation: 0,
              color: Theme.of(context).colorScheme.surfaceContainerLow,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              child: ListTile(
                title: Text(product.name),
                subtitle: Text(
                  [
                    if (product.brand != null) product.brand!,
                    _per100gSummary(product),
                    'Source: ${product.source}',
                  ].join('\n'),
                ),
                isThreeLine: true,
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  setState(() {
                    selectedProduct = product;
                    _portionController.text = '100';
                    _portionError = null;
                    previous = Screen.food;
                    screen = Screen.detail;
                  });
                },
              ),
            ),
      ]);

  Widget _foodSearchNotice(
    String message, {
    required String actionLabel,
    required VoidCallback onAction,
  }) =>
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(message),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: onAction,
                icon: const Icon(Icons.edit_outlined),
                label: Text(actionLabel),
              ),
            ],
          ),
        ),
      );

  double? _scaledValue(double? per100g) {
    final grams =
        double.tryParse(_portionController.text.trim().replaceAll(',', '.'));
    if (per100g == null || grams == null || grams <= 0) return null;
    return per100g * grams / 100;
  }

  Widget _nutritionRow(String label, double? value, String unit) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [Text(label), Text(_nutritionText(value, unit))],
        ),
      );

  Widget _detail() {
    final product = selectedProduct;
    if (product == null) {
      return _page([
        const Text('No product selected.'),
        TextButton(
          onPressed: () => setState(() => screen = Screen.food),
          child: const Text('Back to search'),
        ),
      ]);
    }

    final calories = _scaledValue(product.calories);
    final protein = _scaledValue(product.protein);
    final carbohydrates = _scaledValue(product.carbohydrates);
    final fat = _scaledValue(product.fat);
    final portion = double.tryParse(
      _portionController.text.trim().replaceAll(',', '.'),
    );
    final hasMissingNutrition = [
      product.calories,
      product.protein,
      product.carbohydrates,
      product.fat,
    ].any((value) => value == null);

    return _page([
      TextButton.icon(
        onPressed: () => setState(() => screen = previous),
        icon: const Icon(Icons.arrow_back),
        label: const Text('Back to results'),
      ),
      Text(
        product.name,
        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
      ),
      if (product.brand != null) ...[
        const SizedBox(height: 4),
        Text(product.brand!),
      ],
      const SizedBox(height: 4),
      Text(
        'Source: ${product.source}',
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
      ),
      const SizedBox(height: 16),
      _card([
        Text(
          'Nutrition per 100 g',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 8),
        _nutritionRow('Calories', product.calories, 'kcal'),
        _nutritionRow('Protein', product.protein, 'g'),
        _nutritionRow('Carbohydrates', product.carbohydrates, 'g'),
        _nutritionRow('Fat', product.fat, 'g'),
      ]),
      const SizedBox(height: 16),
      TextField(
        controller: _portionController,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        onChanged: (_) => setState(() => _portionError = null),
        decoration: InputDecoration(
          labelText: 'Portion size',
          suffixText: 'g',
          errorText: _portionError,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
      const SizedBox(height: 12),
      _card([
        Text(
          portion != null && portion > 0
              ? 'For ${_amount(portion)} g'
              : 'Nutrition for your portion',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 8),
        _nutritionRow('Calories', calories, 'kcal'),
        _nutritionRow('Protein', protein, 'g'),
        _nutritionRow('Carbohydrates', carbohydrates, 'g'),
        _nutritionRow('Fat', fat, 'g'),
      ]),
      if (hasMissingNutrition) ...[
        const SizedBox(height: 12),
        const Text(
          'Some nutrition values are missing from this food record. Enter them manually to add this food.',
        ),
      ],
      const SizedBox(height: 16),
      SizedBox(
        width: double.infinity,
        child: FilledButton.icon(
          onPressed: _planLoading ? null : _addProductToPlan,
          icon: const Icon(Icons.add),
          label: Text(hasMissingNutrition
              ? 'Complete missing values'
              : 'Add to meal plan'),
        ),
      ),
      if (!hasMissingNutrition) ...[
        const SizedBox(height: 4),
        Center(
          child: TextButton(
            onPressed: _planLoading ? null : _enterProductManually,
            child: const Text('Adjust values manually'),
          ),
        ),
      ],
    ]);
  }

  Future<void> _addProductToPlan() async {
    final product = selectedProduct;
    if (product == null) return;
    final grams = double.tryParse(
      _portionController.text.trim().replaceAll(',', '.'),
    );
    if (grams == null || !grams.isFinite || grams <= 0) {
      setState(() => _portionError = 'Enter a portion greater than 0 g.');
      return;
    }

    final nutrition = <String, double?>{
      'calories':
          product.calories == null ? null : product.calories! * grams / 100,
      'protein':
          product.protein == null ? null : product.protein! * grams / 100,
      'carbohydrates': product.carbohydrates == null
          ? null
          : product.carbohydrates! * grams / 100,
      'fat': product.fat == null ? null : product.fat! * grams / 100,
    };
    final allValuesPresent = nutrition.values.every((value) => value != null);
    if (allValuesPresent) {
      try {
        await _saveMeal(
          MealEntry(
            name: product.name,
            calories: nutrition['calories']!,
            protein: nutrition['protein']!,
            carbohydrates: nutrition['carbohydrates']!,
            fat: nutrition['fat']!,
            portionGrams: grams,
          ),
        );
        if (mounted) setState(() => screen = Screen.plan);
      } catch (_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not save the meal locally.')),
        );
      }
      return;
    }

    await _enterProductManually(nutrition: nutrition, grams: grams);
  }

  Future<void> _enterProductManually({
    Map<String, double?>? nutrition,
    double? grams,
  }) async {
    final saved = await _openMealForm(
      initialName: selectedProduct?.name,
      initialNutrition: nutrition,
      initialPortionGrams: grams,
    );
    if (saved && mounted) setState(() => screen = Screen.plan);
  }

  Future<void> _openManualMeal() async {
    final saved = await _openMealForm();
    if (saved && mounted) setState(() => screen = Screen.plan);
  }

  Future<void> _chooseMealEntryMethod() async {
    final method = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.search),
                title: const Text('Search foods'),
                subtitle: const Text('Find a food by name or barcode'),
                onTap: () => Navigator.pop(context, 'search'),
              ),
              ListTile(
                leading: const Icon(Icons.edit_outlined),
                title: const Text('Enter manually'),
                subtitle: const Text('Add calories and macros yourself'),
                onTap: () => Navigator.pop(context, 'manual'),
              ),
            ],
          ),
        ),
      ),
    );
    if (!mounted || method == null) return;
    if (method == 'search') {
      setState(() => screen = Screen.food);
    } else {
      await _openManualMeal();
    }
  }

  Future<void> _editInventoryItem({InventoryItem? item}) async {
    final result = await showDialog<InventoryItem>(
      context: context,
      builder: (context) => _InventoryItemDialog(item: item),
    );
    if (result == null || !mounted) return;

    final originalIndex = item == null ? -1 : inventory.indexOf(item);
    setState(() {
      if (originalIndex >= 0) {
        inventory[originalIndex] = result;
      } else {
        inventory.add(result);
      }
    });
    if (!await _persistWorkspace() && mounted) {
      setState(() {
        if (item == null) {
          inventory.removeWhere((entry) => entry.id == result.id);
        } else if (originalIndex >= 0) {
          inventory[originalIndex] = item;
        }
      });
    }
  }

  Future<void> _deleteInventoryItem(InventoryItem item) async {
    final index = inventory.indexOf(item);
    if (index < 0) return;
    setState(() => inventory.removeAt(index));
    if (!await _persistWorkspace() && mounted) {
      setState(() => inventory.insert(index, item));
    }
  }

  List<InventoryItem> get _sortedInventory {
    final items = inventory.toList();
    items.sort((a, b) {
      final aDate = a.expirationDate;
      final bDate = b.expirationDate;
      if (aDate == null) return bDate == null ? a.name.compareTo(b.name) : 1;
      if (bDate == null) return -1;
      final dateOrder =
          DateUtils.dateOnly(aDate).compareTo(DateUtils.dateOnly(bDate));
      return dateOrder == 0 ? a.name.compareTo(b.name) : dateOrder;
    });
    return items;
  }

  String _expirationLabel(DateTime? expirationDate) {
    if (expirationDate == null) return 'Expiration date not set';
    final today = DateUtils.dateOnly(DateTime.now());
    final expiration = DateUtils.dateOnly(expirationDate);
    final days = expiration.difference(today).inDays;
    final date = MaterialLocalizations.of(context).formatMediumDate(expiration);
    if (days < 0) {
      return 'Expired ${-days} day${days == -1 ? '' : 's'} ago · $date';
    }
    if (days == 0) return 'Expires today · $date';
    if (days == 1) return 'Expires tomorrow · $date';
    return 'Expires in $days days · $date';
  }

  Color? _inventoryIconColor(InventoryItem item) {
    final expirationDate = item.expirationDate;
    if (expirationDate == null) return null;
    final days = DateUtils.dateOnly(expirationDate)
        .difference(DateUtils.dateOnly(DateTime.now()))
        .inDays;
    if (days < 0) return Theme.of(context).colorScheme.error;
    if (days <= 3) return Theme.of(context).colorScheme.tertiary;
    return null;
  }

  List<FridgeMealSuggestion> _fridgeMealSuggestions() {
    final items = _sortedInventory;
    if (items.isEmpty) return const [];
    final suggestions = <FridgeMealSuggestion>[];
    if (items.length == 1) {
      suggestions.add(FridgeMealSuggestion(
        name: 'Use ${items.first.name}',
        ingredients: [items.first],
      ));
      return suggestions;
    }

    for (var i = 0; i < items.length && suggestions.length < 6; i++) {
      for (var j = i + 1; j < items.length && suggestions.length < 6; j++) {
        final pair = [items[i], items[j]];
        suggestions.add(FridgeMealSuggestion(
          name: _fridgeMealName(pair),
          ingredients: pair,
        ));
      }
    }
    return suggestions;
  }

  String _fridgeMealName(List<InventoryItem> ingredients) {
    bool has(RegExp pattern) =>
        ingredients.any((item) => pattern.hasMatch(item.name.toLowerCase()));
    final hasEggs = has(RegExp(r'\b(egg|eggs)\b'));
    final hasFruit = has(RegExp(
      r'\b(apple|banana|berry|berries|orange|pear|peach|grape|fruit)\b',
    ));
    final hasVegetables = has(RegExp(
      r'\b(tomato|cucumber|pepper|lettuce|spinach|carrot|broccoli|vegetable)\b',
    ));
    final hasDairy = has(RegExp(r'\b(yogurt|yoghurt|milk|cheese|curd)\b'));
    final hasGrain = has(RegExp(r'\b(oat|oats|rice|quinoa|cereal)\b'));
    final hasProtein = has(RegExp(
      r'\b(chicken|turkey|beef|pork|tofu|fish|salmon|tuna|bean|beans|lentil)\b',
    ));

    if (hasFruit && hasDairy) return 'Fruit and dairy bowl';
    if (hasEggs && hasVegetables) return 'Eggs with vegetables';
    if (hasGrain && hasDairy) return 'Grain and dairy bowl';
    if (hasProtein && hasVegetables) return 'Protein with vegetables';
    if (hasVegetables) return 'Vegetable plate';
    return ingredients.map((item) => item.name).join(' + ');
  }

  Future<void> _showFridgeMealSuggestions() async {
    final suggestions = _fridgeMealSuggestions();
    if (suggestions.isEmpty) return;
    final suggestion = await showModalBottomSheet<FridgeMealSuggestion>(
      context: context,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Meals from your fridge',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 4),
              const Text('Every idea uses only the products listed below.'),
              const SizedBox(height: 12),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.65,
                ),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: suggestions.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 4),
                  itemBuilder: (context, index) {
                    final option = suggestions[index];
                    return Card(
                      elevation: 0,
                      child: ListTile(
                        title: Text(option.name),
                        subtitle: Text(
                          'Uses: ${option.ingredients.map((item) => item.name).join(', ')}',
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.pop(context, option),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (suggestion == null || !mounted) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(suggestion.name),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('This idea uses only these products:'),
            const SizedBox(height: 8),
            for (final ingredient in suggestion.ingredients)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text('• ${ingredient.name}'),
              ),
            const SizedBox(height: 8),
            const Text(
              'No extra ingredients or nutrition values are assumed. Enter the nutrition for your portion manually before saving it to today’s plan.',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Back'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Choose this meal'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final usedProducts =
        suggestion.ingredients.map((item) => item.name).join(', ');
    final saved = await _openMealForm(
      initialName: '${suggestion.name} ($usedProducts)',
    );
    if (saved && mounted) setState(() => screen = Screen.plan);
  }

  Widget _fridge() => _page([
        _heading('My Fridge', 'Track quantities and expiration dates.'),
        FilledButton.icon(
          onPressed: () => _editInventoryItem(),
          icon: const Icon(Icons.add),
          label: const Text('Add product'),
        ),
        const SizedBox(height: 12),
        Text('Products (${inventory.length})'),
        if (inventory.isEmpty)
          _card([
            const Icon(Icons.kitchen_outlined, size: 32),
            const Text('Your fridge is empty. Add a product to get started.'),
          ])
        else
          for (final item in _sortedInventory)
            Card(
              elevation: 0,
              color: Theme.of(context).colorScheme.surfaceContainerLow,
              child: ListTile(
                leading: Icon(
                  Icons.kitchen_outlined,
                  color: _inventoryIconColor(item),
                ),
                title: Text(item.name),
                subtitle: Text(
                  'Quantity: ${item.quantity ?? 'Not entered'}\n'
                  '${_expirationLabel(item.expirationDate)}',
                ),
                isThreeLine: true,
                onTap: () => _editInventoryItem(item: item),
                trailing: PopupMenuButton<String>(
                  tooltip: 'Product actions',
                  onSelected: (action) {
                    if (action == 'edit') {
                      _editInventoryItem(item: item);
                    } else if (action == 'delete') {
                      _deleteInventoryItem(item);
                    }
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(value: 'edit', child: Text('Edit')),
                    PopupMenuItem(value: 'delete', child: Text('Delete')),
                  ],
                ),
              ),
            ),
        const SizedBox(height: 8),
        FilledButton(
          onPressed: inventory.isEmpty ? null : _showFridgeMealSuggestions,
          child: const Text('Build My Plan'),
        ),
      ]);

  Future<void> _logTrainingEntry() async {
    final entry = await showDialog<TrainingEntry>(
      context: context,
      builder: (context) => const _TrainingEntryDialog(),
    );
    if (entry == null || !mounted) return;
    setState(() => trainingEntries.add(entry));
    if (!await _persistWorkspace() && mounted) {
      setState(
          () => trainingEntries.removeWhere((item) => item.id == entry.id));
    }
  }

  Future<void> _deleteTrainingEntry(TrainingEntry entry) async {
    final index = trainingEntries.indexOf(entry);
    if (index < 0) return;
    setState(() => trainingEntries.removeAt(index));
    if (!await _persistWorkspace() && mounted) {
      setState(() => trainingEntries.insert(index, entry));
    }
  }

  Future<void> _deleteLegacyTrainingEntry(int index) async {
    if (index < 0 || index >= legacyTrainingEntries.length) return;
    final entry = legacyTrainingEntries.removeAt(index);
    setState(() {});
    if (!await _persistWorkspace() && mounted) {
      setState(() => legacyTrainingEntries.insert(index, entry));
    }
  }

  Widget _training() {
    final entries = trainingEntries.toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    return _page([
      _heading('Training Journal', 'Record exercises, sets, reps, and load.'),
      _card([
        const Text(
          'Training entries are saved on this device. No original training backend was included in the export.',
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: _logTrainingEntry,
          icon: const Icon(Icons.add),
          label: const Text('Log exercise'),
        ),
        if (entries.isEmpty && legacyTrainingEntries.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 16),
            child: Text('No training entries yet.'),
          ),
        for (final entry in entries)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(entry.exercise),
            subtitle: Text(
              '${entry.sets} sets × ${entry.reps} reps'
              '${entry.weightKg == null ? '' : ' · ${_amount(entry.weightKg!)} kg'}'
              ' · ${MaterialLocalizations.of(context).formatMediumDate(entry.date)}',
            ),
            trailing: IconButton(
              tooltip: 'Delete training entry',
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _deleteTrainingEntry(entry),
            ),
          ),
        for (final (index, item) in legacyTrainingEntries.indexed)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(item),
            subtitle: const Text('Older entry · exercise details not recorded'),
            trailing: IconButton(
              tooltip: 'Delete older training entry',
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _deleteLegacyTrainingEntry(index),
            ),
          ),
      ]),
    ]);
  }

  List<MapEntry<DateTime, double>> get _dailyCalories {
    final firstDay = DateUtils.dateOnly(DateTime.now())
        .subtract(Duration(days: _progressRangeDays - 1));
    final days = _plans.entries
        .where((entry) => entry.value.isNotEmpty)
        .map((entry) {
          final date = DateTime.tryParse(entry.key);
          if (date == null) return null;
          final total = entry.value.fold<double>(
            0,
            (sum, meal) => sum + meal.calories,
          );
          return MapEntry(DateUtils.dateOnly(date), total);
        })
        .whereType<MapEntry<DateTime, double>>()
        .where((day) => _progressRangeDays == 0 || !day.key.isBefore(firstDay))
        .toList();
    days.sort((a, b) => b.key.compareTo(a.key));
    return days;
  }

  List<WeightEntry> get _sortedWeights {
    final entries = weights.toList();
    entries.sort((a, b) {
      if (a.date == null) return b.date == null ? 0 : 1;
      if (b.date == null) return -1;
      return b.date!.compareTo(a.date!);
    });
    return entries;
  }

  Future<void> _logWeight() async {
    final entry = await showDialog<WeightEntry>(
      context: context,
      builder: (context) => const _WeightEntryDialog(),
    );
    if (entry == null || !mounted) return;
    setState(() => weights.add(entry));
    if (!await _persistWorkspace() && mounted) {
      setState(() => weights.removeWhere((item) => item.id == entry.id));
    }
  }

  Future<void> _deleteWeight(WeightEntry entry) async {
    final index = weights.indexOf(entry);
    if (index < 0) return;
    setState(() => weights.removeAt(index));
    if (!await _persistWorkspace() && mounted) {
      setState(() => weights.insert(index, entry));
    }
  }

  Widget _progress() {
    final dailyCalories = _dailyCalories;
    final maximumCalories = dailyCalories.fold<double>(
      0,
      (maximum, day) => day.value > maximum ? day.value : maximum,
    );
    final sortedWeights = _sortedWeights;

    return _page([
      _heading(
          'Progress & Trends', 'Review your saved meal and weight records.'),
      _card([
        Row(
          children: [
            Expanded(
              child: Text('Calories by day',
                  style: Theme.of(context).textTheme.titleMedium),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SegmentedButton<int>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(value: 7, label: Text('7 days')),
            ButtonSegment(value: 30, label: Text('30 days')),
            ButtonSegment(value: 0, label: Text('All time')),
          ],
          selected: {_progressRangeDays},
          onSelectionChanged: (selection) {
            setState(() => _progressRangeDays = selection.first);
          },
        ),
        const SizedBox(height: 8),
        if (_planLoading)
          const Center(child: CircularProgressIndicator())
        else if (dailyCalories.isEmpty)
          Text(_progressRangeDays == 0
              ? 'No meal records yet. Add meals in Plan to see calories by day.'
              : 'No meal records in this period. Add meals in Plan to see calories by day.')
        else ...[
          const Text('Only days with saved meals are shown.'),
          if (dailyCalories.length < 2)
            const Padding(
              padding: EdgeInsets.only(top: 6),
              child: Text(
                'Add meals on another day to compare daily calorie records.',
              ),
            ),
          const SizedBox(height: 8),
          for (final day in dailyCalories) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(MaterialLocalizations.of(context)
                    .formatMediumDate(day.key)),
                Text('${_amount(day.value)} kcal'),
              ],
            ),
            const SizedBox(height: 4),
            LinearProgressIndicator(
              value: maximumCalories > 0
                  ? (day.value / maximumCalories).clamp(0.0, 1.0)
                  : 0,
              minHeight: 8,
            ),
            const SizedBox(height: 12),
          ],
        ],
      ]),
      const SizedBox(height: 12),
      _card([
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text('Weight history',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium),
            ),
            FilledButton.tonalIcon(
              onPressed: _logWeight,
              icon: const Icon(Icons.add),
              label: const Text('Log weight'),
            ),
          ],
        ),
        if (sortedWeights.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 12),
            child: Text('No weight records yet. Add a dated measurement.'),
          )
        else ...[
          if (sortedWeights.length < 2)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text(
                'Add another dated measurement to see how your weight changes.',
              ),
            ),
          for (final entry in sortedWeights)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('${_amount(entry.kilograms)} kg'),
              subtitle: Text(
                entry.date == null
                    ? 'Date not recorded in this older entry'
                    : MaterialLocalizations.of(context)
                        .formatMediumDate(entry.date!),
              ),
              trailing: IconButton(
                tooltip: 'Delete weight record',
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _deleteWeight(entry),
              ),
            ),
        ],
      ]),
    ]);
  }

  double? _positiveNumber(String value) {
    final number = double.tryParse(value.trim().replaceAll(',', '.'));
    return number != null && number.isFinite && number > 0 ? number : null;
  }

  int? get _profileAge => _birthDate == null ? null : calculateAge(_birthDate!);

  double? get _profileBmr {
    final age = _profileAge;
    if (age == null || age < 18 || _heightCm == null || _weightKg == null) {
      return null;
    }
    if (_gender != 'male' && _gender != 'female') return null;
    return calculateBMR(_weightKg!, _heightCm!, age, _gender == 'male');
  }

  double? get _profileMaintenance {
    final bmr = _profileBmr;
    final factor =
        _activityLevel == null ? null : _activityFactors[_activityLevel];
    return bmr == null || factor == null
        ? null
        : calculateMaintenanceCalories(bmr, factor);
  }

  double? get _profileCalorieTarget {
    final maintenance = _profileMaintenance;
    if (maintenance == null) return null;
    final goalType = switch (goal) {
      'Lose Fat' => 'fatLoss',
      'Build Muscle' => 'muscleGain',
      _ => 'maintenance',
    };
    final adjustment = calculateGoalAdjustment(maintenance, goalType);
    return calculateCalorieTarget(maintenance, adjustment);
  }

  String _birthDateLabel() {
    final date = _birthDate;
    if (date == null) return 'Choose date of birth';
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  Future<void> _chooseBirthDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final selected = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? today,
      firstDate: DateTime(1900),
      lastDate: today,
      helpText: 'Select date of birth',
    );
    if (selected == null || !mounted) return;
    setState(() => _birthDate = DateUtils.dateOnly(selected));
  }

  Future<void> _saveProfile() async {
    if (!(_profileFormKey.currentState?.validate() ?? false)) return;
    final saved = await _persistWorkspace();
    if (saved && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile saved on this device.')),
      );
    }
  }

  Future<void> _openAccountAccess() async {
    if (Firebase.apps.isEmpty) return;
    final credentials = await showDialog<_AccountCredentials>(
      context: context,
      builder: (context) => const _AccountAccessDialog(),
    );
    if (credentials == null || !mounted) return;
    try {
      final auth = FirebaseAuth.instance;
      final current = auth.currentUser;
      if (credentials.create && current?.isAnonymous == true) {
        await current!.linkWithCredential(EmailAuthProvider.credential(
          email: credentials.email,
          password: credentials.password,
        ));
      } else if (credentials.create) {
        await auth.createUserWithEmailAndPassword(
          email: credentials.email,
          password: credentials.password,
        );
      } else {
        await auth.signInWithEmailAndPassword(
          email: credentials.email,
          password: credentials.password,
        );
      }
      await _syncAccountData(userInitiated: true);
    } on FirebaseAuthException catch (error) {
      final message = switch (error.code) {
        'email-already-in-use' ||
        'credential-already-in-use' =>
          'This email already has an account. Sign in to that account.',
        'weak-password' => 'Choose a password with at least 6 characters.',
        'invalid-email' => 'Enter a valid email address.',
        'invalid-credential' ||
        'wrong-password' ||
        'user-not-found' =>
          'Email or password is incorrect.',
        'operation-not-allowed' =>
          'Email and password sign-in is disabled in Firebase Authentication.',
        _ =>
          'Could not access the account. Check your connection and try again.',
      };
      _setSyncMessage(message);
    } catch (_) {
      _setSyncMessage(
          'Could not connect to Firebase. Your local data remains saved.');
    }
  }

  Future<void> _signOutOfCloud() async {
    await FirebaseAuth.instance.signOut();
    _setSyncMessage('Signed out. Your data remains on this device.');
  }

  String? _validateProfileNumber(String? value) {
    if ((value ?? '').trim().isEmpty) return null;
    if (_positiveNumber(value!) == null) return 'Enter a value greater than 0.';
    return null;
  }

  Widget _profile() {
    final age = _profileAge;
    final bmr = _profileBmr;
    final maintenance = _profileMaintenance;
    final calorieTarget = _profileCalorieTarget;
    final estimatesReady = calorieTarget != null;

    return _page([
      _heading(
        'Profile & Goals',
        'Set your details to see approximate daily calorie goals.',
      ),
      _accountSyncCard(),
      const SizedBox(height: 12),
      Form(
        key: _profileFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _card([
              const Text('Your details',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _chooseBirthDate,
                icon: const Icon(Icons.calendar_month_outlined),
                label: Text(_birthDateLabel()),
              ),
              if (age != null) Text('Age: $age years'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _profileHeightController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Height',
                  suffixText: 'cm',
                ),
                validator: _validateProfileNumber,
                onChanged: (value) => setState(() {
                  _heightCm = _positiveNumber(value);
                }),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _profileWeightController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Weight',
                  suffixText: 'kg',
                ),
                validator: _validateProfileNumber,
                onChanged: (value) => setState(() {
                  _weightKg = _positiveNumber(value);
                }),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                key: ValueKey('gender-$_gender'),
                initialValue: _gender,
                decoration: const InputDecoration(labelText: 'Gender'),
                items: const [
                  DropdownMenuItem(value: 'male', child: Text('Male')),
                  DropdownMenuItem(value: 'female', child: Text('Female')),
                  DropdownMenuItem(
                    value: 'unspecified',
                    child: Text('Prefer not to say'),
                  ),
                ],
                onChanged: (value) => setState(() => _gender = value),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                key: ValueKey('activity-$_activityLevel'),
                initialValue: _activityLevel,
                decoration: const InputDecoration(labelText: 'Activity'),
                items: [
                  for (final entry in _activityLabels.entries)
                    DropdownMenuItem(
                      value: entry.key,
                      child: Text(entry.value),
                    ),
                ],
                onChanged: (value) => setState(() => _activityLevel = value),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                key: ValueKey('goal-$goal'),
                initialValue: goal,
                decoration: const InputDecoration(labelText: 'Goal'),
                items: [
                  for (final option in _goalOptions)
                    DropdownMenuItem(value: option, child: Text(option)),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => goal = value);
                },
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _saveProfile,
                icon: const Icon(Icons.save_outlined),
                label: const Text('Save profile'),
              ),
            ]),
          ],
        ),
      ),
      const SizedBox(height: 12),
      _card([
        const Text('Approximate daily targets',
            style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        const Text('Estimates only; actual energy needs can differ.'),
        if (age != null && age < 18) ...[
          const SizedBox(height: 8),
          const Text(
            'The current calorie equation is intended for adults, so estimates are not shown under age 18.',
          ),
        ] else if (age == null ||
            _heightCm == null ||
            _weightKg == null ||
            (_gender != 'male' && _gender != 'female') ||
            _activityLevel == null) ...[
          const SizedBox(height: 8),
          const Text(
            'Add date of birth, height, weight, gender, and activity to calculate these estimates.',
          ),
        ] else if (estimatesReady) ...[
          const SizedBox(height: 8),
          _nutritionRow('Age', age.toDouble(), 'years'),
          _nutritionRow('BMR', bmr, 'kcal/day'),
          _nutritionRow('Maintenance', maintenance, 'kcal/day'),
          _nutritionRow('Calorie goal', calorieTarget, 'kcal/day'),
        ],
        const SizedBox(height: 8),
        const Text(
          'Protein and fat goals are not shown because their coefficients are not configured.',
        ),
      ]),
      const SizedBox(height: 12),
      _card([
        Text('Dietary pattern: $diet'),
        Text(
          'Allergy exclusions: ${allergies.isEmpty ? 'None selected' : allergies.join(', ')}',
        ),
        TextButton(
          onPressed: () => setState(() => screen = Screen.onboarding),
          child: const Text('Review dietary preferences'),
        ),
      ]),
    ]);
  }

  Widget _accountSyncCard() {
    final configured = Firebase.apps.isNotEmpty;
    final user = configured ? FirebaseAuth.instance.currentUser : null;
    return _card([
      const Text('Private backup & sync',
          style: TextStyle(fontWeight: FontWeight.bold)),
      const SizedBox(height: 6),
      Text(configured
          ? (user != null && !user.isAnonymous
              ? 'Signed in as ${user.email ?? 'your account'}.'
              : 'Sign in with email to back up meals, fridge, profile and weight.')
          : 'Firebase client configuration is not present. Your data is currently stored on this device.'),
      const SizedBox(height: 6),
      Text(_cloudSyncMessage, style: Theme.of(context).textTheme.bodySmall),
      if (configured) ...[
        const SizedBox(height: 10),
        Wrap(spacing: 8, runSpacing: 8, children: [
          if (user == null || user.isAnonymous)
            OutlinedButton.icon(
                onPressed: _openAccountAccess,
                icon: const Icon(Icons.cloud_upload_outlined),
                label: const Text('Sign in / create account'))
          else ...[
            FilledButton.icon(
                onPressed: _cloudSyncing
                    ? null
                    : () => _syncAccountData(userInitiated: true),
                icon: _cloudSyncing
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.sync),
                label: Text(_cloudSyncing ? 'Syncing…' : 'Sync now')),
            TextButton(
                onPressed: _signOutOfCloud, child: const Text('Sign out')),
          ],
        ]),
      ],
    ]);
  }
}

class _MealFormDialog extends StatefulWidget {
  const _MealFormDialog({
    this.meal,
    this.initialName,
    this.initialNutrition,
    this.initialPortionGrams,
  });

  final MealEntry? meal;
  final String? initialName;
  final Map<String, double?>? initialNutrition;
  final double? initialPortionGrams;

  @override
  State<_MealFormDialog> createState() => _MealFormDialogState();
}

class _MealFormDialogState extends State<_MealFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _caloriesController;
  late final TextEditingController _proteinController;
  late final TextEditingController _carbohydratesController;
  late final TextEditingController _fatController;
  late final TextEditingController _portionController;

  @override
  void initState() {
    super.initState();
    final meal = widget.meal;
    String initialValue(String key, double? existingValue) {
      final value = existingValue ?? widget.initialNutrition?[key];
      return value == null ? '' : _format(value);
    }

    _nameController = TextEditingController(
      text: meal?.name ?? widget.initialName ?? '',
    );
    _caloriesController = TextEditingController(
      text: initialValue('calories', meal?.calories),
    );
    _proteinController = TextEditingController(
      text: initialValue('protein', meal?.protein),
    );
    _carbohydratesController = TextEditingController(
      text: initialValue('carbohydrates', meal?.carbohydrates),
    );
    _fatController = TextEditingController(
      text: initialValue('fat', meal?.fat),
    );
    final portionGrams = meal?.portionGrams ?? widget.initialPortionGrams;
    _portionController = TextEditingController(
      text: portionGrams == null ? '' : _format(portionGrams),
    );
  }

  String _format(double value) => value == value.roundToDouble()
      ? value.toStringAsFixed(0)
      : value.toString();

  @override
  void dispose() {
    _nameController.dispose();
    _caloriesController.dispose();
    _proteinController.dispose();
    _carbohydratesController.dispose();
    _fatController.dispose();
    _portionController.dispose();
    super.dispose();
  }

  String? _requiredNumber(String? value) {
    final number = double.tryParse((value ?? '').trim().replaceAll(',', '.'));
    if (number == null || !number.isFinite) return 'Enter a number';
    if (number < 0) return 'Enter zero or a positive number';
    return null;
  }

  String? _validateOptionalPortion(String? value) {
    if ((value ?? '').trim().isEmpty) return null;
    final number = double.tryParse(value!.trim().replaceAll(',', '.'));
    if (number == null || !number.isFinite || number <= 0) {
      return 'Enter a portion greater than 0 g';
    }
    return null;
  }

  double _number(TextEditingController controller) =>
      double.parse(controller.text.trim().replaceAll(',', '.'));

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      MealEntry(
        name: _nameController.text.trim(),
        calories: _number(_caloriesController),
        protein: _number(_proteinController),
        carbohydrates: _number(_carbohydratesController),
        fat: _number(_fatController),
        portionGrams: double.tryParse(
          _portionController.text.trim().replaceAll(',', '.'),
        ),
      ),
    );
  }

  Widget _numberField({
    required String label,
    required TextEditingController controller,
  }) =>
      TextFormField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(labelText: label),
        validator: _requiredNumber,
      );

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(widget.meal == null ? 'Add meal' : 'Edit meal'),
        content: SizedBox(
          width: 420,
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: _nameController,
                    autofocus: true,
                    decoration: const InputDecoration(labelText: 'Food name'),
                    validator: (value) => (value ?? '').trim().isEmpty
                        ? 'Enter a food name'
                        : null,
                  ),
                  TextFormField(
                    controller: _portionController,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Portion size (g, optional)',
                    ),
                    validator: _validateOptionalPortion,
                  ),
                  _numberField(
                    label: 'Calories (kcal)',
                    controller: _caloriesController,
                  ),
                  _numberField(
                    label: 'Protein (g)',
                    controller: _proteinController,
                  ),
                  _numberField(
                    label: 'Carbohydrates (g)',
                    controller: _carbohydratesController,
                  ),
                  _numberField(
                    label: 'Fat (g)',
                    controller: _fatController,
                  ),
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: _submit,
            child: const Text('Save meal'),
          ),
        ],
      );
}

class _InventoryItemDialog extends StatefulWidget {
  const _InventoryItemDialog({this.item});

  final InventoryItem? item;

  @override
  State<_InventoryItemDialog> createState() => _InventoryItemDialogState();
}

class _InventoryItemDialogState extends State<_InventoryItemDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _quantityController;
  DateTime? _expirationDate;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.item?.name ?? '');
    _quantityController =
        TextEditingController(text: widget.item?.quantity ?? '');
    _expirationDate = widget.item?.expirationDate;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  Future<void> _chooseExpirationDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final date = await showDatePicker(
      context: context,
      initialDate: _expirationDate ?? today,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      helpText: 'Choose expiration date',
    );
    if (date != null) {
      setState(() => _expirationDate = DateUtils.dateOnly(date));
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final item = widget.item;
    Navigator.pop(
      context,
      InventoryItem(
        id: item?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
        name: _nameController.text.trim(),
        quantity: _quantityController.text.trim(),
        expirationDate: _expirationDate,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(widget.item == null ? 'Add product' : 'Edit product'),
        content: SizedBox(
          width: 420,
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _nameController,
                  autofocus: true,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(labelText: 'Product name'),
                  validator: (value) => (value ?? '').trim().isEmpty
                      ? 'Enter a product name'
                      : null,
                ),
                TextFormField(
                  controller: _quantityController,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Quantity',
                    hintText: 'For example, 2 packs or 500 g',
                  ),
                  validator: (value) => (value ?? '').trim().isEmpty
                      ? 'Enter the quantity'
                      : null,
                ),
                const SizedBox(height: 12),
                FormField<DateTime>(
                  initialValue: _expirationDate,
                  validator: (_) => _expirationDate == null
                      ? 'Choose an expiration date'
                      : null,
                  builder: (field) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      InkWell(
                        onTap: () async {
                          await _chooseExpirationDate();
                          field.didChange(_expirationDate);
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: InputDecorator(
                          decoration: InputDecoration(
                            labelText: 'Expiration date',
                            errorText: field.errorText,
                            border: const OutlineInputBorder(),
                            suffixIcon: const Icon(Icons.calendar_today),
                          ),
                          child: Text(
                            _expirationDate == null
                                ? 'Choose a date'
                                : MaterialLocalizations.of(context)
                                    .formatMediumDate(_expirationDate!),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: _submit,
            child: const Text('Save product'),
          ),
        ],
      );
}

class _AccountCredentials {
  const _AccountCredentials(this.email, this.password, this.create);
  final String email;
  final String password;
  final bool create;
}

class _AccountAccessDialog extends StatefulWidget {
  const _AccountAccessDialog();
  @override
  State<_AccountAccessDialog> createState() => _AccountAccessDialogState();
}

class _AccountAccessDialogState extends State<_AccountAccessDialog> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _create = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(_create ? 'Create sync account' : 'Sign in'),
        content: SizedBox(
          width: 400,
          child: Form(
            key: _formKey,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  decoration: const InputDecoration(labelText: 'Email'),
                  validator: (value) => (value ?? '').contains('@')
                      ? null
                      : 'Enter a valid email.'),
              TextFormField(
                  controller: _password,
                  obscureText: true,
                  autofillHints: [
                    _create ? AutofillHints.newPassword : AutofillHints.password
                  ],
                  decoration: const InputDecoration(labelText: 'Password'),
                  validator: (value) => (value ?? '').length >= 6
                      ? null
                      : 'Use at least 6 characters.'),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Create a new account'),
                value: _create,
                onChanged: (value) => setState(() => _create = value),
              ),
            ]),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () {
                if (!(_formKey.currentState?.validate() ?? false)) return;
                Navigator.pop(
                    context,
                    _AccountCredentials(
                        _email.text.trim(), _password.text, _create));
              },
              child: Text(_create ? 'Create account' : 'Sign in')),
        ],
      );
}

class _TrainingEntryDialog extends StatefulWidget {
  const _TrainingEntryDialog();

  @override
  State<_TrainingEntryDialog> createState() => _TrainingEntryDialogState();
}

class _TrainingEntryDialogState extends State<_TrainingEntryDialog> {
  final _formKey = GlobalKey<FormState>();
  final _exerciseController = TextEditingController();
  final _setsController = TextEditingController(text: '3');
  final _repsController = TextEditingController(text: '10');
  final _weightController = TextEditingController();
  DateTime _date = DateUtils.dateOnly(DateTime.now());

  @override
  void dispose() {
    _exerciseController.dispose();
    _setsController.dispose();
    _repsController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  Future<void> _chooseDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      helpText: 'Choose training date',
    );
    if (picked != null) setState(() => _date = DateUtils.dateOnly(picked));
  }

  String? _positiveInteger(String? value) {
    final parsed = int.tryParse((value ?? '').trim());
    return parsed == null || parsed <= 0
        ? 'Enter a whole number above 0.'
        : null;
  }

  String? _optionalWeight(String? value) {
    if ((value ?? '').trim().isEmpty) return null;
    final parsed = double.tryParse(value!.trim().replaceAll(',', '.'));
    return parsed == null || !parsed.isFinite || parsed < 0
        ? 'Enter 0 or a positive weight.'
        : null;
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final weightText = _weightController.text.trim().replaceAll(',', '.');
    Navigator.pop(
      context,
      TrainingEntry(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        exercise: _exerciseController.text.trim(),
        sets: int.parse(_setsController.text.trim()),
        reps: int.parse(_repsController.text.trim()),
        date: _date,
        weightKg: weightText.isEmpty ? null : double.parse(weightText),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Log exercise'),
        content: SizedBox(
          width: 420,
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: _exerciseController,
                    autofocus: true,
                    decoration: const InputDecoration(labelText: 'Exercise'),
                    validator: (value) => (value ?? '').trim().isEmpty
                        ? 'Enter an exercise name.'
                        : null,
                  ),
                  const SizedBox(height: 8),
                  Row(children: [
                    Expanded(
                      child: TextFormField(
                        controller: _setsController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Sets'),
                        validator: _positiveInteger,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _repsController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Reps'),
                        validator: _positiveInteger,
                      ),
                    ),
                  ]),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _weightController,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Weight (optional)',
                      suffixText: 'kg',
                    ),
                    validator: _optionalWeight,
                  ),
                  const SizedBox(height: 12),
                  InkWell(
                    onTap: _chooseDate,
                    borderRadius: BorderRadius.circular(12),
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Training date',
                        border: OutlineInputBorder(),
                        suffixIcon: Icon(Icons.calendar_today),
                      ),
                      child: Text(
                        MaterialLocalizations.of(context)
                            .formatMediumDate(_date),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(onPressed: _save, child: const Text('Save exercise')),
        ],
      );
}

class _WeightEntryDialog extends StatefulWidget {
  const _WeightEntryDialog();

  @override
  State<_WeightEntryDialog> createState() => _WeightEntryDialogState();
}

class _WeightEntryDialogState extends State<_WeightEntryDialog> {
  final _formKey = GlobalKey<FormState>();
  final _weightController = TextEditingController();
  DateTime _date = DateUtils.dateOnly(DateTime.now());

  @override
  void dispose() {
    _weightController.dispose();
    super.dispose();
  }

  Future<void> _chooseDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      helpText: 'Choose measurement date',
    );
    if (picked != null) setState(() => _date = DateUtils.dateOnly(picked));
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final value = double.parse(
      _weightController.text.trim().replaceAll(',', '.'),
    );
    Navigator.pop(
      context,
      WeightEntry(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        kilograms: value,
        date: _date,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Log weight'),
        content: SizedBox(
          width: 420,
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _weightController,
                  autofocus: true,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Weight',
                    suffixText: 'kg',
                  ),
                  validator: (value) {
                    final number = double.tryParse(
                      (value ?? '').trim().replaceAll(',', '.'),
                    );
                    if (number == null || !number.isFinite || number <= 0) {
                      return 'Enter a valid weight greater than 0 kg.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                InkWell(
                  onTap: _chooseDate,
                  borderRadius: BorderRadius.circular(12),
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Measurement date',
                      border: OutlineInputBorder(),
                      suffixIcon: Icon(Icons.calendar_today),
                    ),
                    child: Text(
                      MaterialLocalizations.of(context).formatMediumDate(_date),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(onPressed: _save, child: const Text('Save')),
        ],
      );
}
