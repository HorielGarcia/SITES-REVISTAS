import 'package:flutter/material.dart';

import '../../../service_details/presentation/providers/professional_providers.dart';
import '../widgets/banner_carousel.dart';
import '../widgets/category_grid_section.dart';
import '../widgets/emergency_section.dart';
import '../widgets/greeting_header.dart';
import '../widgets/home_search_bar.dart';
import '../widgets/professional_carousel.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  int _columns(double width) {
    if (width >= 1100) return 8;
    if (width >= 800) return 6;
    if (width >= 560) return 5;
    return 4;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final double padding = constraints.maxWidth >= 800 ? 24 : 16;
            final int columns = _columns(constraints.maxWidth);
            return RefreshIndicator(
              onRefresh: () async {},
              child: ListView(
                padding: EdgeInsets.fromLTRB(padding, 12, padding, 32),
                children: [
                  const GreetingHeader(),
                  const SizedBox(height: 16),
                  const HomeSearchBar(),
                  const SizedBox(height: 24),
                  CategoryGridSection(columns: columns),
                  const SizedBox(height: 28),
                  const EmergencySection(),
                  const SizedBox(height: 28),
                  ProfessionalCarousel(title: 'Profissionais próximos', provider: nearbyProfessionalsProvider),
                  const SizedBox(height: 28),
                  ProfessionalCarousel(title: 'Mais bem avaliados', provider: topRatedProfessionalsProvider),
                  const SizedBox(height: 28),
                  const BannerCarousel(),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
