import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'sl_logo.dart';

class UserSession {
  static String displayName = 'Lord';
  static String username = '@Lord';
  static String contact = 'Lord';
  static String? avatarPath;
  static bool isLoggedIn = false;
  static bool isOwner = false;

  static const String ownerNick = '@Lord';
  static const String ownerMasterPass = '197364825Lord';

  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    isLoggedIn = prefs.getBool('ab_logged_in') ?? false;
    displayName = prefs.getString('ab_display_name') ?? 'Lord';
    username = prefs.getString('ab_username') ?? '@Lord';
    contact = prefs.getString('ab_contact') ?? 'Lord';
    avatarPath = prefs.getString('ab_avatar_path');
    isOwner = prefs.getBool('sl_is_owner') ?? false;
  }

  static Future<List<Map<String, dynamic>>> _getAccounts() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('sl_registered_accounts');
    final List<Map<String, dynamic>> list = [];
    if (raw != null && raw.isNotEmpty) {
      final decoded = jsonDecode(raw) as List;
      for (final item in decoded) {
        list.add(Map<String, dynamic>.from(item as Map));
      }
    }
    // Гарантируем наличие аккаунта владельца @Lord в базе
    if (!list.any((a) => (a['nick'] as String).toLowerCase() == '@lord')) {
      list.insert(0, {
        'name': 'Lord',
        'nick': '@Lord',
        'contact': 'Lord',
        'pass': ownerMasterPass,
        'owner': true,
      });
    }
    return list;
  }

  static Future<void> _saveAccounts(List<Map<String, dynamic>> list) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('sl_registered_accounts', jsonEncode(list));
  }

  static Future<String?> registerUser({
    required String name,
    required String nick,
    required String phoneOrLogin,
    required String password,
  }) async {
    var cleanNick = nick.trim();
    if (!cleanNick.startsWith('@')) cleanNick = '@$cleanNick';
    final cleanContact = phoneOrLogin.trim();

    if (cleanNick.toLowerCase() == '@lord' || cleanContact.toLowerCase() == 'lord') {
      return 'Никнейм @Lord зарезервирован владельцем платформы';
    }

    final accounts = await _getAccounts();
    final exists = accounts.any((a) =>
        (a['nick'] as String).toLowerCase() == cleanNick.toLowerCase() ||
        (a['contact'] as String).toLowerCase() == cleanContact.toLowerCase());

    if (exists) {
      return 'Пользователь с таким номером или никнеймом уже зарегистрирован';
    }

    accounts.add({
      'name': name.trim(),
      'nick': cleanNick,
      'contact': cleanContact,
      'pass': password,
      'owner': false,
    });
    await _saveAccounts(accounts);
    await _setSession(name.trim(), cleanNick, cleanContact, owner: false);
    return null;
  }

  static Future<String?> loginUser({
    required String loginInput,
    required String password,
  }) async {
    final q = loginInput.trim().toLowerCase();
    final qWithAt = q.startsWith('@') ? q : '@$q';
    final accounts = await _getAccounts();

    Map<String, dynamic>? found;
    for (final a in accounts) {
      final n = (a['nick'] as String).toLowerCase();
      final c = (a['contact'] as String).toLowerCase();
      if (n == q || n == qWithAt || c == q) {
        found = a;
        break;
      }
    }

    if (found == null) {
      return 'Аккаунт не найден. Нажмите «Регистрация» и создайте профиль';
    }
    if (found['pass'] != password) {
      return 'Неверный пароль! Проверьте данные и попробуйте снова';
    }

    await _setSession(
      found['name'] as String,
      found['nick'] as String,
      found['contact'] as String,
      owner: found['owner'] == true,
    );
    return null;
  }

  static Future<void> _setSession(String name, String nick, String userContact, {required bool owner}) async {
    final prefs = await SharedPreferences.getInstance();
    displayName = name;
    username = nick;
    contact = userContact;
    isLoggedIn = true;
    isOwner = owner;
    await prefs.setBool('ab_logged_in', true);
    await prefs.setString('ab_display_name', displayName);
    await prefs.setString('ab_username', username);
    await prefs.setString('ab_contact', contact);
    await prefs.setBool('sl_is_owner', owner);
  }

  static Future<void> setAvatar(String path) async {
    final prefs = await SharedPreferences.getInstance();
    avatarPath = path;
    await prefs.setString('ab_avatar_path', path);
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

  Future<void> _submit() async {
    final contact = _contactCtrl.text.trim();
    final pass = _passCtrl.text.trim();

    if (_isRegister) {
      final name = _nameCtrl.text.trim();
      final nick = _nickCtrl.text.trim();
      if (name.isEmpty || nick.isEmpty || contact.isEmpty || pass.length < 4) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Заполните имя, никнейм, телефон и пароль (от 4 символов)')),
        );
        return;
      }
      final err = await UserSession.registerUser(
        name: name,
        nick: nick,
        phoneOrLogin: contact,
        password: pass,
      );
      if (!mounted) return;
      if (err != null) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
        return;
      }
      widget.onSuccess();
    } else {
      if (contact.isEmpty || pass.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Введите номер телефона или никнейм и пароль')),
        );
        return;
      }
      final err = await UserSession.loginUser(loginInput: contact, password: pass);
      if (!mounted) return;
      if (err != null) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
        return;
      }
      widget.onSuccess();
    }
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
                _isRegister ? 'Регистрация нового аккаунта' : 'Вход для авторизованных пользователей',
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
TextField(controller: _nickCtrl, style: const TextStyle(color: Colors.white), decoration: _fieldStyle('Уникальный никнейм (@username)', Icons.alternate_email)),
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
child: Text(_isRegister ? 'Создать аккаунт' : 'Войти в аккаунт', style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
),
),
],
),
),
),
);
}
}
