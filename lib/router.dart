import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'features/backup/restore_preview_screen.dart';
import 'features/favorites/favorites_screen.dart';
import 'features/home/home_screen.dart';
import 'features/provider/provider_list_screen.dart';
import 'features/provider/provider_detail_screen.dart';
import 'features/provider/provider_form_screen.dart';
import 'features/receive/receive_list_preview_screen.dart';
import 'features/receive/receive_preview_screen.dart';
import 'features/search/search_screen.dart';
import 'features/settings/settings_screen.dart';
import 'features/share_preview/share_preview_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/home',
    routes: [
      GoRoute(
        path: '/home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/favorites',
        builder: (context, state) => const FavoritesScreen(),
      ),
      GoRoute(
        path: '/category/:categoryId',
        builder: (context, state) => ProviderListScreen(
          categoryId: state.pathParameters['categoryId']!,
          categoryName: state.uri.queryParameters['name'] ?? '',
        ),
        routes: [
          GoRoute(
            path: 'add',
            builder: (context, state) => ProviderFormScreen(
              categoryId: state.pathParameters['categoryId']!,
            ),
          ),
          GoRoute(
            path: 'provider/:providerId',
            builder: (context, state) => ProviderDetailScreen(
              providerId: state.pathParameters['providerId']!,
            ),
            routes: [
              GoRoute(
                path: 'edit',
                builder: (context, state) => ProviderFormScreen(
                  categoryId: state.pathParameters['categoryId']!,
                  providerId: state.pathParameters['providerId'],
                ),
              ),
              GoRoute(
                path: 'share',
                builder: (context, state) => SharePreviewScreen(
                  providerId: state.pathParameters['providerId']!,
                  categoryId: state.pathParameters['categoryId']!,
                ),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/search',
        builder: (context, state) => const SearchScreen(),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/receive',
        builder: (context, state) => const ReceivePreviewScreen(),
      ),
      GoRoute(
        path: '/receive-list',
        builder: (context, state) => const ReceiveListPreviewScreen(),
      ),
      GoRoute(
        path: '/restore',
        builder: (context, state) => const RestorePreviewScreen(),
      ),
    ],
  );
});
