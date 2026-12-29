import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/auth/auth_controller.dart';
import '../../core/db/app_database.dart';
import '../../core/db/db_providers.dart';

final unfinishedVisitsProvider = StreamProvider<List<VisitRow>>(
  (ref) => ref.watch(visitRepositoryProvider).watchIncomplete(),
);

final participantsTodayProvider = StreamProvider<int>((ref) {
  // Worked out again at every sign-in, so an app left open overnight starts the new day at zero.
  ref.watch(signedInWorkerProvider);
  final now = DateTime.now();
  return ref.watch(visitRepositoryProvider).watchParticipantsSince(DateTime(now.year, now.month, now.day));
});
