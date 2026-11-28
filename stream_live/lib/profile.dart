import 'package:flutter/material.dart';
import 'auth_screen.dart';
import 'post_widgets.dart';

class ProfileTab extends StatefulWidget {
  final int bal;
  final List<Map<String, dynamic>> posts;
  final List<Map<String, dynamic>> harem;
  final VoidCallback onAddBal;
  final VoidCallback? onLogout;

  const ProfileTab({
    super.key,
    required this.bal,
    required this.posts,
    required this.harem,
    required this.onAddBal,
    this.onLogout,
  });

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  int _subTab = 0;
  String _bio = '', _note = 'Кофе или чай?';

  void _edit(String title, String val, Function(String) onSave) {
    final c = TextEditingController(text: val);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF161821),
        title: Text(title, style: const TextStyle(color: Colors.white)),
        content: TextField(
          controller: c,
          autofocus: true,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Color(0xFF00F0FF))),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Отмена', style: TextStyle(color: Colors.white54))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFF2466)),
            onPressed: () {
              setState(() => onSave(c.text.trim()));
              Navigator.pop(ctx);
            },
            child: const Text('OK', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _statCard(String n, String label, Color accent) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF151722),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accent.withOpacity(0.35), width: 1),
        boxShadow: [BoxShadow(color: accent.withOpacity(0.12), blurRadius: 12)],
      ),
      child: Column(children: [
        Text(n, style: TextStyle(color: accent, fontSize: 20, fontWeight: FontWeight.w900)),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(color: Colors.white60, fontSize: 11)),
      ]),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final tabs = [Icons.grid_on_rounded, Icons.lock_outline_rounded, Icons.repeat_rounded, Icons.bookmark_border_rounded, Icons.favorite_border_rounded];
    final initials = UserSession.displayName.length >= 2
        ? UserSession.displayName.substring(0, 2).toUpperCase()
        : UserSession.displayName.toUpperCase();

    return Scaffold(
      backgroundColor: const Color(0xFF0B0C10),
      endDrawer: Drawer(
        backgroundColor: const Color(0xFF12141C),
        child: SafeArea(
          child: ListView(children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text('Stream Live • Меню', style: TextStyle(color: Color(0xFF00F0FF), fontWeight: FontWeight.bold, fontSize: 14)),
            ),
            ListTile(
              leading: const Icon(Icons.account_balance_wallet_outlined, color: Colors.amber),
              title: const Text('Баланс кошелька', style: TextStyle(color: Colors.white)),
              trailing: Text('${widget.bal} ₸ >', style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
              onTap: () {
                Navigator.pop(context);
                widget.onAddBal();
              },
            ),
            ListTile(
              leading: const Icon(Icons.edit_outlined, color: Colors.white70),
              title: const Text('Редактировать описание', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                _edit('Описание', _bio, (v) => _bio = v);
              },
            ),
            const Divider(color: Colors.white12),
            if (widget.onLogout != null)
              ListTile(
                leading: const Icon(Icons.logout, color: Color(0xFFFF2466)),
                title: const Text('Выйти из аккаунта', style: TextStyle(color: Color(0xFFFF2466), fontWeight: FontWeight.bold)),
                onTap: () {
                  Navigator.pop(context);
                  widget.onLogout!();
                },
              ),
          ]),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(children: [
            // Неоновая верхняя панель с заголовком Stream Live
            Container(
              margin: const EdgeInsets.fromLTRB(10, 6, 10, 14),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFF12141D),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFF00F0FF).withOpacity(0.35)),
                boxShadow: [
                  BoxShadow(color: const Color(0xFF00F0FF).withOpacity(0.12), blurRadius: 14, offset: const Offset(-4, 2)),
                  BoxShadow(color: const Color(0xFFFF2466).withOpacity(0.12), blurRadius: 14, offset: const Offset(4, 2)),
                ],
              ),
              child: Row(children: [
                IconButton(
                  icon: const Icon(Icons.edit_outlined, color: Colors.white, size: 21),
                  onPressed: () => _edit('Описание', _bio, (v) => _bio = v),
                ),
                const Spacer(),
                ShaderMask(
                  shaderCallback: (bounds) => const LinearGradient(
                    colors: [Color(0xFF00F0FF), Color(0xFFFF2466)],
                  ).createShader(bounds),
                  child: const Text(
                    'Stream Live',
                    style: TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w900, letterSpacing: 0.8),
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.person_add_outlined, color: Colors.white, size: 21),
                  onPressed: widget.onAddBal,
                ),
                Builder(
                  builder: (ctx) => IconButton(
                    icon: const Icon(Icons.menu_rounded, color: Colors.white, size: 23),
                    onPressed: () => Scaffold.of(ctx).openEndDrawer(),
                  ),
                ),
              ]),
            ),
            // Центральный аватар в двойном неоновом кольце + статус-облачко справа
            Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(colors: [Color(0xFF00F0FF), Color(0xFFFF2466)]),
                    boxShadow: [
                      BoxShadow(color: const Color(0xFF00F0FF).withOpacity(0.35), blurRadius: 20, offset: const Offset(-5, 0)),
                      BoxShadow(color: const Color(0xFFFF2466).withOpacity(0.35), blurRadius: 20, offset: const Offset(5, 0)),
                    ],
                  ),
                  child: CircleAvatar(
                    radius: 44,
                    backgroundColor: const Color(0xFF101218),
                    child: Text(initials, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 28)),
                  ),
                ),
                Positioned(
                  right: -115,
                  bottom: 6,
                  child: GestureDetector(
                    onTap: () => _edit('Статус', _note, (v) {
                      if (v.isNotEmpty) _note = v;
                    }),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFF181A24),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: Colors.white24),
                      ),
                      child: Text(_note, style: const TextStyle(color: Colors.white70, fontSize: 11.5)),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(UserSession.displayName, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900)),
            const SizedBox(height: 2),
            Text(UserSession.username, style: const TextStyle(color: Color(0xFF00F0FF), fontSize: 13, fontWeight: FontWeight.w600)),
            const SizedBox(height: 14),
            // 3 неоновые карточки статистики
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Row(children: [
                _statCard('161', 'Подписки', const Color(0xFF00F0FF)),
                const SizedBox(width: 10),
                _statCard('264', 'Подписчика', const Color(0xFFFF5277)),
                const SizedBox(width: 10),
                _statCard('599', 'Лайки', const Color(0xFFFF2466)),
              ]),
            ),
            const SizedBox(height: 12),
            // Капсула "+ Добавить описание"
            GestureDetector(
              onTap: () => _edit('Описание', _bio, (v) => _bio = v),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFF151722),
