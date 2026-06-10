import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:posts_app/features/posts/domain/entities/post.dart';
import 'package:posts_app/features/posts/presentation/providers/posts_providers.dart';

class PostDetailsPage extends ConsumerWidget {
  const PostDetailsPage({required this.postId, super.key});

  final String postId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(postsControllerProvider);
    final post = _findPost(state.items);

    return Scaffold(
      appBar: AppBar(title: const Text('Detalhes do post')),
      body: switch (post) {
        null when state.isLoading => const Center(
          child: CircularProgressIndicator(),
        ),
        null => const Center(child: Text('Post não encontrado.')),
        final value => SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (value.isLocal)
                    Chip(
                      avatar: const Icon(Icons.offline_pin_outlined, size: 18),
                      label: const Text('Salvo neste dispositivo'),
                    ),
                  const SizedBox(height: 16),
                  Text(
                    value.title,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    value.body,
                    style: Theme.of(
                      context,
                    ).textTheme.bodyLarge?.copyWith(height: 1.6),
                  ),
                  const SizedBox(height: 32),
                  const Divider(),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 24,
                    runSpacing: 12,
                    children: [
                      _Metadata(
                        icon: Icons.person_outline,
                        label: 'Usuário ${value.userId}',
                      ),
                      if (value.remoteId != null)
                        _Metadata(
                          icon: Icons.tag,
                          label: 'ID remoto ${value.remoteId}',
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      },
    );
  }

  Post? _findPost(List<Post> posts) {
    for (final post in posts) {
      if (post.localId == postId) {
        return post;
      }
    }
    return null;
  }
}

class _Metadata extends StatelessWidget {
  const _Metadata({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [Icon(icon, size: 20), const SizedBox(width: 8), Text(label)],
    );
  }
}
