import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import '../../core/i18n/app_localizations.dart';
import '../../core/storage/media_dirs.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui/app_scaffold.dart';
import '../../core/xray/dicom_file.dart';
import '../../core/xray/pixel_codecs.dart';
import '../../core/xray/xray_format.dart';
import '../../core/xray/xray_picture.dart';

/// The picture of a saved X-ray, by file name. Only reads the file. Fails when it cannot be shown.
final xrayPictureProvider = FutureProvider.autoDispose.family<ui.Image, String>((ref, fileName) async {
  var gone = false;
  ref.onDispose(() => gone = true);
  final dirs = await ref.watch(mediaDirsProvider.future);
  final image = await loadXrayPicture(p.join(dirs.xray.path, fileName));
  gone ? image.dispose() : ref.onDispose(image.dispose);
  return image;
}, retry: (_, _) => null);

Future<ui.Image> loadXrayPicture(String path) async {
  if (await xrayFormatOfFile(File(path)) != XrayFormat.dicom) return _decode(await File(path).readAsBytes());

  final (picture, jpeg) = await Isolate.run(() {
    final file = _open(path);
    final samples = dicomSamples(file);
    return samples == null ? (null, Uint8List.fromList(file.compressed)) : (dicomToScreen(file, samples), null);
  });
  if (picture != null) return _toImage(picture);

  final unpacked = await _decode(jpeg!);
  final ScreenPicture screen;
  try {
    final rgba = await unpacked.toByteData();
    screen = (width: unpacked.width, height: unpacked.height, rgba: rgba!.buffer.asUint8List());
  } finally {
    unpacked.dispose();
  }
  return _toImage(
    await Isolate.run(() {
      final file = _open(path);
      return dicomToScreen(file, samplesOfScreen(screen, file.channels));
    }),
  );
}

DicomFile _open(String path) =>
    DicomFile.parse(File(path).readAsBytesSync()) ?? (throw const PixelException('not a DICOM file'));

Future<ui.Image> _decode(Uint8List bytes) async {
  final codec = await ui.instantiateImageCodecWithSize(
    await ui.ImmutableBuffer.fromUint8List(bytes),
    getTargetSize: (w, h) {
      final longest = math.max(w, h);
      return ui.TargetImageSize(width: longest > previewLongestSide ? (w * previewLongestSide / longest).round() : w);
    },
  );
  try {
    return (await codec.getNextFrame()).image;
  } finally {
    codec.dispose();
  }
}

Future<ui.Image> _toImage(ScreenPicture picture) {
  final done = Completer<ui.Image>();
  ui.decodeImageFromPixels(picture.rgba, picture.width, picture.height, ui.PixelFormat.rgba8888, done.complete);
  return done.future;
}

void openXray(BuildContext context, String fileName) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => XrayViewScreen(fileName: fileName)));

/// The X-ray on its card. Tap to see it large.
class XrayThumbnail extends ConsumerWidget {
  const XrayThumbnail({super.key, required this.fileName});

  final String fileName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final picture = ref.watch(xrayPictureProvider(fileName));
    if (picture.hasError) {
      return Column(
        children: [
          const Icon(Icons.insert_drive_file_outlined, size: 56, color: AppColors.primary),
          const SizedBox(height: 4),
          Text(l10n.xrayPreviewFailed, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyMedium),
        ],
      );
    }
    final image = picture.value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Material(
          color: Colors.black,
          borderRadius: BorderRadius.circular(8),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: image == null ? null : () => openXray(context, fileName),
            child: SizedBox(
              height: 200,
              child: image == null
                  ? const Center(child: CircularProgressIndicator(color: Colors.white))
                  : RawImage(image: image, fit: BoxFit.contain, filterQuality: FilterQuality.medium),
            ),
          ),
        ),
        const SizedBox(height: 8),
        XrayViewButton(fileName: fileName, enabled: image != null),
      ],
    );
  }
}

class XrayViewButton extends StatelessWidget {
  const XrayViewButton({super.key, required this.fileName, this.enabled = true});

  final String fileName;
  final bool enabled;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    key: ValueKey('view_$fileName'),
    onPressed: enabled ? () => openXray(context, fileName) : null,
    icon: const Icon(Icons.zoom_in_rounded),
    label: Text(AppLocalizations.of(context).xrayView),
  );
}

/// The X-ray over the whole screen, with zoom.
class XrayViewScreen extends ConsumerWidget {
  const XrayViewScreen({super.key, required this.fileName});

  final String fileName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final style = Theme.of(context).textTheme.bodyMedium;
    final picture = ref.watch(xrayPictureProvider(fileName));
    return AppScaffold(
      title: Text(fileName),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ColoredBox(
              color: Colors.black,
              child: switch (picture) {
                AsyncValue(:final value?) => InteractiveViewer(
                  maxScale: 10,
                  child: SizedBox.expand(
                    child: RawImage(image: value, fit: BoxFit.contain, filterQuality: FilterQuality.medium),
                  ),
                ),
                AsyncValue(hasError: true) => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      l10n.xrayPreviewFailed,
                      textAlign: TextAlign.center,
                      style: style?.copyWith(color: Colors.white),
                    ),
                  ),
                ),
                _ => const Center(child: CircularProgressIndicator(color: Colors.white)),
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text(l10n.xrayViewHint, textAlign: TextAlign.center, style: style),
          ),
        ],
      ),
    );
  }
}
