abstract final class WorkerRoles {
  static const worker = 'worker';
  static const admin = 'admin';

  static const all = [worker, admin];

  static const pinLength = 4;

  /// The PIN a new phone starts with (changed in Settings).
  static const defaultPin = '0000';
}

/// Thrown by a repository when someone without the right role tries a protected change,
/// so a mistake in a screen can never get round the permissions.
class NotAllowed implements Exception {
  const NotAllowed(this.what);

  final String what;

  @override
  String toString() => 'NotAllowed: only the admin can $what';
}
