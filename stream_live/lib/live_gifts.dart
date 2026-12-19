import 'dart:math';
import 'package:flutter/material.dart';

class GiftCatalogItem {
  final String id;
  final String name;
  final String emoji;
  final String? assetPath;
  final int cost;
  final String tab; // 'Подарки', 'LIVE FEST', 'Интерактив', 'Песни'
  final String? badge;

  const GiftCatalogItem({
    required this.id,
    required this.name,
    required this.emoji,
    this.assetPath,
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
  GiftCatalogItem(id: 'heart_rain', name: 'Дождь из сер...', emoji: '🩷', cost: 199, tab: 'Подарки'),
  GiftCatalogItem(id: 'cello', name: 'Виолончель в...', emoji: '🎻', cost: 299, tab: 'Подарки'),
  GiftCatalogItem(id: 'hamster', name: 'Просто хомяк', emoji: '🐹', cost: 499, tab: 'Подарки'),
  GiftCatalogItem(id: 'corgi', name: 'Корги-спасате...', emoji: '🐕', cost: 500, tab: 'Подарки'),
  GiftCatalogItem(id: 'swan', name: 'Лебедь', emoji: '🦢', cost: 699, tab: 'Подарки'),
  GiftCatalogItem(id: 'train', name: 'Поезд', emoji: '🚂', cost: 899, tab: 'Подарки'),
  GiftCatalogItem(id: 'silver_car', name: 'Серебряный с...', emoji: '🏎️', cost: 1000, tab: 'Подарки'),
  GiftCatalogItem(id: 'pink_dream', name: 'Розовая мечта', emoji: '🩷', cost: 2988, tab: 'Подарки'),
  GiftCatalogItem(id: 'moto', name: 'Мотоцикл', emoji: '🏍️', cost: 2988, tab: 'Подарки'),
  GiftCatalogItem(id: 'snow_leopard', name: 'Снежный барс', emoji: '🐆', cost: 4500, tab: 'Подарки'),
  GiftCatalogItem(id: 'private_jet', name: 'Частный само...', emoji: '🛩️', cost: 4888, tab: 'Подарки'),
  GiftCatalogItem(id: 'yurt', name: 'Юрта', emoji: '⛺', cost: 5000, tab: 'Подарки'),
  GiftCatalogItem(id: 'wolf', name: 'Волк', emoji: '🐺', cost: 5500, tab: 'Подарки'),
  GiftCatalogItem(id: 'sportcar', name: 'Спорткар', emoji: '🚘', cost: 7000, tab: 'Подарки'),
  GiftCatalogItem(id: 'eagle', name: 'Орел', emoji: '🦅', cost: 12000, tab: 'Подарки'),
  GiftCatalogItem(id: 'stadium', name: 'Стадион', emoji: '🏟️', cost: 15999, tab: 'Подарки'),

  // Вкладка: LIVE FEST
  GiftCatalogItem(id: 'fest_show', name: 'Шоу FEST!', emoji: '🎡', cost: 2999, tab: 'LIVE FEST'),
  GiftCatalogItem(id: 'meteor', name: 'Метеоритный...', emoji: '☄️', cost: 3000, tab: 'LIVE FEST'),
  GiftCatalogItem(id: 'leon', name: 'Leon the Kitten', emoji: '🦁', cost: 4888, tab: 'LIVE FEST'),
  GiftCatalogItem(id: 'unicorn', name: 'Единорог', emoji: '🦄', cost: 5000, tab: 'LIVE FEST'),
  GiftCatalogItem(id: 'mir_fest', name: 'Мир FEST', emoji: '🌐', cost: 9999, tab: 'LIVE FEST'),
  GiftCatalogItem(id: 'galaxy_fest', name: 'Космическая...', emoji: '🌌', cost: 15000, tab: 'LIVE FEST'),

  // Вкладка: Интерактив
  GiftCatalogItem(id: 'match_master', name: 'Мастер матча', emoji: '🧢', cost: 500, tab: 'Интерактив'),
  GiftCatalogItem(id: 'hunter_dog', name: 'Охотничья со...', emoji: '🐕‍🦺', cost: 1000, tab: 'Интерактив'),
  GiftCatalogItem(id: 'treasure', name: 'Сундук с сокро...', emoji: '🧰', cost: 6000, tab: 'Интерактив', badge: 'Взаимодействия'),
  GiftCatalogItem(id: 'wanted', name: 'Вы в розыске!', emoji: '🤠', cost: 9999, tab: 'Интерактив'),

  // Вкладка: Песни
  GiftCatalogItem(id: 'music_friend', name: 'Друг по музыке', emoji: '📻', cost: 299, tab: 'Песни'),
  GiftCatalogItem(id: 'seal_dj', name: 'Тюлень-диджей', emoji: '🦭', cost: 349, tab: 'Песни'),
  GiftCatalogItem(id: 'unison', name: 'Пение в унисон', emoji: '🎤', cost: 399, tab: 'Песни'),
  GiftCatalogItem(id: 'cyber_music', name: 'Кибермузыка', emoji: '🎸', cost: 449, tab: 'Песни'),
  GiftCatalogItem(id: 'dj_set', name: 'Диджейские...', emoji: '🎧', cost: 500, tab: 'Песни'),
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
  late final List<_ParticleSeed> _particles;

  @override
  void initState() {
    super.initState();
    final rnd = Random(widget.item.id + widget.item.combo * 31);
    final isEpic = widget.item.gift.cost >= 1000;
    final count = isEpic ? 65 : 32;

    _particles = List.generate(count, (i) {
      return _ParticleSeed(
        angle: rnd.nextDouble() * 2 * pi,
        speed: 0.25 + rnd.nextDouble() * 0.85,
        size: 6 + rnd.nextDouble() * 14,
        startX: rnd.nextDouble(),
        wobble: rnd.nextDouble() * 2 * pi,
        color: [
          const Color(0xFFFF2C55),
          const Color(0xFFFFC107),
          const Color(0xFF00F2FE),
          const Color(0xFFA855F7),
          const Color(0xFF38EF7D),
          Colors.white,
        ][i % 6],
      );
    });

    _ctrl = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: isEpic ? 3800 : 2500),
    )..forward().whenComplete(() {
        if (mounted) widget.onFinished();
      });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  String _motionType(String id) {
    if (['silver_car', 'pink_dream', 'moto', 'train', 'sportcar', 'yacht'].contains(id)) {
      return 'drive'; // Въезд сбоку со шлейфом
    }
    if (['private_jet', 'eagle', 'meteor', 'galaxy_fest', 'unicorn'].contains(id)) {
      return 'fly'; // Пролёт по диагонали
    }
    if (['box_1', 'heart_rain', 'swan', 'unison', 'music_friend'].contains(id)) {
      return 'rain'; // Дождь из сердец/лепестков/нот
    }
    return 'epic_burst'; // Мощный взрыв + фейерверк по центру
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final motion = _motionType(widget.item.gift.id);
    final isEpic = widget.item.gift.cost >= 1000;

    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, _) {
        final t = _ctrl.value;
        final fade = t < 0.12
            ? (t / 0.12)
            : (t > 0.82 ? ((1.0 - t) / 0.18) : 1.0);

        // Лёгкая кинематографичная тряска экрана для дорогих подарков
        final shake = (isEpic && t > 0.15 && t < 0.45)
            ? sin(t * 95) * 6.0 * (1.0 - (t - 0.15) / 0.3)
            : 0.0;

        // Вычисляем траекторию главного объекта
        double dx = 0;
        double dy = 0;
        double scale = 1.0;

        if (motion == 'drive') {
          // Вылетает слева направо с торможением в центре
          final p = Curves.easeOutCubic.transform(min(t * 1.4, 1.0));
          dx = -size.width * 0.65 * (1.0 - p) + (t > 0.75 ? (t - 0.75) * size.width * 2.5 : 0);
          dy = 25 + sin(t * 28) * 3;
          scale = 0.85 + p * 0.35;
        } else if (motion == 'fly') {
          // Пролёт снизу-слева вверх-вправо по дуге
          final p = Curves.easeInOutCubic.transform(t);
          dx = -size.width * 0.45 + p * size.width * 0.9;
          dy = size.height * 0.22 - sin(p * pi) * size.height * 0.38;
          scale = 0.65 + sin(p * pi) * 0.75;
        } else {
          // Мощное появление по центру с пульсацией
          final pop = Curves.elasticOut.transform(min(t * 2.2, 1.0));
          scale = 0.5 + pop * (isEpic ? 0.85 : 0.65);
          dy = -15 + sin(t * 8) * 8;
        }

        return Transform.translate(
          offset: Offset(shake, shake * 0.5),
          child: Opacity(
            opacity: fade.clamp(0.0, 1.0),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // 1. Фоновое неоновое затемнение для дорогих подарков
                if (isEpic)
                  Container(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        colors: [
                          const Color(0xFFFF2C55).withOpacity(0.28 * sin(t * pi)),
                          const Color(0xFF7000FF).withOpacity(0.18 * sin(t * pi)),
                          Colors.black.withOpacity(0.35 * sin(t * pi)),
                        ],
                      ),
                    ),
                  ),

                // 2. Слой частиц (салюты, лепестки, звёзды)
                CustomPaint(
                  painter: _GiftParticlesPainter(
                    progress: t,
                    particles: _particles,
                    motion: motion,
                    emoji: widget.item.gift.emoji,
                  ),
                ),

                // 3. Главный анимированный подарок
                Center(
                  child: Transform.translate(
                    offset: Offset(dx, dy),
                    child: Transform.scale(
                      scale: scale,
                      child: Container(
                        padding: const EdgeInsets.all(26),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: (isEpic ? const Color(0xFFFFC107) : const Color(0xFFFF2C55))
                                  .withOpacity(0.55),
                              blurRadius: isEpic ? 55 : 35,
                              spreadRadius: isEpic ? 12 : 4,
                            ),
                          ],
                        ),
                        child: Text(
                          widget.item.gift.emoji,
                          style: TextStyle(fontSize: isEpic ? 115 : 88),
                        ),
                      ),
                    ),
                  ),
                ),

                // 4. Фирменный TikTok-баннер слева с комбо-счётчиком x2, x3...
                Positioned(
                  left: 14,
                  bottom: size.height * 0.34,
                  child: Transform.translate(
                    offset: Offset(-180 * (1.0 - Curves.easeOutBack.transform(min(t * 4.5, 1.0))), 0),
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(8, 6, 14, 6),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(30),
                        gradient: LinearGradient(
                          colors: isEpic
                              ? [const Color(0xFFFF512F), const Color(0xFFDD2476), const Color(0xFF7000FF)]
                              : [const Color(0xFFFF2C55).withOpacity(0.92), const Color(0xFF1F1C2C).withOpacity(0.92)],
                        ),
                        border: Border.all(color: Colors.white54, width: 1.2),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFFF2C55).withOpacity(0.5),
                            blurRadius: 16,
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircleAvatar(
                            radius: 17,
                            backgroundColor: Colors.white24,
                            child: Text(
                              widget.item.sender.isNotEmpty ? widget.item.sender[0].toUpperCase() : 'U',
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                widget.item.sender,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12.5,
                                ),
                              ),
                              Text(
                                'отправил(-а) ${widget.item.gift.name}',
                                style: const TextStyle(color: Colors.white70, fontSize: 10.5),
                              ),
                            ],
                          ),
                          const SizedBox(width: 10),
                          Text(widget.item.gift.emoji, style: const TextStyle(fontSize: 28)),
                          if (widget.item.combo > 1) ...[
const SizedBox(width: 6),
Transform.scale(
scale: 1.0 + sin(min(t * 6, 1.0) * pi) * 0.35,
child: Text(
'x${widget.item.combo}',
style: const TextStyle(
color: Color(0xFFFFD200),
fontWeight: FontWeight.w900,
fontStyle: FontStyle.italic,
fontSize: 22,
shadows: [Shadow(color: Colors.black87, blurRadius: 6)],
),
),
),
],
],
),
),
),
),
],
),
),
);
},
);
}
}
class _ParticleSeed {
final double angle;
final double speed;
final double size;
final double startX;
final double wobble;
final Color color;
_ParticleSeed({
required this.angle,
required this.speed,
required this.size,
required this.startX,
required this.wobble,
required this.color,
});
}
class _GiftParticlesPainter extends CustomPainter {
final double progress;
final List<_ParticleSeed> particles;
final String motion;
final String emoji;
_GiftParticlesPainter({
required this.progress,
required this.particles,
required this.motion,
required this.emoji,
});
@override
void paint(Canvas canvas, Size size) {
final center = Offset(size.width / 2, size.height / 2);
// Светящиеся ударные кольца для дорогих подарков
if (motion == 'epic_burst') {
for (int ring = 0; ring < 2; ring++) {
final rProg = ((progress - ring * 0.12) * 1.4).clamp(0.0, 1.0);
if (rProg > 0 && rProg < 1) {
final ringPaint = Paint()
..style = PaintingStyle.stroke
..strokeWidth = 3.5 * (1.0 - rProg)
..color = const Color(0xFFFFC107).withOpacity(0.55 * (1.0 - rProg));
canvas.drawCircle(center, rProg * size.width * 0.55, ringPaint);
}
}
}
for (final p in particles) {
final paint = Paint()
..color = p.color.withOpacity((1.0 - progress * 0.85).clamp(0.0, 1.0))
..style = PaintingStyle.fill;
if (motion == 'rain') {
// Дождь сверху вниз с плавным покачиванием
final x = p.startX * size.width + sin(progress * 6 + p.wobble) * 28;
final y = -30 + progress * (size.height + 60) * (0.7 + p.speed * 0.5);
canvas.drawCircle(Offset(x, y), p.size * 0.45, paint);
} else {
// Салют / световой шлейф из центра
final dist = progress * size.width * 0.65 * p.speed;
final gravity = progress * progress * 90;
final pos = Offset(
center.dx + cos(p.angle) * dist,
center.dy + sin(p.angle) * dist + gravity,
);
canvas.drawCircle(pos, p.size * 0.42 * (1.0 - progress * 0.5), paint);
}
}
}
@override
bool shouldRepaint(covariant _GiftParticlesPainter oldDelegate) =>
oldDelegate.progress != progress;
}
