import 'package:dio/dio.dart';
import 'package:posts_app/core/constants/api_constants.dart';
import 'package:posts_app/core/errors/app_exception.dart';
import 'package:posts_app/features/posts/data/models/post_dto.dart';

abstract interface class PostRemoteDataSource {
  Future<List<PostDto>> fetchPosts();

  Future<PostDto> createPost({required String title, required String body});
}

class DioPostRemoteDataSource implements PostRemoteDataSource {
  const DioPostRemoteDataSource(this._dio);

  final Dio _dio;

  @override
  Future<List<PostDto>> fetchPosts() async {
    try {
      final response = await _dio.get<List<dynamic>>(ApiConstants.postsPath);
      final data = response.data ?? const <dynamic>[];
      return data
          .map(
            (item) => PostDto.fromJson(Map<String, dynamic>.from(item as Map)),
          )
          .toList(growable: false);
    } on DioException catch (error) {
      throw AppException(_messageFor(error));
    }
  }

  @override
  Future<PostDto> createPost({
    required String title,
    required String body,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        ApiConstants.postsPath,
        data: {'userId': 1, 'title': title, 'body': body},
      );
      final data = response.data;
      if (data == null) {
        throw const AppException('A API retornou uma resposta vazia.');
      }
      return PostDto.fromJson(data);
    } on DioException catch (error) {
      throw AppException(_messageFor(error));
    }
  }

  String _messageFor(DioException error) {
    if (error.type == DioExceptionType.connectionError ||
        error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout) {
      return 'Não foi possível conectar à internet.';
    }
    return 'Não foi possível concluir a solicitação.';
  }
}
