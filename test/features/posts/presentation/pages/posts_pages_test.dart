import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:posts_app/features/posts/presentation/pages/new_post_page.dart';
import 'package:posts_app/features/posts/presentation/pages/post_details_page.dart';
import 'package:posts_app/features/posts/presentation/pages/posts_list_page.dart';
import 'package:posts_app/features/posts/presentation/providers/posts_providers.dart';

import '../../../../helpers/fake_post_repository.dart';

void main() {
  testWidgets('lista um post e navega para detalhes', (tester) async {
    final repository = FakePostRepository(cachedPosts: const [samplePost]);
    final router = GoRouter(
      initialLocation: '/posts',
      routes: [
        GoRoute(
          path: '/posts',
          builder: (_, _) => const PostsListPage(),
          routes: [
            GoRoute(
              path: ':id',
              builder: (_, state) =>
                  PostDetailsPage(postId: state.pathParameters['id']!),
            ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [postRepositoryProvider.overrideWithValue(repository)],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Um título de teste'), findsOneWidget);
    await tester.tap(find.text('Um título de teste'));
    await tester.pumpAndSettle();

    expect(find.text('Detalhes do post'), findsOneWidget);
    expect(
      find.text('Uma descrição que permite validar a interface.'),
      findsOneWidget,
    );
  });

  testWidgets('formulário valida campos e publica um post', (tester) async {
    final repository = FakePostRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [postRepositoryProvider.overrideWithValue(repository)],
        child: const MaterialApp(home: NewPostPage()),
      ),
    );

    await tester.tap(find.byKey(const Key('submitButton')));
    await tester.pump();
    expect(find.text('Informe um título.'), findsOneWidget);
    expect(find.text('Informe uma descrição.'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('titleField')), 'Post criado');
    await tester.enterText(
      find.byKey(const Key('bodyField')),
      'Conteúdo do novo post',
    );
    await tester.tap(find.byKey(const Key('submitButton')));
    await tester.pump();

    expect(repository.getCachedPosts(), completion(hasLength(1)));
  });
}
