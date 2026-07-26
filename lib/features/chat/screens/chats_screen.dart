import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/chat_item.dart';
import '../../../data/repositories/repositories.dart';
import '../../../shared/widgets/avatar.dart';
import '../../../shared/widgets/status_badge.dart';

/// Aba "Conversas" — porta fiel de `ChatsScreen` em App.tsx: título
/// "Mensagens", barra de busca (visual, como no original) e a lista de
/// conversas com avatar + `StatusDot`, nome, horário, prévia da última
/// mensagem (em negrito quando há não lidas) e badge de contagem.
class ChatsScreen extends StatefulWidget {
  final void Function(ChatItem chat) onOpenChat;

  const ChatsScreen({super.key, required this.onOpenChat});

  @override
  State<ChatsScreen> createState() => _ChatsScreenState();
}

class _ChatsScreenState extends State<ChatsScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final repo = ChatRepository.instance;
    final q = _query.trim().toLowerCase();
    final chats = repo.getAll().where((c) => q.isEmpty || c.provider.name.toLowerCase().contains(q)).toList();

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Mensagens', style: AppTextStyles.h1.copyWith(fontWeight: FontWeight.w900, fontSize: 24)),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(color: const Color(0xFFF3F4F6), borderRadius: BorderRadius.circular(16)),
                    child: Row(
                      children: [
                        const Icon(LucideIcons.search, size: 15, color: Color(0xFF9CA3AF)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: _searchCtrl,
                            onChanged: (v) => setState(() => _query = v),
                            style: AppTextStyles.bodyMedium,
                            decoration: const InputDecoration(
                              hintText: 'Buscar conversa...',
                              filled: false,
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              isDense: true,
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: chats.isEmpty
                  ? _EmptyState(hasQuery: q.isNotEmpty)
                  : ListView.separated(
                      itemCount: chats.length,
                      separatorBuilder: (_, __) => const Divider(height: 1, color: Color(0xFFFAFAFA)),
                      itemBuilder: (context, i) {
                        final chat = chats[i];
                        final unread = repo.unreadFor(chat);
                        return InkWell(
                          onTap: () => widget.onOpenChat(chat),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                            child: Row(
                              children: [
                                Stack(
                                  clipBehavior: Clip.none,
                                  children: [
                                    AvatarWidget(photoId: chat.provider.photo, size: 52),
                                    Positioned(bottom: 0, right: 0, child: StatusDotWidget(status: chat.provider.status, size: 14)),
                                  ],
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Flexible(
                                            child: Text(
                                              chat.provider.name,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: AppTextStyles.bodyMediumMedium.copyWith(fontWeight: FontWeight.w900),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Text(chat.time, style: AppTextStyles.bodySmall.copyWith(color: const Color(0xFF9CA3AF))),
                                        ],
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        chat.lastMessage,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTextStyles.bodyMedium.copyWith(
                                          color: unread > 0 ? AppColors.foreground : const Color(0xFF9CA3AF),
                                          fontWeight: unread > 0 ? FontWeight.w600 : FontWeight.w400,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (unread > 0) ...[
                                  const SizedBox(width: 10),
                                  Container(
                                    width: 20,
                                    height: 20,
                                    alignment: Alignment.center,
                                    decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                                    child: Text('$unread', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w900)),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final bool hasQuery;
  const _EmptyState({required this.hasQuery});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(24)),
              child: Icon(hasQuery ? LucideIcons.searchX : LucideIcons.messageCircle, size: 30, color: AppColors.primary),
            ),
            const SizedBox(height: 16),
            Text(
              hasQuery ? 'Nenhuma conversa encontrada' : 'Nenhuma conversa ainda',
              style: AppTextStyles.bodyMediumMedium.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(
              hasQuery ? 'Tente buscar por outro nome.' : 'Suas conversas com profissionais aparecerão aqui.',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySmall.copyWith(color: AppColors.mutedForeground),
            ),
          ],
        ),
      ),
    );
  }
}
