import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import 'package:ea_seminari9_flutter/controllers/chat_controller.dart';
import 'package:ea_seminari9_flutter/models/message.dart';
import 'package:ea_seminari9_flutter/providers/chat_provider.dart';
import 'package:ea_seminari9_flutter/screens/chat_screen.dart';

void main() {
  tearDown(() {
    Get.reset();
  });

  group('Message model', () {
    test('fromJson y toJson conservan texto, emisor y fecha', () {
      final date = DateTime.utc(2026, 4, 15, 10, 30);
      final json = {
        '_id': 'msg1',
        'text': 'Hola clase',
        'sender': 'Ana',
        'date': date.toIso8601String(),
      };

      final msg = Message.fromJson(json);
      expect(msg.id, 'msg1');
      expect(msg.text, 'Hola clase');
      expect(msg.sender, 'Ana');
      expect(msg.date, date);

      final out = msg.toJson();
      expect(out['text'], 'Hola clase');
      expect(out['sender'], 'Ana');
      expect(out['date'], date.toIso8601String());
    });
  });

  group('ChatProvider', () {
    test('send añade el mensaje y llama a notifyListeners()', () async {
      final provider = ChatProvider(
        fetchMessages: () async => [],
        postMessage: (m) async => m,
      );
      var notifications = 0;
      provider.addListener(() => notifications++);

      await provider.send('Primer mensaje', sender: 'Yo');

      expect(provider.messages.length, 1);
      expect(provider.messages.first.text, 'Primer mensaje');
      expect(provider.messages.first.sender, 'Yo');
      expect(notifications, greaterThanOrEqualTo(1));
    });
  });

  group('ChatController', () {
    test('guarda el texto en .obs y calcula si se puede enviar', () {
      final controller = ChatController();
      expect(controller.text.value, '');
      expect(controller.canSend, isFalse);

      controller.onTextChanged('   ');
      expect(controller.canSend, isFalse);

      controller.onTextChanged('Hola');
      expect(controller.text.value, 'Hola');
      expect(controller.canSend, isTrue);

      controller.clear();
      expect(controller.text.value, '');
      expect(controller.canSend, isFalse);
      controller.onClose();
    });
  });

  group('ChatScreen y ruta /chat', () {
    testWidgets('navega con Get.toNamed("/chat"), desactiva Enviar si está vacío y alinea propios a la derecha',
        (tester) async {
      final initialMessages = [
        Message(
          id: '1',
          text: 'Mensaje de otro',
          sender: 'Profe',
          date: DateTime(2026, 4, 15, 10, 0),
        ),
      ];
      final provider = ChatProvider(
        fetchMessages: () async => List<Message>.from(initialMessages),
        postMessage: (m) async => m,
      );
      await provider.loadMessages();

      await tester.pumpWidget(
        ChangeNotifierProvider<ChatProvider>.value(
          value: provider,
          child: GetMaterialApp(
            initialRoute: '/',
            getPages: [
              GetPage(
                name: '/',
                page: () => Scaffold(
                  body: ElevatedButton(
                    onPressed: () => Get.toNamed('/chat'),
                    child: const Text('Ir al chat'),
                  ),
                ),
              ),
              GetPage(name: '/chat', page: () => const ChatScreen()),
            ],
          ),
        ),
      );

      await tester.tap(find.text('Ir al chat'));
      await tester.pumpAndSettle();

      expect(find.byType(ChatScreen), findsOneWidget);
      expect(find.byType(ListView), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);
      expect(find.text('Mensaje de otro'), findsOneWidget);

      final sendButtonFinder = find.widgetWithText(ElevatedButton, 'Enviar');
      expect(tester.widget<ElevatedButton>(sendButtonFinder).onPressed, isNull);

      await tester.enterText(find.byType(TextField), 'Mi mensaje');
      await tester.pump();
      expect(tester.widget<ElevatedButton>(sendButtonFinder).onPressed, isNotNull);

      await tester.tap(sendButtonFinder);
      await tester.pumpAndSettle();

      expect(find.text('Mi mensaje'), findsOneWidget);
      expect(tester.widget<ElevatedButton>(sendButtonFinder).onPressed, isNull);

      final ownAlign = tester.widget<Align>(
        find.ancestor(of: find.text('Mi mensaje'), matching: find.byType(Align)).first,
      );
      final otherAlign = tester.widget<Align>(
        find.ancestor(of: find.text('Mensaje de otro'), matching: find.byType(Align)).first,
      );
      expect(ownAlign.alignment, Alignment.centerRight);
      expect(otherAlign.alignment, Alignment.centerLeft);
    });
  });
}
