import 'dart:async';
import 'package:flutter/material.dart';
import '../services/api.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key, required this.conversationId, required this.name});
  final int conversationId;
  final String name;
  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _ctrl = TextEditingController();
  List<Map<String, dynamic>> _msgs = [];
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _load();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) => _load());
  }

  @override
  void dispose() {
    _timer?.cancel();
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final d = await Api.list('/messages', q: {'conversation_id': widget.conversationId});
      if (mounted) setState(() => _msgs = d);
    } catch (_) {}
  }

  Future<void> _send() async {
    final t = _ctrl.text.trim();
    if (t.isEmpty) return;
    _ctrl.clear();
    try {
      await Api.post('/messages', {'conversation_id': widget.conversationId, 'message': t});
      await _load();
    } catch (e) {
      if (mounted) snack(context, Api.message(e));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(widget.name)),
        body: Column(children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _msgs.length,
              itemBuilder: (c, i) {
                final m = _msgs[i];
                final mine = m['sender_id'] == Api.userId;
                return Align(
                  alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.all(12),
                    constraints: BoxConstraints(maxWidth: MediaQuery.of(c).size.width * 0.75),
                    decoration: BoxDecoration(
                        color: mine ? kBlue : Colors.grey.shade300, borderRadius: BorderRadius.circular(16)),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                      Text('${m['message']}', style: TextStyle(color: mine ? Colors.white : Colors.black87)),
                      Text('${m['time']}', style: TextStyle(fontSize: 10, color: mine ? Colors.white70 : Colors.black54)),
                    ]),
                  ),
                );
              },
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Row(children: [
                Expanded(
                  child: TextField(
                    controller: _ctrl,
                    onSubmitted: (_) => _send(),
                    decoration: InputDecoration(
                        hintText: 'Écrivez un message...',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(24))),
                  ),
                ),
                const SizedBox(width: 8),
                CircleAvatar(backgroundColor: kBlue, child: IconButton(icon: const Icon(Icons.send, color: Colors.white), onPressed: _send)),
              ]),
            ),
          ),
        ]),
      );
}
