import 'package:expirygo/core/l10n/l10n.dart';
import 'package:expirygo/features/categories/domain/entities/category.dart';

String categoryDisplayName(AppLocalizations l10n, Category category) {
  return switch (category.id) {
    'default_food' => l10n.categoryFood,
    'default_drink' => l10n.categoryDrink,
    'default_kitchen' => l10n.categoryKitchen,
    'default_fresh' => l10n.categoryFresh,
    'default_frozen' => l10n.categoryFrozen,
    'default_baby' => l10n.categoryBaby,
    'default_health' => l10n.categoryHealth,
    'default_cosmetic' => l10n.categoryCosmetic,
    'default_cleaning' => l10n.categoryCleaning,
    'default_pet' => l10n.categoryPet,
    'default_egg' => l10n.categoryEgg,
    'default_other' => l10n.categoryOther,
    _ => category.name,
  };
}
