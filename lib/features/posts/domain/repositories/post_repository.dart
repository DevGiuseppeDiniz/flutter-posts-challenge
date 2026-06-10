import 'package:posts_app/features/posts/domain/entities/post.dart';

abstract interface class PostRepository {
  Future<List<Post>> getCachedPosts();

  Future<List<Post>> getPosts({bool forceRefresh = false});

  Future<Post> createPost({required String title, required String body});
}
