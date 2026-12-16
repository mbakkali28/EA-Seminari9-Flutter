### Uso de IA generativa

**Herramienta y modelo utilizado**: Gemini 4 Hydrogen

---

### Prompts

#### Prompt 1:
- **Model**: Gemini 4 Hydrogen
- **Prompt literal**:
  > *"Créame el diseño de las burbujas de mensajes para `ChatScreen`: que los mensajes propios salgan a la derecha con el color principal de la app y los de otros a la izquierda, mostrando el emisor, el texto y la hora."*
- **Respuesta de la IA**:
  Propuso envolver cada elemento del `ListView.builder` en un `Align` (`Alignment.centerRight` si el mensaje es propio y `Alignment.centerLeft` si es de otro) con un `Container` con `maxWidth: 280`, bordes redondeados y una `Column` con el emisor, el cuerpo del mensaje y la hora formateada (`HH:mm`).
- **Incoherencias detectadas**:
  - Escribió los colores directamente a mano (`Colors.blue` y `Colors.grey.shade200`) en vez de usar la paleta ya definida en `lib/theme/app_colors.dart` (`AppColors.primary`, `AppColors.border`, `AppColors.text` y `AppColors.textMuted`).
  - Mostraba la fecha con `msg.date.hour` sin convertirla antes con `.toLocal()`, así que las fechas ISO en UTC que devuelve el backend salían desplazadas.
- **Solución / Adaptación manual**:
  Se cambiaron los colores a `AppColors` y se añadió `_formatTime(DateTime date)` usando `date.toLocal()` y `padLeft(2, '0')` en `lib/screens/chat_screen.dart`.

```dart
Align(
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
        Text(msg.sender),
        Text(msg.text),
        Text(_formatTime(msg.date)),
      ],
    ),
  ),
)
```

---

#### Prompt 2:
- **Model**: Gemini 4 Hydrogen
- **Prompt literal**:
  > *"Genérame los tests en `test/chat_test.dart` para comprobar `Message.fromJson`/`toJson`, `ChatProvider.send` con `notifyListeners()`, `ChatController` y el widget test de `ChatScreen` con `Get.toNamed('/chat')`."*
- **Respuesta de la IA**:
  Generó cuatro pruebas en `test/chat_test.dart`: serialización y deserialización de `Message`, inserción y notificación en `ChatProvider.send`, reactividad `.obs` y `canSend` en `ChatController`, y un `testWidgets` que navega con `Get.toNamed('/chat')`, comprueba que **Enviar** empieza desactivado, envía un mensaje y verifica que los propios se alinean con `Alignment.centerRight` y los ajenos con `Alignment.centerLeft`.
- **Incoherencias detectadas**:
  - Llamar directamente a `ChatService` dentro de `ChatProvider` hacía que los tests dependieran de tener el backend y MongoDB levantados.
  - Al usar `Get.put(ChatController())` en los tests de widgets, el estado de GetX se arrastraba entre tests si no se limpiaba al terminar.
- **Solución / Adaptación manual**:
  Se añadieron callbacks opcionales `fetchMessages` y `postMessage` en el constructor de `ChatProvider` (usando `ChatService` por defecto en producción) y `tearDown(() => Get.reset())` en `test/chat_test.dart`. Se ejecutó `flutter test` y pasaron los 9 tests del proyecto.
