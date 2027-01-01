import 'dart:ui';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';
import 'dart:math';
import 'package:flutter/material.dart';

class GiftCatalogItem {
  final String id;
  final String name;
  final String emoji;
  final String? assetPath;
  final String? videoAsset;
  final int cost;
  final String tab; // 'Подарки', 'LIVE FEST', 'Интерактив', 'Песни'
  final String? badge;

  const GiftCatalogItem({
    required this.id,
    required this.name,
    required this.emoji,
    this.assetPath,
    this.videoAsset,
    required this.cost,
    this.tab = 'Подарки',
    this.badge,
  });
}

class ActiveGiftAnimation {
  final int id;
  final String sender;
  final String target;
  final GiftCatalogItem gift;
  final int combo;

  const ActiveGiftAnimation({
    required this.id,
    required this.sender,
    required this.target,
    required this.gift,
    this.combo = 1,
  });
}

const List<GiftCatalogItem> kAllLiveGifts = [
  // Вкладка: Подарки (популярные и основные со скриншотов)
  GiftCatalogItem(id: 'box_1', name: 'Подарок с...', emoji: '🎁', cost: 1, tab: 'Подарки'),
  GiftCatalogItem(id: 'heart_rain', assetPath: 'assets/gifts/heart_rain.jpeg', name: 'Дождь из сер...', emoji: '🩷', cost: 1, tab: 'Подарки'),
  GiftCatalogItem(id: 'cello', assetPath: 'assets/gifts/cello.jpeg', name: 'Виолончель в...', emoji: '🎻', cost: 1, tab: 'Подарки'),
    GiftCatalogItem(id: 'corgi', assetPath: 'assets/gifts/corgi.jpeg', name: 'Корги-спасате...', emoji: '🐕', cost: 1, tab: 'Подарки'),
  GiftCatalogItem(id: 'swan', name: 'Лебедь', emoji: '🦢', cost: 1, tab: 'Подарки'),
  GiftCatalogItem(id: 'train', videoAsset: 'assets/gift_videos/train.mp4', assetPath: 'assets/gifts/train.jpeg', name: 'Поезд', emoji: '🚂', cost: 1, tab: 'Подарки'),
  GiftCatalogItem(id: 'silver_car', assetPath: 'assets/gifts/sportcar.jpeg', name: 'Серебряный с...', emoji: '🏎️', cost: 1, tab: 'Подарки'),
  GiftCatalogItem(id: 'pink_dream', assetPath: 'assets/gifts/tiger.jpeg', name: 'Тигр', emoji: '🩷', cost: 1, tab: 'Подарки'),
  GiftCatalogItem(id: 'moto', assetPath: 'assets/gifts/moto.jpeg', name: 'Мотоцикл', emoji: '🏍️', cost: 1, tab: 'Подарки'),
  GiftCatalogItem(id: 'snow_leopard', assetPath: 'assets/gifts/snow_leopard.jpeg', name: 'Снежный барс', emoji: '🐆', cost: 1, tab: 'Подарки'),
  GiftCatalogItem(id: 'private_jet', assetPath: 'assets/gifts/private_jet.jpeg', name: 'Частный само...', emoji: '🛩️', cost: 1, tab: 'Подарки'),
  GiftCatalogItem(id: 'yurt', assetPath: 'assets/gifts/ice_dragon.jpeg', name: 'Ледяной Дракон', emoji: '⛺', cost: 1, tab: 'Подарки'),
  GiftCatalogItem(id: 'wolf', assetPath: 'assets/gifts/moon_wolf.jpeg', name: 'Волк', emoji: '🐺', cost: 1, tab: 'Подарки'),
  GiftCatalogItem(id: 'sportcar', assetPath: 'assets/gifts/sportcar.jpeg', name: 'Спорткар', emoji: '🚘', cost: 1, tab: 'Подарки'),
  GiftCatalogItem(id: 'eagle', assetPath: 'assets/gifts/divine_eagle.jpeg', name: 'Орел', emoji: '🦅', cost: 1, tab: 'Подарки'),
    GiftCatalogItem(id: 'swordsman', assetPath: 'assets/gifts/swordsman.jpeg', videoAsset: 'assets/gift_videos/swordsman.mp4', name: 'Мечник', emoji: '⚔️', cost: 1, tab: 'Подарки'),
  GiftCatalogItem(id: 'bmw_m3', assetPath: 'assets/gifts/bmw_m3.jpeg', name: 'BMW M3', emoji: '🏎️', videoAsset: 'assets/gift_videos/bmw_m3.mp4', cost: 1, tab: 'Подарки'),
  GiftCatalogItem(id: 'spearman', assetPath: 'assets/gifts/spearman.png', name: 'Божественный копейщик', emoji: '🔱', videoAsset: 'assets/gift_videos/spearman.mp4', cost: 1, tab: 'Подарки'),
  GiftCatalogItem(id: 'dragon', assetPath: 'assets/gifts/dragon.jpeg', name: 'Огненный дракон', emoji: '🐉', videoAsset: 'assets/gift_videos/dragon.mp4', cost: 1, tab: 'Подарки'),
  GiftCatalogItem(id: 'stadium', assetPath: 'assets/gifts/fire_phoenix.jpeg', name: 'Феникс', emoji: '🏟️', cost: 1, tab: 'Подарки'),

  // Вкладка: LIVE FEST
  GiftCatalogItem(id: 'fest_show', name: 'Шоу FEST!', emoji: '🎡', cost: 1, tab: 'LIVE FEST'),
  GiftCatalogItem(id: 'meteor', assetPath: 'assets/gifts/meteor.jpeg', name: 'Метеоритный...', emoji: '☄️', cost: 1, tab: 'Подарки'),
  GiftCatalogItem(id: 'leon', name: 'Leon the Kitten', emoji: '🦁', cost: 1, tab: 'LIVE FEST'),
  GiftCatalogItem(id: 'unicorn', assetPath: 'assets/gifts/unicorn.jpeg', name: 'Единорог', emoji: '🦄', cost: 1, tab: 'Подарки'),
  GiftCatalogItem(id: 'mir_fest', name: 'Мир FEST', emoji: '🌐', cost: 1, tab: 'LIVE FEST'),
  GiftCatalogItem(id: 'galaxy_fest', assetPath: 'assets/gifts/galaxy_fest.jpeg', name: 'Космическая...', emoji: '🌌', cost: 1, tab: 'Подарки'),

  // Вкладка: Интерактив
  GiftCatalogItem(id: 'match_master', name: 'Мастер матча', emoji: '🧢', cost: 1, tab: 'Интерактив'),
  GiftCatalogItem(id: 'hunter_dog', name: 'Охотничья со...', emoji: '🐕‍🦺', cost: 1, tab: 'Интерактив'),
  GiftCatalogItem(id: 'treasure', name: 'Сундук с сокро...', emoji: '🧰', cost: 1, tab: 'Интерактив', badge: 'Взаимодействия'),
  GiftCatalogItem(id: 'wanted', name: 'Вы в розыске!', emoji: '🤠', cost: 1, tab: 'Интерактив'),

  // Вкладка: Песни
  GiftCatalogItem(id: 'music_friend', name: 'Друг по музыке', emoji: '📻', cost: 1, tab: 'Песни'),
  GiftCatalogItem(id: 'seal_dj', name: 'Тюлень-диджей', emoji: '🦭', cost: 1, tab: 'Песни'),
  GiftCatalogItem(id: 'unison', name: 'Пение в унисон', emoji: '🎤', cost: 1, tab: 'Песни'),
  GiftCatalogItem(id: 'cyber_music', name: 'Кибермузыка', emoji: '🎸', cost: 1, tab: 'Песни'),
  GiftCatalogItem(id: 'dj_set', name: 'Диджейские...', emoji: '🎧', cost: 1, tab: 'Песни'),
];

