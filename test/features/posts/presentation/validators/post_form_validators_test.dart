import 'package:flutter_test/flutter_test.dart';
import 'package:posts_app/features/posts/presentation/validators/post_form_validators.dart';

void main() {
  group('validação de título', () {
    test('rejeita vazio e aceita texto válido', () {
      expect(PostFormValidators.title('  '), 'Informe um título.');
      expect(PostFormValidators.title('Título válido'), isNull);
    });

    test('rejeita mais de 100 caracteres', () {
      expect(
        PostFormValidators.title('a' * 101),
        'Use no máximo 100 caracteres.',
      );
    });
  });

  group('validação de descrição', () {
    test('rejeita vazio e aceita texto válido', () {
      expect(PostFormValidators.body(null), 'Informe uma descrição.');
      expect(PostFormValidators.body('Descrição válida'), isNull);
    });

    test('rejeita mais de 500 caracteres', () {
      expect(
        PostFormValidators.body('a' * 501),
        'Use no máximo 500 caracteres.',
      );
    });
  });
}
