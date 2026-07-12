import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Casca com barra de navegação inferior para as 4 seções principais do
/// fluxo de cliente. Usa `StatefulShellRoute` do go_router para preservar o
/// estado de cada aba ao trocar entre elas.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) => navigationShell.goBranch(
          index,
          initialLocation: index == navigationShell.currentIndex,
        ),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_rounded), label: 'Início'),
          NavigationDestination(
              icon: Icon(Icons.build_outlined), selectedIcon: Icon(Icons.build_rounded), label: 'Chamados'),
          NavigationDestination(
              icon: Icon(Icons.favorite_border_rounded), selectedIcon: Icon(Icons.favorite_rounded), label: 'Favoritos'),
          NavigationDestination(
              icon: Icon(Icons.person_outline_rounded), selectedIcon: Icon(Icons.person_rounded), label: 'Perfil'),
        ],
      ),
    );
  }
}
