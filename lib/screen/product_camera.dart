import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../widgets/govihub_theme.dart';

import '../l10n/app_localizations.dart';
import '../services/product_photo.dart';

class ProductCameraScreen extends StatefulWidget {
  const ProductCameraScreen({super.key});

  @override
  State<ProductCameraScreen> createState() => _ProductCameraScreenState();
}

class _ProductCameraScreenState extends State<ProductCameraScreen>
    with WidgetsBindingObserver {
  CameraController? _camera;
  ProductPhoto? _photo;
  Future<void> _operation = Future.value();
  bool _active = true;
  bool _working = false;
  bool _flash = false;
  bool _flashAvailable = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _queue(_openCamera);
  }

  // Serialize initialization, capture and disposal across permission dialogs
  // and lifecycle changes, including a route that closes during capture.
  void _queue(Future<void> Function() action) {
    _operation = _operation.then((_) async {
      try {
        await action();
      } catch (error) {
        if (mounted) {
          setState(() {
            _working = false;
            _error = error is CameraException ? error.code : 'camera';
          });
        }
      }
    });
  }

  Future<void> _openCamera() async {
    if (!mounted ||
        !_active ||
        _error != null ||
        _photo != null ||
        _camera != null) {
      return;
    }
    setState(() {
      _error = null;
      _working = true;
    });
    try {
      final cameras = await availableCameras();
      if (!mounted || !_active) return;
      if (cameras.isEmpty) throw StateError('No camera');
      final rear = cameras.where(
        (item) => item.lensDirection == CameraLensDirection.back,
      );
      final camera = CameraController(
        rear.isEmpty ? cameras.first : rear.first,
        ResolutionPreset.high,
        enableAudio: false,
      );
      try {
        await camera.initialize();
      } catch (_) {
        await camera.dispose();
        rethrow;
      }
      if (!mounted || !_active) {
        await camera.dispose();
        return;
      }
      _camera = camera;
      _flashAvailable = true;
      _flash = false;
      try {
        await camera.setFlashMode(FlashMode.off);
      } on CameraException {
        _flashAvailable = false;
      }
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  Future<void> _closeCamera() async {
    final camera = _camera;
    _camera = null;
    if (mounted) setState(() {});
    await camera?.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _active = state == AppLifecycleState.resumed;
    if (_active) {
      if (_error == null) _queue(_openCamera);
    } else {
      _queue(_closeCamera);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _queue(_closeCamera);
    super.dispose();
  }

  void _capture() {
    setState(() => _working = true);
    _queue(() async {
      final camera = _camera;
      try {
        if (!mounted || !_active || camera == null) return;
        final file = await camera.takePicture();
        final capturedAt = DateTime.now();
        Uint8List bytes;
        try {
          bytes = await file.readAsBytes();
        } finally {
          if (!kIsWeb) {
            try {
              await File(file.path).delete();
            } on PathNotFoundException {
              // The platform already removed its temporary file.
            }
          }
        }
        if (!mounted) return;
        final jpeg = await compute(compressProductPhoto, bytes);
        if (!mounted) return;
        setState(() => _photo = ProductPhoto(jpeg, capturedAt));
        await _closeCamera();
      } finally {
        if (mounted) setState(() => _working = false);
      }
    });
  }

  void _toggleFlash() {
    setState(() => _working = true);
    _queue(() async {
      try {
        if (!mounted || !_active || _camera == null) return;
        await _camera!.setFlashMode(_flash ? FlashMode.off : FlashMode.auto);
        _flash = !_flash;
      } on CameraException {
        _flashAvailable = false;
      } finally {
        if (mounted) setState(() => _working = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final photo = _photo;
    final camera = _camera;
    final permissionDenied = const {
      'CameraAccessDenied',
      'CameraAccessDeniedWithoutPrompt',
      'CameraAccessRestricted',
    }.contains(_error);
    return Scaffold(
      backgroundColor: context.tone(const Color(0xFFF5F8F3), context.pageColor),
      appBar: AppBar(
        foregroundColor: context.accentColor,
        title: Text(photo == null ? l10n.takeProductPhoto : l10n.photoPreview),
        leading: IconButton(
          tooltip: l10n.cancel,
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          if (camera != null && photo == null && _flashAvailable)
            IconButton(
              tooltip: _flash ? l10n.flashAuto : l10n.flashOff,
              icon: Icon(_flash ? Icons.flash_auto : Icons.flash_off),
              onPressed: _working ? null : _toggleFlash,
            ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: photo != null
                        ? Image.memory(photo.bytes, fit: BoxFit.contain)
                        : _error != null
                        ? Text(
                            permissionDenied
                                ? l10n.cameraPermissionDenied
                                : l10n.cameraFailed,
                            textAlign: TextAlign.center,
                          )
                        : camera != null
                        ? CameraPreview(camera)
                        : const CircularProgressIndicator(),
                  ),
                ),
              ),
              if (_working) const LinearProgressIndicator(),
              const SizedBox(height: 12),
              if (photo != null) ...[
                FilledButton.icon(
                  onPressed: _working
                      ? null
                      : () => Navigator.pop(context, photo),
                  icon: const Icon(Icons.check),
                  label: Text(l10n.confirmPhoto),
                ),
                OutlinedButton(
                  onPressed: _working
                      ? null
                      : () {
                          setState(() => _photo = null);
                          _queue(_openCamera);
                        },
                  child: Text(l10n.retakePhoto),
                ),
              ] else if (_error != null)
                OutlinedButton(
                  onPressed: () {
                    setState(() => _error = null);
                    _queue(() async {
                      await _closeCamera();
                      await _openCamera();
                    });
                  },
                  child: Text(l10n.retryCamera),
                )
              else
                FilledButton.icon(
                  onPressed: _working || camera == null ? null : _capture,
                  icon: const Icon(Icons.camera_alt),
                  label: Text(l10n.capturePhoto),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
