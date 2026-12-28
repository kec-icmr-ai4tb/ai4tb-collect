import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../core/i18n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui/app_scaffold.dart';

/// Four corners to drag onto the corners of the report. Returns them in photo pixels
/// (top left, top right, bottom right, bottom left), or null to take the photo again.
class ReportCropScreen extends StatefulWidget {
  const ReportCropScreen({super.key, required this.photo});

  final ui.Image photo;

  static Future<List<Offset>?> show(BuildContext context, ui.Image photo) => Navigator.of(
    context,
  ).push<List<Offset>>(MaterialPageRoute(builder: (_) => ReportCropScreen(photo: photo), fullscreenDialog: true));

  @override
  State<ReportCropScreen> createState() => _ReportCropScreenState();
}

class _ReportCropScreenState extends State<ReportCropScreen> {
  static const _handle = 56.0;

  /// Each corner as a fraction of the photo's width and height.
  final _corners = [const Offset(.04, .04), const Offset(.96, .04), const Offset(.96, .96), const Offset(.04, .96)];

  /// Corners stay on their own side of the photo, so the frame can never fold over.
  void _drag(int i, Offset by) {
    final left = i == 0 || i == 3;
    final top = i < 2;
    final to = _corners[i] + by;
    setState(() {
      _corners[i] = Offset(
        left ? to.dx.clamp(0, .48) : to.dx.clamp(.52, 1),
        top ? to.dy.clamp(0, .48) : to.dy.clamp(.52, 1),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final photo = widget.photo;
    return AppScaffold(
      title: Text(l10n.scanCropTitle),
      body: Column(
        children: [
          Expanded(
            child: ColoredBox(
              color: Colors.black,
              child: Padding(
                padding: const EdgeInsets.all(_handle / 2),
                child: LayoutBuilder(
                  builder: (context, box) {
                    final scale = math.min(box.maxWidth / photo.width, box.maxHeight / photo.height);
                    final size = Size(photo.width * scale, photo.height * scale);
                    return Center(
                      child: SizedBox.fromSize(
                        size: size,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Positioned.fill(child: RawImage(image: photo, fit: BoxFit.fill)),
                            Positioned.fill(child: CustomPaint(painter: _FramePainter([..._corners]))),
                            for (final (i, c) in _corners.indexed)
                              Positioned(
                                left: c.dx * size.width - _handle / 2,
                                top: c.dy * size.height - _handle / 2,
                                child: GestureDetector(
                                  key: ValueKey('crop_corner_$i'),
                                  behavior: HitTestBehavior.opaque,
                                  onPanUpdate: (d) => _drag(i, Offset(d.delta.dx / size.width, d.delta.dy / size.height)),
                                  child: SizedBox.square(
                                    dimension: _handle,
                                    child: Center(
                                      child: Container(
                                        width: 28,
                                        height: 28,
                                        decoration: BoxDecoration(
                                          color: AppColors.primary,
                                          shape: BoxShape.circle,
                                          border: Border.all(color: Colors.white, width: 3),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(AppSizes.gutter, 10, AppSizes.gutter, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.scanCropHint, style: Theme.of(context).textTheme.bodyMedium, textAlign: TextAlign.center),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close),
                        label: Text(l10n.cancel),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        key: const ValueKey('crop_read'),
                        onPressed: () => Navigator.of(context).pop([
                          for (final c in _corners) Offset(c.dx * photo.width, c.dy * photo.height),
                        ]),
                        icon: const Icon(Icons.document_scanner_rounded),
                        label: Text(l10n.scanReadReport),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FramePainter extends CustomPainter {
  _FramePainter(this.corners);

  final List<Offset> corners;

  @override
  void paint(Canvas canvas, Size size) {
    final frame = Path()..addPolygon([for (final c in corners) Offset(c.dx * size.width, c.dy * size.height)], true);
    canvas
      ..drawPath(
        Path.combine(PathOperation.difference, Path()..addRect(Offset.zero & size), frame),
        Paint()..color = Colors.black54,
      )
      ..drawPath(
        frame,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
  }

  @override
  bool shouldRepaint(_FramePainter old) => true;
}
