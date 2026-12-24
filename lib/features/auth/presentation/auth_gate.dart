import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/supabase_config.dart';
import '../../../screens/main_screen.dart';
import '../../../screens/role_landing_page.dart';
import '../domain/auth_service.dart';
import '../domain/auth_status.dart';
import '../data/supabase_auth_repository.dart';
import 'auth_controller.dart';
import 'auth_page.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  AuthController? _controller;
  StreamSubscription<AuthState>? _authSubscription;

  @override
  void initState() {
    super.initState();

    if (SupabaseConfig.isConfigured) {
      final client = Supabase.instance.client;

      _controller = AuthController(
        AuthService(SupabaseAuthRepository(client: client)),
      );

      _authSubscription = client.auth.onAuthStateChange.listen((_) {
        _controller?.checkAuthStatus();
      });

      _controller!.checkAuthStatus();
    }
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!SupabaseConfig.isConfigured) {
      return const _DemoModePage();
    }

    return ListenableBuilder(
      listenable: _controller!,
      builder: (context, child) {
        final controller = _controller!;

        if (controller.status == AuthStatus.initial ||
            controller.status == AuthStatus.loading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (controller.isAuthenticated) {
          final user = controller.user;

          if (user == null) {
            return const Scaffold(
              body: Center(
                child: Text('Foydalanuvchi ma’lumotlari topilmadi.'),
              ),
            );
          }

          return RoleLandingPage(user: user, onSignOut: controller.signOut);
        }

        return AuthPage(controller: controller);
      },
    );
  }
}

class _DemoModePage extends StatelessWidget {
  const _DemoModePage();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.auto_stories_rounded,
                  size: 72,
                  color: colors.primary,
                ),
                const SizedBox(height: 20),
                Text(
                  'Lumio',
                  style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Supabase hali sozlanmagan. Hozircha demo rejimida '
                  'ilovadan foydalanishingiz mumkin.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: () {
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute<void>(
                        builder: (_) => const MainScreen(),
                      ),
                    );
                  },
                  child: const Text('Demo rejimida davom etish'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
