import 'package:flutter/material.dart';
import 'live_camera_view.dart';
import 'video_filters.dart';

class CreateScreen extends StatefulWidget {
  final Function(String title, bool isPost) onPublish;
  const CreateScreen({super.key, required this.onPublish});

  @override
  State<CreateScreen> createState() => _CreateScreenState();
}

class _CreateScreenState extends State<CreateScreen> {
  int _lensIndex = 1;
  int _filterIdx = 0;
  int _streamType = 1; // 0 = Голосовой чат, 1 = Камера устройства, 2 = Мобильная игра
  bool _showFilters = false;
  bool _beautyOn = false;
  bool _allowComments = true;
  bool _allowGifts = true;
  String _goalText = 'Цель транс...';
  final _titleCtrl = TextEditingController();

  @override
  void dispose() {
    _titleCtrl.dispose();
    super.dispose();
  }

  void _openSettingsSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF141620),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => Padding(
          padding: const EdgeInsets.all(18),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('Настройки прямого эфира', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w900)),
            const SizedBox(height: 12),
            SwitchListTile(
              activeColor: const Color(0xFF00F0FF),
              title: const Text('Разрешить комментарии в эфире', style: TextStyle(color: Colors.white)),
              value: _allowComments,
              onChanged: (v) {
                setModal(() => _allowComments = v);
                setState(() => _allowComments = v);
              },
            ),
            SwitchListTile(
              activeColor: const Color(0xFFFF2466),
              title: const Text('Принимать подарки (₸)', style: TextStyle(color: Colors.white)),
              value: _allowGifts,
              onChanged: (v) {
                setModal(() => _allowGifts = v);
                setState(() => _allowGifts = v);
              },
            ),
            ListTile(
              leading: const Icon(Icons.hd_rounded, color: Color(0xFF00F0FF)),
              title: const Text('Качество видео', style: TextStyle(color: Colors.white)),
              trailing: const Text('1080p HD', style: TextStyle(color: Color(0xFF00F0FF), fontWeight: FontWeight.bold)),
              onTap: () => Navigator.pop(ctx),
            ),
          ]),
        ),
      ),
    );
  }

  void _setGoalDialog() {
    final c = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF161821),
        title: const Text('Цель трансляции (₸)', style: TextStyle(color: Colors.white)),
        content: TextField(
          controller: c,
          autofocus: true,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(hintText: 'Например: 5 000 ₸ на микрофон', hintStyle: TextStyle(color: Colors.white38)),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Отмена', style: TextStyle(color: Colors.white54))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFF2466)),
            onPressed: () {
              if (c.text.trim().isNotEmpty) {
                setState(() => _goalText = c.text.trim());
              }
              Navigator.pop(ctx);
            },
            child: const Text('Установить', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _toolBtn(IconData icon, String label, {bool active = false, VoidCallback? onTap}) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: active ? const Color(0xFFFF2466).withOpacity(0.28) : Colors.black.withOpacity(0.45),
                shape: BoxShape.circle,
                border: Border.all(color: active ? const Color(0xFF00F0FF) : Colors.white12),
              ),
              child: Icon(icon, color: active ? const Color(0xFF00F0FF) : Colors.white, size: 21),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.w600, shadows: [Shadow(color: Colors.black, blurRadius: 4)]),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeFilter = _beautyOn && _filterIdx == 0 ? 6 : _filterIdx;

    return Scaffold(
      backgroundColor: const Color(0xFF0B0C10),
      body: Stack(
        fit: StackFit.expand,
        children: [
          applyStreamFilter(LiveCameraView(lensIndex: _lensIndex), activeFilter),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.black.withOpacity(0.35), Colors.transparent, Colors.black.withOpacity(0.82)],
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                // Верхняя панель: закрыть, прогресс/награды, режим
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.close_rounded, color: Colors.white, size: 28),
                        onPressed: () { SharedLiveCamera.release(); Navigator.pop(context); },
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.55),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: const Color(0xFF00F0FF).withOpacity(0.4)),
                        ),
                        child: const Row(children: [
                          Icon(Icons.monetization_on_rounded, color: Colors.amber, size: 16),
                          SizedBox(width: 5),
                          Text('Бонусы эфира ₸', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                        ]),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.all(7),
                        decoration: BoxDecoration(color: Colors.black.withOpacity(0.5), shape: BoxShape.circle),
                        child: const Icon(Icons.verified_user_outlined, color: Color(0xFF00F0FF), size: 20),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                // Если нажали "Эффекты" — показываем полосу 7 фильтров
                if (_showFilters)
                  Container(
                    height: 44,
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      itemCount: streamFilters.length,
                      itemBuilder: (ctx, i) {
                        final active = _filterIdx == i;
                        return GestureDetector(
                          onTap: () => setState(() => _filterIdx = i),
                          child: Container(
                            margin: const EdgeInsets.only(right: 8),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(
                              gradient: active ? const LinearGradient(colors: [Color(0xFF00F0FF), Color(0xFFFF2466)]) : null,
                              color: active ? null : Colors.black.withOpacity(0.75),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: active ? Colors.white : Colors.white24),
                            ),
                            child: Text(streamFilters[i].name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                          ),
                        );
                      },
                    ),
                  ),
                // Панель подготовки эфира в 2 ряда (как на макете)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Column(children: [
                    Row(children: [
                      _toolBtn(Icons.flip_camera_ios_outlined, 'Повернуть', onTap: () => setState(() => _lensIndex = _lensIndex == 1 ? 0 : 1)),
                      _toolBtn(Icons.auto_fix_high_rounded, 'Улучшение', active: _beautyOn, onTap: () => setState(() => _beautyOn = !_beautyOn)),
                      _toolBtn(Icons.face_retouching_natural_rounded, 'Эффекты', active: _showFilters || _filterIdx > 0, onTap: () => setState(() => _showFilters = !_showFilters)),
                      _toolBtn(Icons.settings_outlined, 'Настройки', onTap: _openSettingsSheet),
                      _toolBtn(Icons.cast_connected_rounded, 'Трансляция', onTap: _openSettingsSheet),
                    ]),
