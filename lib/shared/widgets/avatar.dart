import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

/// Avatar circular com imagem de rede (Unsplash) e placeholder.
/// Equivalente ao componente `Ava` em App.tsx.
class AvatarWidget extends StatelessWidget {
  final String photoId;
  final double size;

  const AvatarWidget({super.key, required this.photoId, this.size = 48});

  String get _url =>
      'https://images.unsplash.com/photo-$photoId?w=${(size * 2).round()}&h=${(size * 2).round()}&fit=crop&auto=format';

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(size / 2),
      child: CachedNetworkImage(
        imageUrl: _url,
        width: size,
        height: size,
        fit: BoxFit.cover,
        placeholder: (_, __) => Container(
          width: size,
          height: size,
          color: AppColors.accent,
        ),
        errorWidget: (_, __, ___) => Container(
          width: size,
          height: size,
          color: AppColors.accent,
          child: Icon(Icons.person, size: size * 0.5, color: AppColors.primary),
        ),
      ),
    );
  }
}
