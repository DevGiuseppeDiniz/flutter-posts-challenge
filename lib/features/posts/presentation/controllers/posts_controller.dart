import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:posts_app/core/errors/app_exception.dart';
import 'package:posts_app/features/posts/domain/entities/post.dart';
import 'package:posts_app/features/posts/presentation/controllers/posts_state.dart';
import 'package:posts_app/features/posts/presentation/providers/posts_providers.dart';

class PostsController extends Notifier<PostsState> {
  @override
  PostsState build() {
    unawaited(Future<void>.microtask(load));
    return const PostsState(isLoading: true);
  }

  Future<void> load() async {
    state = state.copyWith(isLoading: true, clearError: true);
    final repository = ref.read(postRepositoryProvider);

    try {
      final cached = await repository.getCachedPosts();
      if (cached.isNotEmpty) {
        state = PostsState(items: cached, isRefreshing: true);
      }

      final freshPosts = await repository.getPosts(forceRefresh: true);
      state = PostsState(items: freshPosts);
    } on Object catch (error) {
      state = PostsState(items: state.items, errorMessage: _messageFor(error));
    }
  }

  Future<void> refresh() async {
    state = state.copyWith(isRefreshing: true, clearError: true);
    try {
      final posts = await ref
          .read(postRepositoryProvider)
          .getPosts(forceRefresh: true);
      state = PostsState(items: posts);
    } on Object catch (error) {
      state = PostsState(items: state.items, errorMessage: _messageFor(error));
    }
  }

  Future<Post> createPost({required String title, required String body}) async {
    final post = await ref
        .read(postRepositoryProvider)
        .createPost(title: title, body: body);
    state = PostsState(
      items: [
        post,
        ...state.items.where((item) => item.localId != post.localId),
      ],
    );
    return post;
  }

  String _messageFor(Object error) {
    return switch (error) {
      AppException(:final message) => message,
      _ => 'Ocorreu um erro inesperado. Tente novamente.',
    };
  }
}
