import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:posts_app/core/errors/app_exception.dart';
import 'package:posts_app/features/posts/presentation/providers/posts_providers.dart';

import '../../../../helpers/fake_post_repository.dart';

void main() {
  test('carrega cache e atualiza dados remotos', () async {
    final repository = FakePostRepository(
      cachedPosts: const [samplePost],
      remotePosts: const [samplePost],
    );
    final container = ProviderContainer(
      overrides: [postRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);

    container.read(postsControllerProvider);
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);

    final state = container.read(postsControllerProvider);
    expect(state.items, const [samplePost]);
    expect(state.isLoading, isFalse);
    expect(repository.refreshCount, 1);
  });

  test('expõe erro quando cache e rede falham', () async {
    final repository = FakePostRepository(
      error: const AppException('Falha de rede'),
    );
    final container = ProviderContainer(
      overrides: [postRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);

    container.read(postsControllerProvider);
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);

    final state = container.read(postsControllerProvider);
    expect(state.items, isEmpty);
    expect(state.errorMessage, 'Falha de rede');
  });
}
