import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:posts_app/features/posts/data/datasources/post_local_data_source.dart';
import 'package:posts_app/features/posts/data/datasources/post_remote_data_source.dart';
import 'package:posts_app/features/posts/data/models/cached_post_dto.dart';
import 'package:posts_app/features/posts/data/models/post_dto.dart';
import 'package:posts_app/features/posts/data/repositories/post_repository_impl.dart';

class _MockRemoteDataSource extends Mock implements PostRemoteDataSource {}

class _MockLocalDataSource extends Mock implements PostLocalDataSource {}

void main() {
  late _MockRemoteDataSource remote;
  late _MockLocalDataSource local;
  late PostRepositoryImpl repository;

  const localPost = CachedPostDto(
    localId: 'local:1',
    remoteId: 101,
    userId: 1,
    title: 'Local',
    body: 'Criado no aparelho',
    isLocal: true,
  );
  const oldRemotePost = CachedPostDto(
    localId: 'remote:1',
    remoteId: 1,
    userId: 1,
    title: 'Antigo',
    body: 'Cache antigo',
    isLocal: false,
  );
  const freshRemotePost = PostDto(
    id: 2,
    userId: 1,
    title: 'Novo',
    body: 'Resposta atualizada',
  );

  setUp(() {
    remote = _MockRemoteDataSource();
    local = _MockLocalDataSource();
    repository = PostRepositoryImpl(
      remoteDataSource: remote,
      localDataSource: local,
      now: () => DateTime.utc(2026),
    );
    when(() => local.writePosts(any())).thenAnswer((_) async {});
  });

  test(
    'retorna cache sem consultar API quando atualização não é forçada',
    () async {
      when(() => local.readPosts()).thenAnswer((_) async => [oldRemotePost]);

      final posts = await repository.getPosts();

      expect(posts.single.title, 'Antigo');
      verifyNever(remote.fetchPosts);
    },
  );

  test('mantém posts locais e substitui os remotos ao atualizar', () async {
    when(
      () => local.readPosts(),
    ).thenAnswer((_) async => [localPost, oldRemotePost]);
    when(() => remote.fetchPosts()).thenAnswer((_) async => [freshRemotePost]);

    final posts = await repository.getPosts(forceRefresh: true);

    expect(posts.map((post) => post.localId), ['local:1', 'remote:2']);
    final written = verify(
      () => local.writePosts(captureAny()),
    ).captured.single;
    expect(written, isA<List<CachedPostDto>>());
    expect((written as List<CachedPostDto>).length, 2);
  });

  test('cria identificador local e persiste o novo post no topo', () async {
    when(() => local.readPosts()).thenAnswer((_) async => [oldRemotePost]);
    when(
      () => remote.createPost(title: 'Título', body: 'Descrição'),
    ).thenAnswer(
      (_) async =>
          const PostDto(id: 101, userId: 1, title: 'Título', body: 'Descrição'),
    );

    final post = await repository.createPost(
      title: 'Título',
      body: 'Descrição',
    );

    expect(post.localId, startsWith('local:'));
    expect(post.isLocal, isTrue);
    final written =
        verify(() => local.writePosts(captureAny())).captured.single
            as List<CachedPostDto>;
    expect(written.first.localId, post.localId);
  });
}
