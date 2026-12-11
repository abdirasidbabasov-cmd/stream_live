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
      _initCamera(initialDelay: false);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final c = _ctrl;
    if (c == null || !c.value.isInitialized) return;
    if (state == AppLifecycleState.inactive) {
      c.dispose();
    } else if (state == AppLifecycleState.resumed) {
      _initCamera(initialDelay: false);
    }
  }

  Future<void> _initCamera({bool initialDelay = false}) async {
    if (_switching) return;
    _switching = true;

    if (initialDelay) {
      await Future.delayed(const Duration(milliseconds: 350));
    }

    try {
      if (_cams.isEmpty) {
        _cams = await availableCameras();
      }
      if (_cams.isEmpty) {
        if (mounted) setState(() => _error = 'Камера не найдена');
        _switching = false;
        return;
      }

      // Освобождаем текущую камеру перед открытием новой
      final oldCtrl = _ctrl;
      _ctrl = null;
      if (mounted) setState(() => _error = null);
      if (oldCtrl != null) {
        await oldCtrl.dispose();
        await Future.delayed(const Duration(milliseconds: 250));
      }

      final targetDir = widget.lensIndex == 1 ? CameraLensDirection.front : CameraLensDirection.back;
      final candidates = _cams.where((c) => c.lensDirection == targetDir).toList();
      if (candidates.isEmpty) {
        candidates.addAll(_cams);
      }

      // Пробуем подходящие модули (если первый back-сенсор вспомогательный — переходим к следующему)
      for (final cam in candidates) {
        for (int attempt = 0; attempt < 2; attempt++) {
          try {
            if (!mounted) {
              _switching = false;
              return;
            }
            final nextCtrl = CameraController(
              cam,
              ResolutionPreset.high,
              enableAudio: false,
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
            return;
          } catch (_) {
            await Future.delayed(const Duration(milliseconds: 300));
          }
        }
      }

      if (mounted) {
        setState(() => _error = 'Не удалось переключить камеру. Нажмите повторить');
      }
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Разрешите доступ к камере в настройках');
      }
    } finally {
      _switching = false;
    }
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
                onPressed: () => _initCamera(initialDelay: false),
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
              Text('Переключение камеры...', style: TextStyle(color: Colors.white54, fontSize: 12.5)),
            ],
          ),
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
