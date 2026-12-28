import 'package:flutter_test/flutter_test.dart';

import 'package:expirygo/core/theme/theme_style.dart';

void main() {
  test('cozy and modern palettes are distinct', () {
    expect(AppPalettes.cozy.primary, isNot(AppPalettes.modern.primary));
    expect(AppPalettes.cozy.background, isNot(AppPalettes.modern.background));
    expect(AppPalettes.cozy.splashStart, isNot(AppPalettes.modern.splashStart));
  });

  test('style palette lookup returns matching preset', () {
    expect(AppPalettes.forStyle(AppThemeStyle.cozy), AppPalettes.cozy);
    expect(AppPalettes.forStyle(AppThemeStyle.modern), AppPalettes.modern);
  });
}
