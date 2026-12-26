import 'package:material_ui/material_ui.dart';

import 'package:expirygo/l10n/app_localizations.dart';

export 'package:expirygo/l10n/app_localizations.dart';

extension BuildContextL10n on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
