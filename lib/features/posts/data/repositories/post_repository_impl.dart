import 'package:posts_app/features/posts/data/datasources/post_local_data_source.dart';
import 'package:posts_app/features/posts/data/datasources/post_remote_data_source.dart';
import 'package:posts_app/features/posts/data/models/cached_post_dto.dart';
import 'package:posts_app/features/posts/data/models/post_dto.dart';
import 'package:posts_app/features/posts/domain/entities/post.dart';
import 'package:posts_app/features/posts/domain/repositories/post_repository.dart';

class PostRepositoryImpl implements PostRepository {
  const PostRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final PostRemoteDataSource remoteDataSource;
  final PostLocalDataSource localDataSource;
  final DateTime Function() _now;

  @override
  Future<List<Post>> getCachedPosts() async {
    final cached = await localDataSource.readPosts();
    return cached.map((post) => post.toEntity()).toList(growable: false);
  }

  @override
  Future<List<Post>> getPosts({bool forceRefresh = false}) async {
    final cached = await getCachedPosts();
    if (!forceRefresh && cached.isNotEmpty) {
      return cached;
    }

    final remoteDtos = await remoteDataSource.fetchPosts();
    final localPosts = cached.where((post) => post.isLocal);
    final remotePosts = remoteDtos.map(_remoteToEntity);
    final merged = <Post>[...localPosts, ...remotePosts];

    await _persist(merged);
    return merged;
  }

  @override
  Future<Post> createPost({required String title, required String body}) async {
    final response = await remoteDataSource.createPost(
      title: title,
      body: body,
    );
    final post = Post(
      localId: 'local:${_now().microsecondsSinceEpoch}',
      remoteId: response.id,
      userId: response.userId,
      title: response.title,
      body: response.body,
      isLocal: true,
    );

    final cached = await getCachedPosts();
    await _persist([
      post,
      ...cached.where((item) => item.localId != post.localId),
    ]);
    return post;
  }

  Post _remoteToEntity(PostDto dto) => Post(
    localId: 'remote:${dto.id}',
    remoteId: dto.id,
    userId: dto.userId,
    title: dto.title,
    body: dto.body,
    isLocal: false,
  );

  Future<void> _persist(List<Post> posts) {
    final uniquePosts = <String, Post>{
      for (final post in posts) post.localId: post,
    }.values.toList(growable: false);
    return localDataSource.writePosts(
      uniquePosts.map(CachedPostDto.fromEntity).toList(growable: false),
    );
  }
}
