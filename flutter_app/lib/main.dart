import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

const String backendUrl = 'https://layan-chat.onrender.com';

void main() => runApp(const LayanApp());

class ChatMessage {
  final String role;
  final String content;
  final String? agent;
  final String? name;

  ChatMessage(this.role, this.content, {this.agent, this.name});

  Map<String, dynamic> toJson() => {
    'role': role,
    'content': content,
    if (agent != null) 'agent': agent,
    if (name != null) 'name': name,
  };

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
    json['role'] as String,
    json['content'] as String,
    agent: json['agent'] as String?,
    name: json['name'] as String?,
  );
}

class ChatAgent {
  final String id;
  final String name;
  final String subtitle;
  final IconData icon;
  final Color color;

  const ChatAgent(
    this.id, this.name, this.subtitle, this.icon, this.color
  );
}

const agents = [
  ChatAgent('layan', 'ليان', 'محادثتك الخاصة مع ليان',
      Icons.favorite_rounded, Color(0xFF087E78)),
  ChatAgent('sara', 'سارة', 'محادثتك الخاصة مع سارة',
      Icons.face_rounded, Color(0xFFB66A45)),
  ChatAgent('group', 'قروبنا', 'أنت وليان وسارة',
      Icons.groups_rounded, Color(0xFF7860A8)),
];

class LayanApp extends StatefulWidget {
  const LayanApp({super.key});

  @override
  State<LayanApp> createState() => _LayanAppState();
}

