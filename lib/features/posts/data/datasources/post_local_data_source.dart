import 'package:hive_ce/hive.dart';
import 'package:posts_app/features/posts/data/models/cached_post_dto.dart';

abstract interface class PostLocalDataSource {
  Future<List<CachedPostDto>> readPosts();

  Future<void> writePosts(List<CachedPostDto> posts);
}

class HivePostLocalDataSource implements PostLocalDataSource {
  const HivePostLocalDataSource(this._box);

  static const _postsKey = 'posts';

  final Box<dynamic> _box;

  @override
  Future<List<CachedPostDto>> readPosts() async {
    final rawPosts = _box.get(_postsKey, defaultValue: const <dynamic>[]);
    if (rawPosts is! List) {
      return const [];
    }

    return rawPosts
        .whereType<Map>()
        .map((item) => CachedPostDto.fromJson(Map<String, dynamic>.from(item)))
        .toList(growable: false);
  }

  @override
  Future<void> writePosts(List<CachedPostDto> posts) {
    return _box.put(
      _postsKey,
      posts.map((post) => post.toJson()).toList(growable: false),
    );
  }
}
