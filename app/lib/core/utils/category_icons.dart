import 'package:flutter/material.dart';

/// Mapeia o `slug` da categoria (tabela `categories`) para um ícone Material.
///
/// O seed do banco usa 16 categorias fixas; qualquer slug não mapeado cai no
/// ícone genérico [Icons.build_outlined] para nunca quebrar a UI.
IconData categoryIcon(String slug) {
  switch (slug) {
    case 'eletricista':
      return Icons.electrical_services_outlined;
    case 'encanador':
      return Icons.plumbing_outlined;
    case 'pintor':
      return Icons.format_paint_outlined;
    case 'pedreiro':
      return Icons.construction_outlined;
    case 'montador-de-moveis':
    case 'montador-de-móveis':
      return Icons.chair_outlined;
    case 'ar-condicionado':
      return Icons.ac_unit_outlined;
    case 'chaveiro':
      return Icons.key_outlined;
    case 'marceneiro':
      return Icons.carpenter_outlined;
    case 'limpeza':
      return Icons.cleaning_services_outlined;
    case 'jardinagem':
      return Icons.grass_outlined;
    case 'piscina':
      return Icons.pool_outlined;
    case 'telhado':
      return Icons.roofing_outlined;
    case 'cftv':
      return Icons.videocam_outlined;
    case 'energia-solar':
      return Icons.solar_power_outlined;
    case 'automacao-residencial':
    case 'automação-residencial':
      return Icons.sensors_outlined;
    case 'impermeabilizacao':
    case 'impermeabilização':
      return Icons.water_drop_outlined;
    default:
      return Icons.build_outlined;
  }
}
