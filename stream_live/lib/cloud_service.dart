import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CloudService {
  static const String url = 'https://supabase.co';
  static const String anonKey = 'sb_publishable_eEWiTeDOI9Aqmj8G2g9LNQ_bVLCLzYF';

  static Future<void> init() async {
    await Supabase.initialize(url: url, anonKey: anonKey);
  }

  static SupabaseClient get db => Supabase.instance.client;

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

  static Stream<List<Map<String, dynamic>>> liveChatStream() {
    return db
        .from('live_messages')
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: true)
        .map((rows) => rows.where((r) => !(r['message'] ?? '').toString().startsWith('__LIVE_')).map((r) => {
              'user': r['sender'] ?? 'Гость',
              'text': r['message'] ?? '',
              'join': r['is_gift'] == true,
              'c': r['is_gift'] == true ? const Color(0xFFD4AF37) : const Color(0xFF455A64),
            }).toList());
  }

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

  static Future<void> startStreamRecord(String hostName, String title, String roomName) async {
    try {
      await db.from('live_messages').insert({
        'sender': hostName,
        'message': '__LIVE_ON__:\$title',
        'is_gift': false,
      });
    } catch (_) {}
    try {
      await db.from('active_streams').delete().eq('host_name', hostName);
      await db.from('active_streams').insert({
        'host_name': hostName,
        'title': title,
        'room_name': roomName,
        'is_live': true,
      });
    } catch (_) {}
  }

  static Future<void> stopStreamRecord(String hostName) async {
    try {
      await db.from('live_messages').insert({
        'sender': hostName,
        'message': '__LIVE_OFF__',
        'is_gift': false,
      });
    } catch (_) {}
    try {
      await db.from('active_streams').delete().eq('host_name', hostName);
    } catch (_) {}
  }

  static Future<List<Map<String, dynamic>>> fetchActiveStreams() async {
    try {
      final rows = await db.from('active_streams').select().eq('is_live', true).order('created_at', ascending: false);
      if (rows.isNotEmpty) return List<Map<String, dynamic>>.from(rows);
    } catch (_) {}
    try {
      final msgs = await db.from('live_messages').select().order('created_at', ascending: false).limit(60);
      final Map<String, Map<String, dynamic>> active = {};
      final Set<String> stopped = {};
      for (final m in msgs) {
        final sender = (m['sender'] ?? '').toString();
        final msg = (m['message'] ?? '').toString();
        if (sender.isEmpty || stopped.contains(sender) || active.containsKey(sender)) continue;
        if (msg == '__LIVE_OFF__') {
          stopped.add(sender);
        } else if (msg.startsWith('__LIVE_ON__:')) {
          active[sender] = {
            'host_name': sender,
            'title': msg.substring('__LIVE_ON__:'.length),
            'room_name': 'room_\$sender',
            'is_live': true,
          };
        }
      }
      return active.values.toList();
    } catch (_) {
      return [];
    }
  }
}