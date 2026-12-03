import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../features/timer/domain/pomodoro.dart';
import '../l10n/generated/app_localizations.dart';

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
  String get lang => Localizations.localeOf(this).languageCode;
}

extension L10nHelpers on AppLocalizations {
  String phaseName(Phase p) => switch (p) {
        Phase.focus => phaseFocus,
        Phase.shortBreak => phaseShortBreak,
        Phase.longBreak => phaseLongBreak,
      };

  String randomDoneMessage([Random? r]) => [
        motivationDone0,
        motivationDone1,
        motivationDone2,
        motivationDone3,
        motivationDone4,
      ][(r ?? Random()).nextInt(5)];

  String randomWiltMessage([Random? r]) => [
        motivationWilt0,
        motivationWilt1,
        motivationWilt2,
        motivationWilt3,
        motivationWilt4,
      ][(r ?? Random()).nextInt(5)];
}
