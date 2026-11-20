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

/// Nobody is signed in. [lastWorkerId] is preselected on the lock screen.
class SignedOut extends AuthState {
  const SignedOut({this.lastWorkerId});

  final String? lastWorkerId;
}

class SignedIn extends AuthState {
  const SignedIn(this.worker);

  final WorkerRow worker;
}

/// Who is using the app right now. Screens stay underneath while signed out, so
/// unlocking returns to exactly where the work was.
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
    if (current is SignedIn) state = AsyncData(SignedOut(lastWorkerId: current.worker.id));
  }
}

final authProvider = AsyncNotifierProvider<AuthController, AuthState>(AuthController.new);

final signedInWorkerProvider = Provider<WorkerRow?>((ref) {
  final state = ref.watch(authProvider).value;
  return state is SignedIn ? state.worker : null;
});
