import 'enums.dart';
import 'provider.dart';

/// Mensagem individual dentro de um chat.
/// Equivalente a `interface Msg`.
class Msg {
  final int id;
  final MsgSender from;
  final String text;
  final String time;

  const Msg({
    required this.id,
    required this.from,
    required this.text,
    required this.time,
  });
}

/// Conversa entre o cliente e um prestador.
/// Equivalente a `interface ChatItem`.
class ChatItem {
  final int id;
  final Provider provider;
  final String lastMessage;
  final String time;
  final int unread;
  final List<Msg> messages;

  const ChatItem({
    required this.id,
    required this.provider,
    required this.lastMessage,
    required this.time,
    required this.unread,
    required this.messages,
  });
}
