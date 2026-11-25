import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

class LiveCameraView extends StatefulWidget {
  final int lensIndex; // 1 - фронтальная, 0 - основная
  final Color? filterTint;
  const LiveCameraView({super.key, this.lensIndex = 1, this.filterTint});

  @override
  State<LiveCameraView> createState() => _LiveCameraViewState();
}

class _LiveCameraViewState extends State<LiveCameraView> {
  CameraController? _ctrl;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _initCam();
  }

  @override
  void didUpdateWidget(covariant LiveCameraView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.lensIndex != widget.lensIndex) _initCam();
  }

  Future<void> _initCam() async {
    await [Permission.camera, Permission.microphone].request();
    final cams = await availableCameras();
    if (cams.isEmpty) return;
    final idx = widget.lensIndex < cams.length ? widget.lensIndex : 0;
    await _ctrl?.dispose();
    _ctrl = CameraController(cams[idx], ResolutionPreset.medium, enableAudio: true);
    await _ctrl!.initialize();
    if (mounted) setState(() => _ready = true);
  }

  @override
  void dispose() {
    _ctrl?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready || _ctrl == null) {
      return Container(color: const Color(0xFF1A1A1A), child: const Center(child: CircularProgressIndicator(color: Color(0xFFFE2C55))));
    }
    return Stack(fit: StackFit.expand, children: [
      CameraPreview(_ctrl!),
      if (widget.filterTint != null) Container(color: widget.filterTint!.withOpacity(0.28)),
    ]);
  }
}
