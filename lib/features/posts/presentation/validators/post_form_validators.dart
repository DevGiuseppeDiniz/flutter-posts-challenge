abstract final class PostFormValidators {
  static String? title(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'Informe um título.';
    }
    if (text.length > 100) {
      return 'Use no máximo 100 caracteres.';
    }
    return null;
  }

  static String? body(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'Informe uma descrição.';
    }
    if (text.length > 500) {
      return 'Use no máximo 500 caracteres.';
    }
    return null;
  }
}
