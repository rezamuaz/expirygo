import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import 'package:expirygo/core/constants/app_constants.dart';
import 'package:expirygo/core/theme/app_theme.dart';
import 'package:expirygo/core/theme/theme_style.dart';

class BrandLogo extends StatelessWidget {
  const BrandLogo({
    super.key,
    required this.text,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.semanticsLabel,
  });

  final bool text;
  final double? width;
  final double? height;
  final BoxFit fit;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final style = AppTheme.tokensOf(context).style;
    final isCozy = style == AppThemeStyle.cozy;
    final asset = text
        ? (isCozy ? ConstantKeys.logoTextAssetCozy : ConstantKeys.logoTextAsset)
        : (isCozy
              ? ConstantKeys.logoIconAssetCozy
              : ConstantKeys.logoIconAsset);
    return SvgPicture.asset(
      asset,
      width: width,
      height: height,
      fit: fit,
      semanticsLabel: semanticsLabel,
    );
  }
}
