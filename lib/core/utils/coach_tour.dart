import 'package:material_ui/material_ui.dart';
import 'package:tutorial_coach_mark/tutorial_coach_mark.dart';

import 'package:expirygo/core/constants/app_constants.dart';
import 'package:expirygo/core/theme/app_theme.dart';

void showCoachTour({
  required BuildContext context,
  required List<TargetFocus> targets,
  required String skipLabel,
}) {
  if (targets.isEmpty) return;
  TutorialCoachMark(
    targets: targets,
    colorShadow: AppTheme.tokensOf(context).palette.splashStart,
    opacityShadow: 0.8,
    textSkip: skipLabel,
    alignSkip: Alignment.bottomRight,
    focusAnimationDuration: AppDurations.splashTextAnimation,
    unFocusAnimationDuration: AppDurations.splashTextAnimation,
    onSkip: () => true,
    onFinish: () {},
  ).show(context: context);
}
