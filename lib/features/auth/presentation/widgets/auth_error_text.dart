import 'package:material_ui/material_ui.dart';

import 'package:expirygo/core/constants/app_constants.dart';
import 'package:expirygo/core/l10n/l10n.dart';
import 'package:expirygo/features/auth/presentation/controllers/auth_controller.dart';

class AuthErrorText extends StatelessWidget {
  const AuthErrorText({super.key, required this.state});

  final AuthState state;

  @override
  Widget build(BuildContext context) {
    final errorType = state.errorType;
    if (errorType == null) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final l10n = context.l10n;
    final message = switch (errorType) {
      AuthErrorType.cancelled => l10n.authErrorCancelled,
      AuthErrorType.protonFailed => l10n.authErrorProton,
      AuthErrorType.googleFailed => l10n.authErrorGoogle,
      AuthErrorType.userNotFound =>
        l10n.authErrorUserNotFound(state.errorDetail ?? ''),
      AuthErrorType.invalidCredentials => l10n.authErrorInvalidCredentials,
      AuthErrorType.emailExists =>
        l10n.authErrorEmailExists(state.errorDetail ?? ''),
      AuthErrorType.generic => l10n.genericError,
    };

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.s16),
      child: Text(
        message,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.error,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}
