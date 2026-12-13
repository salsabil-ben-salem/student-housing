import 'dart:async';
import 'package:flutter/material.dart';
import '../services/api.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'chat_screen.dart';

class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key});
  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  List<Map<String, dynamic>>? _items;
  String? _error;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _load();
    _timer = Timer.periodic(const Duration(seconds: 6), (_) => _load()); // rafraîchissement automatique
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final l = await Api.list('/conversations');
      Api.unread.value = l.fold<int>(0, (a, c) => a + ((c['unread'] ?? 0) as int));
      if (mounted) setState(() { _items = l; _error = null; });
    } catch (e) {
      if (mounted && _items == null) setState(() => _error = Api.message(e));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Messages', style: TextStyle(fontWeight: FontWeight.bold))),
        body: RefreshIndicator(
          onRefresh: _load,
          child: _items == null
              ? (_error != null
                  ? ListView(children: [EmptyState(Icons.wifi_off, 'Connexion impossible', subtitle: _error)])
                  : const Skeleton(count: 5))
              : _items!.isEmpty
                  ? ListView(children: const [
                      SizedBox(height: 80),
                      EmptyState(Icons.chat_bubble_outline, 'Aucune conversation',
                          subtitle: 'Contactez un propriétaire depuis la fiche d’un logement.'),
                    ])
                  : ListView(
                      children: _items!.map((m) {
                        final name = '${m['name']}';
                        final unread = (m['unread'] ?? 0) as int;
                        return ListTile(
                          leading: CircleAvatar(
                              backgroundColor: kBlue,
                              child: Text(name.isEmpty ? '?' : name[0].toUpperCase(), style: const TextStyle(color: Colors.white))),
                          title: Text(name, style: TextStyle(fontWeight: unread > 0 ? FontWeight.bold : FontWeight.w500)),
                          subtitle: Text('${m['last_message'] ?? 'Nouvelle conversation'}', maxLines: 1, overflow: TextOverflow.ellipsis),
                          trailing: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                            Text('${m['time'] ?? ''}', style: const TextStyle(fontSize: 12)),
                            if (unread > 0)
                              CircleAvatar(radius: 10, backgroundColor: kBlue, child: Text('$unread', style: const TextStyle(fontSize: 11, color: Colors.white))),
                          ]),
                          onTap: () async {
                            await Navigator.push(context, MaterialPageRoute(builder: (_) => ChatScreen(conversationId: m['id'] as int, name: name)));
                            _load();
                          },
                        );
                      }).toList(),
                    ),
        ),
      );
}
