import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ChatController extends GetxController {
  final text = ''.obs;
  final textController = TextEditingController();

  bool get canSend => text.value.trim().isNotEmpty;

  void onTextChanged(String value) {
    text.value = value;
  }

  void clear() {
    textController.clear();
    text.value = '';
  }

  @override
  void onClose() {
    textController.dispose();
    super.onClose();
  }
}
