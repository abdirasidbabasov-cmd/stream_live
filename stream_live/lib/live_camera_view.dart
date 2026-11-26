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
  static List<CameraDescription>? _cachedCams;
  static bool _permGranted = false;
  CameraController? _ctrl;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _initCam();
  }

  @override
  void didUpdateWidget(covariant LiveCameraView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.lensIndex != widget.lensIndex) _switchLens();
  }

  CameraDescription _pickCam(List<CameraDescription> cams) {
    final dir = widget.lensIndex == 1 ? CameraLensDirection.front : CameraLensDirection.back;
    return cams.firstWhere((c) => c.lensDirection == dir, orElse: () => cams.first);
  }

  Future<void> _initCam() async {
    if (_busy) return;
    _busy = true;
    try {
      if (!_permGranted) {
        final st = await [Permission.camera, Permission.microphone].request();
        _permGranted = st[Permission.camera]?.isGranted == true;
        if (!_permGranted) return;
      }
      _cachedCams ??= await availableCameras();
      if (_cachedCams!.isEmpty) return;

      final ctrl = CameraController(_pickCam(_cachedCams!), ResolutionPreset.low, enableAudio: true);
      await ctrl.initialize();
      if (!mounted) {
        await ctrl.dispose();
        return;
      }
      setState(() => _ctrl = ctrl);
    } catch (_) {
    } finally {
      _busy = false;
    }
  }

  Future<void> _switchLens() async {
    final c = _ctrl;
    final cams = _cachedCams;
    if (c == null || cams == null || cams.length < 2 || _busy) {
      await _initCam();
      return;
    }
    _busy = true;
    try {
      await c.setDescription(_pickCam(cams));
      if (mounted) setState(() {});
    } catch (_) {
      final old = _ctrl;
      if (mounted) setState(() => _ctrl = null);
      await old?.dispose();
      _busy = false;
      await _initCam();
      return;
    } finally {
      _busy = false;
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
    if (c == null || !c.value.isInitialized) {
      return Container(
        color: const Color(0xFF141416),
        child: const Center(child: CircularProgressIndicator(color: Color(0xFFFE2C55))),
      );
    }
    return Stack(fit: StackFit.expand, children: [
      FittedBox(
        fit: BoxFit.cover,
        child: SizedBox(
          width: c.value.previewSize?.height ?? 480,
          height: c.value.previewSize?.width ?? 640,
          child: CameraPreview(c),
        ),
      ),
      if (widget.filterTint != null) Container(color: widget.filterTint!.withOpacity(0.28)),
    ]);
  }
}
