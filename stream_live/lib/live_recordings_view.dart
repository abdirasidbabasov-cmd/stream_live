import 'package:flutter/material.dart';

class LiveRecordingsView extends StatefulWidget {
  final VoidCallback onBack;
  const LiveRecordingsView({super.key, required this.onBack});

  @override
  State<LiveRecordingsView> createState() => _LiveRecordingsViewState();
}

class _LiveRecordingsViewState extends State<LiveRecordingsView> {
  bool _autoHighlights = false;
  bool _shareGuests = false;
  bool _shareGifters = false;
  final List<String> _mods = ['Болексын', 'Makosya 🐱', '@alina_kz'];
  final List<String> _selectedMods = [];

  void _pickMods() {
    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          title: const Text('Доступ к записям для модераторов', style: TextStyle(fontSize: 16)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: _mods.map((m) => CheckboxListTile(
              dense: true,
              activeColor: const Color(0xFFFE2C55),
              title: Text(m),
              value: _selectedMods.contains(m),
              onChanged: (v) {
                setDlg(() => v == true ? _selectedMods.add(m) : _selectedMods.remove(m));
                setState(() {});
              },
            )).toList(),
          ),
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFE2C55)),
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Готово', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _card(List<Widget> ch) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
    child: Column(children: ch),
  );

  Widget _sw(String title, String sub, bool val, Function(bool) onCh) => SwitchListTile(
    contentPadding: const EdgeInsets.symmetric(horizontal: 6),
    title: Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
    subtitle: Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Text(sub, style: const TextStyle(fontSize: 12, color: Colors.grey, height: 1.35)),
    ),
    activeColor: const Color(0xFF00C896),
    value: val,
    onChanged: (v) => setState(() => onCh(v)),
  );

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(children: [
          IconButton(icon: const Icon(Icons.arrow_back_ios, size: 18), onPressed: widget.onBack),
          const Spacer(),
          const Text('Записи трансляций', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          const Spacer(),
          const SizedBox(width: 24),
        ]),
        const SizedBox(height: 12),
        _card([
          _sw('Автоматически публиковать лучшие моменты', 'Каждые 20 минут эфира будет публиковаться общедоступное видео с лучшими моментами. Подробнее', _autoHighlights, (v) => _autoHighlights = v),
        ]),
        _card([
          _sw('Делиться записями с гостями', 'После каждой трансляции с гостями гости будут получать входящие уведомления о записях.', _shareGuests, (v) => _shareGuests = v),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 6),
            onTap: _pickMods,
            title: const Text('Делиться записями с модераторами', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
            subtitle: const Padding(
              padding: EdgeInsets.only(top: 4),
              child: Text('После каждой трансляции выбранные модераторы будут получать входящие уведомления о записях.', style: TextStyle(fontSize: 12, color: Colors.grey, height: 1.35)),
            ),
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              Text('${_selectedMods.length}', style: const TextStyle(color: Colors.grey, fontSize: 14)),
              const Icon(Icons.chevron_right, color: Colors.grey, size: 20),
            ]),
          ),
          _sw('Поделиться лучшими моментами с дарителями', 'После каждого эфира дарители получат входящие уведомления о лучших моментах. Подробнее', _shareGifters, (v) => _shareGifters = v),
        ]),
      ],
    );
  }
}
