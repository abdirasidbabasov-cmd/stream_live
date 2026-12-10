import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'sl_logo.dart';

class UserSession {
  static String displayName = 'Lord';
  static String username = '@Lord';
  static bool isLoggedIn = false;
  static bool isOwner = false;

  static const String ownerMasterPass = '197364825Lord';

  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    isLoggedIn = prefs.getBool('ab_logged_in') ?? false;
    displayName = prefs.getString('ab_display_name') ?? 'Lord';
    username = prefs.getString('ab_username') ?? '@Lord';
    isOwner = prefs.getBool('sl_is_owner') ?? false;
  }

  static Future<void> save(String name, String nick, {bool owner = false}) async {
    final prefs = await SharedPreferences.getInstance();
    displayName = name.trim().isEmpty ? (owner ? 'Lord' : 'Участник SL') : name.trim();
    var cleanNick = nick.trim().isEmpty ? (owner ? '@Lord' : '@user_sl') : nick.trim();
    if (!cleanNick.startsWith('@')) cleanNick = '@$cleanNick';
    username = cleanNick;
    isLoggedIn = true;
    isOwner = owner;
    await prefs.setBool('ab_logged_in', true);
    await prefs.setString('ab_display_name', displayName);
    await prefs.setString('ab_username', username);
    await prefs.setBool('sl_is_owner', owner);
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    isLoggedIn = false;
    isOwner = false;
    await prefs.setBool('ab_logged_in', false);
    await prefs.setBool('sl_is_owner', false);
  }
}

class AuthScreen extends StatefulWidget {
  final VoidCallback onSuccess;
  const AuthScreen({super.key, required this.onSuccess});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _isRegister = false;
  bool _hidePass = true;
  final _nameCtrl = TextEditingController();
  final _nickCtrl = TextEditingController();
  final _contactCtrl = TextEditingController();
  final _passCtrl = TextEditingController();

  void _submit() async {
    final contact = _contactCtrl.text.trim();
    final pass = _passCtrl.text.trim();
    final nick = _nickCtrl.text.trim().toLowerCase();

    if (contact.isEmpty || pass.length < 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Введите номер телефона или никнейм и пароль (минимум 4 символа)')),
      );
      return;
    }

    final isLordAccount = contact.toLowerCase() == 'lord' ||
        contact.toLowerCase() == '@lord' ||
        nick == 'lord' ||
        nick == '@lord';

    if (isLordAccount) {
      if (pass != UserSession.ownerMasterPass) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Неверный пароль для аккаунта @Lord')),
        );
        return;
      }
      await UserSession.save('Lord', '@Lord', owner: true);
      widget.onSuccess();
      return;
    }

    final name = _isRegister
        ? _nameCtrl.text
        : (_nameCtrl.text.isEmpty ? contact : _nameCtrl.text);
    final userNick = _isRegister
        ? _nickCtrl.text
        : '@${contact.replaceAll(RegExp(r'[^a-zA-Z0-9_а-яА-Я]'), '')}';

    await UserSession.save(name, userNick, owner: false);
    widget.onSuccess();
  }

  InputDecoration _fieldStyle(String hint, IconData icon, {Widget? suffix}) => InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: Colors.white38, fontSize: 14),
    prefixIcon: Icon(icon, color: const Color(0xFF00F0FF), size: 20),
    suffixIcon: suffix,
    filled: true,
    fillColor: const Color(0xFF1A1A1E),
    contentPadding: const EdgeInsets.symmetric(vertical: 15, horizontal: 16),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: Color(0xFF00F0FF), width: 1.2),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0E0E12),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 42, 24, 24),
          child: Column(
            children: [
              const SlNeonLogo(size: 88),
              const SizedBox(height: 16),
              const Text('Stream Live', style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900, letterSpacing: 1)),
              const SizedBox(height: 4),
              Text(
                _isRegister ? 'Создайте свой аккаунт автора' : 'Вход по номеру телефона или никнейму',
                style: const TextStyle(color: Colors.white54, fontSize: 13),
              ),
              const SizedBox(height: 28),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(color: const Color(0xFF1A1A1E), borderRadius: BorderRadius.circular(12)),
                child: Row(children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _isRegister = false),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: !_isRegister ? const Color(0xFFFF2466) : Colors.transparent,
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: const Center(child: Text('Вход', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _isRegister = true),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: _isRegister ? const Color(0xFFFF2466) : Colors.transparent,
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: const Center(child: Text('Регистрация', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                      ),
                    ),
                  ),
                ]),
              ),
              const SizedBox(height: 20),
              if (_isRegister) ...[
                TextField(controller: _nameCtrl, style: const TextStyle(color: Colors.white), decoration: _fieldStyle('Ваше имя', Icons.badge_outlined)),
                const SizedBox(height: 12),
                TextField(controller: _nickCtrl, style: const TextStyle(color: Colors.white), decoration: _fieldStyle('Никнейм (@username)', Icons.alternate_email)),
                const SizedBox(height: 12),
              ],
              TextField(
                controller: _contactCtrl,
                style: const TextStyle(color: Colors.white),
                keyboardType: TextInputType.text,
                decoration: _fieldStyle('Номер телефона (+7...) или Никнейм', Icons.person_outline_rounded),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _passCtrl,
                obscureText: _hidePass,
                style: const TextStyle(color: Colors.white),
                decoration: _fieldStyle(
                  'Пароль',
                  Icons.lock_outline,
                  suffix: IconButton(
                    icon: Icon(_hidePass ? Icons.visibility_off : Icons.visibility, color: Colors.white38, size: 20),
                    onPressed: () => setState(() => _hidePass = !_hidePass),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF2466),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: _submit,
                  child: Text(_isRegister ? 'Зарегистрироваться' : 'Войти', style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
