import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

class LiveCameraView extends StatefulWidget {
  final int lensIndex; // 1 = передняя (front), 0 = задняя (back)
  const LiveCameraView({super.key, this.lensIndex = 1});

  @override
  State<LiveCameraView> createState() => _LiveCameraViewState();
}

class _LiveCameraViewState extends State<LiveCameraView> with WidgetsBindingObserver {
  CameraController? _ctrl;
  List<CameraDescription> _cams = [];
  String? _error;
  bool _switching = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initCamera(initialDelay: true);
  }

  @override
  void didUpdateWidget(covariant LiveCameraView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.lensIndex != widget.lensIndex) {
      _initCamera();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final c = _ctrl;
    if (c == null || !c.value.isInitialized) return;
    if (state == AppLifecycleState.inactive) {
      c.dispose();
    } else if (state == AppLifecycleState.resumed) {
      _initCamera();
    }
  }

  Future<void> _initCamera({bool initialDelay = false}) async {
    if (_switching) return;
    _switching = true;

    // Даём предыдущему экрану 350 мс полностью освободить камеру Android
    if (initialDelay) {
      await Future.delayed(const Duration(milliseconds: 350));
    }

    for (int attempt = 0; attempt < 3; attempt++) {
      try {
        if (!mounted) {
          _switching = false;
          return;
        }
        if (_cams.isEmpty) {
          _cams = await availableCameras();
        }
        if (_cams.isEmpty) {
          if (mounted) setState(() => _error = 'Камера не найдена на устройстве');
          _switching = false;
          return;
        }

        final targetDir = widget.lensIndex == 1 ? CameraLensDirection.front : CameraLensDirection.back;
        CameraDescription selected = _cams.first;
        for (final cam in _cams) {
          if (cam.lensDirection == targetDir) {
            selected = cam;
            break;
          }
        }

        final oldCtrl = _ctrl;
        _ctrl = null;
        if (mounted) setState(() => _error = null);
        if (oldCtrl != null) {
          await oldCtrl.dispose();
        }

        final nextCtrl = CameraController(
          selected,
          ResolutionPreset.medium,
          enableAudio: false,
          imageFormatGroup: ImageFormatGroup.jpeg,
        );
        await nextCtrl.initialize();

        if (!mounted) {
          await nextCtrl.dispose();
          _switching = false;
          return;
        }
        setState(() {
          _ctrl = nextCtrl;
          _error = null;
        });
        _switching = false;
        return; // Успешно открыли камеру
      } catch (e) {
        if (attempt < 2) {
          // Если камера ещё занята предыдущим экраном — тихо ждём 400 мс и пробуем снова
          await Future.delayed(const Duration(milliseconds: 400));
        } else if (mounted) {
          setState(() => _error = 'Разрешите доступ к камере в настройках телефона');
        }
      }
    }
    _switching = false;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ctrl?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = _ctrl;
    if (_error != null) {
      return Container(
        color: const Color(0xFF0E0E12),
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.videocam_off_rounded, color: Color(0xFFFF2466), size: 48),
              const SizedBox(height: 12),
              Text(_error!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70, fontSize: 14)),
              const SizedBox(height: 14),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00F0FF), foregroundColor: Colors.black),
                onPressed: () => _initCamera(),
                child: const Text('Повторить включение камеры', style: TextStyle(fontWeight: FontWeight.bold)),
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
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(color: Color(0xFF00F0FF)),
              SizedBox(height: 12),
              Text('Запуск камеры...', style: TextStyle(color: Colors.white54, fontSize: 12.5)),
            ],
          ),
        ),
      );
    }

    final size = c.value.previewSize;
    return ClipRect(
      child: SizedBox.expand(
        child: FittedBox(
          fit: BoxFit.cover,
          child: SizedBox(
            width: size?.height ?? 720,
            height: size?.width ?? 1280,
            child: CameraPreview(c),
          ),
        ),
      ),
    );
  }
}
