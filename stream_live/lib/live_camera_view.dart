import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

class SharedLiveCamera {
  static CameraController? controller;
  static List<CameraDescription> cameras = [];
  static int currentLens = 1; // 1 = передняя, 0 = задняя
  static bool busy = false;
  static String? lastError;

  static Future<void> ensureReady(int lensIndex) async {
    if (busy) return;
    if (controller != null &&
        controller!.value.isInitialized &&
        currentLens == lensIndex) {
      return;
    }
    busy = true;
    lastError = null;
    try {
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
        await Future.delayed(const Duration(milliseconds: 200));
      }

      final targetDir =
          lensIndex == 1 ? CameraLensDirection.front : CameraLensDirection.back;
      final candidates =
          cameras.where((c) => c.lensDirection == targetDir).toList();
      if (candidates.isEmpty) candidates.addAll(cameras);

      for (final cam in candidates) {
        try {
          final next = CameraController(
            cam,
            ResolutionPreset.high,
            enableAudio: false,
          );
          await next.initialize();
          controller = next;
          currentLens = lensIndex;
          lastError = null;
          busy = false;
          return;
        } catch (_) {
          await Future.delayed(const Duration(milliseconds: 200));
        }
      }
      lastError = 'Не удалось запустить камеру';
    } catch (_) {
      lastError = 'Разрешите доступ к камере в настройках телефона';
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
    _sync();
  }

  @override
  void didUpdateWidget(covariant LiveCameraView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.lensIndex != widget.lensIndex) {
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
    if (SharedLiveCamera.lastError != null && c == null) {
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
                child: const Text('Повторить',
                    style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      );
    }

    if (c == null || !c.value.isInitialized) {
      return Container(
        color: const Color(0xFF0E0E12),
        child: const Center(
          child: CircularProgressIndicator(color: Color(0xFF00F0FF)),
        ),
      );
    }

    final previewSize = c.value.previewSize;
    final w = previewSize?.height ?? 720.0;
    final h = previewSize?.width ?? 1280.0;

    return SizedBox.expand(
      child: FittedBox(
        fit: BoxFit.cover,
        clipBehavior: Clip.hardEdge,
        child: SizedBox(
          width: w,
          height: h,
          child: CameraPreview(c),
        ),
      ),
    );
  }
}
