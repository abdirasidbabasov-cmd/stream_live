import 'package:flutter/material.dart';

class LiveGiftsSettingsView extends StatefulWidget {
  final VoidCallback onBack;
  const LiveGiftsSettingsView({super.key, required this.onBack});

  @override
  State<LiveGiftsSettingsView> createState() => _LiveGiftsSettingsViewState();
}

class _LiveGiftsSettingsViewState extends State<LiveGiftsSettingsView> {
  bool _allowGifts = true;
  bool _giftGallery = true;
  bool _songGifts = true;
  bool _songSound = true;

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
          const Text('Подарки из прямых эфиров', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const Spacer(),
          const SizedBox(width: 24),
        ]),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
          child: Column(children: [
            _sw('Подарки из прямых эфиров', 'Разрешить зрителям отправлять Подарки во время трансляции.', _allowGifts, (v) => _allowGifts = v),
            _sw('Галерея Подарков', 'Разрешить зрителям подсвечивать Подарки в вашей Галерее Подарков и становиться титульными дарителями во время ваших эфиров.', _giftGallery, (v) => _giftGallery = v),
            _sw('Песни для эфира: разрешить Подарки', 'Разрешите зрителям отправлять Подарки с музыкальными фрагментами.', _songGifts, (v) => _songGifts = v),
            _sw('Песни для эфира: включить звук', 'Отключите, если не хотите слышать звук Подарков «Песни для эфира».', _songSound, (v) => _songSound = v),
          ]),
        ),
      ],
    );
  }
}
