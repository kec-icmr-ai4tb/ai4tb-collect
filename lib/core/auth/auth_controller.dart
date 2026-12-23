import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../db/app_database.dart';
import '../db/db_providers.dart';

sealed class AuthState {
  const AuthState();
}

/// Fresh install: nobody exists yet, so the setup wizard runs.
class NeedsSetup extends AuthState {
  const NeedsSetup();
}

/// Locked: the PIN screen shows.
class SignedOut extends AuthState {
  const SignedOut();
}

class SignedIn extends AuthState {
  const SignedIn(this.worker);

  final WorkerRow worker;
}

/// Whether the app is unlocked, and by whom (the app's one user). Screens stay
/// underneath while locked, so unlocking returns to exactly where the work was.
class AuthController extends AsyncNotifier<AuthState> {
  AuthController([this._initial]);

  /// Tests start already signed in.
  final AuthState? _initial;

  @override
  Future<AuthState> build() async {
    if (_initial case final initial?) return initial;
    return await ref.read(workerRepositoryProvider).anyWorkers() ? const SignedOut() : const NeedsSetup();
  }

  void signIn(WorkerRow worker) => state = AsyncData(SignedIn(worker));

  void lock() {
    final current = state.value;
    if (current is SignedIn) state = const AsyncData(SignedOut());
  }
}

final authProvider = AsyncNotifierProvider<AuthController, AuthState>(AuthController.new);

final signedInWorkerProvider = Provider<WorkerRow?>((ref) {
  final state = ref.watch(authProvider).value;
  return state is SignedIn ? state.worker : null;
});
