import 'package:flutter_test/flutter_test.dart';
import 'package:posts_app/features/posts/data/models/post_dto.dart';

void main() {
  test('serializa e desserializa um post', () {
    final dto = PostDto.fromJson(const {
      'id': 7,
      'userId': 2,
      'title': 'Título',
      'body': 'Descrição',
    });

    expect(dto.id, 7);
    expect(dto.userId, 2);
    expect(dto.toJson(), {
      'id': 7,
      'userId': 2,
      'title': 'Título',
      'body': 'Descrição',
    });
  });
}
