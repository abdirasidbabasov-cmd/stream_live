import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'clan_screen.dart';
import 'effects_sheet.dart';
import 'live_camera_view.dart';
import 'live_settings.dart';

class CreateScreen extends StatefulWidget {
  final Function(String title, bool isVideo) onPublish;
  const CreateScreen({super.key, required this.onPublish});

  @override
  State<CreateScreen> createState() => _CreateScreenState();
}

class _CreateScreenState extends State<CreateScreen> {
  int _bottomMode = 0, _streamType = 1, _lensIndex = 1;
  bool _showBanner = true, _noiseReduce = false;
  String _quality = '480p';
  String? _effectId, _effectName, _pickedMediaName;
  Color? _camTint;
  final _titleCtrl = TextEditingController();

  Widget _tool(IconData ic, String label, {bool dot = false, VoidCallback? onTap}) => GestureDetector(
    onTap: onTap,
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      Stack(clipBehavior: Clip.none, children: [
        Icon(ic, color: Colors.white, size: 26),
        if (dot) const Positioned(right: -2, top: -2, child: CircleAvatar(radius: 3.5, backgroundColor: Color(0xFFFE2C55))),
      ]),
      const SizedBox(height: 4),
      Text(label, style: const TextStyle(color: Colors.white, fontSize: 10), overflow: TextOverflow.ellipsis),
    ]),
  );

  void _openEffects() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => EffectsSheet(
        selectedId: _effectId,
        onSelect: (id, name, tint) => setState(() { _effectId = id; _effectName = name; _camTint = tint; }),
      ),
    );
  }

  void _openSettings() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => LiveSettingsSheet(
        noiseReduce: _noiseReduce,
        quality: _quality,
        onChanged: (n, q) => setState(() { _noiseReduce = n; _quality = q; }),
      ),
    );
  }

  Future<void> _pickFromGallery() async {
    final file = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (file != null && mounted) {
      setState(() {
        _pickedMediaName = file.name;
        if (_titleCtrl.text.isEmpty) _titleCtrl.text = 'Фото: ${file.name}';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLiveMode = _bottomMode == 0;
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(fit: StackFit.expand, children: [
        LiveCameraView(lensIndex: _lensIndex, filterTint: _camTint),
        SafeArea(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Row(children: [
                IconButton(icon: const Icon(Icons.close, color: Colors.white, size: 28), onPressed: () => Navigator.pop(context)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(color: _noiseReduce ? const Color(0xFF00C896).withOpacity(0.85) : Colors.black45, borderRadius: BorderRadius.circular(16)),
                  child: Text(
                    _noiseReduce ? '🎙️ Шумоподавление ВКЛ • $_quality' : (_effectName != null ? '✨ $_effectName' : '💲 Прогрессивные • $_quality'),
                    style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ),
                const Spacer(),
                const CircleAvatar(radius: 16, backgroundColor: Colors.black45, child: Icon(Icons.shield_outlined, color: Colors.white, size: 18)),
                const SizedBox(width: 8),
                const CircleAvatar(radius: 16, backgroundColor: Colors.black45, child: Icon(Icons.slideshow, color: Colors.white, size: 18)),
              ]),
            ),
            if (_showBanner && isLiveMode)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(color: Colors.black45, borderRadius: BorderRadius.circular(12)),
                child: Row(children: [
                  const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('LIVE FEST 2026', style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.bold)),
                    Text('Лига Силы началась!', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
                  ])),
                  GestureDetector(onTap: () => setState(() => _showBanner = false), child: const Icon(Icons.close, color: Colors.white70, size: 18)),
                ]),
              ),
            const Spacer(),
            if (!isLiveMode)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.black54, foregroundColor: Colors.white),
                  onPressed: _pickFromGallery,
                  icon: const Icon(Icons.photo_library_outlined),
                  label: Text(_pickedMediaName == null ? 'Выбрать фото из галереи' : 'Выбрано: $_pickedMediaName'),
                ),
              ),
            if (isLiveMode) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: GridView.count(
                  shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), crossAxisCount: 5, childAspectRatio: 0.95,
                  children: [
                    _tool(Icons.flip_camera_ios_outlined, 'Повернуть', onTap: () => setState(() => _lensIndex = _lensIndex == 1 ? 0 : 1)),
                    _tool(Icons.auto_fix_high, 'Улучшение', dot: true),
                    _tool(Icons.auto_awesome, 'Эффекты', dot: true, onTap: _openEffects),
                    _tool(Icons.settings_outlined, 'Настройки', dot: true, onTap: _openSettings),
                    _tool(Icons.live_tv_outlined, 'Трансляции'),
                    _tool(Icons.add_box_outlined, 'Сервис+'),
                    _tool(Icons.favorite_border, 'Клан', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ClanScreen()))),
                    _tool(Icons.sports_esports_outlined, 'Взаимодейст...'),
                    _tool(Icons.reply, 'Поделиться'),
                    _tool(Icons.local_fire_department_outlined, 'Продвиже...'),
                  ],
                ),
              ),
              const SizedBox(height: 8),
            ],
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 14),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(12)),
              child: Row(children: [
                const CircleAvatar(radius: 16, backgroundColor: Color(0xFF111111), child: Text('AB', style: TextStyle(color: Color(0xFFD4AF37), fontSize: 11, fontWeight: FontWeight.bold))),
                const SizedBox(width: 10),
                Expanded(child: TextField(
                  controller: _titleCtrl, style: const TextStyle(color: Colors.white, fontSize: 14),
                  decoration: InputDecoration(hintText: isLiveMode ? 'Добавьте название' : 'Опишите ваше видео или фото...', hintStyle: const TextStyle(color: Colors.white60, fontSize: 14), border: InputBorder.none),
                )),
                if (isLiveMode) const Text('🎯 Цель транс...', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
              ]),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: SizedBox(
                width: double.infinity, height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFE2C55), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24))),
                  onPressed: () { widget.onPublish(_titleCtrl.text.trim(), !isLiveMode); Navigator.pop(context); },
                  child: Text(isLiveMode ? 'Начать эфир' : 'Опубликовать видео / фото', style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ),
            if (isLiveMode)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                  GestureDetector(onTap: () => setState(() => _streamType = 0), child: Text('Голосовой чат', style: TextStyle(color: _streamType == 0 ? Colors.white : Colors.white54, fontSize: 12))),
                  GestureDetector(onTap: () => setState(() => _streamType = 1), child: Text('📹 Камера устройства', style: TextStyle(color: _streamType == 1 ? Colors.white : Colors.white54, fontSize: 12, fontWeight: FontWeight.bold))),
                  GestureDetector(onTap: () => setState(() => _streamType = 2), child: Text('📱 Мобильн...', style: TextStyle(color: _streamType == 2 ? Colors.white : Colors.white54, fontSize: 12))),
                ]),
              ),
            Container(
              margin: const EdgeInsets.only(top: 12), padding: const EdgeInsets.symmetric(vertical: 14), color: Colors.black,
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                GestureDetector(onTap: () => setState(() => _bottomMode = 0), child: Text('ЭФИР', style: TextStyle(color: _bottomMode == 0 ? Colors.white : Colors.white54, fontWeight: FontWeight.bold, fontSize: 13))),
                const SizedBox(width: 24),
              ]),
            ),
          ]),
        ),
      ]),
    );
  }
}
