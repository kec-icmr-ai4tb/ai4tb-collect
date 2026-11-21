import 'package:ai4tb_collect/core/auth/roles.dart';
import 'package:ai4tb_collect/core/cloud/cloud_settings.dart';
import 'package:ai4tb_collect/core/cloud/cloud_store.dart';
import 'package:ai4tb_collect/core/db/app_database.dart';
import 'package:ai4tb_collect/core/db/audit_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_cloud.dart';
import '../../helpers/test_db.dart';

void main() {
  late AppDatabase db;
  late FakeCloudAccount account;
  late CloudSettings settings;

  setUp(() {
    db = memoryDatabase();
    account = FakeCloudAccount();
    settings = CloudSettings(db, account);
  });

  tearDown(() => db.close());

  test('connecting and disconnecting are admin only and logged; nothing else is touched', () async {
    await expectLater(settings.connect(workerStamp), throwsA(isA<NotAllowed>()));
    await expectLater(settings.token(), throwsA(isA<CloudSignInNeeded>()));

    expect(await settings.connect(adminStamp), 'ai4tb.project@gmail.com');
    expect(await settings.account(), 'ai4tb.project@gmail.com');
    expect(await settings.token(), 'token');

    await settings.disconnect(adminStamp);
    expect(await settings.account(), isNull);
    expect(account.connected, isFalse);
    final log = await AuditRepository(db).all(actions: AuditActions.settingsActions);
    expect(log.map((a) => a.action), [AuditActions.cloudDisconnected, AuditActions.cloudConnected]);
    expect(log.map((a) => a.target).toSet(), {'ai4tb.project@gmail.com'});
  });

  test('X-rays are uploaded unless the admin turns them off, and the change is logged', () async {
    expect(await settings.includeXray(), isTrue);
    await expectLater(settings.setIncludeXray(false, workerStamp), throwsA(isA<NotAllowed>()));
    await settings.setIncludeXray(false, adminStamp);
    await settings.setIncludeXray(false, adminStamp);
    expect(await settings.includeXray(), isFalse);
    final log = await AuditRepository(db).all(actions: {AuditActions.settingChanged});
    expect(log.single.newValue, 'false');
  });
}
