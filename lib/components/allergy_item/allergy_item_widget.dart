import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'allergy_item_model.dart';
export 'allergy_item_model.dart';

class AllergyItemWidget extends StatefulWidget {
  const AllergyItemWidget({
    super.key,
    bool? active,
    String? label,
  })  : this.active = active ?? true,
        this.label = label ?? 'Peanuts';

  final bool active;
  final String label;

  @override
  State<AllergyItemWidget> createState() => _AllergyItemWidgetState();
}

class _AllergyItemWidgetState extends State<AllergyItemWidget> {
  late AllergyItemModel _model;

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => AllergyItemModel());
  }

  @override
  void dispose() {
    _model.maybeDispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: valueOrDefault<Color>(
          valueOrDefault<bool>(
            widget!.active,
            true,
          )
              ? FlutterFlowTheme.of(context).error8
              : FlutterFlowTheme.of(context).secondaryBackground,
          FlutterFlowTheme.of(context).error8,
        ),
        borderRadius: BorderRadius.circular(12),
        shape: BoxShape.rectangle,
        border: Border.all(
          color: valueOrDefault<Color>(
            valueOrDefault<bool>(
              widget!.active,
              true,
            )
                ? FlutterFlowTheme.of(context).error
                : FlutterFlowTheme.of(context).alternate,
            FlutterFlowTheme.of(context).error,
          ),
          width: 1,
        ),
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(16, 8, 16, 8),
        child: Container(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                valueOrDefault<String>(
                  widget!.label,
                  'Peanuts',
                ),
                style: FlutterFlowTheme.of(context).bodySmall.override(
                      font: GoogleFonts.plusJakartaSans(
                        fontWeight:
                            FlutterFlowTheme.of(context).bodySmall.fontWeight,
                        fontStyle:
                            FlutterFlowTheme.of(context).bodySmall.fontStyle,
                      ),
                      color: valueOrDefault<Color>(
                        valueOrDefault<bool>(
                          widget!.active,
                          true,
                        )
                            ? FlutterFlowTheme.of(context).error
                            : FlutterFlowTheme.of(context).primaryText,
                        FlutterFlowTheme.of(context).error,
                      ),
                      letterSpacing: 0.0,
                      fontWeight:
                          FlutterFlowTheme.of(context).bodySmall.fontWeight,
                      fontStyle:
                          FlutterFlowTheme.of(context).bodySmall.fontStyle,
                      lineHeight: 1.5,
                    ),
              ),
              Container(
                width: 16,
                height: 16,
                child: Stack(
                  alignment: AlignmentDirectional(0, 0),
                  children: [
                    Icon(
                      Icons.cancel_rounded,
                      color: valueOrDefault<Color>(
                        valueOrDefault<bool>(
                          widget!.active,
                          true,
                        )
                            ? FlutterFlowTheme.of(context).error
                            : FlutterFlowTheme.of(context).secondaryText,
                        FlutterFlowTheme.of(context).error,
                      ),
                      size: 16,
                    ),
                    Icon(
                      Icons.add_rounded,
                      color: valueOrDefault<Color>(
                        valueOrDefault<bool>(
                          widget!.active,
                          true,
                        )
                            ? FlutterFlowTheme.of(context).error
                            : FlutterFlowTheme.of(context).secondaryText,
                        FlutterFlowTheme.of(context).error,
                      ),
                      size: 16,
                    ),
                  ],
                ),
              ),
            ].divide(SizedBox(width: 8)),
          ),
        ),
      ),
    );
  }
}
