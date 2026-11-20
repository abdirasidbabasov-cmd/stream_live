import 'package:flutter/material.dart';

class OtherTabs {
  static Widget buildSearch(
    List<Map<String, dynamic>> users,
    int bal,
    Function(Map<String, dynamic>) onBuy,
    Function(Map<String, dynamic>) onChat,
  ) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          children: [
            Row(
              children: [
                const Text(
                  'Поиск и Анкеты 👑',
                  style: TextStyle(
                    color: Colors.pinkAccent,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Text(
                  'Баланс: $bal ₸',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 6,
                  mainAxisSpacing: 6,
                  childAspectRatio: 0.65,
                ),
                itemCount: users.length,
                itemBuilder: (_, i) {
                  final u = users[i];
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Container(
                          color: u['color'] as Color,
                          child: Image.network(
                            u['photo'],
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const Icon(
                              Icons.person,
                              size: 40,
                              color: Colors.white54,
                            ),
                          ),
                        ),
                        Container(
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Colors.transparent, Colors.black87],
                              stops: [0.45, 1.0],
                            ),
                          ),
                        ),
                        Positioned(
                          left: 5,
                          right: 5,
                          bottom: 5,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                u['name'],
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                u['city'],
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 9,
                                ),
                              ),
                              const SizedBox(height: 4),
                              SizedBox(
                                width: double.infinity,
                                height: 22,
                                child: u['bought']
                                    ? ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.green,
                                          padding: EdgeInsets.zero,
                                        ),
                                        onPressed: () => onChat(u),
                                        child: const Text(
                                          'Чат 💬',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 9,
                                          ),
                                        ),
                                      )
                                    : ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.pinkAccent,
                                          padding: EdgeInsets.zero,
                                        ),
                                        onPressed: () => onBuy(u),
                                        child: Text(
                                          '${u['price']} ₸',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 10,
                                          ),
                                        ),
                                      ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget buildInbox(
    List<Map<String, dynamic>> users,
    Function(Map<String, dynamic>) onChat,
  ) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          const Text(
            'События 🔔',
            style: TextStyle(
              color: Colors.amber,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const ListTile(
            dense: true,
            leading: Text('👤', style: TextStyle(fontSize: 20)),
            title: Text(
              '@arman_01 подписался на вас',
              style: TextStyle(color: Colors.white, fontSize: 13),
            ),
          ),
          const Divider(color: Colors.white24),
          const Text(
            'Личные чаты 💬',
            style: TextStyle(
              color: Colors.pinkAccent,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          ...users.map(
            (u) => ListTile(
              leading: CircleAvatar(
                backgroundColor: u['bought']
                    ? Colors.pinkAccent
                    : Colors.blueGrey,
                child: Text(
                  u['name'].toUpperCase(),
                  style: const TextStyle(color: Colors.white),
                ),
              ),
              title: Text(
                '${u['name']} ${u['bought'] ? "💖" : ""}',
                style: const TextStyle(color: Colors.white),
              ),
              subtitle: Text(
                (u['msgs'] as List).last,
                style: const TextStyle(color: Colors.white54, fontSize: 12),
              ),
              onTap: () => onChat(u),
            ),
          ),
        ],
      ),
    );
  }

  static Widget buildProfile({
    required String name,
    required String bio,
    required String city,
    required bool isPrivate,
    required int bal,
    required VoidCallback onAddBal,
    required VoidCallback onOutBal,
    required VoidCallback onSettings,
    required List<Map<String, dynamic>> harem,
    required List<Map<String, dynamic>> posts,
    required Function(Map<String, dynamic>) onChat,
  }) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          Align(
            alignment: Alignment.topRight,
            child: IconButton(
              icon: const Icon(Icons.settings, color: Colors.white),
              onPressed: onSettings,
            ),
          ),
          Center(
            child: CircleAvatar(
              radius: 28,
              backgroundColor: Colors.white,
              child: Text(
                name.length > 1 ? name.toUpperCase() : 'M',
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Center(
            child: Text(
              '${isPrivate ? "🔒 " : ""}$name • г. $city',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Center(
            child: Text(
              bio,
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E1E),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Text(
                  'Кошелёк: $bal ₸',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                  ),
                  onPressed: onAddBal,
                  child: const Text(
                    '+2000 ₸',
                    style: TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
                const SizedBox(width: 6),
                OutlinedButton(
                  onPressed: bal >= 1000 ? onOutBal : null,
                  child: const Text(
                    '-1000 ₸',
                    style: TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E1E),
              borderRadius: BorderRadius.circular(12),
            ),
            child: ExpansionTile(
              collapsedIconColor: Colors.pinkAccent,
              iconColor: Colors.pinkAccent,
              title: Text(
                'Мой гарем (${harem.length}) 💖',
                style: const TextStyle(
                  color: Colors.pinkAccent,
                  fontWeight: FontWeight.bold,
                ),
              ),
              children: [
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: harem.isEmpty
                      ? const Text(
                          'Пусто',
                          style: TextStyle(color: Colors.white54),
                        )
                      : GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3,
                                crossAxisSpacing: 6,
                                mainAxisSpacing: 6,
                                childAspectRatio: 0.7,
                              ),
                          itemCount: harem.length,
                          itemBuilder: (_, i) => GestureDetector(
                            onTap: () => onChat(harem[i]),
                            child: Container(
                              color: harem[i]['color'] as Color,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Text(
                                    harem[i]['name'],
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                    ),
                                  ),
                                  const Text(
                                    'Чат 💬',
                                    style: TextStyle(
                                      color: Colors.pinkAccent,
                                      fontSize: 10,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Мои видео (${posts.length}) 🎬',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 4,
              mainAxisSpacing: 4,
            ),
            itemCount: posts.length,
            itemBuilder: (_, i) => Container(
              color: posts[i]['color'] as Color,
              child: const Icon(Icons.play_arrow, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
