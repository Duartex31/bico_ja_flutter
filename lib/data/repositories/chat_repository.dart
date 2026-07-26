import '../mock/mock_chats.dart';
import '../models/chat_item.dart';
import '../models/enums.dart';

/// Repositório central de conversas — usado pela aba Conversas e pelo
/// badge de não lidas no `BottomNavWidget` (via `ScaffoldWithNavBar`).
class ChatRepository {
  ChatRepository._();
  static final ChatRepository instance = ChatRepository._();

  /// Mensagens por conversa nesta sessão — inicializadas a partir do
  /// mock na primeira leitura/envio. `ChatItem.messages` é uma lista
  /// `const` (imutável), então mensagens novas (Módulo 1 — Chat
  /// completo) são mantidas aqui, sem alterar `mock_chats.dart`.
  final Map<int, List<Msg>> _messagesByChat = {};

  /// Sobrescreve a contagem de não lidas de uma conversa nesta sessão
  /// (ex.: ao abrir o chat) — sem alterar o mock original.
  final Map<int, int> _unreadOverride = {};

  List<ChatItem> getAll() => List.unmodifiable(mockChats);

  /// Total de mensagens não lidas somando todas as conversas — usado no
  /// badge vermelho da aba "Mensagens".
  int get unreadCount => mockChats.fold<int>(0, (sum, chat) => sum + unreadFor(chat));

  /// Não lidas de uma conversa específica, já considerando `markRead`.
  int unreadFor(ChatItem chat) => _unreadOverride[chat.id] ?? chat.unread;

  /// Marca uma conversa como lida (Módulo 1 — indicador de leitura).
  void markRead(int chatId) => _unreadOverride[chatId] = 0;

  /// Mensagens de uma conversa, incluindo as enviadas nesta sessão.
  List<Msg> getMessages(ChatItem chat) {
    return List.unmodifiable(_messagesByChat.putIfAbsent(chat.id, () => List.of(chat.messages)));
  }

  /// Envia uma mensagem do cliente ("me") — usada pelo campo de
  /// digitação em `ChatDetailScreen`.
  Msg sendMessage(ChatItem chat, String text) {
    final list = _messagesByChat.putIfAbsent(chat.id, () => List.of(chat.messages));
    final msg = Msg(id: list.length + 1, from: MsgSender.me, text: text, time: 'agora');
    list.add(msg);
    return msg;
  }

  /// Conversa vinculada a um prestador — usada por "Abrir Chat" em
  /// `OngoingServicesScreen` (Módulo 4).
  ChatItem? findByProviderId(int providerId) {
    for (final c in mockChats) {
      if (c.provider.id == providerId) return c;
    }
    return null;
  }
}
