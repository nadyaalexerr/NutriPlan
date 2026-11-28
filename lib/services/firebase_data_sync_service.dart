import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseDataSnapshot {
  const FirebaseDataSnapshot({
    this.workspace,
    this.workspaceUpdatedAt,
    this.mealPlans = const {},
    this.mealPlanUpdatedAt = const {},
  });

  final Map<String, dynamic>? workspace;
  final String? workspaceUpdatedAt;
  final Map<String, List<Map<String, dynamic>>> mealPlans;
  final Map<String, String> mealPlanUpdatedAt;

  bool get hasData =>
      workspace != null || mealPlans.values.any((meals) => meals.isNotEmpty);
}

class FirebaseDataSyncService {
  FirebaseDataSyncService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _userCollection(String uid) =>
      _firestore.collection('users').doc(uid).collection('private');

  CollectionReference<Map<String, dynamic>> _mealPlanCollection(String uid) =>
      _firestore.collection('users').doc(uid).collection('mealPlans');

  CollectionReference<Map<String, dynamic>> _backupCollection(String uid) =>
      _firestore.collection('users').doc(uid).collection('backups');

  Future<FirebaseDataSnapshot> readSnapshot(String uid) async {
    final workspaceDocument = await _userCollection(uid).doc('workspace').get();
    Map<String, dynamic>? workspace;
    String? workspaceUpdatedAt;
    if (workspaceDocument.exists) {
      final data = workspaceDocument.data()!;
      final encoded = data['json'];
      if (encoded is String) {
        final decoded = jsonDecode(encoded);
        if (decoded is Map) workspace = Map<String, dynamic>.from(decoded);
      }
      workspaceUpdatedAt = data['updatedAt']?.toString();
    }

    final plansSnapshot = await _mealPlanCollection(uid).get();
    final plans = <String, List<Map<String, dynamic>>>{};
    final planUpdatedAt = <String, String>{};
    for (final document in plansSnapshot.docs) {
      final data = document.data();
      final encoded = data['json'];
      if (encoded is! String) continue;
      final decoded = jsonDecode(encoded);
      if (decoded is! List) continue;
      plans[document.id] = decoded
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
      final updatedAt = data['updatedAt'];
      if (updatedAt is String) planUpdatedAt[document.id] = updatedAt;
    }

    return FirebaseDataSnapshot(
      workspace: workspace,
      workspaceUpdatedAt: workspaceUpdatedAt,
      mealPlans: plans,
      mealPlanUpdatedAt: planUpdatedAt,
    );
  }

  Future<void> writeWorkspace(
    String uid,
    Map<String, dynamic> workspace,
    String updatedAt,
  ) async {
    final encoded = jsonEncode(workspace);
    if (encoded.length > 700000) {
      throw StateError('Workspace is too large to sync safely.');
    }
    await _userCollection(uid).doc('workspace').set({
      'json': encoded,
      'updatedAt': updatedAt,
    });
  }

  Future<void> writeMealPlan(
    String uid,
    String dayKey,
    List<Map<String, dynamic>> meals,
    String updatedAt,
  ) async {
    if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(dayKey)) {
      throw ArgumentError.value(dayKey, 'dayKey', 'Invalid plan date.');
    }
    final encoded = jsonEncode(meals);
    if (encoded.length > 700000) {
      throw StateError('Daily meal plan is too large to sync safely.');
    }
    await _mealPlanCollection(uid).doc(dayKey).set({
      'json': encoded,
      'updatedAt': updatedAt,
    });
  }

  Future<void> createBackup(String uid, FirebaseDataSnapshot snapshot) async {
    final backupId = DateTime.now().toUtc().microsecondsSinceEpoch.toString();
    final backup = _backupCollection(uid).doc(backupId);
    final workspaceJson = jsonEncode(snapshot.workspace ?? const {});
    if (workspaceJson.length > 700000) {
      throw StateError('Workspace is too large to back up safely.');
    }
    await backup.set({
      'workspaceJson': workspaceJson,
      'workspaceUpdatedAt': snapshot.workspaceUpdatedAt ?? '',
      'createdAt': DateTime.now().toUtc().toIso8601String(),
    });

    final plans = snapshot.mealPlans.entries.toList();
    for (var start = 0; start < plans.length; start += 400) {
      final batch = _firestore.batch();
      for (final entry in plans.skip(start).take(400)) {
        final encoded = jsonEncode(entry.value);
        if (encoded.length > 700000) {
          throw StateError('A daily meal plan is too large to back up.');
        }
        batch.set(backup.collection('mealPlans').doc(entry.key), {
          'json': encoded,
          'updatedAt': snapshot.mealPlanUpdatedAt[entry.key] ?? '',
        });
      }
      await batch.commit();
    }
  }
}
