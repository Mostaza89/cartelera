import 'package:flutter/material.dart';
import 'package:cartelera_cine/modelos/pelicula.dart';
import 'package:cartelera_cine/tema/tema_app.dart';

/// ============================================================
/// BannerDestacado — Hero banner con la película destacada.
/// Muestra imagen backdrop, badge "POPULAR AHORA" y botón.
/// ============================================================
class BannerDestacado extends StatelessWidget {
  final Pelicula pelicula;
  final VoidCallback alPresionar;

  const BannerDestacado({
    super.key,
    required this.pelicula,
    required this.alPresionar,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: alPresionar,
      child: Container(
        height: 280,
        margin: const EdgeInsets.symmetric(horizontal: 32),
        decoration: BoxDecoration(
          borderRadius: TemaApp.bordeRedondeado24,
          boxShadow: TemaApp.sombraCard,
        ),
        child: ClipRRect(
          borderRadius: TemaApp.bordeRedondeado24,
          child: Stack(
            fit: StackFit.expand,
            children: [
              // ─── Imagen de fondo ───
              Image.network(
                pelicula.urlFondo,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, progreso) {
                  if (progreso == null) return child;
                  return Container(
                    color: TemaApp.superficie,
                    child: const Center(
                      child: CircularProgressIndicator(
                        color: TemaApp.acento,
                        strokeWidth: 2,
                      ),
                    ),
                  );
                },
                errorBuilder: (context, error, stackTrace) => Container(
                  color: TemaApp.superficie,
                  child: const Center(
                    child: Icon(Icons.image_not_supported_rounded,
                        color: TemaApp.textoSecundario, size: 60),
                  ),
                ),
              ),

              // ─── Gradiente oscuro inferior ───
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.4),
                      Colors.black.withValues(alpha: 0.85),
                    ],
                    stops: const [0.0, 0.5, 1.0],
                  ),
                ),
              ),

              // ─── Gradiente izquierdo para legibilidad ───
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      Colors.black.withValues(alpha: 0.7),
                      Colors.transparent,
                    ],
                    stops: const [0.0, 0.6],
                  ),
                ),
              ),

              // ─── Contenido sobre la imagen ───
              Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    // Badge "POPULAR AHORA"
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: TemaApp.acento,
                        borderRadius: TemaApp.bordeRedondeado8,
                      ),
                      child: const Text(
                        'POPULAR AHORA',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Título de la película
                    Text(
                      pelicula.titulo,
                      style: Theme.of(context)
                          .textTheme
                          .displayMedium
                          ?.copyWith(
                            fontSize: 28,
                            height: 1.2,
                            shadows: [
                              Shadow(
                                color: Colors.black.withValues(alpha: 0.8),
                                blurRadius: 12,
                              ),
                            ],
                          ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 10),

                    // Rating • Género • Clasificación
                    Row(
                      children: [
                        const Icon(Icons.star_rounded,
                            color: TemaApp.amarilloRating, size: 18),
                        const SizedBox(width: 4),
                        Text(
                          (pelicula.puntuacion / 10).toStringAsFixed(1),
                          style: const TextStyle(
                            color: TemaApp.amarilloRating,
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          '•',
                          style: TextStyle(
                            color: TemaApp.textoSecundario.withValues(alpha: 0.6),
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          pelicula.generos.take(2).join(' / '),
                          style: const TextStyle(
                            color: TemaApp.textoPrimario,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: TemaApp.textoSecundario.withValues(alpha: 0.5),
                            ),
                            borderRadius: TemaApp.bordeRedondeado4,
                          ),
                          child: Text(
                            pelicula.clasificacion,
                            style: const TextStyle(
                              color: TemaApp.textoPrimario,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Botones "Reproducir" y "+"
                    Row(
                      children: [
                        ElevatedButton.icon(
                          onPressed: alPresionar,
                          icon: const Icon(Icons.confirmation_number_rounded, size: 20),
                          label: const Text('Ver Horarios'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: TemaApp.acento,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 24, vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: TemaApp.bordeRedondeado24,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: TemaApp.textoSecundario.withValues(alpha: 0.4),
                              width: 1.5,
                            ),
                          ),
                          child: IconButton(
                            icon: const Icon(Icons.bookmark_add_rounded),
                            color: TemaApp.textoPrimario,
                            iconSize: 22,
                            onPressed: () {},
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
