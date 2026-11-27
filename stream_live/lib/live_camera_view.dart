import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

class LiveCameraView extends StatefulWidget {
  final int lensIndex;
  final Color? filterTint;
  const LiveCameraView({super.key, this.lensIndex = 1, this.filterTint});

  @override
  State<LiveCameraView> createState() => _LiveCameraViewState();
}

class _LiveCameraViewState extends State<LiveCameraView> {
  static Future<void> _cameraLock = Future.value();
  static List<CameraDescription>? _cachedCams;
  static bool _permChecked = false;
  CameraController? _ctrl;
  String? _errorText;
  int _epoch = 0;

  @override
  void initState() {
    super.initState();
    _restartCamera();
  }

  @override
  void didUpdateWidget(covariant LiveCameraView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.lensIndex != widget.lensIndex) {
      _restartCamera();
    }
  }

  void _restartCamera() {
    final currentEpoch = ++_epoch;
    final oldCtrl = _ctrl;
    if (mounted) {
      setState(() {
        _ctrl = null;
        _errorText = null;
      });
    } else {
      _ctrl = null;
    }

    _cameraLock = _cameraLock.then((_) async {
      if (oldCtrl != null) {
        try {
          await oldCtrl.dispose();
        } catch (_) {}
        await Future.delayed(const Duration(milliseconds: 220));
      }

      if (!mounted || currentEpoch != _epoch) return;

      if (!_permChecked) {
        final camStatus = await Permission.camera.request();
        if (!camStatus.isGranted) {
          if (mounted && currentEpoch == _epoch) {
            setState(() => _errorText = 'Нет доступа к камере');
          }
          return;
        }
        _permChecked = true;
      }

      _cachedCams ??= await availableCameras();
      final cams = _cachedCams!;
      if (cams.isEmpty) return;

      final targetDir = widget.lensIndex == 1 ? CameraLensDirection.front : CameraLensDirection.back;
      final cam = cams.firstWhere((c) => c.lensDirection == targetDir, orElse: () => cams.first);

      for (int attempt = 0; attempt < 2; attempt++) {
        if (!mounted || currentEpoch != _epoch) return;
        final nextCtrl = CameraController(cam, ResolutionPreset.low, enableAudio: false);
        try {
          await nextCtrl.initialize();
          if (!mounted || currentEpoch != _epoch) {
            await nextCtrl.dispose();
            return;
          }
          setState(() => _ctrl = nextCtrl);
          return;
        } catch (e) {
          try {
            await nextCtrl.dispose();
          } catch (_) {}
          if (attempt == 0) {
            await Future.delayed(const Duration(milliseconds: 350));
          } else if (mounted && currentEpoch == _epoch) {
            setState(() => _errorText = 'Камера занята: $e');
          }
        }
      }
    });
  }

  @override
  void dispose() {
    _epoch++;
    final oldCtrl = _ctrl;
    _ctrl = null;
    _cameraLock = _cameraLock.then((_) async {
      if (oldCtrl != null) {
        try {
          await oldCtrl.dispose();
        } catch (_) {}
        await Future.delayed(const Duration(milliseconds: 220));
      }
    });
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = _ctrl;
    if (_errorText != null) {
      return Container(
        color: const Color(0xFF141416),
        padding: const EdgeInsets.all(20),
        child: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.videocam_off, color: Colors.white54, size: 42),
            const SizedBox(height: 10),
            Text(_errorText!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70, fontSize: 13)),
            const SizedBox(height: 12),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFE2C55)),
              onPressed: _restartCamera,
              child: const Text('Включить камеру', style: TextStyle(color: Colors.white)),
            ),
          ]),
        ),
      );
    }

    if (c == null || !c.value.isInitialized) {
      return Container(
        color: const Color(0xFF141416),
        child: const Center(child: CircularProgressIndicator(color: Color(0xFFFE2C55))),
      );
    }

    return RepaintBoundary(
      child: Stack(fit: StackFit.expand, children: [
        FittedBox(
          fit: BoxFit.cover,
          child: SizedBox(
            width: c.value.previewSize?.height ?? 480,
            height: c.value.previewSize?.width ?? 640,
            child: CameraPreview(c),
          ),
        ),
        if (widget.filterTint != null) Container(color: widget.filterTint!.withOpacity(0.28)),
      ]),
    );
  }
}