const SizedBox(height: 12),
Row(children: [
_toolBtn(Icons.bolt_rounded, 'Сервис+', onTap: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Сервис+ продвижения эфира готов к запуску')))),
_toolBtn(Icons.favorite_border_rounded, 'Фан-клуб', onTap: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Фан-клуб и Гарем активны в эфире')))),
_toolBtn(Icons.sports_kabaddi_rounded, 'PK-батл', onTap: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('PK-батл 1 на 1 включится сразу после старта')))),
_toolBtn(Icons.reply_rounded, 'Поделиться', onTap: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ссылка на эфир скопирована')))),
_toolBtn(Icons.local_fire_department_rounded, 'Продвижение', onTap: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Буст эфира в топ рекомендаций')))),
]),
]),
),
const SizedBox(height: 14),
// Поле названия эфира + Цель трансляции
Container(
margin: const EdgeInsets.symmetric(horizontal: 14),
padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
decoration: BoxDecoration(
color: Colors.black.withOpacity(0.55),
borderRadius: BorderRadius.circular(16),
border: Border.all(color: Colors.white12),
),
child: Row(children: [
const CircleAvatar(
radius: 16,
backgroundColor: Color(0xFF141620),
child: Text('SL', style: TextStyle(color: Color(0xFF00F0FF), fontWeight: FontWeight.w900, fontSize: 12)),
),
const SizedBox(width: 10),
Expanded(
child: TextField(
controller: _titleCtrl,
style: const TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.w600),
decoration: const InputDecoration(
hintText: 'Добавьте название...',
hintStyle: TextStyle(color: Colors.white60, fontSize: 13.5),
border: InputBorder.none,
isDense: true,
),
),
),
GestureDetector(
onTap: _setGoalDialog,
child: Container(
padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
decoration: BoxDecoration(
color: Colors.white.withOpacity(0.1),
borderRadius: BorderRadius.circular(12),
),
child: Row(children: [
const Icon(Icons.track_changes_rounded, color: Color(0xFF00F0FF), size: 15),
const SizedBox(width: 4),
Text(_goalText, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
]),
),
),
]),
),
const SizedBox(height: 12),
// Большая кнопка "Начать эфир"
Padding(
padding: const EdgeInsets.symmetric(horizontal: 14),
child: SizedBox(
width: double.infinity,
height: 52,
child: ElevatedButton(
style: ElevatedButton.styleFrom(
backgroundColor: const Color(0xFFFF2466),
foregroundColor: Colors.white,
shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
),
onPressed: () {
Navigator.pop(context);
widget.onPublish(_titleCtrl.text.trim(), false);
},
child: const Text('Начать эфир', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
),
),
),
const SizedBox(height: 12),
// Нижние режимы трансляции
Row(
mainAxisAlignment: MainAxisAlignment.center,
children: [
_modeChip(0, 'Голосовой чат'),
const SizedBox(width: 16),
_modeChip(1, 'Камера устройства'),
const SizedBox(width: 16),
_modeChip(2, 'Мобильная игра'),
],
),
const SizedBox(height: 12),
],
),
),
],
),
);
}
Widget _modeChip(int idx, String label) {
final active = _streamType == idx;
return GestureDetector(
onTap: () => setState(() => _streamType = idx),
child: Row(mainAxisSize: MainAxisSize.min, children: [
if (active) ...[
const Icon(Icons.videocam_rounded, color: Color(0xFF00F0FF), size: 15),
const SizedBox(width: 4),
],
Text(
label,
style: TextStyle(
color: active ? Colors.white : Colors.white54,
fontSize: 12,
fontWeight: active ? FontWeight.bold : FontWeight.normal,
),
),
]),
);
}
}
