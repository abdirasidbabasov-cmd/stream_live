import 'dart:ui';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

class SharedCamera {
  static CameraController? ctrl;
  static List<CameraDescription>? cams;
  static bool permGranted = false;
  static int currentLens = 1; // 1 = передняя, 0 = задняя
  static bool isSwitching = false;
  static String? error;
  static final List<VoidCallback> _listeners = [];

  static void addListener(VoidCallback cb) => _listeners.add(cb);
  static void removeListener(VoidCallback cb) => _listeners.remove(cb);
  static void _notify() {
    for (final cb in List<VoidCallback>.from(_listeners)) {
      cb();
    }
  }

  static CameraDescription _pickCam(int lens) {
    final dir = lens == 1 ? CameraLensDirection.front : CameraLensDirection.back;
    return cams!.firstWhere((c) => c.lensDirection == dir, orElse: () => cams!.first);
  }

  static Future<void> ensureStarted(int lens) async {
    if (isSwitching) return;
    if (ctrl != null && ctrl!.value.isInitialized && currentLens == lens) {
      return;
    }

    isSwitching = true;
    error = null;
    currentLens = lens;
    _notify(); // Сразу включаем плавное размытие поверх экрана

    try {
      if (!permGranted) {
        final st = await Permission.camera.request();
        permGranted = st.isGranted;
        if (!permGranted) {
          error = 'Нет доступа к камере';
          return;
        }
      }

      cams ??= await availableCameras();
      if (cams!.isEmpty) {
        error = 'Камера не найдена';
        return;
      }

      final targetCam = _pickCam(lens);

      if (ctrl != null && ctrl!.value.isInitialized) {
        try {
          await ctrl!.setDescription(targetCam);
          return;
        } catch (_) {}
      }

      final old = ctrl;
      ctrl = null;
      _notify();
      await old?.dispose();

      final next = CameraController(targetCam, ResolutionPreset.low, enableAudio: false);
      await next.initialize();
      ctrl = next;
    } catch (e) {
      error = 'Ошибка: $e';
    } finally {
      isSwitching = false;
      _notify(); // Плавно убираем размытие, показывая новую камеру
    }
  }
}

class LiveCameraView extends StatefulWidget {
  final int lensIndex;
  final Color? filterTint;
  const LiveCameraView({super.key, this.lensIndex = 1, this.filterTint});

  @override
  State<LiveCameraView> createState() => _LiveCameraViewState();
}

class _LiveCameraViewState extends State<LiveCameraView> {
  void _onCamChanged() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    SharedCamera.addListener(_onCamChanged);
    SharedCamera.ensureStarted(widget.lensIndex);
  }

  @override
  void didUpdateWidget(covariant LiveCameraView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.lensIndex != widget.lensIndex) {
      SharedCamera.ensureStarted(widget.lensIndex);
    }
  }

  @override
  void dispose() {
    SharedCamera.removeListener(_onCamChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = SharedCamera.ctrl;
    final switching = SharedCamera.isSwitching;

    if (SharedCamera.error != null) {
      return Container(
        color: const Color(0xFF141416),
        child: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(SharedCamera.error!, style: const TextStyle(color: Colors.white70)),
            const SizedBox(height: 10),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFE2C55)),
              onPressed: () => SharedCamera.ensureStarted(widget.lensIndex),
              child: const Text('Повторить', style: TextStyle(color: Colors.white)),
            ),
          ]),
        ),
      );
    }

    return RepaintBoundary(
      child: Stack(fit: StackFit.expand, children: [
        if (c != null && c.value.isInitialized)
          FittedBox(
            fit: BoxFit.cover,
            child: SizedBox(
              width: c.value.previewSize?.height ?? 480,
              height: c.value.previewSize?.width ?? 640,
              child: CameraPreview(c),
            ),
          )
        else
          Container(color: const Color(0xFF141416)),
        if (widget.filterTint != null)
          Container(color: widget.filterTint!.withOpacity(0.28)),
        // Плавная шторка размытия во время переключения сенсора
        IgnorePointer(
          child: AnimatedOpacity(
            opacity: (switching || c == null || !c.value.isInitialized) ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 220),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              child: Container(
                color: Colors.black.withOpacity(0.35),
                child: Center(
                  child: AnimatedRotation(
                    turns: switching ? 0.5 : 0.0,
                    duration: const Duration(milliseconds: 350),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
                      child: const Icon(Icons.flip_camera_ios_outlined, color: Colors.white, size: 32),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}
