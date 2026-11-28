import '/components/bottom_nav/bottom_nav_widget.dart';
import '/components/bottom_nav_child4/bottom_nav_child4_widget.dart';
import '/components/button/button_widget.dart';
import '/components/macro_pill/macro_pill_widget.dart';
import '/components/nutrient_row/nutrient_row_widget.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import '/index.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'food_nutrition_detail_model.dart';
export 'food_nutrition_detail_model.dart';

class FoodNutritionDetailWidget extends StatefulWidget {
  const FoodNutritionDetailWidget({super.key});

  static String routeName = 'FoodNutritionDetail';
  static String routePath = '/foodNutritionDetail';

  @override
  State<FoodNutritionDetailWidget> createState() =>
      _FoodNutritionDetailWidgetState();
}

class _FoodNutritionDetailWidgetState extends State<FoodNutritionDetailWidget> {
  late FoodNutritionDetailModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => FoodNutritionDetailModel());
  }

  @override
  void dispose() {
    _model.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: Scaffold(
        key: scaffoldKey,
        backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
        body: Column(
          mainAxisSize: MainAxisSize.max,
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              decoration: BoxDecoration(
                color: FlutterFlowTheme.of(context).secondaryBackground,
                shape: BoxShape.rectangle,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: EdgeInsetsDirectional.fromSTEB(24, 16, 24, 16),
                    child: Container(
                      child: Row(
                        mainAxisSize: MainAxisSize.max,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          FlutterFlowIconButton(
                            borderRadius: 8,
                            buttonSize: 40,
                            fillColor: Colors.transparent,
                            icon: Icon(
                              Icons.arrow_back_ios_new_rounded,
                              color: FlutterFlowTheme.of(context).primaryText,
                              size: 20,
                            ),
                            onPressed: () async {
                              context
                                  .goNamed(FoodDatabaseSearchWidget.routeName);
                            },
                          ),
                          Text(
                            'Nutrition Facts',
                            style: FlutterFlowTheme.of(context)
                                .titleMedium
                                .override(
                                  font: GoogleFonts.outfit(
                                    fontWeight: FontWeight.bold,
                                    fontStyle: FlutterFlowTheme.of(context)
                                        .titleMedium
                                        .fontStyle,
                                  ),
                                  letterSpacing: 0.0,
                                  fontWeight: FontWeight.bold,
                                  fontStyle: FlutterFlowTheme.of(context)
                                      .titleMedium
                                      .fontStyle,
                                  lineHeight: 1.5,
                                ),
                          ),
                          FlutterFlowIconButton(
                            borderRadius: 8,
                            buttonSize: 40,
                            fillColor: Colors.transparent,
                            icon: Icon(
                              Icons.favorite_border_rounded,
                              color: FlutterFlowTheme.of(context).primaryText,
                              size: 22,
                            ),
                            onPressed: () {
                              print('IconButton pressed ...');
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  Container(
                    height: 1,
                    decoration: BoxDecoration(
                      color: FlutterFlowTheme.of(context).alternate,
                      shape: BoxShape.rectangle,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 1,
              child: Container(
                child: SingleChildScrollView(
                  primary: false,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: EdgeInsetsDirectional.fromSTEB(0, 0, 0, 24),
                        child: Container(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Container(
                                height: 280,
                                child: Stack(
                                  alignment: AlignmentDirectional(-1, -1),
                                  children: [
                                    CachedNetworkImage(
                                      fadeInDuration: Duration(milliseconds: 0),
                                      fadeOutDuration:
                                          Duration(milliseconds: 0),
                                      imageUrl:
                                          'https://dimg.dreamflow.cloud/v1/image/Grilled%20Atlantic%20Salmon%20fillet%20with%20lemon%20and%20herbs',
                                      height: 280,
                                      fit: BoxFit.cover,
                                      alignment: Alignment(0, 0),
                                    ),
                                    Align(
                                      alignment: AlignmentDirectional(0, 1),
                                      child: Container(
                                        height: 80,
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            colors: [
                                              FlutterFlowTheme.of(context)
                                                  .background0,
                                              FlutterFlowTheme.of(context)
                                                  .primaryBackground
                                            ],
                                            stops: [0, 1],
                                            begin: AlignmentDirectional(0, 1),
                                            end: AlignmentDirectional(0, -1),
                                          ),
                                          shape: BoxShape.rectangle,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Padding(
                                padding: EdgeInsetsDirectional.fromSTEB(
                                    24, 0, 24, 0),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Text(
                                      'Wild Caught Atlantic Salmon',
                                      style: FlutterFlowTheme.of(context)
                                          .headlineMedium
                                          .override(
                                            font: GoogleFonts.outfit(
                                              fontWeight: FontWeight.bold,
                                              fontStyle:
                                                  FlutterFlowTheme.of(context)
                                                      .headlineMedium
                                                      .fontStyle,
                                            ),
                                            color: FlutterFlowTheme.of(context)
                                                .primaryText,
                                            letterSpacing: 0.0,
                                            fontWeight: FontWeight.bold,
                                            fontStyle:
                                                FlutterFlowTheme.of(context)
                                                    .headlineMedium
                                                    .fontStyle,
                                            lineHeight: 1.35,
                                          ),
                                    ),
                                    Text(
                                      'Serving Size: 150g (1 fillet)',
                                      style: FlutterFlowTheme.of(context)
                                          .bodyMedium
                                          .override(
                                            font: GoogleFonts.plusJakartaSans(
                                              fontWeight:
                                                  FlutterFlowTheme.of(context)
                                                      .bodyMedium
                                                      .fontWeight,
                                              fontStyle:
                                                  FlutterFlowTheme.of(context)
                                                      .bodyMedium
                                                      .fontStyle,
                                            ),
                                            color: FlutterFlowTheme.of(context)
                                                .secondaryText,
                                            letterSpacing: 0.0,
                                            fontWeight:
                                                FlutterFlowTheme.of(context)
                                                    .bodyMedium
                                                    .fontWeight,
                                            fontStyle:
                                                FlutterFlowTheme.of(context)
                                                    .bodyMedium
                                                    .fontStyle,
                                            lineHeight: 1.6,
                                          ),
                                    ),
                                  ].divide(SizedBox(height: 4)),
                                ),
                              ),
                              Padding(
                                padding: EdgeInsetsDirectional.fromSTEB(
                                    24, 0, 24, 0),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Row(
                                      mainAxisSize: MainAxisSize.max,
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: [
                                        wrapWithModel(
                                          model: _model.macroPillModel1,
                                          updateCallback: () =>
                                              safeSetState(() {}),
                                          child: MacroPillWidget(
                                            tone: FlutterFlowTheme.of(context)
                                                .primary,
                                            label: 'Calories',
                                            value: '312',
                                          ),
                                        ),
                                        wrapWithModel(
                                          model: _model.macroPillModel2,
                                          updateCallback: () =>
                                              safeSetState(() {}),
                                          child: MacroPillWidget(
                                            tone: FlutterFlowTheme.of(context)
                                                .success,
                                            label: 'Protein',
                                            value: '38g',
                                          ),
                                        ),
                                      ].divide(SizedBox(width: 16)),
                                    ),
                                    Row(
                                      mainAxisSize: MainAxisSize.max,
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: [
                                        wrapWithModel(
                                          model: _model.macroPillModel3,
                                          updateCallback: () =>
                                              safeSetState(() {}),
                                          child: MacroPillWidget(
                                            tone: FlutterFlowTheme.of(context)
                                                .tertiary,
                                            label: 'Carbs',
                                            value: '0g',
                                          ),
                                        ),
                                        wrapWithModel(
                                          model: _model.macroPillModel4,
                                          updateCallback: () =>
                                              safeSetState(() {}),
                                          child: MacroPillWidget(
                                            tone: FlutterFlowTheme.of(context)
                                                .warning,
                                            label: 'Fat',
                                            value: '18g',
                                          ),
                                        ),
                                      ].divide(SizedBox(width: 16)),
                                    ),
                                  ].divide(SizedBox(height: 16)),
                                ),
                              ),
                              Padding(
                                padding: EdgeInsetsDirectional.fromSTEB(
                                    24, 0, 24, 0),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Container(
                                      decoration: BoxDecoration(
                                        color: FlutterFlowTheme.of(context)
                                            .secondaryBackground,
                                        borderRadius: BorderRadius.circular(24),
                                        shape: BoxShape.rectangle,
                                        border: Border.all(
                                          color: FlutterFlowTheme.of(context)
                                              .alternate,
                                          width: 1,
                                        ),
                                      ),
                                      child: Padding(
                                        padding: EdgeInsets.all(24),
                                        child: Container(
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment:
                                                MainAxisAlignment.start,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.stretch,
                                            children: [
                                              Text(
                                                'Main Nutrients',
                                                style: FlutterFlowTheme.of(
                                                        context)
                                                    .titleSmall
                                                    .override(
                                                      font: GoogleFonts.outfit(
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        fontStyle:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .titleSmall
                                                                .fontStyle,
                                                      ),
                                                      color:
                                                          FlutterFlowTheme.of(
                                                                  context)
                                                              .secondaryText,
                                                      letterSpacing: 0.0,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontStyle:
                                                          FlutterFlowTheme.of(
                                                                  context)
                                                              .titleSmall
                                                              .fontStyle,
                                                      lineHeight: 1.5,
                                                    ),
                                              ),
                                              wrapWithModel(
                                                model: _model.nutrientRowModel1,
                                                updateCallback: () =>
                                                    safeSetState(() {}),
                                                child: NutrientRowWidget(
                                                  label: 'Dietary Fiber',
                                                  isHeader: false,
                                                  value: '0g',
                                                ),
                                              ),
                                              wrapWithModel(
                                                model: _model.nutrientRowModel2,
                                                updateCallback: () =>
                                                    safeSetState(() {}),
                                                child: NutrientRowWidget(
                                                  label: 'Total Sugars',
                                                  isHeader: false,
                                                  value: '0g',
                                                ),
                                              ),
                                              wrapWithModel(
                                                model: _model.nutrientRowModel3,
                                                updateCallback: () =>
                                                    safeSetState(() {}),
                                                child: NutrientRowWidget(
                                                  label: 'Omega-3 Fatty Acids',
                                                  isHeader: true,
                                                  value: '2.5g',
                                                ),
                                              ),
                                              wrapWithModel(
                                                model: _model.nutrientRowModel4,
                                                updateCallback: () =>
                                                    safeSetState(() {}),
                                                child: NutrientRowWidget(
                                                  label: 'Sodium',
                                                  isHeader: false,
                                                  value: '75mg',
                                                ),
                                              ),
                                              wrapWithModel(
                                                model: _model.nutrientRowModel5,
                                                updateCallback: () =>
                                                    safeSetState(() {}),
                                                child: NutrientRowWidget(
                                                  label: 'Potassium',
                                                  isHeader: false,
                                                  value: '620mg',
                                                ),
                                              ),
                                              wrapWithModel(
                                                model: _model.nutrientRowModel6,
                                                updateCallback: () =>
                                                    safeSetState(() {}),
                                                child: NutrientRowWidget(
                                                  label: 'Calcium',
                                                  isHeader: false,
                                                  value: '22mg',
                                                ),
                                              ),
                                              wrapWithModel(
                                                model: _model.nutrientRowModel7,
                                                updateCallback: () =>
                                                    safeSetState(() {}),
                                                child: NutrientRowWidget(
                                                  label: 'Iron',
                                                  isHeader: false,
                                                  value: '0.9mg',
                                                ),
                                              ),
                                              wrapWithModel(
                                                model: _model.nutrientRowModel8,
                                                updateCallback: () =>
                                                    safeSetState(() {}),
                                                child: NutrientRowWidget(
                                                  label: 'Magnesium',
                                                  isHeader: false,
                                                  value: '42mg',
                                                ),
                                              ),
                                              wrapWithModel(
                                                model: _model.nutrientRowModel9,
                                                updateCallback: () =>
                                                    safeSetState(() {}),
                                                child: NutrientRowWidget(
                                                  label: 'Zinc',
                                                  isHeader: false,
                                                  value: '0.6mg',
                                                ),
                                              ),
                                              wrapWithModel(
                                                model:
                                                    _model.nutrientRowModel10,
                                                updateCallback: () =>
                                                    safeSetState(() {}),
                                                child: NutrientRowWidget(
                                                  label: 'Selenium',
                                                  isHeader: false,
                                                  value: '48mcg',
                                                ),
                                              ),
                                              wrapWithModel(
                                                model:
                                                    _model.nutrientRowModel11,
                                                updateCallback: () =>
                                                    safeSetState(() {}),
                                                child: NutrientRowWidget(
                                                  label: 'Phosphorus',
                                                  isHeader: false,
                                                  value: '360mg',
                                                ),
                                              ),
                                            ].divide(SizedBox(height: 16)),
                                          ),
                                        ),
                                      ),
                                    ),
                                    Container(
                                      decoration: BoxDecoration(
                                        color: FlutterFlowTheme.of(context)
                                            .secondaryBackground,
                                        borderRadius: BorderRadius.circular(24),
                                        shape: BoxShape.rectangle,
                                        border: Border.all(
                                          color: FlutterFlowTheme.of(context)
                                              .alternate,
                                          width: 1,
                                        ),
                                      ),
                                      child: Padding(
                                        padding: EdgeInsets.all(24),
                                        child: Container(
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment:
                                                MainAxisAlignment.start,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.stretch,
                                            children: [
                                              Text(
                                                'Vitamins',
                                                style: FlutterFlowTheme.of(
                                                        context)
                                                    .titleSmall
                                                    .override(
                                                      font: GoogleFonts.outfit(
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        fontStyle:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .titleSmall
                                                                .fontStyle,
                                                      ),
                                                      color:
                                                          FlutterFlowTheme.of(
                                                                  context)
                                                              .secondaryText,
                                                      letterSpacing: 0.0,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontStyle:
                                                          FlutterFlowTheme.of(
                                                                  context)
                                                              .titleSmall
                                                              .fontStyle,
                                                      lineHeight: 1.5,
                                                    ),
                                              ),
                                              wrapWithModel(
                                                model:
                                                    _model.nutrientRowModel12,
                                                updateCallback: () =>
                                                    safeSetState(() {}),
                                                child: NutrientRowWidget(
                                                  label: 'Vitamin A',
                                                  isHeader: false,
                                                  value: '60 IU',
                                                ),
                                              ),
                                              wrapWithModel(
                                                model:
                                                    _model.nutrientRowModel13,
                                                updateCallback: () =>
                                                    safeSetState(() {}),
                                                child: NutrientRowWidget(
                                                  label: 'Vitamin C',
                                                  isHeader: false,
                                                  value: '0mg',
                                                ),
                                              ),
                                              wrapWithModel(
                                                model:
                                                    _model.nutrientRowModel14,
                                                updateCallback: () =>
                                                    safeSetState(() {}),
                                                child: NutrientRowWidget(
                                                  label: 'Vitamin D',
                                                  isHeader: false,
                                                  value: '570 IU',
                                                ),
                                              ),
                                              wrapWithModel(
                                                model:
                                                    _model.nutrientRowModel15,
                                                updateCallback: () =>
                                                    safeSetState(() {}),
                                                child: NutrientRowWidget(
                                                  label: 'Vitamin E',
                                                  isHeader: false,
                                                  value: '1.8mg',
                                                ),
                                              ),
                                              wrapWithModel(
                                                model:
                                                    _model.nutrientRowModel16,
                                                updateCallback: () =>
                                                    safeSetState(() {}),
                                                child: NutrientRowWidget(
                                                  label: 'Vitamin K',
                                                  isHeader: false,
                                                  value: '0.7mcg',
                                                ),
                                              ),
                                              wrapWithModel(
                                                model:
                                                    _model.nutrientRowModel17,
                                                updateCallback: () =>
                                                    safeSetState(() {}),
                                                child: NutrientRowWidget(
                                                  label: 'Vitamin B12',
                                                  isHeader: false,
                                                  value: '4.8mcg',
                                                ),
                                              ),
                                              wrapWithModel(
                                                model:
                                                    _model.nutrientRowModel18,
                                                updateCallback: () =>
                                                    safeSetState(() {}),
                                                child: NutrientRowWidget(
                                                  label: 'Vitamin B6',
                                                  isHeader: false,
                                                  value: '0.9mg',
                                                ),
                                              ),
                                              wrapWithModel(
                                                model:
                                                    _model.nutrientRowModel19,
                                                updateCallback: () =>
                                                    safeSetState(() {}),
                                                child: NutrientRowWidget(
                                                  label: 'Niacin (B3)',
                                                  isHeader: false,
                                                  value: '12mg',
                                                ),
                                              ),
                                            ].divide(SizedBox(height: 16)),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ].divide(SizedBox(height: 16)),
                                ),
                              ),
                              Container(
                                child: Padding(
                                  padding: EdgeInsetsDirectional.fromSTEB(
                                      24, 0, 24, 0),
                                  child: Container(
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color:
                                            FlutterFlowTheme.of(context).info5,
                                        borderRadius: BorderRadius.circular(16),
                                        shape: BoxShape.rectangle,
                                        border: Border.all(
                                          color: FlutterFlowTheme.of(context)
                                              .info20,
                                          width: 1,
                                        ),
                                      ),
                                      child: Padding(
                                        padding: EdgeInsets.all(16),
                                        child: Container(
                                          child: Row(
                                            mainAxisSize: MainAxisSize.max,
                                            mainAxisAlignment:
                                                MainAxisAlignment.start,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Icon(
                                                Icons.info_rounded,
                                                color:
                                                    FlutterFlowTheme.of(context)
                                                        .onInfo,
                                                size: 18,
                                              ),
                                              Expanded(
                                                flex: 1,
                                                child: Text(
                                                  'Nutritional values are estimates based on standard databases. Consult a healthcare professional for medical advice.',
                                                  maxLines: 3,
                                                  style: FlutterFlowTheme.of(
                                                          context)
                                                      .bodySmall
                                                      .override(
                                                        font: GoogleFonts
                                                            .plusJakartaSans(
                                                          fontWeight:
                                                              FlutterFlowTheme.of(
                                                                      context)
                                                                  .bodySmall
                                                                  .fontWeight,
                                                          fontStyle:
                                                              FlutterFlowTheme.of(
                                                                      context)
                                                                  .bodySmall
                                                                  .fontStyle,
                                                        ),
                                                        color:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .onInfo,
                                                        letterSpacing: 0.0,
                                                        fontWeight:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .bodySmall
                                                                .fontWeight,
                                                        fontStyle:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .bodySmall
                                                                .fontStyle,
                                                        lineHeight: 1.5,
                                                      ),
                                                ),
                                              ),
                                            ].divide(SizedBox(width: 8)),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ].divide(SizedBox(height: 24)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                color: FlutterFlowTheme.of(context).secondaryBackground,
                shape: BoxShape.rectangle,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    height: 1,
                    decoration: BoxDecoration(
                      color: FlutterFlowTheme.of(context).alternate,
                      shape: BoxShape.rectangle,
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.all(24),
                    child: Container(
                      child: InkWell(
                        splashColor: Colors.transparent,
                        focusColor: Colors.transparent,
                        hoverColor: Colors.transparent,
                        highlightColor: Colors.transparent,
                        onTap: () async {
                          context.goNamed(DailyMealPlanWidget.routeName);
                        },
                        child: wrapWithModel(
                          model: _model.buttonModel,
                          updateCallback: () => safeSetState(() {}),
                          child: ButtonWidget(
                            icon: Icon(
                              Icons.add_rounded,
                              color: FlutterFlowTheme.of(context).primaryText,
                              size: 24,
                            ),
                            iconPresent: true,
                            iconEndPresent: false,
                            content: 'Add to Daily Plan',
                            variant: 'primary',
                            size: 'medium',
                            fullWidth: true,
                            loading: false,
                            disabled: false,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Align(
              alignment: AlignmentDirectional(0, 1),
              child: Container(
                child: wrapWithModel(
                  model: _model.bottomNavModel,
                  updateCallback: () => safeSetState(() {}),
                  child: BottomNavWidget(
                    child: () => BottomNavChild4Widget(),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
