import 'package:posts_app/features/posts/domain/entities/post.dart';

class PostsState {
  const PostsState({
    this.items = const [],
    this.isLoading = false,
    this.isRefreshing = false,
    this.errorMessage,
  });

  final List<Post> items;
  final bool isLoading;
  final bool isRefreshing;
  final String? errorMessage;

  PostsState copyWith({
    List<Post>? items,
    bool? isLoading,
    bool? isRefreshing,
    String? errorMessage,
    bool clearError = false,
  }) {
    return PostsState(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}