class _LayanAppState extends State<LayanApp> {
  bool dark = false;

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF087E78),
      brightness: dark ? Brightness.dark : Brightness.light,
    );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorScheme: scheme, useMaterial3: true),
      home: HomeScreen(
        onTheme: () => setState(() => dark = !dark),
        dark: dark,
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  final VoidCallback onTheme;
  final bool dark;

  const HomeScreen({
    super.key,
    required this.onTheme,
    required this.dark,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'محادثاتنا',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: onTheme,
            icon: Icon(dark ? Icons.light_mode : Icons.dark_mode),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
            child: Text(
              'أهلًا بك',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Text(
              'اختر المحادثة التي تريد فتحها',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: agents.length,
              separatorBuilder: (_, __) => const Divider(
                indent: 76,
                height: 1,
              ),
              itemBuilder: (context, index) {
                final agent = agents[index];

                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 9,
                  ),
                  leading: CircleAvatar(
                    radius: 27,
                    backgroundColor: agent.color.withOpacity(.15),
                    child: Icon(
                      agent.icon,
                      color: agent.color,
                      size: 27,
                    ),
                  ),
                  title: Text(
                    agent.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                    ),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 5),
                    child: Text(agent.subtitle),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChatScreen(agent: agent),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class ChatScreen extends StatefulWidget {
  final ChatAgent agent;

  const ChatScreen({super.key, required this.agent});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final controller = TextEditingController();
  final scroll = ScrollController();
  final List<ChatMessage> messages = [];
  bool sending = false;

  String get storageKey => 'chat_${widget.agent.id}';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(storageKey);

    if (raw != null) {
      final list = (jsonDecode(raw) as List)
          .cast<Map<String, dynamic>>();

      if (mounted) {
        setState(() {
          messages.addAll(list.map(ChatMessage.fromJson));
        });
      }
    }
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      storageKey,
      jsonEncode(messages.map((m) => m.toJson()).toList()),
    );
  }

  Future<void> _send() async {
    final text = controller.text.trim();
    if (text.isEmpty || sending) return;

    controller.clear();

    setState(() {
      messages.add(ChatMessage('user', text));
      sending = true;
    });

    await _save();

    try {
      final history = messages.map((m) => {
        'role': m.role,
        'content': m.content,
        if (m.agent != null) 'agent': m.agent,
        if (m.name != null) 'name': m.name,
      }).toList();

      final response = await http.post(
        Uri.parse('$backendUrl/chat'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'agent': widget.agent.id,
          'messages': history,
        }),
      ).timeout(const Duration(seconds: 90));

      final data = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode >= 200 && response.statusCode < 300) {
        if (widget.agent.id == 'group') {
          final replies = data['replies'] as List? ?? [];

          for (final item in replies) {
            final reply = item as Map<String, dynamic>;
            messages.add(ChatMessage(
              'assistant',
              reply['reply']?.toString() ?? '',
              agent: reply['agent']?.toString(),
              name: reply['name']?.toString(),
            ));
          }
        } else {
          messages.add(ChatMessage(
            'assistant',
            data['reply']?.toString() ?? '',
            agent: widget.agent.id,
            name: widget.agent.name,
          ));
        }
      } else {
        messages.add(ChatMessage(
          'assistant',
          'تعذر الاتصال: ${data['error'] ?? response.statusCode}',
          name: widget.agent.name,
        ));
      }
    } catch (e) {
      messages.add(ChatMessage(
        'assistant',
        'خطأ الاتصال: $e',
        name: widget.agent.name,
      ));
    } finally {
      if (mounted) {
        setState(() => sending = false);
        await _save();

        if (scroll.hasClients) {
          scroll.animateTo(
            scroll.position.maxScrollExtent + 150,
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final agent = widget.agent;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: agent.color.withOpacity(.15),
              child: Icon(agent.icon, color: agent.color),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  agent.name,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  agent.id == 'group' ? 'ثلاثتنا معًا' : 'محادثة خاصة',
                  style: const TextStyle(fontSize: 11),
                ),
              ],
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: messages.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(agent.icon, size: 55, color: agent.color),
                        const SizedBox(height: 12),
                        Text(
                          agent.id == 'group'
                              ? 'أهلًا بك في قروبنا'
                              : 'أهلًا بك، أنا ${agent.name}',
                          style: theme.textTheme.titleLarge,
                        ),
                        const SizedBox(height: 5),
                        const Text('اكتب رسالة ونبدأ سوالفنا.'),
                      ],
                    ),
                  )
                : ListView.builder(
                    controller: scroll,
                    padding: const EdgeInsets.all(14),
                    itemCount: messages.length + (sending ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (sending && index == messages.length) {
                        return Align(
                          alignment: Alignment.centerLeft,
                          child: Padding(
                            padding: const EdgeInsets.all(10),
                            child: Text(
                              '${agent.name} تكتب...',
                              style: TextStyle(
                                color: theme.colorScheme.primary,
                              ),
                            ),
                          ),
                        );
                      }

                      final message = messages[index];
                      final mine = message.role == 'user';
                      final color = message.agent == 'sara'
                          ? const Color(0xFFB66A45)
                          : const Color(0xFF087E78);

                      return Align(
                        alignment: mine
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 5),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          constraints: BoxConstraints(
                            maxWidth:
                                MediaQuery.of(context).size.width * .82,
                          ),
                          decoration: BoxDecoration(
                            color: mine
                                ? const Color(0xFF087E78)
                                : theme.colorScheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (!mine &&
                                  agent.id == 'group' &&
                                  message.name != null)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 4),
                                  child: Text(
                                    message.name!,
                                    style: TextStyle(
                                      color: color,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              Text(
                                message.content,
                                style: TextStyle(
                                  color: mine
                                      ? Colors.white
                                      : theme.colorScheme.onSurface,
                                  height: 1.35,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 6, 10, 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: controller,
                      minLines: 1,
                      maxLines: 5,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      decoration: InputDecoration(
                        hintText: 'اكتب رسالة...',
                        filled: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(26),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 11,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    backgroundColor: const Color(0xFF087E78),
                    child: IconButton(
                      onPressed: sending ? null : _send,
                      icon: const Icon(
                        Icons.send,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    controller.dispose();
    scroll.dispose();
    super.dispose();
  }
}
