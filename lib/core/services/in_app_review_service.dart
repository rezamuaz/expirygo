import 'package:advanced_in_app_review/advanced_in_app_review.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final inAppReviewServiceProvider = Provider<AdvancedInAppReview>((ref) {
  final review = AdvancedInAppReview()
    ..setMinDaysAfterInstall(7)
    ..setMinLaunchTimes(5)
    ..setMinSignificantEvents(3)
    ..setMinDaysBeforeRemind(90)
    ..setMinSecondsBeforeShowDialog(2);
  ref.onDispose(review.dispose);
  return review;
});

Future<void> requestInAppReview(WidgetRef ref) async {
  try {
    final review = ref.read(inAppReviewServiceProvider);
    await review.monitor();
    await review.recordSignificantEvent();
    await review.requestReviewIfEligible();
  } catch (_) {}
}
