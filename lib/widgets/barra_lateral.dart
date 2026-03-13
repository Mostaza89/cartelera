import 'package:flutter/material.dart';
import 'package:cartelera_cine/modelos/usuario.dart';
import 'package:cartelera_cine/tema/tema_app.dart';

/// ============================================================
/// BarraLateral — Sidebar de navegación estilo CineBox.
/// Incluye logo, secciones Descubrir/Categorías y perfil.
/// ============================================================
class BarraLateral extends StatelessWidget {
  final String categoriaSeleccionada;
  final List<String> categorias;
  final ValueChanged<String> alSeleccionarCategoria;
  final Usuario? usuarioLogueado;
  final VoidCallback alPresionarUsuario;

  const BarraLateral({
    super.key,
    required this.categoriaSeleccionada,
    required this.categorias,
    required this.alSeleccionarCategoria,
    this.usuarioLogueado,
    required this.alPresionarUsuario,
  });

  // Iconos para las categorías de género
  static const Map<String, IconData> _iconosCategorias = {
    'Anime': Icons.auto_awesome_rounded,
    'Acción': Icons.bolt_rounded,
    'Drama': Icons.theater_comedy_rounded,
    'Fantasía': Icons.auto_fix_high_rounded,
    'Animación': Icons.animation_rounded,
    'Ciencia Ficción': Icons.rocket_launch_rounded,
    'Romance': Icons.favorite_rounded,
    'Thriller': Icons.psychology_rounded,
    'Comedia': Icons.sentiment_very_satisfied_rounded,
    'Terror': Icons.dark_mode_rounded,
  };

  @override
  Widget build(BuildContext context) {
    // Separar categorías en secciones
    final opcionesDescubrir = ['Todos', 'Estrenos', 'Tendencias'];
    final opcionesGenero = categorias
        .where((c) => !opcionesDescubrir.contains(c))
        .toList();

    return Container(
      width: 220,
      color: TemaApp.superficie,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ─── Logo CineBox ───
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 32, 20, 32),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: TemaApp.acento,
                    borderRadius: TemaApp.bordeRedondeado12,
                  ),
                  child: const Icon(Icons.movie_creation_rounded,
                      color: Colors.white, size: 22),
                ),
                const SizedBox(width: 12),
                Text(
                  'CineBox',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w900,
                        fontSize: 20,
                        letterSpacing: 0.5,
                      ),
                ),
              ],
            ),
          ),

          // ─── Sección: DESCUBRIR ───
          _buildEtiquetaSeccion(context, 'DESCUBRIR'),
          const SizedBox(height: 8),
          _buildOpcionSidebar(
            context,
            icono: Icons.home_rounded,
            texto: 'Inicio',
            esSeleccionada: categoriaSeleccionada == 'Todos',
            alPresionar: () => alSeleccionarCategoria('Todos'),
          ),
          _buildOpcionSidebar(
            context,
            icono: Icons.local_fire_department_rounded,
            texto: 'Estrenos',
            esSeleccionada: categoriaSeleccionada == 'Estrenos',
            alPresionar: () => alSeleccionarCategoria('Estrenos'),
          ),
          _buildOpcionSidebar(
            context,
            icono: Icons.trending_up_rounded,
            texto: 'Tendencias',
            esSeleccionada: categoriaSeleccionada == 'Tendencias',
            alPresionar: () => alSeleccionarCategoria('Tendencias'),
          ),

          const SizedBox(height: 24),

          // ─── Sección: CATEGORÍAS ───
          _buildEtiquetaSeccion(context, 'CATEGORÍAS'),
          const SizedBox(height: 8),

          // Lista scrolleable de categorías de género
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.only(bottom: 16),
              itemCount: opcionesGenero.length,
              itemBuilder: (context, index) {
                final categoria = opcionesGenero[index];
                return _buildOpcionSidebar(
                  context,
                  icono: _iconosCategorias[categoria] ?? Icons.category_rounded,
                  texto: categoria,
                  esSeleccionada: categoriaSeleccionada == categoria,
                  alPresionar: () => alSeleccionarCategoria(categoria),
                );
              },
            ),
          ),



          // ─── Perfil de usuario ───
          GestureDetector(
            onTap: alPresionarUsuario,
            child: Container(
              margin: const EdgeInsets.fromLTRB(12, 0, 12, 24),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: usuarioLogueado != null 
                    ? TemaApp.acento.withValues(alpha: 0.1)
                    : TemaApp.fondoPrincipal.withValues(alpha: 0.5),
                borderRadius: TemaApp.bordeRedondeado12,
                border: Border.all(
                  color: usuarioLogueado != null 
                      ? TemaApp.acento.withValues(alpha: 0.3)
                      : Colors.transparent,
                ),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: usuarioLogueado != null
                        ? TemaApp.acento.withValues(alpha: 0.3)
                        : TemaApp.textoSecundario.withValues(alpha: 0.2),
                    child: Icon(
                      usuarioLogueado != null
                          ? Icons.person_rounded
                          : Icons.person_outline_rounded,
                      color: usuarioLogueado != null
                          ? TemaApp.acento
                          : TemaApp.textoSecundario,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          usuarioLogueado != null ? usuarioLogueado!.nombre : 'Iniciar Sesión',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontSize: 13),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (usuarioLogueado != null)
                          Text(
                            usuarioLogueado!.membresia,
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                  color: TemaApp.acento,
                                  fontSize: 11,
                                ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEtiquetaSeccion(BuildContext context, String texto) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Text(
        texto,
        style: Theme.of(context).textTheme.labelSmall,
      ),
    );
  }

  Widget _buildOpcionSidebar(
    BuildContext context, {
    required IconData icono,
    required String texto,
    required bool esSeleccionada,
    required VoidCallback alPresionar,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: alPresionar,
          borderRadius: TemaApp.bordeRedondeado12,
          hoverColor: TemaApp.acento.withValues(alpha: 0.08),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: esSeleccionada
                  ? TemaApp.acento.withValues(alpha: 0.15)
                  : Colors.transparent,
              borderRadius: TemaApp.bordeRedondeado12,
            ),
            child: Row(
              children: [
                Icon(
                  icono,
                  size: 20,
                  color: esSeleccionada
                      ? TemaApp.acento
                      : TemaApp.textoSecundario,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    texto,
                    style: TextStyle(
                      color: esSeleccionada
                          ? TemaApp.textoPrimario
                          : TemaApp.textoSecundario,
                      fontWeight:
                          esSeleccionada ? FontWeight.w600 : FontWeight.w500,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
