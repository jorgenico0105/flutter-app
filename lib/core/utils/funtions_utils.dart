import 'package:flutter/material.dart';

class HelperFunts {
  static Color? getEstadoColor(String? estado) {
    if (estado == null) return null;
    switch (estado.toUpperCase()) {
      case 'A':
        return Colors.green;
      case 'I':
        return Colors.red;
      default:
        return null;
    }
  }

  static Color? getEstadoFisicoColor(String? estadoFisico) {
    if (estadoFisico == null) return null;
    switch (estadoFisico.toUpperCase()) {
      case 'E':
        return Colors.green;
      case 'R':
        return Colors.orange;
      default:
        return null;
    }
  }
}
