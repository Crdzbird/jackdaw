import 'package:jackdaw/jackdaw.dart';

/// One line about a screen that took [elapsed] to build and has
/// [problems], of which only the warnings are harmless.
String describeBuild(List<UiProblem> problems, Duration elapsed) =>
    switch (problems.where((problem) => !problem.warning).toList()) {
      [] =>
        'Built in ${elapsed.inSeconds} s. Ask for a change, or start a new '
            'screen.',
      [final first, ...] => 'The model left a problem: ${first.message}',
    };
