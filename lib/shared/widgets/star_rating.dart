import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

/// Fileira de 5 estrelas indicando uma nota (0 a 5).
/// Equivalente ao componente `StarRating` em App.tsx.
class StarRatingWidget extends StatelessWidget {
  final double rating;
  final double size;

  const StarRatingWidget({super.key, required this.rating, this.size = 12});

  @override
  Widget build(BuildContext context) {
    final rounded = rating.round();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        final filled = i < rounded;
        return Padding(
          padding: const EdgeInsets.only(right: 2),
          child: Icon(
            Icons.star_rounded,
            size: size,
            color: filled ? AppColors.starFilled : AppColors.starEmpty,
          ),
        );
      }),
    );
  }
}
