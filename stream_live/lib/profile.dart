import 'package:flutter/material.dart';
import 'auth_screen.dart';
import 'post_widgets.dart';

class ProfileTab extends StatefulWidget {
  final int bal;
  final List<Map<String, dynamic>> posts;
  final List<Map<String, dynamic>> harem;
  final VoidCallback onAddBal;
  final VoidCallback? onLogout;

  const ProfileTab({super.key, required this.bal, required this.posts, required this.harem, required this.onAddBal, this.onLogout});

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
        title: Text(title),
        content: TextField(controller: c, autofocus: true),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Отмена')),
          ElevatedButton(onPressed: () { setState(() => onSave(c.text.trim())); Navigator.pop(ctx); }, child: const Text('OK')),
        ],
      ),
    );
  }

  Widget _stat(String n, String t) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(n, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
    Text(t, style: const TextStyle(fontSize: 12, color: Colors.grey)),
  ]);

  Widget _chip(String t, {IconData? ic, Color? c, VoidCallback? onTap}) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(color: const Color(0xFFF1F1F2), borderRadius: BorderRadius.circular(8)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (ic != null) ...[Icon(ic, size: 15, color: c ?? Colors.black), const SizedBox(width: 5)],
        Text(t, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
      ]),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final tabs = [Icons.grid_on, Icons.lock_outline, Icons.repeat, Icons.bookmark_border, Icons.favorite_border];
    final initials = UserSession.displayName.length >= 2
        ? UserSession.displayName.substring(0, 2).toUpperCase()
        : UserSession.displayName.toUpperCase();

    return Scaffold(
      backgroundColor: Colors.white,
      endDrawer: Drawer(
        width: MediaQuery.of(context).size.width * 0.85,
        backgroundColor: Colors.white,
        child: SafeArea(child: ListView(children: [
          const Padding(padding: EdgeInsets.fromLTRB(16, 14, 16, 4), child: Text('Ресурсы', style: TextStyle(fontSize: 12, color: Colors.grey))),
          ListTile(dense: true, leading: const Icon(Icons.account_balance_wallet_outlined), title: const Text('Баланс'), trailing: Text('${widget.bal} ₸ >'), onTap: () { Navigator.pop(context); widget.onAddBal(); }),
          const Divider(height: 1),
          const Padding(padding: EdgeInsets.fromLTRB(16, 14, 16, 4), child: Text('Личные инструменты', style: TextStyle(fontSize: 12, color: Colors.grey))),
          const ListTile(dense: true, leading: Icon(Icons.access_time), title: Text('Центр активности'), trailing: Icon(Icons.chevron_right)),
          const ListTile(dense: true, leading: Icon(Icons.cloud_download_outlined), title: Text('Видео офлайн'), trailing: Icon(Icons.chevron_right)),
          const ListTile(dense: true, leading: Icon(Icons.qr_code_2), title: Text('Ваш QR-код'), trailing: Icon(Icons.chevron_right)),
          const Divider(height: 1),
          const Padding(padding: EdgeInsets.fromLTRB(16, 14, 16, 4), child: Text('Аккаунт', style: TextStyle(fontSize: 12, color: Colors.grey))),
          const ListTile(dense: true, leading: Icon(Icons.person_search_outlined), title: Text('Studio'), trailing: Icon(Icons.chevron_right)),
          const ListTile(dense: true, leading: Icon(Icons.settings_outlined), title: Text('Настройки и конфиденциальность'), trailing: Icon(Icons.chevron_right)),
          if (widget.onLogout != null)
            ListTile(
              dense: true,
              leading: const Icon(Icons.logout, color: Color(0xFFFE2C55)),
              title: const Text('Выйти из аккаунта', style: TextStyle(color: Color(0xFFFE2C55), fontWeight: FontWeight.bold)),
              onTap: () {
                Navigator.pop(context);
                widget.onLogout!();
              },
            ),
        ])),
      ),
      appBar: AppBar(
        backgroundColor: Colors.white, elevation: 0,
        leading: IconButton(icon: const Icon(Icons.edit_outlined, color: Colors.black), onPressed: () => _edit('Описание', _bio, (v) => _bio = v)),
        actions: [
          IconButton(icon: const Icon(Icons.person_add_outlined, color: Colors.black), onPressed: () {}),
          Builder(builder: (ctx) => IconButton(icon: const Icon(Icons.menu, color: Colors.black), onPressed: () => Scaffold.of(ctx).openEndDrawer())),
        ],
      ),
      body: SingleChildScrollView(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [Text(UserSession.displayName, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)), const Icon(Icons.arrow_drop_down)]),
            Text(UserSession.username, style: const TextStyle(fontSize: 13, color: Colors.black54)),
            const SizedBox(height: 12),
            Row(children: [_stat('161', 'Подписки'), const SizedBox(width: 20), _stat('264', 'Подписчика'), const SizedBox(width: 20), _stat('599', 'Лайки')]),
          ])),
          Column(children: [
            GestureDetector(
              onTap: () => _edit('Статус', _note, (v) { if (v.isNotEmpty) _note = v; }),
              child: Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6)]), child: Text(_note, style: const TextStyle(fontSize: 11))),
            ),
            const SizedBox(height: 4),
            CircleAvatar(radius: 36, backgroundColor: const Color(0xFF111111), child: Text(initials, style: const TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold, fontSize: 22))),
          ]),
        ])),
        const SizedBox(height: 12),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _chip(_bio.isEmpty ? '+ Добавить описание' : _bio, onTap: () => _edit('Описание', _bio, (v) => _bio = v)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, children: [
            _chip('Studio', ic: Icons.bar_chart_rounded, c: Colors.pinkAccent, onTap: widget.onAddBal),
            _chip('Гарем (${widget.harem.length})', ic: Icons.favorite, c: Colors.pinkAccent, onTap: () => showModalBottomSheet(context: context, builder: (_) => Padding(padding: const EdgeInsets.all(16), child: Text(widget.harem.isEmpty ? 'Пока пусто' : 'В гареме: ${widget.harem.map((e) => e['name']).join(', ')}')))),
          ]),
        ])),
        const SizedBox(height: 12),
        Row(children: List.generate(tabs.length, (i) => Expanded(child: InkWell(onTap: () => setState(() => _subTab = i), child: Container(padding: const EdgeInsets.symmetric(vertical: 10), decoration: BoxDecoration(border: Border(bottom: BorderSide(color: _subTab == i ? Colors.black : Colors.black12, width: _subTab == i ? 2 : 0.5))), child: Icon(tabs[i], size: 20, color: _subTab == i ? Colors.black : Colors.grey)))))),
        GridView.builder(
          shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), itemCount: widget.posts.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, childAspectRatio: 0.72, crossAxisSpacing: 1.5, mainAxisSpacing: 1.5),
          itemBuilder: (_, i) {
            final p = widget.posts[i];
            return GestureDetector(
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => FullScreenPostView(
                post: p,
                onPinToggle: () => setState(() => p['pin'] = !(p['pin'] == true)),
                onDelete: () => setState(() => widget.posts.removeAt(i)),
              ))),
              child: Container(color: p['color'], padding: const EdgeInsets.all(6), child: Stack(children: [
                Center(child: Text(p['desc'], maxLines: 3, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70, fontSize: 11))),
                if (p['pin'] == true) Positioned(top: 0, left: 0, child: Container(padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2), decoration: BoxDecoration(color: const Color(0xFFFE2C55), borderRadius: BorderRadius.circular(3)), child: const Text('Закреплено', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)))),
                Positioned(bottom: 0, left: 0, child: Row(children: [const Icon(Icons.play_arrow_outlined, color: Colors.white, size: 15), Text(p['views'], style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600))])),
              ])),
            );
          },
        ),
      ])),
    );
  }
}
