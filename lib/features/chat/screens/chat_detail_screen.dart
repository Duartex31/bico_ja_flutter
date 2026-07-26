import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/chat_item.dart';
import '../../../data/models/enums.dart';
import '../../../data/repositories/repositories.dart';
import '../../../shared/widgets/avatar.dart';
import '../../../shared/widgets/coming_soon.dart';
import '../../../shared/widgets/level_badge.dart';
import '../../../shared/widgets/status_badge.dart';

/// Conversa individual — porta fiel de `ChatDetailScreen` em App.tsx:
/// fundo `#EDF2FB`, cabeçalho branco com avatar + nome + `StatusBadge` +
/// botão Ligar, divisor "Hoje", bolhas de mensagem (azul à direita para
/// "me", branca com sombra à esquerda para o prestador), horário sob
/// cada bolha, indicador de leitura na última mensagem enviada, campo
/// de digitação com botão enviar. Scroll automático para o fim ao abrir
/// e a cada nova mensagem.
class ChatDetailScreen extends StatefulWidget {
  final ChatItem chat;

  const ChatDetailScreen({super.key, required this.chat});

  @override
  State<ChatDetailScreen> createState() => _ChatDetailScreenState();
}

class _ChatDetailScreenState extends State<ChatDetailScreen> {
  final _inputCtrl = TextEditingController();
  final _scrollController = ScrollController();
  late final ChatRepository _repo;

  @override
  void initState() {
    super.initState();
    _repo = ChatRepository.instance;
    // Marca como lida ao abrir (Módulo 1 — status de leitura) e o badge
    // da aba/bottom nav reflete isso automaticamente na próxima leitura.
    _repo.markRead(widget.chat.id);
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToEnd(animated: false));
  }

  @override
  void dispose() {
    _inputCtrl.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToEnd({bool animated = true}) {
    if (!_scrollController.hasClients) return;
    final target = _scrollController.position.maxScrollExtent;
    if (animated) {
      _scrollController.animateTo(target, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
    } else {
      _scrollController.jumpTo(target);
    }
  }

  void _send() {
    final text = _inputCtrl.text.trim();
    if (text.isEmpty) return;
    setState(() => _repo.sendMessage(widget.chat, text));
    _inputCtrl.clear();
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToEnd());
  }

  Future<void> _call() async {
    final uri = Uri(scheme: 'tel', path: widget.chat.provider.phone);
    final launched = await launchUrl(uri);
    if (!launched && mounted) showComingSoon(context, 'Ligação');
  }

  @override
  Widget build(BuildContext context) {
    final provider = widget.chat.provider;
    final messages = _repo.getMessages(widget.chat);
    final lastMineIndex = messages.lastIndexWhere((m) => m.from == MsgSender.me);

    return Scaffold(
      backgroundColor: const Color(0xFFEDF2FB),
      body: SafeArea(
        child: Column(
          children: [
            // ── Cabeçalho ──
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(bottom: BorderSide(color: Color(0xFFF3F4F6))),
              ),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: const Icon(LucideIcons.arrowLeft, size: 22, color: Color(0xFF374151)),
                  ),
                  const SizedBox(width: 12),
                  AvatarWidget(photoId: provider.photo, size: 38),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          provider.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.bodyMediumMedium.copyWith(fontWeight: FontWeight.w900),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ProviderStatusBadgeWidget(status: provider.status),
                            const SizedBox(width: 6),
                            LevelBadge(level: provider.level, compact: true),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: _call,
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(color: const Color(0xFFF3F4F6), borderRadius: BorderRadius.circular(12)),
                      child: const Icon(LucideIcons.phone, size: 16, color: Color(0xFF4B5563)),
                    ),
                  ),
                ],
              ),
            ),

            // ── Mensagens ──
            Expanded(
              child: ListView(
                controller: _scrollController,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                children: [
                  Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.8), borderRadius: BorderRadius.circular(999)),
                      child: Text('Hoje', style: AppTextStyles.bodySmall.copyWith(color: const Color(0xFF9CA3AF), fontWeight: FontWeight.w700)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  for (int i = 0; i < messages.length; i++) ...[
                    _MessageBubble(
                      msg: messages[i],
                      providerPhoto: provider.photo,
                      showReadReceipt: i == lastMineIndex,
                    ),
                    const SizedBox(height: 8),
                  ],
                ],
              ),
            ),

            // ── Campo de digitação ──
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: Color(0xFFF3F4F6))),
              ),
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => showComingSoon(context, 'Enviar foto'),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(color: const Color(0xFFF3F4F6), borderRadius: BorderRadius.circular(12)),
                        child: const Icon(LucideIcons.image, size: 15, color: Color(0xFF6B7280)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _inputCtrl,
                        onSubmitted: (_) => _send(),
                        textInputAction: TextInputAction.send,
                        style: AppTextStyles.bodyMedium,
                        decoration: InputDecoration(
                          hintText: 'Mensagem...',
                          filled: true,
                          fillColor: const Color(0xFFF3F4F6),
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: _send,
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(12)),
                        child: const Icon(LucideIcons.send, size: 15, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final Msg msg;
  final String providerPhoto;
  final bool showReadReceipt;

  const _MessageBubble({required this.msg, required this.providerPhoto, required this.showReadReceipt});

  @override
  Widget build(BuildContext context) {
    final isMe = msg.from == MsgSender.me;

    return Row(
      mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (!isMe) ...[
          AvatarWidget(photoId: providerPhoto, size: 26),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: Column(
            crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              Container(
                constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.72),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: isMe ? AppColors.primary : Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(18),
                    topRight: const Radius.circular(18),
                    bottomLeft: Radius.circular(isMe ? 18 : 4),
                    bottomRight: Radius.circular(isMe ? 4 : 18),
                  ),
                  boxShadow: isMe ? null : const [BoxShadow(color: Color(0x08000000), blurRadius: 4, offset: Offset(0, 2))],
                ),
                child: Text(
                  msg.text,
                  style: AppTextStyles.bodyMedium.copyWith(color: isMe ? Colors.white : const Color(0xFF1F2937), height: 1.4),
                ),
              ),
              const SizedBox(height: 3),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(msg.time, style: AppTextStyles.bodySmall.copyWith(color: const Color(0xFF9CA3AF), fontSize: 11)),
                  if (isMe && showReadReceipt) ...[
                    const SizedBox(width: 4),
                    const Icon(LucideIcons.checkCheck, size: 13, color: AppColors.primary),
                  ],
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
