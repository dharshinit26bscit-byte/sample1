import 'package:flutter/material.dart';

import 'providers/poll_store.dart';
import 'screens/activity_screen.dart';
import 'screens/create_poll_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/explore_screen.dart';
import 'theme/app_theme.dart';

/// Root application widget for Polliva.
class PollivaApp extends StatefulWidget {
  const PollivaApp({super.key});

  @override
  State<PollivaApp> createState() => _PollivaAppState();
}

class _PollivaAppState extends State<PollivaApp> {
  final PollStore _store = PollStore();
  int _selectedIndex = 0;

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Polliva',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.light,
      home: AnimatedBuilder(
        animation: _store,
        builder: (context, _) {
          final destinations = <Widget>[
            DashboardScreen(
              store: _store,
              onCreatePoll: () => setState(() => _selectedIndex = 2),
            ),
            ExploreScreen(store: _store),
            CreatePollScreen(
              store: _store,
              onPublished: () => setState(() => _selectedIndex = 0),
            ),
            ActivityScreen(store: _store),
          ];

          return Scaffold(
            body: IndexedStack(index: _selectedIndex, children: destinations),
            bottomNavigationBar: Container(
              decoration: const BoxDecoration(
                border: Border(
                  top: BorderSide(color: PollivaColors.borderViolet, width: 1),
                ),
              ),
              child: NavigationBar(
                selectedIndex: _selectedIndex,
                onDestinationSelected: (index) =>
                    setState(() => _selectedIndex = index),
                destinations: const [
                  NavigationDestination(
                    icon: Icon(Icons.home_outlined),
                    selectedIcon: Icon(Icons.home_rounded),
                    label: 'Home',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.explore_outlined),
                    selectedIcon: Icon(Icons.explore_rounded),
                    label: 'Explore',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.add_circle_outline_rounded),
                    selectedIcon: Icon(Icons.add_circle_rounded),
                    label: 'Create',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.insights_outlined),
                    selectedIcon: Icon(Icons.insights_rounded),
                    label: 'Activity',
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
