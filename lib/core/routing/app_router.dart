import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/models/user_model.dart';
import '../../features/admin/admin_dashboard_screen.dart';
import '../../features/admin/admin_profile_screen.dart';
import '../../features/admin/admin_shell.dart';
import '../../features/admin/user_control_screen.dart';
import '../../features/authentication/forgot_password_screen.dart';
import '../../features/authentication/login_screen.dart';
import '../../features/authentication/registration_screen.dart';
import '../../features/chat/concierge_chat_screen.dart';
import '../../features/customer/customer_calendar_screen.dart';
import '../../features/customer/customer_home_screen.dart';
import '../../features/customer/customer_profile_screen.dart';
import '../../features/customer/customer_shell.dart';
import '../../features/customer/event_management_screen.dart';
import '../../features/customer/explore_packages_screen.dart';
import '../../features/customer/my_events_screen.dart';
import '../../features/customer/wizard/event_wizard_screen.dart';
import '../../features/notifications/notifications_screen.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/onboarding/splash_screen.dart';
import '../../features/operations/booking_details_screen.dart';
import '../../features/operations/catalog_packages_screen.dart';
import '../../features/operations/client_bookings_screen.dart';
import '../../features/operations/master_calendar_screen.dart';
import '../../features/operations/operations_dashboard_screen.dart';
import '../../features/operations/operations_profile_screen.dart';
import '../../features/operations/operations_shell.dart';
import '../../features/operations/revenue_analytics_screen.dart';
import '../providers/app_providers.dart';

class _RouterNotifier extends ChangeNotifier {
  _RouterNotifier(Ref ref) {
    ref.listen(currentUserProvider, (_, __) => notifyListeners());
  }
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final notifier = _RouterNotifier(ref);

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: notifier,
    redirect: (context, state) {
      final user = ref.read(currentUserProvider);
      final loc = state.matchedLocation;
      const publicRoutes = [
        '/splash',
        '/onboarding',
        '/login',
        '/register',
        '/forgot-password',
      ];
      final isPublic = publicRoutes.contains(loc);

      if (user == null) {
        return isPublic ? null : '/login';
      }

      // Role-based route guards
      if (loc.startsWith('/customer') && user.role != UserRole.customer) {
        return user.role == UserRole.admin
            ? '/admin/dashboard'
            : '/ops/dashboard';
      }
      if (loc.startsWith('/admin') && user.role != UserRole.admin) {
        return user.role == UserRole.customer
            ? '/customer/home'
            : '/ops/dashboard';
      }
      if (loc.startsWith('/ops') && user.role != UserRole.operations) {
        return user.role == UserRole.customer
            ? '/customer/home'
            : '/admin/dashboard';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (_, __) => const SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (_, __) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (_, __) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (_, __) => const RegistrationScreen(),
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (_, __) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: '/notifications',
        builder: (_, __) => const NotificationsScreen(),
      ),
      GoRoute(
        path: '/customer/chat',
        builder: (_, __) => const ConciergeChatScreen(),
      ),
      GoRoute(
        path: '/customer/wizard',
        builder: (_, __) => const EventWizardScreen(),
      ),
      GoRoute(
        path: '/customer/events/:id',
        builder: (_, state) => EventManagementScreen(
          bookingId: state.pathParameters['id']!,
        ),
      ),
      ShellRoute(
        builder: (_, __, child) => CustomerShell(child: child),
        routes: [
          GoRoute(
            path: '/customer/home',
            builder: (_, __) => const CustomerHomeScreen(),
          ),
          GoRoute(
            path: '/customer/events',
            builder: (_, __) => const MyEventsScreen(),
          ),
          GoRoute(
            path: '/customer/packages',
            builder: (_, __) => const ExplorePackagesScreen(),
          ),
          GoRoute(
            path: '/customer/calendar',
            builder: (_, __) => const CustomerCalendarScreen(),
          ),
          GoRoute(
            path: '/customer/profile',
            builder: (_, __) => const CustomerProfileScreen(),
          ),
        ],
      ),
      ShellRoute(
        builder: (_, __, child) => AdminShell(child: child),
        routes: [
          GoRoute(
            path: '/admin/dashboard',
            builder: (_, __) => const AdminDashboardScreen(),
          ),
          GoRoute(
            path: '/admin/users',
            builder: (_, __) => const UserControlScreen(),
          ),
          GoRoute(
            path: '/admin/profile',
            builder: (_, __) => const AdminProfileScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/ops/bookings/:id',
        builder: (_, state) => BookingDetailsScreen(
          bookingId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '/ops/analytics',
        builder: (_, __) => const RevenueAnalyticsScreen(),
      ),
      GoRoute(
        path: '/ops/chat',
        builder: (_, __) => const ConciergeChatScreen(),
      ),
      ShellRoute(
        builder: (_, __, child) => OperationsShell(child: child),
        routes: [
          GoRoute(
            path: '/ops/dashboard',
            builder: (_, __) => const OperationsDashboardScreen(),
          ),
          GoRoute(
            path: '/ops/bookings',
            builder: (_, __) => const ClientBookingsScreen(),
          ),
          GoRoute(
            path: '/ops/catalog',
            builder: (_, __) => const CatalogPackagesScreen(),
          ),
          GoRoute(
            path: '/ops/calendar',
            builder: (_, __) => const MasterCalendarScreen(),
          ),
          GoRoute(
            path: '/ops/profile',
            builder: (_, __) => const OperationsProfileScreen(),
          ),
        ],
      ),
    ],
  );
});
