import 'package:flutter/material.dart';

import 'package:cartelera_cine/repositories/movie_repository.dart';
import 'package:cartelera_cine/models/movie.dart';
import 'package:cartelera_cine/theme/app_theme.dart';
import 'package:cartelera_cine/screens/movie_detail_screen.dart';
import 'package:cartelera_cine/utils/responsive_layout.dart';

class HomeScreen extends StatefulWidget {
  final MovieRepository repository;

  const HomeScreen({super.key, required this.repository});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _selectedCategory = 'Todos';
  late List<Movie> _filteredMovies;

  @override
  void initState() {
    super.initState();
    _filteredMovies = widget.repository.movies;
  }

  void _onCategorySelected(String category) {
    setState(() {
      _selectedCategory = category;
      _filteredMovies = widget.repository.getMoviesByCategory(category);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: isMobile(context) ? _buildMobileAppBar() : null,
      body: Row(
        children: [
          // Sidebar para Web / Desktop
          if (!isMobile(context)) _buildDesktopSidebar(),

          // Contenido principal
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!isMobile(context)) _buildDesktopHeader(),
                if (isMobile(context)) _buildCategories(),
                
                const SizedBox(height: 16),
                
                Expanded(
                  child: _buildMoviesGrid(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  AppBar _buildMobileAppBar() {
    return AppBar(
      title: const Text('En Cartelera'),
      actions: [
        IconButton(
          icon: const Icon(Icons.search, color: AppTheme.textPrimary),
          onPressed: () {},
        )
      ],
    );
  }

  Widget _buildDesktopHeader() {
    return Padding(
      padding: const EdgeInsets.only(left: 32.0, right: 32.0, top: 40.0, bottom: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Explorar', style: Theme.of(context).textTheme.displayLarge),
              const SizedBox(height: 8),
              Text('Descubre tu próxima película favorita', style: Theme.of(context).textTheme.bodyLarge),
            ],
          ),
          Container(
            width: 300,
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const TextField(
              decoration: InputDecoration(
                hintText: 'Buscar películas...',
                hintStyle: TextStyle(color: AppTheme.textSecondary),
                prefixIcon: Icon(Icons.search, color: AppTheme.textSecondary),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              ),
              style: TextStyle(color: Colors.white),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildDesktopSidebar() {
    return Container(
      width: 250,
      color: AppTheme.surface,
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 16.0, bottom: 40),
            child: Row(
              children: [
                const Icon(Icons.movie_creation_rounded, color: AppTheme.accent, size: 32),
                const SizedBox(width: 12),
                Text('CineBox', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900, letterSpacing: 1)),
              ],
            ),
          ),
          Text('CATEGORÍAS', style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppTheme.textSecondary, letterSpacing: 1.5)),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.builder(
              itemCount: widget.repository.categories.length,
              itemBuilder: (context, index) {
                final category = widget.repository.categories[index];
                final isSelected = category == _selectedCategory;
                
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: isSelected ? AppTheme.accent.withValues(alpha: 0.1) : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected ? AppTheme.accent : Colors.transparent,
                    )
                  ),
                  child: ListTile(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    title: Text(
                      category,
                      style: TextStyle(
                        color: isSelected ? AppTheme.accent : AppTheme.textSecondary,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                      ),
                    ),
                    onTap: () => _onCategorySelected(category),
                    hoverColor: AppTheme.accent.withValues(alpha: 0.05),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategories() {
    // Solo para Móviles. Para Web se usa el Sidebar.
    return SizedBox(
      height: 48,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: widget.repository.categories.length,
        itemBuilder: (context, index) {
          final category = widget.repository.categories[index];
          final isSelected = category == _selectedCategory;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(category),
              selected: isSelected,
              onSelected: (selected) {
                if (selected) _onCategorySelected(category);
              },
              backgroundColor: AppTheme.surface,
              selectedColor: AppTheme.accent,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : AppTheme.textSecondary,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              showCheckmark: false,
            ),
          );
        },
      ),
    );
  }

  Widget _buildMoviesGrid() {
    if (_filteredMovies.isEmpty) {
      return const Center(
        child: Text('No se encontraron películas.', style: TextStyle(color: AppTheme.textSecondary)),
      );
    }

    int crossAxisCount = 2; // Default para móviles
    if (isTablet(context)) crossAxisCount = 3;
    if (isDesktop(context)) crossAxisCount = 4; // Si la pantalla es ancha, mostramos más columnas

    // Padding más amplio en web
    final horizontalPadding = isMobile(context) ? 16.0 : 32.0;

    return GridView.builder(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 8),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        childAspectRatio: 0.65,
        crossAxisSpacing: 24,
        mainAxisSpacing: 32,
      ),
      itemCount: _filteredMovies.length,
      itemBuilder: (context, index) {
        return _MovieCard(movie: _filteredMovies[index]);
      },
    );
  }
}

class _MovieCard extends StatefulWidget {
  final Movie movie;

  const _MovieCard({required this.movie});

  @override
  State<_MovieCard> createState() => _MovieCardState();
}

class _MovieCardState extends State<_MovieCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => MovieDetailScreen(movie: widget.movie),
          ),
        );
      },
      child: MouseRegion(
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        cursor: SystemMouseCursors.click,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          transform: Matrix4.translationValues(0, _isHovered ? -8 : 0, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Hero(
                  tag: 'poster_${widget.movie.id}',
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: _isHovered ? [
                        BoxShadow(
                          color: AppTheme.accent.withValues(alpha: 0.3),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        )
                      ] : [],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.network(
                        widget.movie.posterUrl,
                        fit: BoxFit.cover,
                        width: double.infinity,
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Container(
                            color: AppTheme.surface,
                            child: const Center(
                              child: CircularProgressIndicator(color: AppTheme.accent),
                            ),
                          );
                        },
                        errorBuilder: (context, error, stackTrace) => Container(
                          color: AppTheme.surface,
                          child: const Icon(Icons.error, color: Colors.white54),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                widget.movie.title,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: _isHovered ? AppTheme.accent : Colors.white,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.star_rounded, color: Colors.amber, size: 18),
                  const SizedBox(width: 4),
                  Text(
                    '${widget.movie.audienceScore}%',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.amber,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: AppTheme.textSecondary.withValues(alpha: 0.2)),
                    ),
                    child: Text(
                      widget.movie.rating,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppTheme.textSecondary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  )
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}
