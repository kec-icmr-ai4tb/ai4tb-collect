import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../core/i18n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui/app_scaffold.dart';
import '../../core/ui/message_banner.dart';

/// The app's own camera, so a report's photo never reaches the phone's gallery.
/// Returns the path of the photo, or null.
class ReportCameraScreen extends ConsumerStatefulWidget {
  const ReportCameraScreen({super.key});

  static Future<String?> show(BuildContext context) =>
      Navigator.of(context).push<String>(MaterialPageRoute(builder: (_) => const ReportCameraScreen(), fullscreenDialog: true));

  @override
  ConsumerState<ReportCameraScreen> createState() => _ReportCameraScreenState();
}

class _ReportCameraScreenState extends ConsumerState<ReportCameraScreen> with WidgetsBindingObserver {
  CameraController? _camera;
  PermissionStatus? _permission;
  String? _error;
  bool _light = false;
  bool _taking = false;
  bool _starting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_start());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_camera?.dispose());
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (_camera == null) unawaited(_start(ask: false));
    } else if (state == AppLifecycleState.inactive && !_starting) {
      final camera = _camera;
      if (camera == null) return;
      setState(() => _camera = null);
      unawaited(camera.dispose());
    }
  }

  /// Coming back to the app must not ask again: closing the permission question also counts as coming back.
  Future<void> _start({bool ask = true}) async {
    if (_starting) return;
    _starting = true;
    try {
      final permission = await (ask ? Permission.camera.request() : Permission.camera.status);
      if (!mounted || (!ask && !permission.isGranted)) return;
      setState(() => _permission = permission);
      if (!permission.isGranted) return;
      final cameras = await availableCameras();
      final back = cameras.where((c) => c.lensDirection == CameraLensDirection.back).firstOrNull ?? cameras.firstOrNull;
      if (back == null) throw CameraException('none', 'no camera');
      final camera = CameraController(back, ResolutionPreset.ultraHigh, enableAudio: false);
      await camera.initialize();
      await camera.setFlashMode(FlashMode.off);
      if (!mounted) return await camera.dispose();
      setState(() {
        _camera = camera;
        _light = false;
        _error = null;
      });
    } on CameraException catch (e) {
      if (mounted) setState(() => _error = e.description ?? e.code);
    } finally {
      _starting = false;
    }
  }

  Future<void> _toggleLight() async {
    try {
      await _camera?.setFlashMode(_light ? FlashMode.off : FlashMode.torch);
      if (mounted) setState(() => _light = !_light);
    } on CameraException catch (e) {
      if (mounted) setState(() => _error = e.description ?? e.code);
    }
  }

  Future<void> _take() async {
    final camera = _camera;
    if (camera == null || _taking) return;
    setState(() => _taking = true);
    try {
      final photo = await camera.takePicture();
      if (mounted) Navigator.of(context).pop(photo.path);
    } on CameraException catch (e) {
      if (mounted) setState(() => _error = e.description ?? e.code);
    } finally {
      if (mounted) setState(() => _taking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final camera = _camera;
    final denied = _permission != null && !_permission!.isGranted;
    final blocked = _permission?.isPermanentlyDenied ?? false;

    final Widget view;
    if (denied) {
      view = Padding(
        padding: const EdgeInsets.all(AppSizes.gutter),
        child: Align(
          alignment: Alignment.topCenter,
          child: MessageBanner(
            icon: Icons.no_photography_rounded,
            text: l10n.scanCameraOff,
            actionLabel: blocked ? l10n.permissionOpenSettings : l10n.permissionTurnOn,
            onTap: blocked ? openAppSettings : _start,
          ),
        ),
      );
    } else if (_error case final error?) {
      view = Padding(
        padding: const EdgeInsets.all(AppSizes.gutter),
        child: Align(
          alignment: Alignment.topCenter,
          child: MessageBanner(icon: Icons.error_outline_rounded, text: l10n.scanCameraError(error)),
        ),
      );
    } else if (camera == null) {
      view = const Center(child: CircularProgressIndicator());
    } else {
      view = ColoredBox(
        color: Colors.black,
        child: Center(
          child: CameraPreview(
            camera,
            child: IgnorePointer(
              child: Container(
                margin: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.white, width: 3),
                  borderRadius: BorderRadius.circular(AppRadii.field),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return AppScaffold(
      title: Text(l10n.scanTakePhoto),
      body: Column(
        children: [
          Expanded(child: view),
          if (camera != null)
            Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(AppSizes.gutter, 10, AppSizes.gutter, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l10n.scanCameraHint, style: Theme.of(context).textTheme.bodyMedium, textAlign: TextAlign.center),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _toggleLight,
                          icon: Icon(_light ? Icons.flashlight_off_rounded : Icons.flashlight_on_rounded),
                          label: Text(_light ? l10n.scanLightOff : l10n.scanLightOn),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: _taking ? null : _take,
                          icon: const Icon(Icons.photo_camera_rounded),
                          label: Text(l10n.scanTakePhoto),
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
