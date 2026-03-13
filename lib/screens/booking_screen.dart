import 'package:flutter/material.dart';
import 'package:cartelera_cine/models/movie.dart';
import 'package:cartelera_cine/theme/app_theme.dart';

class BookingScreen extends StatefulWidget {
  final Movie movie;

  const BookingScreen({super.key, required this.movie});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final List<String> _selectedSeats = [];
  String _selectedTime = '';
  
  // Matriz de asientos (0 = Ocupado, 1 = Libre) simulada
  final List<List<int>> seatLayout = [
    [1, 1, 0, 1, 1, 1, 0, 1],
    [1, 1, 1, 1, 1, 1, 1, 1],
    [0, 1, 1, 0, 0, 1, 1, 1],
    [1, 1, 1, 1, 1, 1, 1, 1],
    [1, 1, 0, 1, 1, 0, 1, 1],
  ];

  @override
  void initState() {
    super.initState();
    if (widget.movie.showtimes.isNotEmpty) {
      _selectedTime = widget.movie.showtimes.first;
    }
  }

  void _toggleSeat(int row, int col) {
    if (seatLayout[row][col] == 0) return; // Asiento ocupado
    
    final seatId = '${String.fromCharCode(65 + row)}${col + 1}';
    setState(() {
      if (_selectedSeats.contains(seatId)) {
        _selectedSeats.remove(seatId);
      } else {
        _selectedSeats.add(seatId);
      }
    });
  }

  void _showTicketDialog() {
    if (_selectedSeats.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Por favor, selecciona al menos un asiento.'),
          backgroundColor: AppTheme.surface,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        content: Container(
          width: 400, // Limitar ancho en Web
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.check_circle_outline_rounded, color: Colors.greenAccent, size: 80),
              const SizedBox(height: 16),
              Text('¡Reserva Confirmada!', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),
              Text(widget.movie.title, style: Theme.of(context).textTheme.titleMedium, textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.background,
                  borderRadius: BorderRadius.circular(16)
                ),
                child: Column(
                  children: [
                    Text('Horario de Función', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppTheme.textSecondary)),
                    Text(_selectedTime, style: Theme.of(context).textTheme.titleMedium),
                    const Divider(color: Colors.white24, height: 24),
                    Text('Tus Asientos', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppTheme.textSecondary)),
                    Text(_selectedSeats.join(', '), style: Theme.of(context).textTheme.titleMedium?.copyWith(color: AppTheme.accent)),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.accent,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: () {
                    Navigator.of(context).popUntil((route) => route.isFirst);
                  },
                  child: const Text('Volver al Inicio', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Selecciona Asientos', style: Theme.of(context).textTheme.titleMedium),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800), // En web lo centramos limitando su contención visual
            child: Column(
              children: [
                const SizedBox(height: 48),
                _buildCustomScreen(),
                const SizedBox(height: 48),
                _buildSeatLegend(),
                const SizedBox(height: 48),
                Expanded(child: _buildSeatGrid()),
                _buildTimeSelector(),
                _buildBottomBar(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCustomScreen() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 40),
      height: 40,
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: AppTheme.accent.withValues(alpha: 0.5), width: 6),
        ),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppTheme.accent.withValues(alpha: 0.2),
            Colors.transparent,
          ],
        ),
      ),
      alignment: Alignment.topCenter,
      child: const Padding(
        padding: EdgeInsets.only(top: 8.0),
        child: Text('PANTALLA', style: TextStyle(color: AppTheme.textSecondary, letterSpacing: 4, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildSeatLegend() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _legendItem(Colors.white, 'Libre'),
        const SizedBox(width: 24),
        _legendItem(AppTheme.accent, 'Seleccionado'),
        const SizedBox(width: 24),
        _legendItem(AppTheme.textSecondary.withValues(alpha: 0.3), 'Ocupado'),
      ],
    );
  }

  Widget _legendItem(Color color, String text) {
    return Row(
      children: [
        Container(width: 20, height: 20, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(6))),
        const SizedBox(width: 8),
        Text(text, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 14, fontWeight: FontWeight.w600)),
      ],
    );
  }

  Widget _buildSeatGrid() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: List.generate(seatLayout.length, (row) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(seatLayout[row].length, (col) {
                final isAvailable = seatLayout[row][col] == 1;
                final seatId = '${String.fromCharCode(65 + row)}${col + 1}';
                final isSelected = _selectedSeats.contains(seatId);

                if (col == 4) return const SizedBox(width: 48); // Pasillo central más ancho

                return MouseRegion(
                  cursor: isAvailable ? SystemMouseCursors.click : SystemMouseCursors.basic,
                  child: GestureDetector(
                    onTap: () => _toggleSeat(row, col),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 6),
                      width: 40, // Asientos un poco más grandes para facilitar click
                      height: 40,
                      decoration: BoxDecoration(
                        color: !isAvailable
                            ? AppTheme.textSecondary.withValues(alpha: 0.2)
                            : isSelected
                                ? AppTheme.accent
                                : Colors.white.withValues(alpha: 0.9),
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: isSelected ? [BoxShadow(color: AppTheme.accent.withValues(alpha: 0.5), blurRadius: 10)] : [],
                      ),
                      child: isSelected ? const Icon(Icons.check, color: Colors.white, size: 20) : null,
                    ),
                  ),
                );
              }),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildTimeSelector() {
    return Container(
      height: 64,
      margin: const EdgeInsets.symmetric(vertical: 24),
      child: Center(
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          shrinkWrap: true, // Esto ayuda a centrar en web
          padding: const EdgeInsets.symmetric(horizontal: 24),
          itemCount: widget.movie.showtimes.length,
          itemBuilder: (context, index) {
            final time = widget.movie.showtimes[index];
            final isSelected = time == _selectedTime;
            return MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                onTap: () => setState(() => _selectedTime = time),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.only(right: 16),
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  decoration: BoxDecoration(
                    color: isSelected ? AppTheme.accent.withValues(alpha: 0.15) : AppTheme.surface,
                    border: Border.all(color: isSelected ? AppTheme.accent : AppTheme.surface),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    time,
                    style: TextStyle(
                      color: isSelected ? AppTheme.accent : AppTheme.textSecondary,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildBottomBar() {
    final totalPrice = _selectedSeats.length * 8.5; // Simulación

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 32),
      decoration: const BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Precio Total', style: TextStyle(color: AppTheme.textSecondary, fontSize: 16)),
              const SizedBox(height: 4),
              Text('\$${totalPrice.toStringAsFixed(2)}', style: Theme.of(context).textTheme.displayMedium),
            ],
          ),
          SizedBox(
            height: 56,
            child: ElevatedButton(
              onPressed: _showTicketDialog,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.accent,
                padding: const EdgeInsets.symmetric(horizontal: 40),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: const Text('Confirmar Reserva', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
            ),
          ),
        ],
      ),
    );
  }
}
