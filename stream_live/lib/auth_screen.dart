import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserSession {
  static String displayName = 'A.B';
  static String username = '@a.babashov';
  static bool isLoggedIn = false;

  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    isLoggedIn = prefs.getBool('ab_logged_in') ?? false;
    displayName = prefs.getString('ab_display_name') ?? 'A.B';
    username = prefs.getString('ab_username') ?? '@a.babashov';
  }

  static Future<void> save(String name, String nick) async {
    final prefs = await SharedPreferences.getInstance();
    displayName = name.trim().isEmpty ? 'A.B' : name.trim();
    var cleanNick = nick.trim().isEmpty ? '@a.babashov' : nick.trim();
    if (!cleanNick.startsWith('@')) cleanNick = '@$cleanNick';
    username = cleanNick;
    isLoggedIn = true;
    await prefs.setBool('ab_logged_in', true);
    await prefs.setString('ab_display_name', displayName);
    await prefs.setString('ab_username', username);
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    isLoggedIn = false;
    await prefs.setBool('ab_logged_in', false);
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
    if (_contactCtrl.text.trim().isEmpty || _passCtrl.text.trim().length < 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Введите телефон/email и пароль (минимум 4 символа)')),
      );
      return;
    }
    final name = _isRegister ? _nameCtrl.text : (_nameCtrl.text.isEmpty ? 'A.B' : _nameCtrl.text);
    final nick = _isRegister ? _nickCtrl.text : (_nickCtrl.text.isEmpty ? '@a.babashov' : _nickCtrl.text);
    await UserSession.save(name, nick);
    widget.onSuccess();
  }

  void _quickDemo() async {
    await UserSession.save('A.B', '@a.babashov');
    widget.onSuccess();
  }

  InputDecoration _fieldStyle(String hint, IconData icon, {Widget? suffix}) => InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: Colors.white38, fontSize: 14),
    prefixIcon: Icon(icon, color: const Color(0xFFD4AF37), size: 20),
    suffixIcon: suffix,
    filled: true,
    fillColor: const Color(0xFF1A1A1E),
    contentPadding: const EdgeInsets.symmetric(vertical: 15, horizontal: 16),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: Color(0xFFD4AF37), width: 1.2),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0E0E10),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 36, 24, 24),
          child: Column(
            children: [
              Container(
                width: 84,
                height: 84,
                decoration: BoxDecoration(
                  color: const Color(0xFF141416),
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFD4AF37), width: 2.5),
                  boxShadow: [BoxShadow(color: const Color(0xFFD4AF37).withOpacity(0.25), blurRadius: 18)],
                ),
                child: const Center(
                  child: Text('AB', style: TextStyle(color: Color(0xFFD4AF37), fontSize: 30, fontWeight: FontWeight.w900)),
                ),
              ),
              const SizedBox(height: 14),
              const Text('Stream Live', style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900, letterSpacing: 1)),
              const SizedBox(height: 4),
              Text(
                _isRegister ? 'Создайте свой аккаунт автора' : 'Добро пожаловать в эфир',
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
                          color: !_isRegister ? const Color(0xFFFE2C55) : Colors.transparent,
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
                          color: _isRegister ? const Color(0xFFFE2C55) : Colors.transparent,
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
                TextField(controller: _nameCtrl, style: const TextStyle(color: Colors.white), decoration: _fieldStyle('Ваше имя (например: A.B)', Icons.badge_outlined)),
                const SizedBox(height: 12),
                TextField(controller: _nickCtrl, style: const TextStyle(color: Colors.white), decoration: _fieldStyle('Никнейм (@a.babashov)', Icons.alternate_email)),
                const SizedBox(height: 12),
              ],
              TextField(
                controller: _contactCtrl,
                style: const TextStyle(color: Colors.white),
                keyboardType: TextInputType.emailAddress,
                decoration: _fieldStyle('Телефон (+7...) или Email', Icons.phone_android),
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
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFE2C55),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: _submit,
                  child: Text(_isRegister ? 'Зарегистрироваться' : 'Войти', style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 14),
              TextButton.icon(
                onPressed: _quickDemo,
                icon: const Icon(Icons.flash_on, color: Color(0xFFD4AF37), size: 18),
                label: const Text('Быстрый вход (Демо A.B)', style: TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
