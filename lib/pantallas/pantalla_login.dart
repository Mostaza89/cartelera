import 'package:flutter/material.dart';
import 'package:cartelera_cine/tema/tema_app.dart';
import 'package:cartelera_cine/datos/repositorio_usuarios.dart';
import 'package:cartelera_cine/modelos/usuario.dart';

/// ============================================================
/// PantallaLogin — Pantalla de inicio de sesión.
/// Valida credenciales y redirige según rol (Admin/Cliente).
/// ============================================================
class PantallaLogin extends StatefulWidget {
  final RepositorioUsuarios repositorioUsuarios;
  final ValueChanged<Usuario> alIniciarSesion;

  const PantallaLogin({
    super.key,
    required this.repositorioUsuarios,
    required this.alIniciarSesion,
  });

  @override
  State<PantallaLogin> createState() => _PantallaLoginState();
}

class _PantallaLoginState extends State<PantallaLogin> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  String? _error;
  bool _cargando = false;
  bool _mostrarPassword = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _iniciarSesion() async {
    setState(() {
      _error = null;
      _cargando = true;
    });

    // Simular delay de autenticación
    await Future.delayed(const Duration(milliseconds: 800));

    final usuario = widget.repositorioUsuarios.iniciarSesion(
      _emailController.text,
      _passwordController.text,
    );

    if (usuario != null) {
      widget.alIniciarSesion(usuario);
    } else {
      setState(() {
        _error = 'Credenciales incorrectas. Intenta de nuevo.';
        _cargando = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final ancho = MediaQuery.of(context).size.width;
    final esMovil = ancho < 600;

    return Scaffold(
      backgroundColor: TemaApp.fondoPrincipal,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Container(
            width: esMovil ? double.infinity : 420,
            padding: const EdgeInsets.all(40),
            decoration: BoxDecoration(
              color: TemaApp.superficie,
              borderRadius: TemaApp.bordeRedondeado24,
              border: Border.all(color: TemaApp.bordeSutil),
              boxShadow: TemaApp.sombraCard,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // ─── Logo ───
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: TemaApp.acento,
                    borderRadius: TemaApp.bordeRedondeado16,
                  ),
                  child: const Icon(Icons.movie_creation_rounded,
                      color: Colors.white, size: 32),
                ),
                const SizedBox(height: 20),

                Text(
                  'CineBox v3',
                  style: Theme.of(context).textTheme.displayMedium?.copyWith(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                      ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Inicia sesión para continuar',
                  style: TextStyle(
                      color: TemaApp.textoSecundario, fontSize: 14),
                ),
                const SizedBox(height: 32),

                // ─── Campo Email ───
                _buildCampo(
                  controlador: _emailController,
                  icono: Icons.email_rounded,
                  hint: 'Correo electrónico',
                  tipoTeclado: TextInputType.emailAddress,
                ),
                const SizedBox(height: 16),

                // ─── Campo Password ───
                _buildCampo(
                  controlador: _passwordController,
                  icono: Icons.lock_rounded,
                  hint: 'Contraseña',
                  esPassword: true,
                ),

                // ─── Error ───
                if (_error != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: TemaApp.badgeRojo.withValues(alpha: 0.1),
                      borderRadius: TemaApp.bordeRedondeado8,
                      border: Border.all(
                        color: TemaApp.badgeRojo.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Text(
                      _error!,
                      style: const TextStyle(
                          color: TemaApp.badgeRojo, fontSize: 13),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],

                const SizedBox(height: 24),

                // ─── Botón Login ───
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _cargando ? null : _iniciarSesion,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: TemaApp.acento,
                      shape: RoundedRectangleBorder(
                        borderRadius: TemaApp.bordeRedondeado16,
                      ),
                    ),
                    child: _cargando
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text(
                            'Iniciar Sesión',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                  ),
                ),

                const SizedBox(height: 24),

                // ─── Credenciales de prueba ───
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: TemaApp.fondoPrincipal,
                    borderRadius: TemaApp.bordeRedondeado12,
                    border: Border.all(color: TemaApp.bordeSutil),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'CUENTAS DE PRUEBA',
                        style: Theme.of(context)
                            .textTheme
                            .labelSmall
                            ?.copyWith(
                              color: TemaApp.acento,
                              fontSize: 10,
                              letterSpacing: 1.5,
                            ),
                      ),
                      const SizedBox(height: 8),
                      _buildCredencial(
                          'Admin', 'admin@cinebox.com', 'admin123'),
                      const SizedBox(height: 6),
                      _buildCredencial(
                          'Cliente', 'cliente@cinebox.com', 'cliente123'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCampo({
    required TextEditingController controlador,
    required IconData icono,
    required String hint,
    bool esPassword = false,
    TextInputType? tipoTeclado,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: TemaApp.fondoPrincipal,
        borderRadius: TemaApp.bordeRedondeado12,
        border: Border.all(color: TemaApp.bordeSutil),
      ),
      child: TextField(
        controller: controlador,
        obscureText: esPassword && !_mostrarPassword,
        keyboardType: tipoTeclado,
        style: const TextStyle(color: TemaApp.textoPrimario, fontSize: 15),
        decoration: InputDecoration(
          prefixIcon: Icon(icono, color: TemaApp.textoSecundario, size: 20),
          suffixIcon: esPassword
              ? IconButton(
                  icon: Icon(
                    _mostrarPassword
                        ? Icons.visibility_off_rounded
                        : Icons.visibility_rounded,
                    color: TemaApp.textoSecundario,
                    size: 20,
                  ),
                  onPressed: () =>
                      setState(() => _mostrarPassword = !_mostrarPassword),
                )
              : null,
          hintText: hint,
          hintStyle:
              const TextStyle(color: TemaApp.textoSecundario, fontSize: 14),
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
      ),
    );
  }

  Widget _buildCredencial(String rol, String email, String pass) {
    return GestureDetector(
      onTap: () {
        _emailController.text = email;
        _passwordController.text = pass;
      },
      child: Row(
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: rol == 'Admin' ? TemaApp.amarilloRating : TemaApp.verdeConfirmacion,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '$rol: ',
            style: const TextStyle(
              color: TemaApp.textoSecundario,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            '$email / $pass',
            style: TextStyle(
              color: TemaApp.textoPrimario.withValues(alpha: 0.7),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
