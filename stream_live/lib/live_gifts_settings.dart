import 'package:flutter/material.dart';
import 'comment_safety.dart';
import 'live_gifts_settings.dart';
import 'live_rankings_view.dart';
import 'live_recordings_view.dart';
import 'moderators_view.dart';

class LiveSettingsSheet extends StatefulWidget {
  final bool noiseReduce;
  final String quality;
  final Function(bool noise, String qual) onChanged;

  const LiveSettingsSheet({super.key, required this.noiseReduce, required this.quality, required this.onChanged});

  @override
  State<LiveSettingsSheet> createState() => _LiveSettingsSheetState();
}

class _LiveSettingsSheetState extends State<LiveSettingsSheet> {
  late String _quality = widget.quality;
  late bool _noise = widget.noiseReduce;
  int _audIndex = 0, _page = 0; // 0-меню, 1-ауд, 2-кач, 3-спр, 4-безоп, 5-мод, 6-под, 7-рейт, 8-записи
  bool _stab = true, _guard = true, _only18 = false, _ai = false;
  final List<String> _picked = ['@alina_kz'];
  final List<String> _allUsers = ['@alina_kz', '@diana_star', '@madina_vip', '@aigerim_02', '@zarina_kz'];

  void _sync() => widget.onChanged(_noise, _quality);

