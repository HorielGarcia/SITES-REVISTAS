import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Exibe estrelas de avaliação (somente leitura).
class RatingStars extends StatelessWidget {
  const RatingStars({
    super.key,
    required this.rating,
    this.size = 16,
    this.showValue = true,
  });

  final double rating;
  final double size;
  final bool showValue;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (int i = 1; i <= 5; i++)
          Icon(
            rating >= i
                ? Icons.star_rounded
                : rating >= i - 0.5
                    ? Icons.star_half_rounded
                    : Icons.star_border_rounded,
            color: AppColors.accent,
            size: size,
          ),
        if (showValue) ...[
          const SizedBox(width: 4),
          Text(
            rating.toStringAsFixed(1),
            style: TextStyle(fontSize: size * 0.8, fontWeight: FontWeight.w600),
          ),
        ],
      ],
    );
  }
}

/// Seletor de estrelas interativo (formulário de avaliação).
class RatingStarsInput extends StatelessWidget {
  const RatingStarsInput({
    super.key,
    required this.rating,
    required this.onChanged,
    this.size = 40,
  });

  final int rating;
  final ValueChanged<int> onChanged;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (int i = 1; i <= 5; i++)
          IconButton(
            iconSize: size,
            icon: Icon(
              i <= rating ? Icons.star_rounded : Icons.star_border_rounded,
              color: AppColors.accent,
            ),
            onPressed: () => onChanged(i),
          ),
      ],
    );
  }
}
