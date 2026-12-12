import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

class SharedLiveCamera {
  static CameraController? controller;
  static List<CameraDescription> cameras = [];
  static int currentLens = 1; // 1 = передняя, 0 = задняя
  static bool busy = false;
  static String? lastError;

  static bool isReadyFor(int lensIndex) {
    return controller != null &&
        controller!.value.isInitialized &&
        currentLens == lensIndex;
  }

  static Future<void> ensureReady(int lensIndex) async {
    if (busy || isReadyFor(lensIndex)) return;
    busy = true;
    lastError = null;
    try {
      final status = await Permission.camera.request();
      if (!status.isGranted) {
        lastError = 'Разрешите доступ к камере в настройках телефона';
        busy = false;
        return;
      }

      if (cameras.isEmpty) {
        cameras = await availableCameras();
      }
      if (cameras.isEmpty) {
        lastError = 'Камера не найдена на устройстве';
        busy = false;
        return;
      }

      final old = controller;
      controller = null;
      if (old != null) {
        await old.dispose();
      }

      final targetDir =
          lensIndex == 1 ? CameraLensDirection.front : CameraLensDirection.back;
      final candidates =
          cameras.where((c) => c.lensDirection == targetDir).toList();
      if (candidates.isEmpty) candidates.addAll(cameras);

      for (final cam in candidates) {
        for (final preset in [ResolutionPreset.medium, ResolutionPreset.low]) {
          try {
            final next = CameraController(
              cam,
              preset,
              enableAudio: false,
            );
            await next.initialize();
            controller = next;
            currentLens = lensIndex;
            lastError = null;
            busy = false;
            return;
          } catch (_) {}
        }
      }
      lastError = 'Не удалось запустить камеру';
    } catch (e) {
      lastError = 'Ошибка камеры: $e';
    } finally {
      busy = false;
    }
  }

  static Future<void> release() async {
    final old = controller;
    controller = null;
    if (old != null) {
      await old.dispose();
    }
  }
}

class LiveCameraView extends StatefulWidget {
  final int lensIndex;
  final bool releaseOnDispose;

  const LiveCameraView({
    super.key,
    this.lensIndex = 1,
    this.releaseOnDispose = false,
  });

  @override
  State<LiveCameraView> createState() => _LiveCameraViewState();
}

class _LiveCameraViewState extends State<LiveCameraView> {
  @override
  void initState() {
    super.initState();
    if (!SharedLiveCamera.isReadyFor(widget.lensIndex)) {
      _sync();
    }
  }

  @override
  void didUpdateWidget(covariant LiveCameraView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.lensIndex != widget.lensIndex &&
        !SharedLiveCamera.isReadyFor(widget.lensIndex)) {
      _sync();
    }
  }

  Future<void> _sync() async {
    await SharedLiveCamera.ensureReady(widget.lensIndex);
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    if (widget.releaseOnDispose) {
      SharedLiveCamera.release();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = SharedLiveCamera.controller;
    if (c != null && c.value.isInitialized) {
      final size = c.value.previewSize;
      final w = size?.height ?? 720.0;
      final h = size?.width ?? 1280.0;
      return ClipRect(
        child: SizedBox.expand(
          child: FittedBox(
            fit: BoxFit.cover,
            child: SizedBox(
              width: w,
              height: h,
              child: CameraPreview(c),
            ),
          ),
        ),
      );
    }

    if (SharedLiveCamera.lastError != null) {
      return Container(
        color: const Color(0xFF0E0E12),
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.videocam_off_rounded,
                  color: Color(0xFFFF2466), size: 48),
              const SizedBox(height: 12),
              Text(
                SharedLiveCamera.lastError!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70, fontSize: 14),
              ),
              const SizedBox(height: 14),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00F0FF),
                    foregroundColor: Colors.black),
                onPressed: _sync,
                child: const Text('Включить камеру',
                    style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      color: const Color(0xFF0E0E12),
      child: const Center(
        child: CircularProgressIndicator(color: Color(0xFF00F0FF)),
      ),
    );
  }
}