  void _toggleStab(bool v) {
    setState(() { _stab = v; if (_stab && _quality == '1080p') _quality = '720p'; });
    _sync();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(duration: const Duration(seconds: 2), content: Text(_stab ? '⚡ Адаптивный режим ВКЛ: защита от лагов' : 'Адаптивный режим ВЫКЛ')));
  }

  void _toggle18Plus(bool v) {
    if (!v) { setState(() => _only18 = false); return; }
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: const Text('Вы пометили этот эфир как контент для ограниченной аудитории', textAlign: TextAlign.center, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
        content: RichText(
          textAlign: TextAlign.center,
          text: const TextSpan(
            style: TextStyle(fontSize: 13, color: Colors.black54, height: 1.4),
            children: [
              TextSpan(text: 'Спасибо за помощь в подборе верной аудитории для своего контента.\n\nТрансляция все еще может быть удалена, если она нарушает '),
              TextSpan(text: 'Правила сообщества.', style: TextStyle(color: Color(0xFFFE2C55), fontWeight: FontWeight.w600)),
            ],
          ),
        ),
        actionsAlignment: MainAxisAlignment.spaceEvenly,
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Отмена', style: TextStyle(color: Colors.black54, fontSize: 15))),
          TextButton(onPressed: () { setState(() => _only18 = true); Navigator.pop(ctx); }, child: const Text('OK', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 15))),
        ],
      ),
    );
  }

  Widget _card(List<Widget> ch) => Container(margin: const EdgeInsets.only(bottom: 12), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)), child: Column(children: ch));

  Widget _arrow(IconData ic, String t, {String? val, bool dot = false, VoidCallback? onTap}) => ListTile(
    dense: true, onTap: onTap, leading: Icon(ic, color: Colors.black87, size: 22),
    title: Text(t, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
    trailing: Row(mainAxisSize: MainAxisSize.min, children: [
      if (dot) const Padding(padding: EdgeInsets.only(right: 4), child: CircleAvatar(radius: 3.5, backgroundColor: Color(0xFFFE2C55))),
      if (val != null) Text(val, style: const TextStyle(color: Colors.grey, fontSize: 13)),
      const Icon(Icons.chevron_right, color: Colors.grey, size: 20),
    ]),
  );

  Widget _sw(IconData ic, String t, String sub, bool val, Function(bool) onCh, {VoidCallback? onTitle}) => SwitchListTile(
    dense: true, secondary: Icon(ic, color: Colors.black87, size: 22),
    title: GestureDetector(onTap: onTitle, child: Text(t, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500))),
    subtitle: GestureDetector(onTap: onTitle, child: Text(sub, style: const TextStyle(fontSize: 11, color: Colors.grey))),
    activeColor: const Color(0xFF00C896), value: val, onChanged: (v) { setState(() => onCh(v)); _sync(); },
  );

  @override
  Widget build(BuildContext context) {
    final audLabel = _audIndex == 0 ? 'Все' : (_audIndex == 1 ? 'Друзья' : 'Выбранные (${_picked.length})');
    Widget body;
    if (_page == 4) {
      body = CommentSafetyView(onBack: () => setState(() => _page = 0));
    } else if (_page == 5) {
      body = ModeratorsView(onBack: () => setState(() => _page = 0));
    } else if (_page == 6) {
      body = LiveGiftsSettingsView(onBack: () => setState(() => _page = 0));
    } else if (_page == 7) {
      body = LiveRankingsView(onBack: () => setState(() => _page = 0));
    } else if (_page == 8) {
      body = LiveRecordingsView(onBack: () => setState(() => _page = 0));
    } else if (_page == 1) {
      body = ListView(padding: const EdgeInsets.all(16), children: [
        Row(children: [IconButton(icon: const Icon(Icons.arrow_back_ios, size: 18), onPressed: () => setState(() => _page = 0)), const Text('Кто может смотреть этот эфир', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold))]),
        const Padding(padding: EdgeInsets.symmetric(horizontal: 12), child: Text('Эта настройка применяется только к данной трансляции', style: TextStyle(color: Colors.grey, fontSize: 12))),
        const SizedBox(height: 8),
        _card([
          ListTile(title: const Text('Все', style: TextStyle(fontWeight: FontWeight.w600)), trailing: Icon(_audIndex == 0 ? Icons.radio_button_checked : Icons.radio_button_off, color: _audIndex == 0 ? const Color(0xFFFE2C55) : Colors.grey), onTap: () => setState(() => _audIndex = 0)),
          ListTile(title: const Text('Друзья', style: TextStyle(fontWeight: FontWeight.w600)), subtitle: const Text('Подписчики, на которых вы подписаны • 153 друга >', style: TextStyle(fontSize: 12)), trailing: Icon(_audIndex == 1 ? Icons.radio_button_checked : Icons.radio_button_off, color: _audIndex == 1 ? const Color(0xFFFE2C55) : Colors.grey), onTap: () => setState(() => _audIndex = 1)),
          ListTile(title: const Text('Определенные пользователи', style: TextStyle(fontWeight: FontWeight.w600)), subtitle: const Text('Выберите, кто может смотреть', style: TextStyle(fontSize: 12)), trailing: Icon(_audIndex == 2 ? Icons.radio_button_checked : Icons.radio_button_off, color: _audIndex == 2 ? const Color(0xFFFE2C55) : Colors.grey), onTap: () => setState(() => _audIndex = 2)),
        ]),
        if (_audIndex == 2)
          _card(_allUsers.map((u) => CheckboxListTile(dense: true, activeColor: const Color(0xFFFE2C55), title: Text(u), value: _picked.contains(u), onChanged: (v) => setState(() => v == true ? _picked.add(u) : _picked.remove(u)))).toList()),
      ]);
    } else if (_page == 2) {
      body = ListView(padding: const EdgeInsets.all(16), children: [
        Row(children: [IconButton(icon: const Icon(Icons.arrow_back_ios, size: 18), onPressed: () => setState(() => _page = 0)), const Spacer(), const Text('Качество видео', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)), const Spacer(), const Icon(Icons.speed)]),
        const SizedBox(height: 12),
        _card(['1080p', '720p', '480p'].map((q) => ListTile(
          title: Text(q == '480p' ? '480p  [Рекомендуемые]' : q, style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: Text(q == '1080p' ? 'Наилучшее качество.' : (q == '720p' ? 'Высокое качество.' : 'Самая быстрая загрузка, низкое качество.')),
          trailing: Icon(_quality == q ? Icons.radio_button_checked : Icons.radio_button_off, color: _quality == q ? const Color(0xFFFE2C55) : Colors.grey),
          onTap: () { setState(() { _quality = q; if (q == '1080p') _stab = false; }); _sync(); },
        )).toList()),
      ]);
    } else if (_page == 3) {
      body = ListView(padding: const EdgeInsets.all(20), children: [
        Row(children: [IconButton(icon: const Icon(Icons.arrow_back_ios, size: 18), onPressed: () => setState(() => _page = 0)), const Expanded(child: Text('Адаптивный облегченный режим', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis))]),
        const SizedBox(height: 12),
        const Text('Что такое адаптивный облегченный режим?', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        const Text('При включении адаптивный облегченный режим определяет, когда ваше устройство работает в условиях высокой нагрузки (перегрев, задержки, разряд батареи), и ограничивает фоновые задачи для стабильного эфира. Как только работа стабилизируется, функции восстанавливаются.', style: TextStyle(fontSize: 14, height: 1.45)),
      ]);
    } else {
      body = ListView(padding: const EdgeInsets.all(16), children: [
        Row(children: const [
          Column(children: [CircleAvatar(radius: 24, backgroundColor: Color(0xFFE5E5EA), child: Icon(Icons.shopping_bag_outlined, color: Colors.black87)), SizedBox(height: 4), Text('Таблички', style: TextStyle(fontSize: 11))]),
          SizedBox(width: 20),
          Column(children: [CircleAvatar(radius: 24, backgroundColor: Color(0xFFE5E5EA), child: Icon(Icons.people_outline, color: Colors.black87)), SizedBox(height: 4), Text('Трансляция\nс гостями', textAlign: TextAlign.center, style: TextStyle(fontSize: 11))]),
        ]),
        const SizedBox(height: 16),
        _card([_arrow(Icons.public, 'Кто может смотреть этот эфир', val: audLabel, onTap: () => setState(() => _page = 1)), _arrow(Icons.article_outlined, 'Обо мне', val: 'Скрыто', dot: true)]),
        _card([
          _arrow(Icons.smart_display_outlined, 'Качество трансляции', val: _quality, onTap: () => setState(() => _page = 2)),
