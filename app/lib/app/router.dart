import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:haq/screens/onboarding_screen.dart';
import 'package:haq/screens/home_screen.dart';
import 'package:haq/screens/intake_screen.dart';
import 'package:haq/screens/voice_intake_screen.dart';
import 'package:haq/screens/grievance_review.dart';
import 'package:haq/screens/timeline_screen.dart';
import 'package:haq/screens/education_screen.dart';
import 'package:haq/screens/contract_explainer_screen.dart';
import 'package:haq/app/theme.dart';

class RakshakRouter {
  static final _rootNavKey = GlobalKey<NavigatorState>();
  static final _shellNavKey = GlobalKey<NavigatorState>();

  static final router = GoRouter(
    navigatorKey: _rootNavKey,
    initialLocation: '/onboarding',
    routes: [
      GoRoute(
        path: '/onboarding',
        parentNavigatorKey: _rootNavKey,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/voice-intake',
        parentNavigatorKey: _rootNavKey,
        builder: (context, state) => const VoiceIntakeScreen(),
      ),
      GoRoute(
        path: '/grievance-review',
        parentNavigatorKey: _rootNavKey,
        builder: (context, state) => const GrievanceReviewScreen(),
      ),
      ShellRoute(
        navigatorKey: _shellNavKey,
        builder: (context, state, child) => _AppShell(child: child, location: state.matchedLocation),
        routes: [
          GoRoute(
            path: '/',
            parentNavigatorKey: _shellNavKey,
            builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: '/intake',
            parentNavigatorKey: _shellNavKey,
            builder: (context, state) => const IntakeScreen(),
          ),
          GoRoute(
            path: '/timeline',
            parentNavigatorKey: _shellNavKey,
            builder: (context, state) => const TimelineScreen(),
          ),
          GoRoute(
            path: '/rights',
            parentNavigatorKey: _shellNavKey,
            builder: (context, state) => const EducationScreen(),
          ),
          GoRoute(
            path: '/scan',
            parentNavigatorKey: _shellNavKey,
            builder: (context, state) => const ContractExplainerScreen(),
          ),
        ],
      ),
    ],
  );
}

class _AppShell extends StatelessWidget {
  final Widget child;
  final String location;
  const _AppShell({required this.child, required this.location});

  int get _currentIndex {
    if (location == '/') return 0;
    if (location == '/intake') return 1;
    if (location == '/timeline') return 2;
    if (location == '/scan') return 3;
    if (location == '/rights') return 4;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: HaqTheme.bgElevated,
          border: Border(top: BorderSide(color: Color(0xFF2A3D2C), width: 1)),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          backgroundColor: Colors.transparent,
          elevation: 0,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: HaqTheme.accentPrimary,
          unselectedItemColor: HaqTheme.textSecondary,
          selectedLabelStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
          unselectedLabelStyle: const TextStyle(fontSize: 10),
          onTap: (index) {
            switch (index) {
              case 0: context.go('/'); break;
              case 1: context.go('/intake'); break;
              case 2: context.go('/timeline'); break;
              case 3: context.go('/scan'); break;
              case 4: context.go('/rights'); break;
            }
          },
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.shield_outlined), activeIcon: Icon(Icons.shield), label: 'Home'),
            BottomNavigationBarItem(icon: Icon(Icons.add_circle_outline), activeIcon: Icon(Icons.add_circle), label: 'File Case'),
            BottomNavigationBarItem(icon: Icon(Icons.timeline_outlined), activeIcon: Icon(Icons.timeline), label: 'My Cases'),
            BottomNavigationBarItem(icon: Icon(Icons.document_scanner_outlined), activeIcon: Icon(Icons.document_scanner), label: 'Scan'),
            BottomNavigationBarItem(icon: Icon(Icons.menu_book_outlined), activeIcon: Icon(Icons.menu_book), label: 'Rights'),
          ],
        ),
      ),
    );
  }
}
