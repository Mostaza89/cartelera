import 'package:cartelera_cine/modelos/usuario.dart';

/// ============================================================
/// RepositorioUsuarios
/// Maneja autenticación simple con usuarios hardcodeados.
/// ============================================================
class RepositorioUsuarios {
  // Usuarios de prueba hardcodeados
  static final List<Usuario> _usuarios = [
    Usuario(
      id: 'u1',
      nombre: 'Alex Rivera',
      email: 'admin@cinebox.com',
      contrasena: 'admin123',
      rol: RolUsuario.admin,
      membresia: 'Administrador',
      peliculasVistas: 0,
      puntos: 0,
    ),
    Usuario(
      id: 'u2',
      nombre: 'Alex Rivera',
      email: 'cliente@cinebox.com',
      contrasena: 'cliente123',
      rol: RolUsuario.cliente,
      membresia: 'Premium Gold Member',
      peliculasVistas: 24,
      puntos: 450,
    ),
  ];

  Usuario? _usuarioActual;

  /// El usuario que tiene sesión activa actualmente.
  Usuario? get usuarioActual => _usuarioActual;

  /// Verifica si hay una sesión activa.
  bool get hayUsuarioLogueado => _usuarioActual != null;

  /// Intenta iniciar sesión con email y contraseña.
  /// Retorna el usuario si las credenciales son correctas, null si no.
  Usuario? iniciarSesion(String email, String contrasena) {
    try {
      final usuario = _usuarios.firstWhere(
        (u) => u.email == email.trim() && u.contrasena == contrasena.trim(),
      );
      _usuarioActual = usuario;
      return usuario;
    } catch (_) {
      return null;
    }
  }

  /// Cierra la sesión del usuario actual.
  void cerrarSesion() {
    _usuarioActual = null;
  }
}
