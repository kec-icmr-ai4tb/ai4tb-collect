import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/auth/auth_controller.dart';
import '../../core/auth/auto_lock.dart';
import '../../core/i18n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui/motion.dart';
import '../setup/setup_wizard.dart';
import 'login_screen.dart';

/// Shows the setup wizard on a fresh install, and the login screen over the app while
/// nobody is signed in. The app's screens stay in place (hidden) underneath, so signing
/// in again returns to exactly where the work was.
class AuthGate extends ConsumerWidget {
  const AuthGate({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    final signedIn = auth.value is SignedIn;
    final cover = switch (auth) {
      AsyncData(value: NeedsSetup()) => const _Own(key: ValueKey('setup'), child: SetupWizard()),
      AsyncData(value: SignedOut()) => const _Own(key: ValueKey('login'), child: LoginScreen()),
      AsyncData() => null,
      AsyncError(:final error) => ColoredBox(
        color: AppColors.ground,
        child: Center(child: Text(AppLocalizations.of(context).openFailed('$error'), textAlign: TextAlign.center)),
      ),
      _ => const ColoredBox(
        color: AppColors.ground,
        child: Center(child: CircularProgressIndicator()),
      ),
    };
    return AutoLock(
      child: Stack(
        children: [
          Positioned.fill(
            child: Offstage(
              offstage: !signedIn,
              child: TickerMode(enabled: signedIn, child: child),
            ),
          ),
          // Locking covers the app at once; unlocking fades the cover away.
          Positioned.fill(
            child: AnimatedSwitcher(
              duration: Duration.zero,
              reverseDuration: Motion.off(context) ? Duration.zero : Motion.page,
              layoutBuilder: (current, previous) => Stack(fit: StackFit.expand, children: [...previous, ?current]),
              child: cover ?? const SizedBox.shrink(key: ValueKey('uncovered')),
            ),
          ),
        ],
      ),
    );
  }
}

/// Gives the cover screen its own navigator (for dialogs, the recovery screen and text
/// selection handles), apart from the app's screens underneath.
class _Own extends StatelessWidget {
  const _Own({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => HeroControllerScope.none(
    child: Navigator(onGenerateRoute: (_) => MaterialPageRoute<void>(builder: (_) => child)),
  );
}
