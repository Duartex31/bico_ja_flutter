import 'package:flutter/material.dart';

/// Um slide do onboarding — equivalente aos objetos do array `slides`
/// dentro de `OnboardingScreen` em App.tsx.
class OnboardingSlide {
  final IconData icon;
  final Color color;
  final Color background;
  final String title;
  final String description;

  const OnboardingSlide({
    required this.icon,
    required this.color,
    required this.background,
    required this.title,
    required this.description,
  });
}
