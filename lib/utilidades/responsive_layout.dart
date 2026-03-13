import 'package:flutter/material.dart';

/// ============================================================
/// Utilidades de Diseño Responsivo
/// Funciones helper para adaptar la UI a diferentes tamaños.
/// ============================================================

class LayoutResponsivo extends StatelessWidget {
  final Widget scaffoldMovil;
  final Widget scaffoldTablet;
  final Widget scaffoldEscritorio;

  const LayoutResponsivo({
    super.key,
    required this.scaffoldMovil,
    required this.scaffoldTablet,
    required this.scaffoldEscritorio,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, restricciones) {
        if (restricciones.maxWidth < 600) {
          return scaffoldMovil;
        } else if (restricciones.maxWidth < 1100) {
          return scaffoldTablet;
        } else {
          return scaffoldEscritorio;
        }
      },
    );
  }
}

/// Verifica si el dispositivo actual es móvil (< 600px).
bool esMovil(BuildContext context) =>
    MediaQuery.of(context).size.width < 600;

/// Verifica si el dispositivo actual es tablet (600–1100px).
bool esTablet(BuildContext context) =>
    MediaQuery.of(context).size.width >= 600 &&
    MediaQuery.of(context).size.width < 1100;

/// Verifica si el dispositivo actual es escritorio (>= 1100px).
bool esEscritorio(BuildContext context) =>
    MediaQuery.of(context).size.width >= 1100;
