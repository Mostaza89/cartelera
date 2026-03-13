// Modelo: Usuario
// Representa un usuario del sistema (Admin o Cliente).

/// Roles posibles en el sistema.
enum RolUsuario { admin, cliente }

class Usuario {
  final String id;
  final String nombre;
  final String email;
  final String contrasena;
  final RolUsuario rol;
  final String membresia;
  final int peliculasVistas;
  final int puntos;
  final String avatarUrl;

  Usuario({
    required this.id,
    required this.nombre,
    required this.email,
    required this.contrasena,
    required this.rol,
    this.membresia = 'Estándar',
    this.peliculasVistas = 0,
    this.puntos = 0,
    this.avatarUrl = '',
  });

  /// Verifica si el usuario es administrador.
  bool get esAdmin => rol == RolUsuario.admin;

  /// Verifica si el usuario es cliente.
  bool get esCliente => rol == RolUsuario.cliente;
}
