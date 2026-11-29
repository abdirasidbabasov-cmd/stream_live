import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'live_camera_view.dart';
import 'local_video_player.dart';

class CreateScreen extends StatefulWidget {
  final Function(String title, bool isPost, {String? videoPath}) onPublish;
  const CreateScreen({super.key, required this.onPublish});

  @override
  State<CreateScreen> createState() => _CreateScreenState();
}

class _CreateScreenState extends State<CreateScreen> {
  int _mode = 0; // 0 = ЭФИР, 1 = ВИДЕО ИЗ ГАЛЕРЕИ
  int _lensIndex = 1;
  final _titleCtrl = TextEditingController();
  String? _videoPath;

  Future<void> _pickVideo() async {
    final picker = ImagePicker();
    final XFile? file = await picker.pickVideo(source: ImageSource.gallery);
    if (file != null && mounted) {
      setState(() => _videoPath = file.path);
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0C10),
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (_mode == 0)
            LiveCameraView(lensIndex: _lensIndex)
          else if (_videoPath != null)
            LocalVideoPlayer(path: _videoPath!)
          else
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF161824), Color(0xFF0B0C10)],
                ),
              ),
              child: Center(
                child: GestureDetector(
                  onTap: _pickVideo,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
                    decoration: BoxDecoration(
                      color: const Color(0xFF151824),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFF00F0FF), width: 1.2),
                    ),
                    child: const Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.video_library_rounded, color: Color(0xFF00F0FF), size: 46),
                        SizedBox(height: 10),
                        Text('Выбрать видео с телефона', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                        SizedBox(height: 4),
                        Text('Формат MP4 / MOV из галереи', style: TextStyle(color: Colors.white54, fontSize: 12)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.close_rounded, color: Colors.white, size: 28),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const Spacer(),
                      if (_mode == 0)
                        IconButton(
                          icon: const Icon(Icons.flip_camera_ios_outlined, color: Colors.white, size: 26),
                          onPressed: () => setState(() => _lensIndex = _lensIndex == 1 ? 0 : 1),
                        ),
                      if (_mode == 1 && _videoPath != null)
                        TextButton.icon(
                          onPressed: _pickVideo,
                          icon: const Icon(Icons.swap_horiz_rounded, color: Color(0xFF00F0FF)),
                          label: const Text('Другое видео', style: TextStyle(color: Color(0xFF00F0FF), fontWeight: FontWeight.bold)),
                        ),
                    ],
                  ),
                ),
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.65),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white12),
                  ),
                  child: TextField(
                    controller: _titleCtrl,
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                    decoration: InputDecoration(
                      hintText: _mode == 0 ? 'Название прямого эфира...' : 'Описание вашего видео...',
                      hintStyle: const TextStyle(color: Colors.white54),
                      border: InputBorder.none,
                    ),
                  ),
                ),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _mode == 0 ? const Color(0xFFFF2466) : const Color(0xFF00F0FF),
                        foregroundColor: _mode == 0 ? Colors.white : Colors.black,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      onPressed: () {
                        if (_mode == 1 && _videoPath == null) {
                          _pickVideo();
                          return;
                        }
                        Navigator.pop(context);
                        widget.onPublish(_titleCtrl.text.trim(), _mode == 1, videoPath: _videoPath);
                      },
                      child: Text(
                        _mode == 0
                            ? 'Начать прямой эфир'
                            : (_videoPath == null ? 'Выбрать видео из галереи' : 'Опубликовать видео в Stream Live'),
                        style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w900),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _tabMode(0, 'ЭФИР'),
                    const SizedBox(width: 24),
                    _tabMode(1, 'ВИДЕО С ТЕЛЕФОНА'),
                  ],
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _tabMode(int idx, String label) {
    final active = _mode == idx;
    return GestureDetector(
      onTap: () => setState(() => _mode = idx),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              color: active ? Colors.white : Colors.white54,
              fontWeight: FontWeight.w900,
              fontSize: 13,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 4),
          Container(
            height: 3,
            width: 28,
            decoration: BoxDecoration(
              color: active ? const Color(0xFF00F0FF) : Colors.transparent,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    );
  }
}
