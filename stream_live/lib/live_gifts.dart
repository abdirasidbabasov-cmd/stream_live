import 'dart:math';
import 'package:flutter/material.dart';

class GiftCatalogItem {
  final String id;
  final String name;
  final String emoji;
  final int cost;
  final String category; // 'Классика', 'VIP', 'Люкс'
  final List<Color> colors;

  const GiftCatalogItem({
    required this.id,
    required this.name,
    required this.emoji,
    required this.cost,
    required this.category,
    required this.colors,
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
  GiftCatalogItem(id: 'rose', name: 'Роза', emoji: '🌹', cost: 10, category: 'Классика', colors: [Color(0xFFFF416C), Color(0xFFFF4B2B)]),
  GiftCatalogItem(id: 'fire', name: 'Огонь', emoji: '🔥', cost: 30, category: 'Классика', colors: [Color(0xFFF7971E), Color(0xFFFFD200)]),
  GiftCatalogItem(id: 'heart', name: 'Неон-сердце', emoji: '💖', cost: 50, category: 'Классика', colors: [Color(0xFFEC008C), Color(0xFFFC6767)]),
  GiftCatalogItem(id: 'kiss', name: 'Поцелуй', emoji: '💋', cost: 100, category: 'Классика', colors: [Color(0xFFF953C6), Color(0xFFB91D73)]),

  GiftCatalogItem(id: 'crown', name: 'Корона', emoji: '👑', cost: 200, category: 'VIP', colors: [Color(0xFFFFB75E), Color(0xFFED8F03)]),
  GiftCatalogItem(id: 'diamond', name: 'Бриллиант', emoji: '💎', cost: 350, category: 'VIP', colors: [Color(0xFF00C6FF), Color(0xFF0072FF)]),
  GiftCatalogItem(id: 'car', name: 'Спорткар', emoji: '🏎️', cost: 500, category: 'VIP', colors: [Color(0xFF8E2DE2), Color(0xFF4A00E0)]),
  GiftCatalogItem(id: 'fireworks', name: 'Салют', emoji: '🎆', cost: 1000, category: 'VIP', colors: [Color(0xFF11998E), Color(0xFF38EF7D)]),

  GiftCatalogItem(id: 'yacht', name: 'Яхта', emoji: '🛥️', cost: 2500, category: 'Люкс', colors: [Color(0xFF00B4DB), Color(0xFF0083B0)]),
  GiftCatalogItem(id: 'jet', name: 'Частный джет', emoji: '🛩️', cost: 5000, category: 'Люкс', colors: [Color(0xFFDA22FF), Color(0xFF9733EE)]),
  GiftCatalogItem(id: 'castle', name: 'Замок', emoji: '🏰', cost: 10000, category: 'Люкс', colors: [Color(0xFFFF512F), Color(0xFFDD2476)]),
  GiftCatalogItem(id: 'galaxy', name: 'Галактика', emoji: '🌌', cost: 25000, category: 'Люкс', colors: [Color(0xFF4776E6), Color(0xFF8E54E9)]),
];

/// Показывает современное окно подарков с категориями и комбо-отправкой
Future<void> showEnhancedGiftsSheet({
  required BuildContext context,
  required String targetLabel,
  required int initialBalance,
  required bool Function(GiftCatalogItem gift, int combo) onSendGift,
}) {
  return showModalBottomSheet(
    context: context,
    backgroundColor: const Color(0xFF111420),
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => _EnhancedGiftsSheetBody(
      targetLabel: targetLabel,
      initialBalance: initialBalance,
      onSendGift: onSendGift,
    ),
  );
}

class _EnhancedGiftsSheetBody extends StatefulWidget {
  final String targetLabel;
  final int initialBalance;
  final bool Function(GiftCatalogItem gift, int combo) onSendGift;

  const _EnhancedGiftsSheetBody({
    required this.targetLabel,
    required this.initialBalance,
    required this.onSendGift,
  });

  @override
  State<_EnhancedGiftsSheetBody> createState() => _EnhancedGiftsSheetBodyState();
}

class _EnhancedGiftsSheetBodyState extends State<_EnhancedGiftsSheetBody> {
  String _selectedCategory = 'Все';
  GiftCatalogItem _selectedGift = kAllLiveGifts.first;
  late int _balance;
  int _comboCount = 0;
  String? _lastSentId;

  @override
  void initState() {
    super.initState();
    _balance = widget.initialBalance;
  }

  @override
  Widget build(BuildContext context) {
    final categories = ['Все', 'Классика', 'VIP', 'Люкс'];
    final items = _selectedCategory == 'Все'
        ? kAllLiveGifts
        : kAllLiveGifts.where((g) => g.category == _selectedCategory).toList();

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 38,
              height: 4,
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: Text(
                    widget.targetLabel,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF00F0).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFFF00F0).withOpacity(0.45)),
                  ),
                  child: Text(
                    'Баланс: $_balance ⚡',
                    style: const TextStyle(
                      color: Color(0xFFFF66F7),
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Вкладки категорий
            Row(
              children: categories.map((cat) {
                final active = _selectedCategory == cat;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedCategory = cat),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        gradient: active
                            ? const LinearGradient(colors: [Color(0xFFFF00F0), Color(0xFF7000FF)])
                            : null,
                        color: active ? null : Colors.white.withOpacity(0.08),
                      ),
                      child: Text(
                        cat,
                        style: TextStyle(
                          color: active ? Colors.white : Colors.white60,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            // Сетка подарков
            SizedBox(
              height: 230,
              child: GridView.builder(
                itemCount: items.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  childAspectRatio: 0.78,
                ),
                itemBuilder: (_, i) {
                  final g = items[i];
                  final isSel = g.id == _selectedGift.id;
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        if (_selectedGift.id != g.id) {
                          _comboCount = 0;
                        }
                        _selectedGift = g;
                      });
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      decoration: BoxDecoration(
                        color: isSel
                            ? g.colors.first.withOpacity(0.22)
                            : const Color(0xFF1A1E2E),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isSel ? g.colors.first : Colors.white12,
                          width: isSel ? 1.6 : 1.0,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(g.emoji, style: const TextStyle(fontSize: 28)),
                          const SizedBox(height: 4),
                          Text(
                            g.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${g.cost} ⚡',
                            style: const TextStyle(
                              color: Color(0xFFFFD200),
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
},
),
),
const SizedBox(height: 10),
// Нижняя кнопка отправки с комбо
Row(
children: [
Expanded(
child: Text(
'Выбрано: ${_selectedGift.emoji} ${_selectedGift.name} (${_selectedGift.cost} ⚡)',
style: const TextStyle(color: Colors.white70, fontSize: 12),
),
),
GestureDetector(
onTap: () {
final nextCombo = (_lastSentId == _selectedGift.id) ? _comboCount + 1 : 1;
final ok = widget.onSendGift(_selectedGift, nextCombo);
if (ok) {
setState(() {
_balance -= _selectedGift.cost;
_lastSentId = _selectedGift.id;
_comboCount = nextCombo;
});
}
},
child: Container(
padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 11),
decoration: BoxDecoration(
borderRadius: BorderRadius.circular(22),
gradient: LinearGradient(colors: _selectedGift.colors),
boxShadow: [
BoxShadow(
color: _selectedGift.colors.first.withOpacity(0.45),
blurRadius: 12,
),
],
),
child: Text(
_comboCount > 0 ? 'Отправить x${_comboCount + 1}' : 'Отправить',
style: const TextStyle(
color: Colors.white,
fontWeight: FontWeight.w900,
fontSize: 13,
),
),
),
),
],
),
],
),
),
);
}
}
/// Полноэкранный слой анимации отправленного подарка с салютом и баннером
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
child: AnimatedGiftStage(
key: ValueKey('${activeGift!.id}${activeGift!.combo}'),
item: activeGift!,
onFinished: onFinished,
),
);
}
}
class _AnimatedGiftStage extends StatefulWidget {
final ActiveGiftAnimation item;
final VoidCallback onFinished;
const _AnimatedGiftStage({
super.key,
required this.item,
required this.onFinished,
});
@override
State<_AnimatedGiftStage> createState() => _AnimatedGiftStageState();
}
class _AnimatedGiftStageState extends State<_AnimatedGiftStage>
with SingleTickerProviderStateMixin {
late final AnimationController _ctrl;
@override
void initState() {
super.initState();
_ctrl = AnimationController(
vsync: this,
duration: Duration(milliseconds: widget.item.gift.cost >= 500 ? 3200 : 2200),
)..forward().whenComplete(() {
if (mounted) widget.onFinished();
});
}
@override
void dispose() {
_ctrl.dispose();
super.dispose();
}
@override
Widget build(BuildContext context) {
return AnimatedBuilder(
animation: _ctrl,
builder: (context, child) {
final t = _ctrl.value;
final opacity = t < 0.15
? (t / 0.15)
: (t > 0.8 ? ((1.0 - t) / 0.2) : 1.0);
final scale = 0.65 + sin(min(t * 1.4, 1.0) * pi) * 0.55;
return Center(
child: Opacity(
opacity: opacity.clamp(0.0, 1.0),
child: Column(
mainAxisSize: MainAxisSize.min,
children: [
// Светящаяся аура подарка
Transform.scale(
scale: scale,
child: Container(
padding: const EdgeInsets.all(24),
decoration: BoxDecoration(
shape: BoxShape.circle,
gradient: RadialGradient(
colors: [
widget.item.gift.colors.first.withOpacity(0.55),
widget.item.gift.colors.last.withOpacity(0.15),
Colors.transparent,
],
),
),
child: Text(
widget.item.gift.emoji,
style: TextStyle(
fontSize: widget.item.gift.cost >= 500 ? 96 : 74,
),
),
),
),
const SizedBox(height: 8),
// Неоновый баннер отправителя и комбо
Container(
padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
decoration: BoxDecoration(
borderRadius: BorderRadius.circular(24),
gradient: LinearGradient(colors: widget.item.gift.colors),
border: Border.all(color: Colors.white70, width: 1.3),
boxShadow: [
BoxShadow(
color: widget.item.gift.colors.first.withOpacity(0.6),
blurRadius: 16,
),
],
),
child: Row(
mainAxisSize: MainAxisSize.min,
children: [
Text(
'${widget.item.sender} → ${widget.item.gift.name}',
style: const TextStyle(
color: Colors.white,
fontWeight: FontWeight.w900,
fontSize: 13,
),
),
if (widget.item.combo > 1) ...[
const SizedBox(width: 8),
Container(
padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
decoration: BoxDecoration(
color: Colors.black45,
borderRadius: BorderRadius.circular(10),
),
child: Text(
'x${widget.item.combo}',
style: const TextStyle(
color: Color(0xFFFFD200),
fontWeight: FontWeight.w900,
fontSize: 14,
),
),
),
],
],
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
