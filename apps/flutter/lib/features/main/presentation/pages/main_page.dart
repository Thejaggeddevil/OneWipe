import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';

class MainPage extends StatelessWidget {
  final Widget child;
  
  const MainPage({Key? key, required this.child}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: const MainBottomNavigation(),
    );
  }
}

class MainBottomNavigation extends StatelessWidget {
  const MainBottomNavigation({Key? key}) : super(key: key);

  int _calculateSelectedIndex(BuildContext context) {
    final String location = GoRouterState.of(context).location;
    if (location.startsWith('/home')) return 0;
    if (location.startsWith('/devices')) return 1;
    if (location.startsWith('/wipe')) return 2;
    if (location.startsWith('/certificates')) return 3;
    if (location.startsWith('/settings')) return 4;
    return 0;
  }

  void _onItemTapped(BuildContext context, int index) {
    switch (index) {
      case 0:
        context.go('/home');
        break;
      case 1:
        context.go('/devices');
        break;
      case 2:
        context.go('/wipe');
        break;
      case 3:
        context.go('/certificates');
        break;
      case 4:
        context.go('/settings');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: Theme.of(context).dividerColor,
            width: 0.5,
          ),
        ),
      ),
      child: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _calculateSelectedIndex(context),
        onTap: (index) => _onItemTapped(context, index),
        elevation: 0,
        selectedItemColor: Theme.of(context).primaryColor,
        unselectedItemColor: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
        selectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
        unselectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.normal,
          fontSize: 12,
        ),
        items: [
          BottomNavigationBarItem(
            icon: Icon(MdiIcons.home),
            activeIcon: Icon(MdiIcons.home, color: Theme.of(context).primaryColor),
            label: 'Home',
            tooltip: 'Dashboard and overview',
          ),
          BottomNavigationBarItem(
            icon: Icon(MdiIcons.harddisk),
            activeIcon: Icon(MdiIcons.harddisk, color: Theme.of(context).primaryColor),
            label: 'Devices',
            tooltip: 'Connected storage devices',
          ),
          BottomNavigationBarItem(
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                MdiIcons.deleteForever,
                color: Theme.of(context).primaryColor,
                size: 20,
              ),
            ),
            activeIcon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                MdiIcons.deleteForever,
                color: Colors.white,
                size: 20,
              ),
            ),
            label: 'Wipe',
            tooltip: 'Secure data wiping',
          ),
          BottomNavigationBarItem(
            icon: Icon(MdiIcons.certificate),
            activeIcon: Icon(MdiIcons.certificate, color: Theme.of(context).primaryColor),
            label: 'Certificates',
            tooltip: 'Wipe certificates',
          ),
          BottomNavigationBarItem(
            icon: Icon(MdiIcons.cog),
            activeIcon: Icon(MdiIcons.cog, color: Theme.of(context).primaryColor),
            label: 'Settings',
            tooltip: 'App settings',
          ),
        ],
      ),
    );
  }
}