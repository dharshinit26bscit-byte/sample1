import 'package:flutter/material.dart';

import 'providers/auth_store.dart';
import 'providers/decision_board_store.dart';
import 'providers/notification_store.dart';
import 'providers/poll_store.dart';
import 'screens/create_poll_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/decision_board_screen.dart';
import 'screens/explore_screen.dart';
import 'screens/login_screen.dart';
import 'screens/notifications_screen.dart';
import 'screens/opinion_map_screen.dart';
import 'screens/otp_verification_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/register_screen.dart';
import 'screens/splash_screen.dart';
import 'theme/app_theme.dart';

/// Root application widget for Polliva.
class PollivaApp extends StatefulWidget {
  const PollivaApp({super.key, this.showSplash = true});

  final bool showSplash;

  @override
  State<PollivaApp> createState() => _PollivaAppState();
}

class _PollivaAppState extends State<PollivaApp> {
  final PollStore _store = PollStore();
  final AuthStore _authStore = AuthStore();
  final DecisionBoardStore _decisionBoardStore = DecisionBoardStore();
  final NotificationStore _notificationStore = NotificationStore();

  late bool _showingSplash = widget.showSplash;
  bool _showRegister = false;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _authStore.initialize();
  }

  @override
  void dispose() {
    _store.dispose();
    _authStore.dispose();
    _decisionBoardStore.dispose();
    _notificationStore.dispose();
    super.dispose();
  }

  Widget _buildBody() {
    if (_showingSplash) {
      return SplashScreen(
        key: const ValueKey('polliva_splash'),
        onComplete: () {
          if (mounted) {
            setState(() => _showingSplash = false);
          }
        },
      );
    }

    if (_authStore.pendingOtp != null) {
      return OtpVerificationScreen(
        key: const ValueKey('polliva_otp'),
        authStore: _authStore,
      );
    }

    if (!_authStore.isAuthenticated) {
      if (_showRegister) {
        return RegisterScreen(
          key: const ValueKey('polliva_register'),
          authStore: _authStore,
          onGoToLogin: () => setState(() => _showRegister = false),
        );
      }
      return LoginScreen(
        key: const ValueKey('polliva_login'),
        authStore: _authStore,
        onGoToRegister: () => setState(() => _showRegister = true),
      );
    }

    final destinations = <Widget>[
      DashboardScreen(
        store: _store,
        authStore: _authStore,
        notificationStore: _notificationStore,
        onCreatePoll: () => setState(() => _selectedIndex = 3),
        onOpenNotifications: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => NotificationsScreen(
                notificationStore: _notificationStore,
                pollStore: _store,
              ),
            ),
          );
        },
        onOpenDecisionBoard: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => DecisionBoardScreen(
                boardStore: _decisionBoardStore,
                authStore: _authStore,
              ),
            ),
          );
        },
      ),
      ExploreScreen(
        store: _store,
        authStore: _authStore,
      ),
      OpinionMapScreen(
        store: _store,
        authStore: _authStore,
      ),
      CreatePollScreen(
        store: _store,
        authStore: _authStore,
        onPublished: () {
          final latest = _store.allPolls.isNotEmpty ? _store.allPolls.first : null;
          if (latest != null) {
            _notificationStore.sendNotification(
              title: 'New Poll Published',
              body: '"${latest.question}" is now open for voting.',
              type: NotificationType.newPoll,
              pollId: latest.id,
            );
          }
          setState(() => _selectedIndex = 0);
        },
      ),
      ProfileScreen(
        store: _store,
        authStore: _authStore,
        boardStore: _decisionBoardStore,
      ),
    ];

    return Scaffold(
      key: const ValueKey('polliva_home'),
      body: IndexedStack(
        index: _selectedIndex,
        children: destinations,
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(
            top: BorderSide(
              color: PollivaColors.borderViolet,
              width: 1,
            ),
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
              icon: Icon(Icons.public_outlined),
              selectedIcon: Icon(Icons.public_rounded),
              label: 'Map',
            ),
            NavigationDestination(
              icon: Icon(Icons.add_circle_outline_rounded),
              selectedIcon: Icon(Icons.add_circle_rounded),
              label: 'Create',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon: Icon(Icons.person_rounded),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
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
        animation: Listenable.merge([
          _store,
          _authStore,
          _decisionBoardStore,
          _notificationStore,
        ]),
        builder: (context, _) {
          return AnimatedSwitcher(
            duration: const Duration(milliseconds: 450),
            switchInCurve: Curves.easeOut,
            switchOutCurve: Curves.easeIn,
            child: _buildBody(),
          );
        },
      ),
    );
  }
}