Future<void> showEnhancedGiftsSheet({
  required BuildContext context,
  required String targetLabel,
  required int initialBalance,
  required bool Function(GiftCatalogItem gift, int combo) onSendGift,
}) {
  return showModalBottomSheet(
    context: context,
    backgroundColor: const Color(0xFF121218),
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
    ),
    builder: (ctx) => _TikTokStyleGiftsSheet(
      targetLabel: targetLabel,
      initialBalance: initialBalance,
      onSendGift: onSendGift,
    ),
  );
}

class _TikTokStyleGiftsSheet extends StatefulWidget {
  final String targetLabel;
  final int initialBalance;
  final bool Function(GiftCatalogItem gift, int combo) onSendGift;

  const _TikTokStyleGiftsSheet({
    required this.targetLabel,
    required this.initialBalance,
    required this.onSendGift,
  });

  @override
  State<_TikTokStyleGiftsSheet> createState() => _TikTokStyleGiftsSheetState();
}

class _TikTokStyleGiftsSheetState extends State<_TikTokStyleGiftsSheet> {
  String _activeTab = 'Подарки';
  String? _selectedId;
  late int _balance;
  int _combo = 0;

  @override
  void initState() {
    super.initState();
    _balance = widget.initialBalance;
  }

  @override
  Widget build(BuildContext context) {
    final tabs = ['Подарки', 'LIVE FEST', 'Интерактив', 'Песни'];
    final items = kAllLiveGifts.where((g) => g.tab == _activeTab).toList();

    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Верхняя полоса прогресса уровня (как на скриншоте)
          Container(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: Colors.white10)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        '230 очков опыта до нового уровня',
                        style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                    ),
                    Text(
                      widget.targetLabel,
                      style: const TextStyle(color: Colors.white54, fontSize: 11),
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.chevron_right_rounded, color: Colors.white54, size: 18),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2B3553),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.shield_rounded, color: Color(0xFF60A5FA), size: 11),
                          SizedBox(width: 2),
                          Text('12', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: const LinearProgressIndicator(
                          value: 0.68,
                          minHeight: 4,
                          backgroundColor: Colors.white12,
                          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF8B5CF6)),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Сетка подарков 4 колонки x 3 ряда
          SizedBox(
            height: 295,
            child: GridView.builder(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 6),
              itemCount: items.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                mainAxisSpacing: 8,
                crossAxisSpacing: 6,
                childAspectRatio: 0.80,
              ),
              itemBuilder: (_, i) {
                final g = items[i];
                final isSelected = _selectedId == g.id;

                return GestureDetector(
                  onTap: () {
                    if (!isSelected) {
                      setState(() {
                        _selectedId = g.id;
                        _combo = 0;
                      });
                    } else {
                      final nextCombo = _combo + 1;
                      if (widget.onSendGift(g, nextCombo)) {
                        setState(() {
                          _balance -= g.cost;
                          _combo = nextCombo;
                        });
                      }
                    }
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: isSelected ? const Color(0xFF1F202C) : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                      border: isSelected ? Border.all(color: Colors.white24) : null,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Center(
                            child: g.assetPath != null
                                ? Image.asset(g.assetPath!, width: 48, height: 48, fit: BoxFit.contain)
                                : Text(g.emoji, style: const TextStyle(fontSize: 38)),
                          ),
                        ),
                        if (isSelected)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 5),
                            decoration: const BoxDecoration(
                              color: Color(0xFFFF2C55),
                              borderRadius: BorderRadius.vertical(bottom: Radius.circular(11)),
                            ),
                            child: Text(
                              _combo > 0 ? 'Отправить x${_combo + 1}' : 'Отправить',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          )
                        else ...[
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 2),
                            child: Text(
                              g.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w500),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 11,
                                height: 11,
                                decoration: const BoxDecoration(
                                  color: Color(0xFFFFC107),
                                  shape: BoxShape.circle,
                                ),
                                child: const Center(
                                  child: Text('¢', style: TextStyle(color: Colors.black, fontSize: 8, fontWeight: FontWeight.bold)),
                                ),
                              ),
                              const SizedBox(width: 3),
                              Text(
                                '${g.cost}',
                                style: const TextStyle(color: Colors.white70, fontSize: 10.5, fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // Нижняя панель вкладок и баланса монет (как на скриншоте)
          Container(
            padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: Colors.white10)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: tabs.map((t) {
                        final active = _activeTab == t;
                        return GestureDetector(
                          onTap: () => setState(() {
                            _activeTab = t;
_selectedId = null;
_combo = 0;
}),
child: Padding(
padding: const EdgeInsets.only(right: 14),
child: Text(
t,
style: TextStyle(
color: active ? Colors.white : Colors.white54,
fontSize: 12.5,
fontWeight: active ? FontWeight.w800 : FontWeight.w500,
),
),
),
);
}).toList(),
),
),
),
Container(
padding: const EdgeInsets.all(5),
decoration: BoxDecoration(
color: Colors.white10,
borderRadius: BorderRadius.circular(8),
),
child: const Icon(Icons.workspace_premium_rounded, color: Colors.white70, size: 16),
),
const SizedBox(width: 8),
Container(
padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
decoration: BoxDecoration(
color: Colors.white10,
borderRadius: BorderRadius.circular(14),
),
child: Row(
mainAxisSize: MainAxisSize.min,
children: [
const CircleAvatar(
radius: 7,
backgroundColor: Color(0xFFFFC107),
child: Text('¢', style: TextStyle(color: Colors.black, fontSize: 9, fontWeight: FontWeight.bold)),
),
const SizedBox(width: 4),
Text(
'$_balance >',
style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w800),
),
],
),
),
],
),
),
],
),
);
}
}


