import 'package:flutter/material.dart';

/// Paleta de marca do ReparaJá: âmbar/laranja energético (confiança + ação)
/// combinado com grafite neutro. Evita deliberadamente o azul/roxo padrão
/// do Material 3.
class AppColors {
  AppColors._();

  // Marca
  static const Color primary = Color(0xFFE9691A); // laranja telha
  static const Color primaryDark = Color(0xFFB84E10);
  static const Color primaryLight = Color(0xFFFFB877);
  static const Color secondary = Color(0xFF2B6E5C); // verde-azulado, apoio
  static const Color accent = Color(0xFFF2B705); // âmbar de destaque/promo

  // Neutros (grafite)
  static const Color graphite900 = Color(0xFF1B1B1F);
  static const Color graphite800 = Color(0xFF2A2A30);
  static const Color graphite700 = Color(0xFF3D3D45);
  static const Color graphite500 = Color(0xFF6B6B75);
  static const Color graphite300 = Color(0xFFB7B7C0);
  static const Color graphite100 = Color(0xFFEDEDF2);
  static const Color graphite50 = Color(0xFFF7F7FA);

  // Semânticas
  static const Color success = Color(0xFF2E9E5B);
  static const Color warning = Color(0xFFE0A100);
  static const Color danger = Color(0xFFD64545);
  static const Color info = Color(0xFF3186C6);

  // Status de pedido (mapeados 1:1 com `order_status`)
  static const Color statusPending = Color(0xFF8B8B96);
  static const Color statusSearching = Color(0xFF3186C6);
  static const Color statusQuoted = Color(0xFFF2B705);
  static const Color statusAccepted = Color(0xFF2B6E5C);
  static const Color statusInProgress = Color(0xFFE9691A);
  static const Color statusCompleted = Color(0xFF2E9E5B);
  static const Color statusCancelled = Color(0xFF9A9A9A);
  static const Color statusDisputed = Color(0xFFD64545);

  static const Color surfaceDark = Color(0xFF17171B);
  static const Color surfaceContainerDark = Color(0xFF232328);
}
