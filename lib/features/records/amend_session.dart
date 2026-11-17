import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/context/app_context.dart';
import '../../core/db/app_database.dart';
import '../../core/db/audit_repository.dart';
import '../../core/db/visit_repository.dart';

/// The reason chosen when a finished visit is opened for changes. The cough and X-ray parts
/// read it, so recordings and files added then are logged with that reason.
final amendReasonProvider = NotifierProvider.family<AmendReason, String?, String>(AmendReason.new);

class AmendReason extends Notifier<String?> {
  AmendReason(this.visitId);

  final String visitId;

  @override
  String? build() => null;

  void set(String reason) => state = reason;
}

/// How to log a change to [visit]: null while the visit is still open (not logged), a stamp once it is finished.
AuditStamp? auditStampFor(VisitRow visit, AppContext context, String? reason) =>
    visit.status == VisitStatus.completed ? AuditStamp.of(context, reason ?? AmendReasons.other) : null;
