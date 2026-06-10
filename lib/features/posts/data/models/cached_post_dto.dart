import 'package:json_annotation/json_annotation.dart';
import 'package:posts_app/features/posts/domain/entities/post.dart';

part 'cached_post_dto.g.dart';

@JsonSerializable()
class CachedPostDto {
  const CachedPostDto({
    required this.localId,
    required this.userId,
    required this.title,
    required this.body,
    required this.isLocal,
    this.remoteId,
  });

  final String localId;
  final int? remoteId;
  final int userId;
  final String title;
  final String body;
  final bool isLocal;

  factory CachedPostDto.fromJson(Map<String, dynamic> json) =>
      _$CachedPostDtoFromJson(json);

  factory CachedPostDto.fromEntity(Post post) => CachedPostDto(
    localId: post.localId,
    remoteId: post.remoteId,
    userId: post.userId,
    title: post.title,
    body: post.body,
    isLocal: post.isLocal,
  );

  Map<String, dynamic> toJson() => _$CachedPostDtoToJson(this);

  Post toEntity() => Post(
    localId: localId,
    remoteId: remoteId,
    userId: userId,
    title: title,
    body: body,
    isLocal: isLocal,
  );
}
