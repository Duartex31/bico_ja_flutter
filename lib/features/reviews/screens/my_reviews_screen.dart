import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/repositories/repositories.dart';
import '../../../shared/widgets/avatar.dart';
import '../../../shared/widgets/star_rating.dart';

/// Sistema completo de avaliações (Fase 6 da V2) — nota, comentário,
/// média geral, quantidade e lista pública. Duas abas: avaliações
/// recebidas (com resumo/média) e avaliações dadas. Reaproveita
/// `ReviewRepository`, `AvatarWidget` e `StarRatingWidget` existentes.
class MyReviewsScreen extends StatefulWidget {
  const MyReviewsScreen({super.key});

  @override
  State<MyReviewsScreen> createState() => _MyReviewsScreenState();
}

class _MyReviewsScreenState extends State<MyReviewsScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabController = TabController(length: 2, vsync: this);

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final repo = ReviewRepository.instance;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Avaliações'),
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.mutedForeground,
          indicatorColor: AppColors.primary,
          tabs: const [Tab(text: 'Recebidas'), Tab(text: 'Dadas')],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _ReceivedTab(repo: repo),
          _GivenTab(repo: repo),
        ],
      ),
    );
  }
}

class _ReceivedTab extends StatelessWidget {
  final ReviewRepository repo;
  const _ReceivedTab({required this.repo});

  @override
  Widget build(BuildContext context) {
    final reviews = repo.getReceived();
    final average = repo.receivedAverage;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(16)),
          child: Column(
            children: [
              Text(average.toStringAsFixed(1), style: AppTextStyles.h1.copyWith(fontSize: 40, fontWeight: FontWeight.w900, color: AppColors.primary)),
              const SizedBox(height: 4),
              StarRatingWidget(rating: average, size: 18),
              const SizedBox(height: 4),
              Text('${repo.receivedCount} avaliações', style: AppTextStyles.bodySmall.copyWith(color: AppColors.mutedForeground)),
            ],
          ),
        ),
        const SizedBox(height: 20),
        if (reviews.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 20),
            child: Center(child: Text('Nenhuma avaliação recebida ainda', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.mutedForeground))),
          ),
        for (final r in reviews)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFF3F4F6))),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(child: Text(r.clientName, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.bodyMediumMedium.copyWith(fontWeight: FontWeight.w800))),
                    Text(r.date, style: AppTextStyles.bodySmall.copyWith(color: AppColors.mutedForeground, fontSize: 11)),
                  ],
                ),
                const SizedBox(height: 4),
                StarRatingWidget(rating: r.overall.toDouble(), size: 12),
                const SizedBox(height: 6),
                Text(r.comment, style: AppTextStyles.bodySmall.copyWith(color: const Color(0xFF4B5563), height: 1.4)),
              ],
            ),
          ),
      ],
    );
  }
}

class _GivenTab extends StatelessWidget {
  final ReviewRepository repo;
  const _GivenTab({required this.repo});

  @override
  Widget build(BuildContext context) {
    final reviews = repo.getGiven();

    if (reviews.isEmpty) {
      return Center(child: Text('Você ainda não avaliou nenhum profissional', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.mutedForeground)));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: reviews.length,
      itemBuilder: (context, i) {
        final r = reviews[i];
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFF3F4F6))),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AvatarWidget(photoId: r.provider.photo, size: 44),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(r.provider.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.bodyMediumMedium.copyWith(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 2),
                    StarRatingWidget(rating: r.overall.toDouble(), size: 12),
                    const SizedBox(height: 6),
                    Text(r.comment, style: AppTextStyles.bodySmall.copyWith(color: const Color(0xFF4B5563), height: 1.4)),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
