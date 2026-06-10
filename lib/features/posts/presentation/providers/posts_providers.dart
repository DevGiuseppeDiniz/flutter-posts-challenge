import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce/hive.dart';
import 'package:posts_app/core/constants/api_constants.dart';
import 'package:posts_app/features/posts/data/datasources/post_local_data_source.dart';
import 'package:posts_app/features/posts/data/datasources/post_remote_data_source.dart';
import 'package:posts_app/features/posts/data/repositories/post_repository_impl.dart';
import 'package:posts_app/features/posts/domain/repositories/post_repository.dart';
import 'package:posts_app/features/posts/presentation/controllers/posts_controller.dart';
import 'package:posts_app/features/posts/presentation/controllers/posts_state.dart';

final postsBoxProvider = Provider<Box<dynamic>>(
  (ref) => throw StateError('postsBoxProvider deve ser sobrescrito no main.'),
);

final dioProvider = Provider<Dio>((ref) {
  return Dio(
    BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      sendTimeout: const Duration(seconds: 10),
      headers: const {'Accept': 'application/json'},
    ),
  );
});

final postRemoteDataSourceProvider = Provider<PostRemoteDataSource>(
  (ref) => DioPostRemoteDataSource(ref.watch(dioProvider)),
);

final postLocalDataSourceProvider = Provider<PostLocalDataSource>(
  (ref) => HivePostLocalDataSource(ref.watch(postsBoxProvider)),
);

final postRepositoryProvider = Provider<PostRepository>(
  (ref) => PostRepositoryImpl(
    remoteDataSource: ref.watch(postRemoteDataSourceProvider),
    localDataSource: ref.watch(postLocalDataSourceProvider),
  ),
);

final postsControllerProvider = NotifierProvider<PostsController, PostsState>(
  PostsController.new,
);
