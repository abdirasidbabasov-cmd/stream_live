import 'package:flutter/material.dart';

class LiveRankingsView extends StatefulWidget {
  final VoidCallback onBack;
  const LiveRankingsView({super.key, required this.onBack});

  @override
  State<LiveRankingsView> createState() => _LiveRankingsViewState();
}

class _LiveRankingsViewState extends State<LiveRankingsView> {
  bool _creatorRank = true;
  bool _gameRank = true;
  bool _rankNotify = true;

  Widget _sw(String title, String sub, bool val, Function(bool) onCh) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: SwitchListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
      title: Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Text(sub, style: const TextStyle(fontSize: 12, color: Colors.grey, height: 1.35)),
      ),
      activeColor: const Color(0xFF00C896),
      value: val,
      onChanged: (v) => setState(() => onCh(v)),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(children: [
          IconButton(icon: const Icon(Icons.arrow_back_ios, size: 18), onPressed: widget.onBack),
          const Spacer(),
          const Text('Рейтинги', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          const Spacer(),
          const SizedBox(width: 24),
        ]),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
          child: Column(children: [
            _sw('Рейтинг авторов трансляций', 'Разрешает показывать ваши имя пользователя и данные об активности в рейтингах авторов эфиров. Переключатель не действует для кампаний в эфире.', _creatorRank, (v) => _creatorRank = v),
            _sw('Игровой рейтинг', 'Разрешить показывать ваше имя пользователя и сведения о трансляции в игровом рейтинге.', _gameRank, (v) => _gameRank = v),
            _sw('Уведомления о рейтинге авторов', 'Включите, чтобы получать уведомления об обновлениях и изменениях рейтинга.', _rankNotify, (v) => _rankNotify = v),
          ]),
        ),
      ],
    );
  }
}
