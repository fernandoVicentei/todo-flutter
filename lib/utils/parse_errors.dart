class ParseErrors {
  static List<String> parseErrorMessages(Object error) {
    if (error is Exception) {
      final raw = error.toString().replaceFirst('Exception: ', '');
      if (raw.startsWith('[') && raw.endsWith(']')) {
        return raw
            .substring(1, raw.length - 1)
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList();
      }
      if (raw.isNotEmpty) {
        return [raw];
      }
    }
    return ['Ocurrió un error inesperado'];
  }

  static String parseErrorMessage(Object error) {
    if (error is Exception) {
      final raw = error.toString().replaceFirst('Exception: ', '');
      return raw;
    }
    return 'Ocurrió un error inesperado';
  }
}
