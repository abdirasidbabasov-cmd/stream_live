import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CloudService {
  static const String url = 'https://supabase.co';
  static const String anonKey = 'sb_publishable_eEWiTeDOI9Aqmj8G2g9LNQ_bVLCLzYF';

  static Future<void> init() async {
    await Supabase.initialize(url: url, anonKey: anonKey);
  }

  static SupabaseClient get db => Supabase.instance.client;

  // Загрузить посты из облака
  static Future<List<Map<String, dynamic>>> fetchPosts() async {
    try {
      final rows = await db.from('posts').select().order('created_at', ascending: false);
      return rows.map((r) => {
        'author': r['author'] ?? '@a.babashov',
        'desc': r['description'] ?? '',
        'views': r['views'] ?? '1',
        'pin': false,
        'color': Color((r['color_hex'] as int?) ?? 0xFF3E2723),
      }).toList();
    } catch (_) {
      return [];
    }
  }

  // Опубликовать новый пост в облако (увидят все телефоны)
  static Future<void> publishPost(String author, String desc, int colorHex) async {
    try {
      await db.from('posts').insert({
        'author': author,
        'description': desc,
        'views': '1',
        'color_hex': colorHex,
      });
    } catch (_) {}
  }

  // Живой поток сообщений и подарков в прямом эфире (Realtime)
  static Stream<List<Map<String, dynamic>>> liveChatStream() {
    return db
        .from('live_messages')
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: true)
        .map((rows) => rows.map((r) => {
              'user': r['sender'] ?? 'Гость',
              'text': r['message'] ?? '',
              'join': r['is_gift'] == true,
              'c': r['is_gift'] == true ? const Color(0xFFD4AF37) : const Color(0xFF455A64),
            }).toList());
  }

  // Отправить сообщение или подарок в облачный чат эфира
  static Future<void> sendLiveMessage(String sender, String text, {bool isGift = false}) async {
    try {
      await db.from('live_messages').insert({
        'room': 'main',
        'sender': sender,
        'message': text,
        'is_gift': isGift,
      });
    } catch (_) {}
  }
}
