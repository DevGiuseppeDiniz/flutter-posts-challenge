import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:posts_app/features/posts/presentation/pages/new_post_page.dart';
import 'package:posts_app/features/posts/presentation/pages/post_details_page.dart';
import 'package:posts_app/features/posts/presentation/pages/posts_list_page.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/posts',
    routes: [
      GoRoute(
        path: '/posts',
        builder: (context, state) => const PostsListPage(),
        routes: [
          GoRoute(
            path: 'new',
            builder: (context, state) => const NewPostPage(),
          ),
          GoRoute(
            path: ':id',
            builder: (context, state) =>
                PostDetailsPage(postId: state.pathParameters['id']!),
          ),
        ],
      ),
    ],
  );
});
