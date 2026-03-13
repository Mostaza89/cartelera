import 'package:flutter/material.dart';

import 'package:cartelera_cine/models/movie.dart';
import 'package:cartelera_cine/theme/app_theme.dart';
import 'package:cartelera_cine/screens/booking_screen.dart';
import 'package:cartelera_cine/utils/responsive_layout.dart';

class MovieDetailScreen extends StatelessWidget {
  final Movie movie;

  const MovieDetailScreen({super.key, required this.movie});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: isMobile(context) || isTablet(context) 
          ? _buildMobileLayout(context) 
          : _buildDesktopLayout(context),
    );
  }

  // --- MOBILE & TABLET LAYOUT (SliverAppBar) ---
  Widget _buildMobileLayout(BuildContext context) {
    return CustomScrollView(
      slivers: [
        _buildSliverAppBar(context),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: _buildDetailsContent(context, isMobile: true),
          ),
        )
      ],
    );
  }

  Widget _buildSliverAppBar(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 400,
      pinned: true,
      backgroundColor: AppTheme.background,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
        onPressed: () => Navigator.pop(context),
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: Hero(
          tag: 'poster_${movie.id}',
          child: Image.network(
            movie.posterUrl,
            fit: BoxFit.cover,
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return const Center(child: CircularProgressIndicator());
            },
            errorBuilder: (context, error, stackTrace) => const Icon(Icons.error),
          ),
        ),
      ),
    );
  }

  // --- DESKTOP LAYOUT (Row with Background Image) ---
  Widget _buildDesktopLayout(BuildContext context) {
    return Stack(
      children: [
        // Background blurred image
        Positioned.fill(
          child: Opacity(
            opacity: 0.15,
            child: Image.network(
              movie.backdropUrl,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(color: AppTheme.background),
            ),
          ),
        ),
        // Content
        Positioned.fill(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 64.0, vertical: 32.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Left Column: Poster Image
                  _buildDesktopPoster(context),
                  const SizedBox(width: 64),
                  // Right Column: Details
                  Expanded(
                    child: _buildDetailsContent(context, isMobile: false),
                  ),
                  // Close button top right
                  Align(
                    alignment: Alignment.topRight,
                    child: IconButton(
                      icon: const Icon(Icons.close_rounded, color: Colors.white, size: 32),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDesktopPoster(BuildContext context) {
    return SizedBox(
      width: 400,
      child: Column(
        children: [
          Hero(
            tag: 'poster_${movie.id}',
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.8),
                    blurRadius: 30,
                    offset: const Offset(0, 15),
                  )
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Image.network(
                  movie.posterUrl,
                  height: 600,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Container(
                      height: 600,
                      color: AppTheme.surface,
                      child: const Center(child: CircularProgressIndicator(color: AppTheme.accent)),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) => Container(
                    height: 600,
                    color: AppTheme.surface,
                    child: const Icon(Icons.error, color: Colors.white54),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            height: 64,
            child: ElevatedButton(
              onPressed: () => _navigateToBooking(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.accent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 10,
                shadowColor: AppTheme.accent.withValues(alpha: 0.5),
              ),
              child: Text(
                'Comprar Entradas',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- REUSABLE CONTENT BLOCK ---
  Widget _buildDetailsContent(BuildContext context, {required bool isMobile}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(context, isMobile: isMobile),
        const SizedBox(height: 32),
        _buildInfoRow(context, isMobile: isMobile),
        const SizedBox(height: 32),
        _buildSynopsis(context, isMobile: isMobile),
        const SizedBox(height: 48),
        
        // Buy button is rendered here only on mobile
        if (isMobile)
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: () => _navigateToBooking(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.accent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
              child: Text(
                'Comprar Entradas',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          
        const SizedBox(height: 48),
      ],
    );
  }

  void _navigateToBooking(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => BookingScreen(movie: movie)),
    );
  }

  Widget _buildHeader(BuildContext context, {required bool isMobile}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                movie.title,
                style: isMobile 
                    ? Theme.of(context).textTheme.displayMedium
                    : Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 64, height: 1.1),
              ),
            ),
            if (isMobile) _buildScoreBadge(context), // Mobile puts badge next to title
          ],
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            if (!isMobile) ...[
              _buildScoreBadge(context),
              const SizedBox(width: 24),
            ],
            Expanded(
              child: Wrap(
                spacing: 12,
                runSpacing: 12,
                children: movie.genres.map((g) => Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: AppTheme.textSecondary.withValues(alpha: 0.2)),
                  ),
                  child: Text(
                    g, 
                    style: const TextStyle(
                      fontSize: 14, 
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                  ),
                )).toList(),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildScoreBadge(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.amber.withValues(alpha: 0.2), Colors.transparent],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: Colors.amber.withValues(alpha: 0.5)),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          const Icon(Icons.star_rounded, color: Colors.amber, size: 32),
          const SizedBox(height: 4),
          Text(
            '${movie.audienceScore}%',
            style: const TextStyle(fontWeight: FontWeight.w900, color: Colors.amber, fontSize: 18),
          ),
        ],
      ),
    );
  }

  Widget _buildSynopsis(BuildContext context, {required bool isMobile}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Sinopsis',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: isMobile ? 22 : 28),
        ),
        const SizedBox(height: 16),
        Text(
          movie.synopsis,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            fontSize: isMobile ? 16 : 18,
            height: 1.8,
            color: AppTheme.textSecondary.withValues(alpha: 0.9),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(BuildContext context, {required bool isMobile}) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.surface.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildInfoColumn('Director', movie.director, context, isMobile: isMobile),
          Container(width: 1, height: 40, color: Colors.white.withValues(alpha: 0.1)),
          _buildInfoColumn('Duración', '${movie.duration} min', context, isMobile: isMobile),
          Container(width: 1, height: 40, color: Colors.white.withValues(alpha: 0.1)),
          _buildInfoColumn('Clasificación', movie.rating, context, isMobile: isMobile),
        ],
      ),
    );
  }

  Widget _buildInfoColumn(String title, String value, BuildContext context, {required bool isMobile}) {
    return Column(
      children: [
        Text(title, style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: AppTheme.textSecondary,
          letterSpacing: 1.2,
        )),
        const SizedBox(height: 8),
        Text(
          value, 
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontSize: isMobile ? 16 : 20,
            fontWeight: FontWeight.bold,
          )
        ),
      ],
    );
  }
}
