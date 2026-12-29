import 'dart:io';
import 'dart:typed_data';

import 'package:ai4tb_collect/core/i18n/app_localizations.dart';
import 'package:ai4tb_collect/core/storage/media_dirs.dart';
import 'package:ai4tb_collect/features/xray/xray_preview.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import '../helpers/dicom_builder.dart';

void main() {
  late Directory root;
  late MediaDirs dirs;

  setUp(() {
    root = Directory.systemTemp.createTempSync('ai4tb_preview');
    dirs = MediaDirs.under(root.path);
    dirs.xray.createSync();
  });
  tearDown(() => root.deleteSync(recursive: true));

  File save(String name, List<int> bytes) => File(p.join(dirs.xray.path, name))..writeAsBytesSync(bytes);

  Future<void> show(WidgetTester t, String name) async {
    await t.pumpWidget(
      ProviderScope(
        overrides: [mediaDirsProvider.overrideWith((ref) => dirs)],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: XrayThumbnail(fileName: name)),
        ),
      ),
    );
    for (var i = 0; i < 200 && find.byType(CircularProgressIndicator).evaluate().isNotEmpty; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 25)));
      await t.pump(const Duration(milliseconds: 50));
    }
    await t.pumpAndSettle();
  }

  testWidgets('a DICOM file shows its picture, opens large and is left unchanged', (t) async {
    final bytes = dicomBytes(width: 60, height: 40);
    final file = save('a.dcm', bytes);
    await show(t, 'a.dcm');
    final image = t.widget<RawImage>(find.byType(RawImage)).image!;
    expect((image.width, image.height), (60, 40));

    await t.tap(find.text('View X-ray'));
    await t.pumpAndSettle();
    expect(find.byType(InteractiveViewer), findsOneWidget);
    expect(find.text('a.dcm'), findsOneWidget);
    expect(file.readAsBytesSync(), bytes);
  });

  testWidgets('a picture the app cannot show says so, and has no view button', (t) async {
    save('b.dcm', dicomBytes(syntax: '1.2.840.10008.1.2.4.102', fragment: Uint8List(64)));
    await show(t, 'b.dcm');
    expect(find.textContaining('The X-ray is saved'), findsOneWidget);
    expect(find.text('View X-ray'), findsNothing);
  });

  testWidgets('an ordinary JPEG inside a DICOM file, a JPEG and a PNG', (t) async {
    final dicom = File('test/fixtures/dicom/SC_rgb_jpeg_dcmtk.dcm');
    final icon = File('android/app/src/main/res/mipmap-mdpi/ic_launcher.png');
    await t.runAsync(() async {
      final inside = await loadXrayPicture(dicom.path);
      expect((inside.width, inside.height), (100, 100));
      final data = (await inside.toByteData())!;
      expect({for (var i = 0; i < data.lengthInBytes; i += 4) data.getUint32(i)}.length, greaterThan(5));
      expect((await loadXrayPicture(icon.path)).width, greaterThan(0));
    });
  });
}
