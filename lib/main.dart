import 'package:flutter/material.dart';
import 'package:cartelera_cine/tema/tema_app.dart';
import 'package:cartelera_cine/datos/repositorio_peliculas.dart';
import 'package:cartelera_cine/datos/repositorio_dulceria.dart';
import 'package:cartelera_cine/datos/repositorio_usuarios.dart';
import 'package:cartelera_cine/modelos/usuario.dart';
import 'package:cartelera_cine/modelos/reserva.dart';
import 'package:cartelera_cine/pantallas/pantalla_inicio.dart';
import 'package:cartelera_cine/pantallas/pantalla_dulceria.dart';
import 'package:cartelera_cine/pantallas/pantalla_perfil.dart';
import 'package:cartelera_cine/pantallas/pantalla_login.dart';
import 'package:cartelera_cine/pantallas/pantalla_admin.dart';
import 'package:cartelera_cine/widgets/barra_navegacion.dart';

/// ============================================================
/// Punto de entrada de la aplicación CineBox v3.
/// Hub central: sesión, navegación, estado global de reservas,
/// carrito y búsqueda.
/// ============================================================
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final repositorioPeliculas = RepositorioPeliculas();
  final repositorioDulceria = RepositorioDulceria();
  final repositorioUsuarios = RepositorioUsuarios();

  await repositorioPeliculas.cargarDatos();
  await repositorioDulceria.cargarDatos();

  runApp(CineBoxApp(
    repositorioPeliculas: repositorioPeliculas,
    repositorioDulceria: repositorioDulceria,
    repositorioUsuarios: repositorioUsuarios,
  ));
}

class CineBoxApp extends StatelessWidget {
  final RepositorioPeliculas repositorioPeliculas;
  final RepositorioDulceria repositorioDulceria;
  final RepositorioUsuarios repositorioUsuarios;

  const CineBoxApp({
    super.key,
    required this.repositorioPeliculas,
    required this.repositorioDulceria,
    required this.repositorioUsuarios,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CineBox v3 - Cartelera de Cine',
      debugShowCheckedModeBanner: false,
      theme: TemaApp.temaCineBox,
      home: PantallaRaiz(
        repositorioPeliculas: repositorioPeliculas,
        repositorioDulceria: repositorioDulceria,
        repositorioUsuarios: repositorioUsuarios,
      ),
    );
  }
}

/// Pantalla raíz: gestiona sesión, tabs, estado global de
/// reservas, carrito de dulcería e ingresos.
class PantallaRaiz extends StatefulWidget {
  final RepositorioPeliculas repositorioPeliculas;
  final RepositorioDulceria repositorioDulceria;
  final RepositorioUsuarios repositorioUsuarios;

  const PantallaRaiz({
    super.key,
    required this.repositorioPeliculas,
    required this.repositorioDulceria,
    required this.repositorioUsuarios,
  });

  @override
  State<PantallaRaiz> createState() => _PantallaRaizState();
}

class _PantallaRaizState extends State<PantallaRaiz> {
  int _tabActiva = 0;
  Usuario? _usuarioActual;
  bool _enPantallaAdmin = false;

  // ─── Estado global ────────────────────────────────────────
  final List<Reserva> _reservas = [];
  int _itemsCarrito = 0;
  double _ingresosDulceria = 0.0;

  // ─── Callbacks de sesión ──────────────────────────────────
  void _alIniciarSesion(Usuario usuario) {
    setState(() {
      _usuarioActual = usuario;
      _enPantallaAdmin = usuario.esAdmin;
      if (!usuario.esAdmin) _tabActiva = 0;
    });
  }

  void _alCerrarSesion() {
    widget.repositorioUsuarios.cerrarSesion();
    setState(() {
      _usuarioActual = null;
      _enPantallaAdmin = false;
      _tabActiva = 0;
    });
  }

  void _alPresionarUsuario() {
    if (_usuarioActual != null) {
      setState(() => _tabActiva = 2);
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => PantallaLogin(
            repositorioUsuarios: widget.repositorioUsuarios,
            alIniciarSesion: (usuario) {
              Navigator.pop(context);
              _alIniciarSesion(usuario);
            },
          ),
        ),
      );
    }
  }

  // ─── Callback para guardar reserva globalmente ────────────
  void _alConfirmarReserva(Reserva reserva) {
    setState(() {
      _reservas.add(reserva);
    });
  }

  // ─── Callbacks de dulcería ────────────────────────────────
  void _alCambiarCarrito(int cantidad) {
    setState(() {
      _itemsCarrito = cantidad;
    });
  }

  void _alConfirmarCompraDulceria(double total) {
    setState(() {
      _ingresosDulceria += total;
      _itemsCarrito = 0;
    });
  }


  @override
  Widget build(BuildContext context) {
    // Si es admin, mostrar panel de administración
    if (_enPantallaAdmin) {
      return PantallaAdmin(
        reservas: _reservas,
        ingresosDulceria: _ingresosDulceria,
        repositorioPeliculas: widget.repositorioPeliculas,
        alCerrarSesion: _alCerrarSesion,
      );
    }

    // Contenido según la tab activa
    Widget contenido;
    switch (_tabActiva) {
      case 1:
        contenido = PantallaDulceria(
          repositorio: widget.repositorioDulceria,
          alCambiarCarrito: _alCambiarCarrito,
          alConfirmarCompra: _alConfirmarCompraDulceria,
        );
        break;
      case 2:
        if (_usuarioActual != null) {
          contenido = PantallaPerfil(
            usuario: _usuarioActual!,
            reservas: _reservas,
            repositorioPeliculas: widget.repositorioPeliculas,
            alCerrarSesion: _alCerrarSesion,
          );
        } else {
          contenido = PantallaLogin(
            repositorioUsuarios: widget.repositorioUsuarios,
            alIniciarSesion: _alIniciarSesion,
          );
        }
        break;
      default:
        contenido = PantallaInicio(
          repositorio: widget.repositorioPeliculas,
          alConfirmarReserva: _alConfirmarReserva,
          usuarioActual: _usuarioActual,
          alPresionarUsuario: _alPresionarUsuario,
        );
    }

    final esMovil = MediaQuery.of(context).size.width < 600;

    return Scaffold(
      backgroundColor: TemaApp.fondoPrincipal,
      appBar: esMovil
          ? null
          : BarraNavegacion(
              tabActiva: _tabActiva,
              alCambiarTab: (tab) => setState(() => _tabActiva = tab),
              itemsCarrito: _itemsCarrito,
            ),
      bottomNavigationBar: esMovil
          ? BottomNavigationBar(
              currentIndex: _tabActiva,
              onTap: (index) {
                if (index == 2 && _usuarioActual == null) {
                  _alPresionarUsuario();
                } else {
                  setState(() => _tabActiva = index);
                }
              },
              backgroundColor: TemaApp.superficie,
              selectedItemColor: TemaApp.acento,
              unselectedItemColor: TemaApp.textoSecundario,
              items: [
                const BottomNavigationBarItem(
                  icon: Icon(Icons.movie_rounded),
                  label: 'Movies',
                ),
                const BottomNavigationBarItem(
                  icon: Icon(Icons.fastfood_rounded),
                  label: 'Snacks',
                ),
                BottomNavigationBarItem(
                  icon: Icon(_usuarioActual != null
                      ? Icons.person_rounded
                      : Icons.person_outline_rounded),
                  label: 'My Bookings',
                ),
              ],
            )
          : null,
      body: contenido,
    );
  }
}
