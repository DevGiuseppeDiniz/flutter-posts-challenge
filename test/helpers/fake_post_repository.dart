import 'package:posts_app/features/posts/domain/entities/post.dart';
import 'package:posts_app/features/posts/domain/repositories/post_repository.dart';

class FakePostRepository implements PostRepository {
  FakePostRepository({
    List<Post>? cachedPosts,
    List<Post>? remotePosts,
    this.error,
  }) : _cachedPosts = cachedPosts ?? [],
       _remotePosts = remotePosts ?? cachedPosts ?? [];

  List<Post> _cachedPosts;
  List<Post> _remotePosts;
  Object? error;
  int refreshCount = 0;

  @override
  Future<List<Post>> getCachedPosts() async => List.of(_cachedPosts);

  @override
  Future<List<Post>> getPosts({bool forceRefresh = false}) async {
    refreshCount++;
    if (error case final Object failure) {
      throw failure;
    }
    _cachedPosts = List.of(_remotePosts);
    return List.of(_remotePosts);
  }

  @override
  Future<Post> createPost({required String title, required String body}) async {
    if (error case final Object failure) {
      throw failure;
    }
    final post = Post(
      localId: 'local:test',
      remoteId: 101,
      userId: 1,
      title: title,
      body: body,
      isLocal: true,
    );
    _cachedPosts = [post, ..._cachedPosts];
    _remotePosts = List.of(_cachedPosts);
    return post;
  }
}

const samplePost = Post(
  localId: 'remote:1',
  remoteId: 1,
  userId: 1,
  title: 'Um título de teste',
  body: 'Uma descrição que permite validar a interface.',
  isLocal: false,
);
