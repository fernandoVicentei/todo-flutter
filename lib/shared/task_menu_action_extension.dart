import 'package:flutter/material.dart';
import 'package:to_do/constants/options-task.constants.dart';

extension TaskMenuActionX on TaskMenuAction {
  String get label {
    switch (this) {
      /*  case TaskMenuAction.view:
        return 'Ver detalle';
      
      case TaskMenuAction.delete:
        return 'Eliminar'; */
      case TaskMenuAction.edit:
        return 'Editar';
      case TaskMenuAction.updateStatus:
        return 'Actualizar estado';
    }
  }

  IconData get icon {
    switch (this) {
      /* case TaskMenuAction.view:
        return Icons.visibility;
     
      case TaskMenuAction.delete:
        return Icons.delete; */
      case TaskMenuAction.edit:
        return Icons.edit;
      case TaskMenuAction.updateStatus:
        return Icons.sync;
    }
  }

  Color? get color {
    switch (this) {
      /* case TaskMenuAction.delete:
        return Colors.red; */
      default:
        return null;
    }
  }
}
