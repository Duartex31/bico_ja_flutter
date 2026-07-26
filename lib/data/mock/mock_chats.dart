import '../models/models.dart';
import 'mock_providers.dart';

/// Conversas mockadas — porta fiel de `const CHATS` em App.tsx.
final List<ChatItem> mockChats = [
  ChatItem(
    id: 1,
    provider: mockProviders[0],
    lastMessage: 'Posso ir amanhã às 9h, tudo bem?',
    time: '10:32',
    unread: 2,
    messages: const [
      Msg(id: 1, from: MsgSender.provider, text: 'Olá! Vi sua solicitação. Posso ajudar com o problema elétrico.', time: '10:15'),
      Msg(id: 2, from: MsgSender.me, text: 'Ótimo! O problema é na tomada da sala.', time: '10:18'),
      Msg(id: 3, from: MsgSender.provider, text: 'Entendido. Qual o endereço e o melhor horário?', time: '10:20'),
      Msg(id: 4, from: MsgSender.me, text: 'Rua das Flores, 123, Pinheiros. Prefiro de manhã.', time: '10:28'),
      Msg(id: 5, from: MsgSender.provider, text: 'Posso ir amanhã às 9h, tudo bem?', time: '10:32'),
    ],
  ),
  ChatItem(
    id: 2,
    provider: mockProviders[1],
    lastMessage: 'Serviço concluído! Obrigada 😊',
    time: 'Ontem',
    unread: 0,
    messages: const [
      Msg(id: 1, from: MsgSender.provider, text: 'Serviço concluído! Obrigada pela preferência 😊', time: '18:45'),
    ],
  ),
  ChatItem(
    id: 3,
    provider: mockProviders[3],
    lastMessage: 'Que tal quinta-feira às 16h?',
    time: 'Ter',
    unread: 1,
    messages: const [
      Msg(id: 1, from: MsgSender.provider, text: 'Olá! Podemos marcar uma aula de reforço.', time: '14:00'),
      Msg(id: 2, from: MsgSender.me, text: 'Sim! Qual a sua disponibilidade?', time: '14:10'),
      Msg(id: 3, from: MsgSender.provider, text: 'Que tal quinta-feira às 16h?', time: '14:15'),
    ],
  ),
];