borderRadius: BorderRadius.circular(20),
border: Border.all(color: const Color(0xFFFF2466).withOpacity(0.45)),
),
child: Text(
_bio.isEmpty ? '+ Добавить описание' : bio,
style: const TextStyle(color: Colors.white70, fontSize: 12.5, fontWeight: FontWeight.w600),
),
),
),
const SizedBox(height: 10),
// Кнопки Studio (Баланс) и Гарем
Row(mainAxisAlignment: MainAxisAlignment.center, children: [
GestureDetector(
onTap: widget.onAddBal,
child: Container(
padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
decoration: BoxDecoration(
color: const Color(0xFF151722),
borderRadius: BorderRadius.circular(14),
border: Border.all(color: const Color(0xFFFF2466).withOpacity(0.4)),
),
child: Row(children: [
const Icon(Icons.favorite, color: Color(0xFFFF2466), size: 16),
const SizedBox(width: 6),
Text('Studio (${widget.bal} ₸)', style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.bold)),
]),
),
),
const SizedBox(width: 10),
GestureDetector(
onTap: () => showModalBottomSheet(
context: context,
backgroundColor: const Color(0xFF161821),
builder: () => Padding(
padding: const EdgeInsets.all(20),
child: Text(
widget.harem.isEmpty ? 'Пока пусто' : 'В гареме: ${widget.harem.map((e) => e['name']).join(', ')}',
style: const TextStyle(color: Colors.white, fontSize: 14),
),
),
),
child: Container(
padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
decoration: BoxDecoration(
color: const Color(0xFF151722),
borderRadius: BorderRadius.circular(14),
border: Border.all(color: const Color(0xFF00F0FF).withOpacity(0.4)),
),
child: Row(children: [
const Icon(Icons.bar_chart_rounded, color: Color(0xFF00F0FF), size: 16),
const SizedBox(width: 6),
Text('Гарем (${widget.harem.length})', style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.bold)),
]),
),
),
]),
const SizedBox(height: 14),
// Ряд иконок-вкладок
Row(
children: List.generate(
tabs.length,
(i) => Expanded(
child: InkWell(
onTap: () => setState(() => _subTab = i),
child: Container(
padding: const EdgeInsets.symmetric(vertical: 10),
decoration: BoxDecoration(
border: Border(
bottom: BorderSide(color: _subTab == i ? const Color(0xFF00F0FF) : Colors.white12, width: subTab == i ? 2 : 0.5),
),
),
child: Icon(tabs[i], size: 20, color: subTab == i ? Colors.white : Colors.white38),
),
),
),
),
),
const SizedBox(height: 12),
// Скруглённые неоновые карточки постов (3 в ряд, как на макете)
Padding(
padding: const EdgeInsets.fromLTRB(12, 0, 12, 95),
child: GridView.builder(
shrinkWrap: true,
physics: const NeverScrollableScrollPhysics(),
itemCount: widget.posts.length,
gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
crossAxisCount: 3,
childAspectRatio: 0.76,
crossAxisSpacing: 8,
mainAxisSpacing: 8,
),
itemBuilder: (, i) {
final p = widget.posts[i];
final borderColor = i == 0 ? const Color(0xFFFF7043) : (i == 1 ? const Color(0xFF00F0FF) : const Color(0xFFE040FB));
return GestureDetector(
onTap: () => Navigator.push(
context,
MaterialPageRoute(
builder: () => FullScreenPostView(
post: p,
onPinToggle: () => setState(() => p['pin'] = !(p['pin'] == true)),
onDelete: () => setState(() => widget.posts.removeAt(i)),
),
),
),
child: Container(
padding: const EdgeInsets.all(8),
decoration: BoxDecoration(
color: p['color'],
borderRadius: BorderRadius.circular(16),
border: Border.all(color: borderColor.withOpacity(0.65), width: 1.2),
boxShadow: [BoxShadow(color: borderColor.withOpacity(0.18), blurRadius: 10)],
),
child: Stack(children: [
Center(
child: Text(
p['desc'],
maxLines: 3,
textAlign: TextAlign.center,
style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w600),
),
),
if (p['pin'] == true)
Positioned(
top: 0,
left: 0,
child: Container(
padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
decoration: BoxDecoration(color: const Color(0xFFFF2466), borderRadius: BorderRadius.circular(5)),
child: const Text('ТОП', style: TextStyle(color: Colors.white, fontSize: 8.5, fontWeight: FontWeight.bold)),
),
),
Positioned(
bottom: 0,
left: 0,
child: Row(children: [
const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 14),
Text(p['views'], style: const TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.bold)),
]),
),
]),
),
);
},
),
),
]),
),
),
);
}
}