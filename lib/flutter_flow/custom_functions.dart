import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:timeago/timeago.dart' as timeago;
import '/flutter_flow/custom_functions.dart';
import '/flutter_flow/lat_lng.dart';
import '/flutter_flow/place.dart';
import '/flutter_flow/uploaded_file.dart';
import '/backend/backend.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Type;
import '/backend/schema/structs/index.dart';
import '/backend/schema/enums/enums.dart';
import '/auth/firebase_auth/auth_util.dart';
export 'package:nutri_plan/services/profile_calculations.dart'
    show
        calculateAge,
        calculateBMR,
        calculateMaintenanceCalories,
        calculateCalorieTarget,
        calculateGoalAdjustment;

double calculateProteinTarget(double weightKg, double proteinFactor) =>
    weightKg * proteinFactor;

double calculateFatTarget(double weightKg, double fatFactor) =>
    weightKg * fatFactor;

double calculateCarbohydrateTarget(
    double calorieTargetKcal, double proteinTargetG, double fatTargetG) {
  final proteinKcal = proteinTargetG * 4;
  final fatKcal = fatTargetG * 9;
  final remainingKcal = calorieTargetKcal - proteinKcal - fatKcal;
  return remainingKcal / 4;
}

double calculateFiberTarget(double calorieTargetKcal) =>
    (calorieTargetKcal / 1000) * 14;

double calculateIronTarget(int age, bool isMale) =>
    age <= 50 ? (isMale ? 8.0 : 18.0) : 8.0;

double calculateMagnesiumTarget(int age, bool isMale) =>
    age <= 30 ? (isMale ? 400.0 : 310.0) : (isMale ? 420.0 : 320.0);

double calculateZincTarget(int age, bool isMale) => isMale ? 11.0 : 8.0;

double calculatePhosphorusTarget(int age, bool isMale) => 700.0;

double calculatePotassiumTarget(int age, bool isMale) =>
    isMale ? 3400.0 : 2600.0;

double calculateSodiumTarget(int age, bool isMale) => 1500.0;

double calculateVitaminATarget(int age, bool isMale) => isMale ? 900.0 : 700.0;

double calculateVitaminCTarget(int age, bool isMale) => isMale ? 90.0 : 75.0;

double calculateVitaminDTarget(int age, bool isMale) => age <= 70 ? 15.0 : 20.0;

double calculateVitaminETarget(int age, bool isMale) => 15.0;

double calculateVitaminKTarget(int age, bool isMale) => isMale ? 120.0 : 90.0;

double calculateThiaminTarget(int age, bool isMale) => isMale ? 1.2 : 1.1;

double calculateRiboflavinTarget(int age, bool isMale) => isMale ? 1.3 : 1.1;

double calculateNiacinTarget(int age, bool isMale) => isMale ? 16.0 : 14.0;

double calculateVitaminB6Target(int age, bool isMale) =>
    age <= 50 ? 1.3 : (isMale ? 1.7 : 1.5);

double calculateFolateTarget(int age, bool isMale) => 400.0;

double calculateVitaminB12Target(int age, bool isMale) => 2.4;

double calculatePantothenicAcidTarget(int age, bool isMale) => 5.0;

double calculateBiotinTarget(int age, bool isMale) => 30.0;

double calculateCholineTarget(int age, bool isMale) => isMale ? 550.0 : 425.0;

MicronutrientTargetStruct buildMicronutrientTarget(
  double sodiumTargetMg,
  double potassiumTargetMg,
  double calciumTargetMg,
  double ironTargetMg,
  double magnesiumTargetMg,
  double zincTargetMg,
  double phosphorusTargetMg,
  double vitaminATargetMcg,
  double vitaminCTargetMg,
  double vitaminDTargetMcg,
  double vitaminETargetMg,
  double vitaminKTargetMcg,
  double thiaminTargetMg,
  double riboflavinTargetMg,
  double niacinTargetMg,
  double vitaminB6TargetMg,
  double folateTargetMcg,
  double vitaminB12TargetMcg,
  double pantothenicAcidTargetMg,
  double biotinTargetMcg,
  double cholineTargetMg,
) =>
    MicronutrientTargetStruct(
      sodiumTargetMg: sodiumTargetMg,
      potassiumTargetMg: potassiumTargetMg,
      calciumTargetMg: calciumTargetMg,
      ironTargetMg: ironTargetMg,
      magnesiumTargetMg: magnesiumTargetMg,
      zincTargetMg: zincTargetMg,
      phosphorusTargetMg: phosphorusTargetMg,
      vitaminATargetMcg: vitaminATargetMcg,
      vitaminCTargetMg: vitaminCTargetMg,
      vitaminDTargetMcg: vitaminDTargetMcg,
      vitaminETargetMg: vitaminETargetMg,
      vitaminKTargetMcg: vitaminKTargetMcg,
      thiaminTargetMg: thiaminTargetMg,
      riboflavinTargetMg: riboflavinTargetMg,
      niacinTargetMg: niacinTargetMg,
      vitaminB6TargetMg: vitaminB6TargetMg,
      folateTargetMcg: folateTargetMcg,
      vitaminB12TargetMcg: vitaminB12TargetMcg,
      pantothenicAcidTargetMg: pantothenicAcidTargetMg,
      biotinTargetMcg: biotinTargetMcg,
      cholineTargetMg: cholineTargetMg,
    );
