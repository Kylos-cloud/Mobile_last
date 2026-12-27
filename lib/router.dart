import 'package:go_router/go_router.dart';

import 'providers/auth_provider.dart';
import 'screens/admin/admin_home_screen.dart';
import 'screens/admin/admin_parcel_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/user/parcel_form_screen.dart';
import 'screens/user/user_home_screen.dart';
import 'screens/user/user_parcel_detail_screen.dart';
import 'utils/parcel_rules.dart';

/// Аппын бүх зам.
/// /user/... зөвхөн хэрэглэгчид, /admin/... зөвхөн админд.
GoRouter createRouter(AuthProvider auth) {
  return GoRouter(
    initialLocation: '/login',
    // Нэвтрэх, гарах үед redirect дахин шалгагдана.
    refreshListenable: auth,
    redirect: (context, state) =>
        redirectFor(auth.currentUser, state.matchedLocation),
    routes: [
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),

      // Хэрэглэгчийн хэсэг
      GoRoute(
        path: '/user',
        builder: (context, state) => const UserHomeScreen(),
        routes: [
          GoRoute(
            path: 'add',
            builder: (context, state) => const ParcelFormScreen(),
          ),
          GoRoute(
            path: 'parcel/:id',
            builder: (context, state) => UserParcelDetailScreen(
              parcelId: int.tryParse(state.pathParameters['id']!) ?? 0,
            ),
            routes: [
              GoRoute(
                path: 'edit',
                builder: (context, state) => ParcelFormScreen(
                  parcelId: int.tryParse(state.pathParameters['id']!) ?? 0,
                ),
              ),
            ],
          ),
        ],
      ),

      // Админы хэсэг
      GoRoute(
        path: '/admin',
        builder: (context, state) => const AdminHomeScreen(),
        routes: [
          GoRoute(
            path: 'parcel/:id',
            builder: (context, state) => AdminParcelScreen(
              parcelId: int.tryParse(state.pathParameters['id']!) ?? 0,
            ),
          ),
        ],
      ),
    ],
  );
}
