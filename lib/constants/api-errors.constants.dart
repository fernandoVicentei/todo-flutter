class ApiErrorCodes {
  static const int ok = 200;
  static const int badRequest = 400;
  static const int notFound = 404;
  static const int internalServerError = 500;
  static const int created = 201;
}

class ApiErrorMessages {
  static const String badRequest = 'La solicitud enviada no es válida';

  static const String notFound = 'El recurso solicitado no existe';

  static const String internalServerError = 'Error interno del servidor';

  static const String unknown =
      'Ocurrió un error inesperado, no se pudieron cargar las tareas. Intenta nuevamente';

  static String fromStatusCode(int statusCode) {
    switch (statusCode) {
      case ApiErrorCodes.badRequest:
        return badRequest;
      case ApiErrorCodes.notFound:
        return notFound;
      case ApiErrorCodes.internalServerError:
        return internalServerError;
      default:
        return unknown;
    }
  }
}
