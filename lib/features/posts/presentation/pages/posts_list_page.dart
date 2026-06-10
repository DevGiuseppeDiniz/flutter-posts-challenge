import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:posts_app/features/posts/domain/entities/post.dart';
import 'package:posts_app/features/posts/presentation/providers/posts_providers.dart';
import 'package:posts_app/features/posts/presentation/widgets/post_card.dart';
import 'package:posts_app/features/posts/presentation/widgets/posts_error_view.dart';

class PostsListPage extends ConsumerWidget {
  const PostsListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final postsState = ref.watch(postsControllerProvider);
    final controller = ref.read(postsControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mural de posts'),
        actions: [
          IconButton(
            onPressed: postsState.isRefreshing ? null : controller.refresh,
            tooltip: 'Atualizar',
            icon: postsState.isRefreshing
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openNewPost(context),
        icon: const Icon(Icons.add),
        label: const Text('Novo post'),
      ),
      body: switch (postsState) {
        _ when postsState.isLoading && postsState.items.isEmpty => const Center(
          child: CircularProgressIndicator(),
        ),
        _ when postsState.errorMessage != null && postsState.items.isEmpty =>
          PostsErrorView(
            message: postsState.errorMessage!,
            onRetry: controller.load,
          ),
        _ => RefreshIndicator(
          onRefresh: controller.refresh,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                sliver: SliverToBoxAdapter(
                  child: _ListHeader(
                    count: postsState.items.length,
                    warning: postsState.errorMessage,
                  ),
                ),
              ),
              if (postsState.items.isEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: Text('Nenhum post encontrado.')),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 104),
                  sliver: SliverList.separated(
                    itemCount: postsState.items.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final post = postsState.items[index];
                      return ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 760),
                        child: PostCard(
                          post: post,
                          onTap: () => context.push(
                            '/posts/${Uri.encodeComponent(post.localId)}',
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      },
    );
  }

  Future<void> _openNewPost(BuildContext context) async {
    final created = await context.push<Post>('/posts/new');
    if (created == null || !context.mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Post adicionado com sucesso.')),
    );
  }
}

class _ListHeader extends StatelessWidget {
  const _ListHeader({required this.count, this.warning});

  final int count;
  final String? warning;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$count ${count == 1 ? 'publicação' : 'publicações'}',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            if (warning != null) ...[
              const SizedBox(height: 12),
              Material(
                color: Theme.of(context).colorScheme.errorContainer,
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          '$warning Exibindo os dados salvos.',
                          style: TextStyle(
                            color: Theme.of(
                              context,
                            ).colorScheme.onErrorContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
