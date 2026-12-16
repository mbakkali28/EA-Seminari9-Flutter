import '../models/message.dart';
import 'http_client.dart';

class ChatService {
  static Future<List<Message>> getMessages() async {
    final res = await request('/messages');
    return (res['messages'] as List<dynamic>)
        .map((m) => Message.fromJson(m as Map<String, dynamic>))
        .toList();
  }

  static Future<Message> sendMessage(Message message) async {
    final res = await request('/messages', method: 'POST', body: message.toJson());
    return Message.fromJson(res['message'] as Map<String, dynamic>);
  }
}
