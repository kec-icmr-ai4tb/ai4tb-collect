import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/db/app_database.dart';
import '../../core/db/db_providers.dart';

final unfinishedVisitsProvider = StreamProvider<List<VisitRow>>(
  (ref) => ref.watch(visitRepositoryProvider).watchIncomplete(),
);

final participantsTodayProvider = StreamProvider<int>((ref) {
  final now = DateTime.now();
  return ref.watch(visitRepositoryProvider).watchParticipantsSince(DateTime(now.year, now.month, now.day));
});
