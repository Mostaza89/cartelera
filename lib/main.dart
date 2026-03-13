import 'package:flutter/material.dart';
import 'package:cartelera_cine/theme/app_theme.dart';
import 'package:cartelera_cine/screens/home_screen.dart';
import 'package:cartelera_cine/repositories/movie_repository.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Instanciamos el repositorio (singleton simple para esta prueba)
  final repository = MovieRepository();
  await repository.loadData();

  runApp(CarteleraApp(repository: repository));
}

class CarteleraApp extends StatelessWidget {
  final MovieRepository repository;

  const CarteleraApp({super.key, required this.repository});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cartelera Modular',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: HomeScreen(repository: repository),
    );
  }
}
