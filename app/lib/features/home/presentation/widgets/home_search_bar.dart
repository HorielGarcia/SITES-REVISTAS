import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';

class HomeSearchBar extends StatelessWidget {
  const HomeSearchBar({super.key});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => context.push('/busca'),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.graphite100),
        ),
        child: const Row(
          children: [
            Icon(Icons.search_rounded, color: AppColors.graphite500),
            SizedBox(width: 10),
            Text('Buscar categoria ou profissional...', style: TextStyle(color: AppColors.graphite500)),
          ],
        ),
      ),
    );
  }
}
