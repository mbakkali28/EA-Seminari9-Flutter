import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../controllers/chat_controller.dart';
import '../providers/chat_provider.dart';
import '../theme/app_colors.dart';
import '../widgets/error_banner.dart';

class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key});

  String _formatTime(DateTime date) {
    final local = date.toLocal();
    final h = local.hour.toString().padLeft(2, '0');
    final m = local.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  @override
  Widget build(BuildContext context) {
    final c = Get.put(ChatController());
    final chat = context.watch<ChatProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chat'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Recargar mensajes',
            onPressed: chat.loadMessages,
          ),
        ],
      ),
      body: Column(
        children: [
          if (chat.error.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
              child: ErrorBanner(message: chat.error),
            ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: chat.messages.length,
              itemBuilder: (context, index) {
                final msg = chat.messages[index];
                final isOwn = msg.sender == ChatProvider.currentUser;

                return Align(
                  alignment: isOwn ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    constraints: const BoxConstraints(maxWidth: 280),
                    decoration: BoxDecoration(
                      color: isOwn ? AppColors.primary : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: isOwn ? null : Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment:
                          isOwn ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                      children: [
                        Text(
                          msg.sender,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: isOwn ? Colors.white70 : AppColors.textMuted,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          msg.text,
                          style: TextStyle(
                            color: isOwn ? Colors.white : AppColors.text,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _formatTime(msg.date),
                          style: TextStyle(
                            fontSize: 10,
                            color: isOwn ? Colors.white70 : AppColors.textMuted,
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
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: c.textController,
                      onChanged: c.onTextChanged,
                      decoration: const InputDecoration(
                        hintText: 'Escribe un mensaje...',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Obx(
                    () => ElevatedButton(
                      onPressed: c.canSend
                          ? () async {
                              final textToSend = c.text.value;
                              c.clear();
                              await context.read<ChatProvider>().send(textToSend);
                            }
                          : null,
                      child: const Text('Enviar'),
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
}
