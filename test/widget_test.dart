import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:expirygo/app.dart';
import 'package:expirygo/core/database/app_database.dart';
import 'package:expirygo/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:expirygo/features/auth/domain/entities/auth_session.dart';
import 'package:expirygo/features/auth/domain/repositories/auth_repository.dart';
import 'package:expirygo/features/onboarding/data/onboarding_local_datasource.dart';

class _FakeAuthRepository implements AuthRepository {
  @override
  Future<AuthSession?> restoreSession() async => null;

  @override
  Future<void> touchSession() async {}

  @override
  Future<void> clearSession() async {}

  @override
  Future<AuthSession> signInWithEmail({
    required String email,
    required String password,
  }) =>
      throw UnimplementedError();

  @override
  Future<AuthSession> registerWithEmail({
    required String email,
    required String password,
  }) =>
      throw UnimplementedError();

  @override
  Future<AuthSession> signInWithGoogle() => throw UnimplementedError();

  @override
  Future<AuthSession> signInWithProton() => throw UnimplementedError();
}

class _FakeOnboardingLocalDatasource extends OnboardingLocalDatasource {
  _FakeOnboardingLocalDatasource() : super(AppDatabase());

  @override
  Future<bool> hasSeenOnboarding() async => true;

  @override
  Future<void> markSeen() async {}
}

void main() {
  testWidgets('shows splash screen then login page', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(_FakeAuthRepository()),
          onboardingLocalDatasourceProvider.overrideWithValue(
            _FakeOnboardingLocalDatasource(),
          ),
        ],
        child: const ExpiryGoApp(),
      ),
    );

    expect(find.byType(Image), findsWidgets);

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.text('Welcome to ExpiryGo'), findsOneWidget);
    expect(find.text('Sign in with Email'), findsOneWidget);
    expect(find.text('Continue with Proton'), findsNothing);
    expect(find.text('Continue with Google'), findsNothing);
  });
}
