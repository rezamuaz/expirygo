import 'package:material_ui/material_ui.dart';

import 'package:expirygo/core/constants/app_constants.dart';

IconData categoryIconData(String iconKey) {
  return switch (iconKey) {
    'food' => Icons.restaurant_rounded,
    'drink' => Icons.local_drink_rounded,
    'kitchen' => Icons.kitchen_rounded,
    'fresh' => Icons.eco_rounded,
    'frozen' => Icons.ac_unit_rounded,
    'baby' => Icons.child_care_rounded,
    'health' => Icons.medical_services_rounded,
    'cosmetic' => Icons.face_retouching_natural_rounded,
    'cleaning' => Icons.cleaning_services_rounded,
    'pet' => Icons.pets_rounded,
    'egg' => Icons.egg_alt_rounded,
    'coffee' => Icons.local_cafe_rounded,
    'icecream' => Icons.icecream_rounded,
    'candy' => Icons.cake_rounded,
    'flower' => Icons.local_florist_rounded,
    'game' => Icons.sports_esports_rounded,
    'gift' => Icons.card_giftcard_rounded,
    'star' => Icons.star_rounded,
    'paint' => Icons.format_paint_rounded,
    'tools' => Icons.handyman_rounded,
    'home' => Icons.home_rounded,
    'electronics' => Icons.electrical_services_rounded,
    'stationery' => Icons.edit_note_rounded,
    'clothing' => Icons.checkroom_rounded,
    'furniture' => Icons.chair_rounded,
    'automotive' => Icons.directions_car_rounded,
    'garden' => Icons.yard_rounded,
    'sports' => Icons.sports_soccer_rounded,
    'music' => Icons.music_note_rounded,
    'travel' => Icons.luggage_rounded,
    'book' => Icons.menu_book_rounded,
    'toy' => Icons.toys_rounded,
    'jewelry' => Icons.diamond_rounded,
    'office' => Icons.business_center_rounded,
    'battery' => Icons.battery_charging_full_rounded,
    'camera' => Icons.photo_camera_rounded,
    'art' => Icons.palette_rounded,
    'computer' => Icons.computer_rounded,
    _ => Icons.category_rounded,
  };
}

class CategoryIconBadge extends StatelessWidget {
  const CategoryIconBadge({
    super.key,
    required this.iconKey,
    required this.colorValue,
    this.size = AppSizes.categoryBadge,
  });

  final String iconKey;
  final int colorValue;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = Color(colorValue);
    final emojiPrefix = ConstantKeys.categoryEmojiPrefix;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            color.withValues(alpha: 0.95),
            color.withValues(alpha: 0.65),
          ],
        ),
        borderRadius: BorderRadius.circular(
          size * AppSizes.categoryBadgeRadiusScale,
        ),
        border: Border.all(
          color: AppColors.whiteSoft,
          width: AppSizes.categoryBadgeBorder,
        ),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.4),
            blurRadius: AppSpacing.s10,
            offset: const Offset(0, AppSpacing.s4),
          ),
        ],
      ),
      child: iconKey.startsWith(emojiPrefix)
          ? Center(
              child: Text(
                iconKey.substring(emojiPrefix.length),
                style: TextStyle(
                  fontSize: size * AppSizes.categoryEmojiScale,
                ),
              ),
            )
          : Icon(
              categoryIconData(iconKey),
              color: AppColors.white,
              size: size * AppSizes.categoryBadgeIconScale,
              shadows: const [
                Shadow(
                  color: AppColors.blackShadow,
                  blurRadius: AppSpacing.s4,
                  offset: Offset(0, AppSpacing.s2),
                ),
              ],
            ),
    );
  }
}
