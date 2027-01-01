import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:livekit_client/livekit_client.dart';

class LiveKitService {
  static const String wsUrl = 'wss://ab-live-yx7esz7f.livekit.cloud';
  static const String apiKey = 'API8qzFYLvW68KW';
  static const String apiSecret = 'UZuSA9VuUGGM93kmPP1DhCxGp4lhuezF9UZ2jX9FL8A';

  static String _b64Url(List<int> bytes) =>
      base64Url.encode(bytes).replaceAll('=', '');

  static String createToken({required String roomName, required String identity, required bool isHost}) {
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final header = _b64Url(utf8.encode(jsonEncode({'alg': 'HS256', 'typ': 'JWT'})));
    final payload = _b64Url(utf8.encode(jsonEncode({
      'iss': apiKey,
      'sub': identity,
      'nbf': now - 10,
      'exp': now + 86400,
      'video': {
        'room': roomName,
        'roomJoin': true,
        'canPublish': isHost,
        'canSubscribe': true,
        'canPublishData': true,
      },
    })));
    final sig = _b64Url(Hmac(sha256, utf8.encode(apiSecret)).convert(utf8.encode('$header.$payload')).bytes);
    return '$header.$payload.$sig';
  }

  static Future<Room> connectRoom({required String roomName, required String userName, required bool isHost}) async {
    final token = createToken(roomName: roomName, identity: userName, isHost: isHost);
    final room = Room();
    await room.connect(
      wsUrl,
      token,
      roomOptions: const RoomOptions(
        adaptiveStream: true,
        dynacast: true,
        defaultCameraCaptureOptions: CameraCaptureOptions(cameraPosition: CameraPosition.front),
      ),
    );
    if (isHost) {
      await room.localParticipant?.setCameraEnabled(true);
      await room.localParticipant?.setMicrophoneEnabled(true);
    }
    return room;
  }

  static Future<void> sendRoomEvent(Room? room, Map<String, dynamic> data) async {
    if (room?.localParticipant == null) return;
    try {
      await room!.localParticipant!.publishData(utf8.encode(jsonEncode(data)), reliable: true);
    } catch (_) {}
  }

  static EventsListener<RoomEvent> listenRoomEvents(Room room, void Function(Map<String, dynamic>) onData) {
    final listener = room.createListener();
    listener.on<DataReceivedEvent>((event) {
      try {
        final decoded = jsonDecode(utf8.decode(event.data));
        if (decoded is Map<String, dynamic>) onData(decoded);
      } catch (_) {}
    });
    return listener;
  }
}