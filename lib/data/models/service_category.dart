import 'package:flutter/material.dart';

/// Categoria de serviço exibida na Home (CATS) e nas emergências (EMG_CATS).
/// Equivalente aos objetos literais `{ id, label, Icon, bg, fg }`.
class ServiceCategory {
  final Object id; // int nas categorias normais, String nas de emergência
  final String label;
  final IconData icon;
  final Color background;
  final Color foreground;

  const ServiceCategory({
    required this.id,
    required this.label,
    required this.icon,
    required this.background,
    required this.foreground,
  });
}
