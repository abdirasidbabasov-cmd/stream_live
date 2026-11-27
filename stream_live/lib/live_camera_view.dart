import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

class SharedCamera {
  static CameraController? ctrl;
  static List<CameraDescription>? cams;
  static int currentLens = 1; // 1 = передняя, 0 = задняя
  static bool isInitializing = false;
  static String? error;
  static final List<VoidCallback> _listeners = [];

  static void addListener(VoidCallback cb) => _listeners.add(cb);
  static void removeListener(VoidCallback cb) => _listeners.remove(cb);
  static void _notify() {
    for (final cb in List<VoidCallback>.from(_listeners)) {
      cb();
    }
  }

  static Future<void> ensureStarted(int lens) async {
    if (isInitializing) return;
    if (ctrl != null && ctrl!.value.isInitialized && currentLens == lens) {
      return;
    }

    isInitializing = true;
    error = null;
    currentLens = lens;
    _notify();

    try {
      final st = await Permission.camera.request();
      if (!st.isGranted) {
        error = 'Нет доступа к камере';
        isInitializing = false;
        _notify();
        return;
      }

      cams ??= await availableCameras();
      if (cams!.isEmpty) {
        error = 'Камера не найдена';
        isInitializing = false;
        _notify();
        return;
      }

      final old = ctrl;
      ctrl = null;
      _notify();
      await old?.dispose();

      final targetDir = lens == 1 ? CameraLensDirection.front : CameraLensDirection.back;
      final cam = cams!.firstWhere((c) => c.lensDirection == targetDir, orElse: () => cams!.first);

      final next = CameraController(cam, ResolutionPreset.low, enableAudio: false);
      await next.initialize();
      ctrl = next;
    } catch (e) {
      error = 'Ошибка: $e';
    } finally {
      isInitializing = false;
      _notify();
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

    if (c == null || !c.value.isInitialized || SharedCamera.isInitializing) {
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
