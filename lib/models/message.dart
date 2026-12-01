import 'json.dart';

/// One line of a conversation.
class Message {
  const Message({
    required this.id,
    required this.fromId,
    required this.fromName,
    required this.text,
    required this.sentAt,
  });

  factory Message.fromJson(Map<String, dynamic> json) => Message(
    id: asString(json['_id'], asString(json['id'])),
    fromId: asString(json['fromId']),
    fromName: asString(json['fromName']),
    text: asString(json['text']),
    sentAt: DateTime.tryParse(asString(json['createdAt'])) ?? DateTime.now(),
  );

  final String id;
  final String fromId;
  final String fromName;
  final String text;
  final DateTime sentAt;

  bool isMine(String accountId) => fromId == accountId;
}

/// A conversation in the list: who it is with and how it ended.
class ChatThread {
  const ChatThread({
    required this.peerId,
    required this.peerName,
    required this.lastText,
    required this.lastAt,
    required this.unread,
  });

  factory ChatThread.fromJson(Map<String, dynamic> json) => ChatThread(
    peerId: asString(json['peerId']),
    peerName: asString(json['peerName'], 'Somebody'),
    lastText: asString(json['lastText']),
    lastAt: DateTime.tryParse(asString(json['lastAt'])) ?? DateTime.now(),
    unread: asInt(json['unread']),
  );

  final String peerId;
  final String peerName;
  final String lastText;
  final DateTime lastAt;
  final int unread;
}
