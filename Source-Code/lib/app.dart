import 'package:flutter/material.dart';

import 'providers/admin_store.dart';
import 'providers/auth_store.dart';
import 'providers/decision_board_store.dart';
import 'providers/notification_store.dart';
import 'providers/poll_store.dart';
import 'providers/settings_store.dart';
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
import 'widgets/voice_assistant_sheet.dart';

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
  final SettingsStore _settingsStore = SettingsStore();
  final AdminStore _adminStore = AdminStore();

  late bool _showingSplash = widget.showSplash;
  bool _showRegister = false;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _store.initialize();
    _authStore.initialize();
    _settingsStore.initialize();
  }

  @override
  void dispose() {
    _store.dispose();
    _authStore.dispose();
    _decisionBoardStore.dispose();
    _notificationStore.dispose();
    _settingsStore.dispose();
    _adminStore.dispose();
    super.dispose();
  }

  Widget _buildBody(BuildContext navContext) {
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

    final strings = _settingsStore.strings;

    final destinations = <Widget>[
      DashboardScreen(
        store: _store,
        authStore: _authStore,
        notificationStore: _notificationStore,
        settingsStore: _settingsStore,
        onCreatePoll: () => setState(() => _selectedIndex = 3),
        onOpenVoiceAssistant: () => showVoiceAssistantSheet(
          navContext,
          settingsStore: _settingsStore,
          onNavigateTab: (idx) => setState(() => _selectedIndex = idx),
        ),
        onOpenNotifications: () {
          Navigator.of(navContext).push(
            MaterialPageRoute<void>(
              builder: (_) => NotificationsScreen(
                notificationStore: _notificationStore,
                pollStore: _store,
              ),
            ),
          );
        },
        onOpenDecisionBoard: () {
          Navigator.of(navContext).push(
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
        settingsStore: _settingsStore,
        adminStore: _adminStore,
        onOpenVoiceAssistant: () => showVoiceAssistantSheet(
          navContext,
          settingsStore: _settingsStore,
          onNavigateTab: (idx) => setState(() => _selectedIndex = idx),
        ),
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
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.home_outlined),
              selectedIcon: const Icon(Icons.home_rounded),
              label: strings.home,
            ),
            NavigationDestination(
              icon: const Icon(Icons.explore_outlined),
              selectedIcon: const Icon(Icons.explore_rounded),
              label: strings.explore,
            ),
            NavigationDestination(
              icon: const Icon(Icons.public_outlined),
              selectedIcon: const Icon(Icons.public_rounded),
              label: strings.map,
            ),
            NavigationDestination(
              icon: const Icon(Icons.add_circle_outline_rounded),
              selectedIcon: const Icon(Icons.add_circle_rounded),
              label: strings.create,
            ),
            NavigationDestination(
              icon: const Icon(Icons.person_outline_rounded),
              selectedIcon: const Icon(Icons.person_rounded),
              label: strings.profile,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([
        _store,
        _authStore,
        _decisionBoardStore,
        _notificationStore,
        _settingsStore,
        _adminStore,
      ]),
      builder: (context, _) {
        return MaterialApp(
          title: 'Polliva',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: _settingsStore.themeMode,
          builder: (context, child) {
            final mq = MediaQuery.of(context);
            return MediaQuery(
              data: mq.copyWith(
                textScaler: TextScaler.linear(_settingsStore.fontScale),
              ),
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: Builder(
            builder: (navContext) {
              return AnimatedSwitcher(
                duration: const Duration(milliseconds: 450),
                switchInCurve: Curves.easeOut,
                switchOutCurve: Curves.easeIn,
                child: _buildBody(navContext),
              );
            },
          ),
        );
      },
    );
  }
}
