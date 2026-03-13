import 'package:flutter/material.dart';
import 'package:cartelera_cine/modelos/pelicula.dart';
import 'package:cartelera_cine/tema/tema_app.dart';

/// ============================================================
/// TarjetaPelicula — Card individual de película para el grid.
/// Muestra poster, badge de score, título, género y clasificación.
/// ============================================================
class TarjetaPelicula extends StatefulWidget {
  final Pelicula pelicula;
  final VoidCallback alPresionar;

  const TarjetaPelicula({
    super.key,
    required this.pelicula,
    required this.alPresionar,
  });

  @override
  State<TarjetaPelicula> createState() => _TarjetaPeliculaState();
}

class _TarjetaPeliculaState extends State<TarjetaPelicula> {
  bool _estaSobrevolando = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.alPresionar,
      child: MouseRegion(
        onEnter: (_) => setState(() => _estaSobrevolando = true),
        onExit: (_) => setState(() => _estaSobrevolando = false),
        cursor: SystemMouseCursors.click,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          transform: Matrix4.translationValues(0, _estaSobrevolando ? -8 : 0, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ─── Imagen del poster con badge de score ───
              Expanded(
                child: Stack(
                  children: [
                    // Poster
                    Hero(
                      tag: 'poster_${widget.pelicula.id}',
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          borderRadius: TemaApp.bordeRedondeado16,
                          boxShadow: _estaSobrevolando
                              ? TemaApp.sombraAcento
                              : TemaApp.sombraCard,
                        ),
                        child: ClipRRect(
                          borderRadius: TemaApp.bordeRedondeado16,
                          child: Image.network(
                            widget.pelicula.urlPoster,
                            fit: BoxFit.cover,
                            width: double.infinity,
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
                            errorBuilder: (context, error, stackTrace) =>
                                Container(
                              color: TemaApp.superficie,
                              child: const Center(
                                child: Icon(Icons.movie_outlined,
                                    color: TemaApp.textoSecundario, size: 40),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Badge de puntuación (esquina superior derecha)
                    Positioned(
                      top: 10,
                      right: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: _colorBadgeScore(widget.pelicula.puntuacion),
                          borderRadius: TemaApp.bordeRedondeado8,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.5),
                              blurRadius: 8,
                            )
                          ],
                        ),
                        child: Text(
                          '${widget.pelicula.puntuacion}%',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),

                    // Badge HDR si puntuación es >= 95
                    if (widget.pelicula.puntuacion >= 95)
                      Positioned(
                        top: 10,
                        left: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: TemaApp.superficie.withValues(alpha: 0.9),
                            borderRadius: TemaApp.bordeRedondeado4,
                            border: Border.all(
                              color: TemaApp.bordeSutil,
                              width: 1,
                            ),
                          ),
                          child: const Text(
                            'HDR',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // ─── Título de la película ───
              Text(
                widget.pelicula.titulo,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: _estaSobrevolando
                          ? TemaApp.acento
                          : TemaApp.textoPrimario,
                    ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),

              const SizedBox(height: 6),

              // ─── Género • Año   |   Badge Clasificación ───
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${widget.pelicula.generos.isNotEmpty ? widget.pelicula.generos.first : ""} • ${widget.pelicula.anio}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: TemaApp.textoSecundario,
                            fontSize: 12,
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: TemaApp.superficie,
                      borderRadius: TemaApp.bordeRedondeado4,
                      border: Border.all(
                        color: TemaApp.bordeSutil,
                        width: 1,
                      ),
                    ),
                    child: Text(
                      widget.pelicula.clasificacion,
                      style: const TextStyle(
                        color: TemaApp.textoSecundario,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Devuelve el color del badge según la puntuación.
  Color _colorBadgeScore(int puntuacion) {
    if (puntuacion >= 90) return TemaApp.verdeConfirmacion;
    if (puntuacion >= 80) return TemaApp.amarilloRating;
    if (puntuacion >= 60) return TemaApp.naranjaPendiente;
    return TemaApp.badgeRojo;
  }
}
