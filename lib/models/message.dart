class Message {
  final String id;
  final String text;
  final String sender;
  final DateTime date;

  Message({
    this.id = '',
    required this.text,
    required this.sender,
    required this.date,
  });

  factory Message.fromJson(Map<String, dynamic> json) {
    final rawDate = json['date'] as String?;
    return Message(
      id: (json['_id'] ?? json['id'] ?? '') as String,
      text: json['text'] as String? ?? '',
      sender: json['sender'] as String? ?? '',
      date: rawDate != null ? (DateTime.tryParse(rawDate) ?? DateTime.now()) : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'text': text,
      'sender': sender,
      'date': date.toIso8601String(),
    };
  }
}
