import 'package:jackdaw_flutter/src/material/material.dart';

/// How a `justify` prop places children along a row or column.
MainAxisAlignment uiJustify(Object? value) => switch (value) {
  'center' => MainAxisAlignment.center,
  'end' => MainAxisAlignment.end,
  'spaceBetween' => MainAxisAlignment.spaceBetween,
  'spaceAround' => MainAxisAlignment.spaceAround,
  'spaceEvenly' => MainAxisAlignment.spaceEvenly,
  _ => MainAxisAlignment.start,
};

/// How an `align` prop places children across a row or column; they only
/// stretch where that is [stretchable].
CrossAxisAlignment uiAlign(Object? value, {required bool stretchable}) =>
    switch (value) {
      'start' => CrossAxisAlignment.start,
      'center' => CrossAxisAlignment.center,
      'end' => CrossAxisAlignment.end,
      'stretch' when stretchable => CrossAxisAlignment.stretch,
      _ => CrossAxisAlignment.start,
    };

/// How a `justify` prop places children along a line that wraps.
WrapAlignment uiWrapJustify(Object? value) => switch (value) {
  'center' => WrapAlignment.center,
  'end' => WrapAlignment.end,
  'spaceBetween' => WrapAlignment.spaceBetween,
  'spaceAround' => WrapAlignment.spaceAround,
  'spaceEvenly' => WrapAlignment.spaceEvenly,
  _ => WrapAlignment.start,
};
