import '/components/text_field/text_field_widget.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'set_row_model.dart';
export 'set_row_model.dart';

class SetRowWidget extends StatefulWidget {
  const SetRowWidget({
    super.key,
    String? label,
    String? weight,
    String? reps,
    bool? isDone,
  })  : this.label = label ?? 'Set 1',
        this.weight = weight ?? '45',
        this.reps = reps ?? '12',
        this.isDone = isDone ?? true;

  final String label;
  final String weight;
  final String reps;
  final bool isDone;

  @override
  State<SetRowWidget> createState() => _SetRowWidgetState();
}

class _SetRowWidgetState extends State<SetRowWidget> {
  late SetRowModel _model;

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => SetRowModel());
  }

  @override
  void dispose() {
    _model.maybeDispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.max,
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 40,
          child: Text(
            valueOrDefault<String>(
              widget!.label,
              'Set 1',
            ),
            style: FlutterFlowTheme.of(context).labelMedium.override(
                  font: GoogleFonts.plusJakartaSans(
                    fontWeight:
                        FlutterFlowTheme.of(context).labelMedium.fontWeight,
                    fontStyle:
                        FlutterFlowTheme.of(context).labelMedium.fontStyle,
                  ),
                  color: FlutterFlowTheme.of(context).secondaryText,
                  letterSpacing: 0.0,
                  fontWeight:
                      FlutterFlowTheme.of(context).labelMedium.fontWeight,
                  fontStyle: FlutterFlowTheme.of(context).labelMedium.fontStyle,
                  lineHeight: 1.4,
                ),
          ),
        ),
        Expanded(
          flex: 1,
          child: wrapWithModel(
            model: _model.textFieldModel1,
            updateCallback: () => safeSetState(() {}),
            child: TextFieldWidget(
              label: '',
              labelPresent: false,
              helper: '',
              helperPresent: false,
              leadingIconPresent: false,
              trailingIconPresent: false,
              hint: 'lb',
              value: valueOrDefault<String>(
                widget!.weight,
                '45',
              ),
              onChange: '',
              onSubmit: '',
              variant: 'filled',
              error: false,
            ),
          ),
        ),
        Expanded(
          flex: 1,
          child: wrapWithModel(
            model: _model.textFieldModel2,
            updateCallback: () => safeSetState(() {}),
            child: TextFieldWidget(
              label: '',
              labelPresent: false,
              helper: '',
              helperPresent: false,
              leadingIconPresent: false,
              trailingIconPresent: false,
              hint: 'reps',
              value: valueOrDefault<String>(
                widget!.reps,
                '12',
              ),
              onChange: '',
              onSubmit: '',
              variant: 'filled',
              error: false,
            ),
          ),
        ),
        Container(
          width: 24,
          height: 24,
          child: Stack(
            alignment: AlignmentDirectional(0, 0),
            children: [
              Icon(
                Icons.check_circle_rounded,
                color: valueOrDefault<Color>(
                  valueOrDefault<bool>(
                    widget!.isDone,
                    true,
                  )
                      ? FlutterFlowTheme.of(context).success
                      : FlutterFlowTheme.of(context).alternate,
                  FlutterFlowTheme.of(context).success,
                ),
                size: 24,
              ),
              Icon(
                Icons.radio_button_unchecked_rounded,
                color: valueOrDefault<Color>(
                  valueOrDefault<bool>(
                    widget!.isDone,
                    true,
                  )
                      ? FlutterFlowTheme.of(context).success
                      : FlutterFlowTheme.of(context).alternate,
                  FlutterFlowTheme.of(context).success,
                ),
                size: 24,
              ),
            ],
          ),
        ),
      ].divide(SizedBox(width: 16)),
    );
  }
}
