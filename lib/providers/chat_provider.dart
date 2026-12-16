import 'package:flutter/foundation.dart';

import '../models/message.dart';
import '../services/chat_service.dart';
import '../utils/format.dart';

class ChatProvider extends ChangeNotifier {
  static const String currentUser = 'Yo';

  final Future<List<Message>> Function() _fetchMessages;
  final Future<Message> Function(Message) _postMessage;

  List<Message> messages = [];
  bool loading = false;
  String error = '';

  ChatProvider({
    Future<List<Message>> Function()? fetchMessages,
    Future<Message> Function(Message)? postMessage,
  })  : _fetchMessages = fetchMessages ?? ChatService.getMessages,
        _postMessage = postMessage ?? ChatService.sendMessage;

  Future<void> loadMessages() async {
    loading = true;
    notifyListeners();
    try {
      messages = await _fetchMessages();
      error = '';
    } catch (e) {
      error = errorMessage(e);
    }
    loading = false;
    notifyListeners();
  }

  Future<void> send(String text, {String sender = currentUser}) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    final draft = Message(
      text: trimmed,
      sender: sender,
      date: DateTime.now(),
    );

    try {
      final saved = await _postMessage(draft);
      messages.add(saved);
      error = '';
    } catch (e) {
      error = errorMessage(e);
    }
    notifyListeners();
  }
}