class GiftOverlayLayer extends StatelessWidget {
  final ActiveGiftAnimation? activeGift;
  final VoidCallback onFinished;

  const GiftOverlayLayer({
    super.key,
    required this.activeGift,
    required this.onFinished,
  });

  @override
  Widget build(BuildContext context) {
    if (activeGift == null) return const SizedBox.shrink();
    return IgnorePointer(
      child: _TikTokFullScreenGiftStage(
        key: ValueKey('${activeGift!.id}_${activeGift!.combo}'),
        item: activeGift!,
        onFinished: onFinished,
      ),
    );
  }
}

class _TikTokFullScreenGiftStage extends StatefulWidget {
  final ActiveGiftAnimation item;
  final VoidCallback onFinished;

  const _TikTokFullScreenGiftStage({
    super.key,
    required this.item,
    required this.onFinished,
  });

  @override
  State<_TikTokFullScreenGiftStage> createState() => _TikTokFullScreenGiftStageState();
}

class _TikTokFullScreenGiftStageState extends State<_TikTokFullScreenGiftStage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  VideoPlayerController? _videoCtrl;
  bool _hasVideo = false;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3500),
    );
    _initGiftVideoOrFallback();
  }

  Future<void> _initGiftVideoOrFallback() async {
    final videoPath = 'assets/gift_videos/${widget.item.gift.id}.mp4';
    try {
      await rootBundle.load(videoPath);
      final vc = VideoPlayerController.asset(videoPath);
      await vc.initialize();
      if (!mounted) {
        vc.dispose();
        return;
      }
      vc.setLooping(false);
      vc.setVolume(1.0);
      vc.addListener(() {
        if (vc.value.isInitialized &&
            vc.value.position >= vc.value.duration &&
            vc.value.duration > Duration.zero) {
          if (mounted) widget.onFinished();
        }
      });
      setState(() {
        _videoCtrl = vc;
        _hasVideo = true;
      });
      await vc.play();
    } catch (_) {
      // Если .mp4 для этого подарка ещё не добавлен — запускаем встроенную анимацию
      if (mounted) {
        _ctrl.forward().whenComplete(() {
          if (mounted) widget.onFinished();
        });
      }
    }
  }

  @override
  void dispose() {
    _videoCtrl?.dispose();
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Stack(
      fit: StackFit.expand,
      children: [
        // 1. Полноэкранный 3D-видеоролик подарка (если есть assets/gift_videos/<id>.mp4)
        if (_hasVideo && _videoCtrl != null && _videoCtrl!.value.isInitialized)
          Align(
            alignment: Alignment.bottomCenter,
            child: AspectRatio(
              aspectRatio: 9 / 10,
              child: RepaintBoundary(
                child: ShaderMask(
                  blendMode: BlendMode.dstIn,
                  shaderCallback: (Rect bounds) {
                    return const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.white,
                        Colors.white,
                      ],
                      stops: [0.0, 0.28, 1.0],
                    ).createShader(bounds);
                  },
                  child: FittedBox(
                    fit: BoxFit.cover,
                    child: SizedBox(
                      width: _videoCtrl!.value.size.width,
                      height: _videoCtrl!.value.size.height,
                      child: VideoPlayer(_videoCtrl!),
                    ),
                  ),
                ),
              ),
            ),
          ),

        // 2. Компактная полупрозрачная плашка отправителя над нижней сценой (как в TikTok)
        Positioned(
          left: 12,
          bottom: size.height * 0.36,
          child: Container(
            padding: const EdgeInsets.fromLTRB(6, 4, 10, 4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: Colors.black.withOpacity(0.42),
              border: Border.all(color: Colors.white24, width: 0.8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 13,
                  backgroundColor: Colors.white24,
                  child: Text(
                    widget.item.sender.isNotEmpty ? widget.item.sender[0].toUpperCase() : 'U',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11),
                  ),
                ),
                const SizedBox(width: 6),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.item.sender,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 11),
                    ),
                    Text(
                      'отправил(-а) ' + widget.item.gift.name,
                      style: const TextStyle(color: Colors.white70, fontSize: 9.5),
                    ),
                  ],
                ),
                const SizedBox(width: 6),
                widget.item.gift.assetPath != null ? Image.asset(widget.item.gift.assetPath!, width: 26, height: 26, fit: BoxFit.contain) : Text(widget.item.gift.emoji, style: const TextStyle(fontSize: 20)),
                if (widget.item.combo > 1) ...[
                  const SizedBox(width: 4),
                  Text(
                    "x\${widget.item.combo}",
                    style: const TextStyle(
                      color: Color(0xFFFFD200),
                      fontWeight: FontWeight.w900,
                      fontStyle: FontStyle.italic,
                      fontSize: 16,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}


ActiveGiftAnimation? tryBuildNetworkGift(List<Map<String, dynamic>> msgs, String myName, Set<String> seenKeys) {
  if (msgs.isEmpty) return null;
  final last = msgs.last;
  final user = (last['user'] ?? '').toString();
  final text = (last['text'] ?? '').toString();
  final key = "\$user|\$text|\${msgs.length}";
  if (seenKeys.contains(key)) return null;
  seenKeys.add(key);
  if (user == myName || !text.contains('отправил(-а)')) return null;
  for (final g in kAllLiveGifts) {
    if (text.contains(g.name)) {
      int combo = 1;
      final m = RegExp(r'x(\d+)').firstMatch(text);
      if (m != null) combo = int.tryParse(m.group(1) ?? '1') ?? 1;
      return ActiveGiftAnimation(id: msgs.length + 1000, sender: user, target: 'Эфир', gift: g, combo: combo);
    }
  }
  return null;
}
