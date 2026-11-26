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
  CameraController? _ctrl;
  bool _isSwitching = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 300), _initCam);
  }

  @override
  void didUpdateWidget(covariant LiveCameraView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.lensIndex != widget.lensIndex) _initCam();
  }

  Future<void> _initCam() async {
    if (_isSwitching) return;
    _isSwitching = true;

    final old = _ctrl;
    if (mounted) {
      setState(() => _ctrl = null);
    } else {
      _ctrl = null;
    }
    await old?.dispose();

    final st = await [Permission.camera, Permission.microphone].request();
    if (!st[Permission.camera]!.isGranted) {
      _isSwitching = false;
      return;
    }

    final cams = await availableCameras();
    if (cams.isEmpty) {
      _isSwitching = false;
      return;
    }

    final targetDir = widget.lensIndex == 1 ? CameraLensDirection.front : CameraLensDirection.back;
    final cam = cams.firstWhere((c) => c.lensDirection == targetDir, orElse: () => cams.first);

    final ctrl = CameraController(cam, ResolutionPreset.medium, enableAudio: true);
    try {
      await ctrl.initialize();
      if (!mounted) {
        await ctrl.dispose();
        return;
      }
      setState(() => _ctrl = ctrl);
    } catch (_) {
      await ctrl.dispose();
    } finally {
      _isSwitching = false;
    }
  }

  @override
  void dispose() {
    final old = _ctrl;
    _ctrl = null;
    old?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = _ctrl;
    if (c == null || !c.value.isInitialized || _isSwitching) {
      return Container(
        color: const Color(0xFF141416),
        child: const Center(child: CircularProgressIndicator(color: Color(0xFFFE2C55))),
      );
    }
    return Stack(fit: StackFit.expand, children: [
      FittedBox(
        fit: BoxFit.cover,
        child: SizedBox(
          width: c.value.previewSize?.height ?? 720,
          height: c.value.previewSize?.width ?? 1280,
          child: CameraPreview(c),
        ),
      ),
      if (widget.filterTint != null) Container(color: widget.filterTint!.withOpacity(0.28)),
    ]);
  }
}
