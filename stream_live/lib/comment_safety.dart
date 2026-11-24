import 'package:flutter/material.dart';

class CommentSafetyView extends StatefulWidget {
  final VoidCallback onBack;
  const CommentSafetyView({super.key, required this.onBack});

  @override
  State<CommentSafetyView> createState() => _CommentSafetyViewState();
}

class _CommentSafetyViewState extends State<CommentSafetyView> {
  bool _allowComments = true;
  bool _secretComments = true;
  bool _filterComments = true;
  bool _topComment = true;
  bool _pickMute = false;
  String _muteTime = 'Полная трансляция';
  String _blockedWords = '';
  final List<String> _durations = ['5 с.', '30 с.', '1 мин.', '5 мин.', 'Полная трансляция'];

  void _editWords() {
    final c = TextEditingController(text: _blockedWords);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Блокировка ключевых слов', style: TextStyle(fontSize: 16)),
        content: TextField(controller: c, autofocus: true, decoration: const InputDecoration(hintText: 'Введите слова через запятую...')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Отмена')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFE2C55)),
            onPressed: () { setState(() => _blockedWords = c.text.trim()); Navigator.pop(ctx); },
            child: const Text('Сохранить', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _card(List<Widget> ch) => Container(
    margin: const EdgeInsets.only(bottom: 14),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
    child: Column(children: ch),
  );

  Widget _sw(String t, String? sub, bool val, Function(bool) onCh) => SwitchListTile(
    dense: true,
    title: Text(t, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
    subtitle: sub == null ? null : Text(sub, style: const TextStyle(fontSize: 11.5, color: Colors.grey)),
    activeColor: const Color(0xFF00C896),
    value: val,
    onChanged: (v) => setState(() => onCh(v)),
  );

  Widget _arrow(String t, {String? val, VoidCallback? onTap}) => ListTile(
    dense: true, onTap: onTap,
    title: Text(t, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
    trailing: Row(mainAxisSize: MainAxisSize.min, children: [
      if (val != null)
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 95),
          child: Text(val, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.grey, fontSize: 13)),
        ),
      const Icon(Icons.chevron_right, color: Colors.grey, size: 20),
    ]),
  );

  @override
  Widget build(BuildContext context) {
    if (_pickMute) {
      return ListView(padding: const EdgeInsets.all(16), children: [
        Row(children: [
          IconButton(icon: const Icon(Icons.arrow_back_ios, size: 18), onPressed: () => setState(() => _pickMute = false)),
          const Spacer(),
          const Text('Длительность отключения звука', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const Spacer(),
          const SizedBox(width: 24),
        ]),
        const SizedBox(height: 12),
        _card(_durations.map((d) => ListTile(
          title: Text(d, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
          trailing: Icon(
            _muteTime == d ? Icons.radio_button_checked : Icons.radio_button_off,
            color: _muteTime == d ? const Color(0xFFFE2C55) : Colors.grey,
          ),
          onTap: () => setState(() => _muteTime = d),
        )).toList()),
      ]);
    }

    return ListView(padding: const EdgeInsets.all(16), children: [
      Row(children: [
        IconButton(icon: const Icon(Icons.arrow_back_ios, size: 18), onPressed: widget.onBack),
        const Spacer(),
        const Text('Настройки комментариев', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
        const Spacer(),
        const SizedBox(width: 24),
      ]),
      const Padding(padding: EdgeInsets.fromLTRB(4, 8, 4, 6), child: Text('Управление комментариями', style: TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.w600))),
      _card([
        _sw('Разрешить комментарии', null, _allowComments, (v) => _allowComments = v),
        _sw('Секретные комментарии', 'Разрешить участникам в режиме «Энигма» отправлять секретные комментарии в вашем эфире. Эти комментарии будут видны вам, модераторам и другим участникам в режиме «Энигма».', _secretComments, (v) => _secretComments = v),
        _arrow('Фильтровать комментарии', val: _filterComments ? 'Вкл.' : 'Выкл.', onTap: () => setState(() => _filterComments = !_filterComments)),
        _arrow('Блокировка ключевых слов', val: _blockedWords.isEmpty ? null : _blockedWords, onTap: _editWords),
        _sw('Показывать самый частый ком...', null, _topComment, (v) => _topComment = v),
      ]),
      const Padding(padding: EdgeInsets.fromLTRB(4, 4, 4, 6), child: Text('Управление зрителями', style: TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.w600))),
      _card([
        _arrow('Длительность заглушения', val: _muteTime, onTap: () => setState(() => _pickMute = true)),
      ]),
    ]);
  }
}