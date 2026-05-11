import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_theme.dart';
import '../screens/tours_screen.dart';
import '../screens/ticket_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/map_screen.dart'; // ✅ usa tu screen existente
import '../services/config.dart';

// Pantalla principal con navegación inferior
class MainScreen extends StatefulWidget {
  final Map user;

  const MainScreen({super.key, required this.user});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  late final List<Widget> _screens;

  // ===== Burbuja draggable =====
  // Posición actual (en px) relativa al Stack
  Offset _bubbleOffset = const Offset(0, 0);

  // Para inicializar una sola vez cuando ya conozcamos tamaños
  bool _bubbleInitialized = false;

  // Tamaño visual de la burbuja
  static const double _bubbleSize = 58;

  @override
  void initState() {
    super.initState();
    _screens = [
      HomeTabScreen(user: widget.user),
      const ToursScreen(),
      const TicketScreen(),
      const ProfileScreen(),
    ];
  }

  void _openMapSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor:
          Colors.transparent, // permite esquinas redondeadas lindas
      builder: (_) {
        return DraggableScrollableSheet(
          initialChildSize: 0.60,
          minChildSize: 0.25,
          maxChildSize: 0.95,
          builder: (context, scrollController) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Column(
                children: [
                  const SizedBox(height: 10),
                  Container(
                    width: 42,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.black12,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // ✅ Aquí usamos tu MapScreen existente
                  // Si tu MapScreen requiere parámetros, dímelo y lo ajusto a tu constructor real.
                  Expanded(
                    child: SingleChildScrollView(
                      controller:
                          scrollController, // ✅ clave para DraggableScrollableSheet
                      child: SizedBox(
                        height: MediaQuery.of(context).size.height * 0.92,
                        child: const MapScreen(embedded: true),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Offset _clampOffset({
    required Offset desired,
    required Size screenSize,
    required EdgeInsets padding,
  }) {
    // Reservamos espacio para el bottom bar para que la burbuja no quede “debajo”
    final bottomBarHeight = kBottomNavigationBarHeight;

    final minX = 8.0;
    final maxX = screenSize.width - _bubbleSize - 8.0;

    final minY = padding.top + 8.0;
    final maxY =
        screenSize.height -
        bottomBarHeight -
        padding.bottom -
        _bubbleSize -
        8.0;

    final dx = desired.dx.clamp(minX, maxX);
    final dy = desired.dy.clamp(minY, maxY);

    return Offset(dx.toDouble(), dy.toDouble());
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final padding = mq.padding;

    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final screenSize = Size(constraints.maxWidth, constraints.maxHeight);

          // Inicializa la burbuja una sola vez cuando ya tenemos medidas
          if (!_bubbleInitialized) {
            // Posición inicial: abajo a la derecha (sin tapar bottom bar)
            final initial = Offset(
              screenSize.width - _bubbleSize - 16,
              screenSize.height -
                  kBottomNavigationBarHeight -
                  padding.bottom -
                  _bubbleSize -
                  16,
            );

            _bubbleOffset = _clampOffset(
              desired: initial,
              screenSize: screenSize,
              padding: padding,
            );
            _bubbleInitialized = true;
          }

          return Stack(
            children: [
              // Contenido normal (tabs)
              Positioned.fill(child: _screens[_currentIndex]),

              // Burbuja flotante draggable
              Positioned(
                left: _bubbleOffset.dx,
                top: _bubbleOffset.dy,
                child: GestureDetector(
                  onTap: _openMapSheet,
                  onPanUpdate: (details) {
                    final next = _bubbleOffset + details.delta;
                    setState(() {
                      _bubbleOffset = _clampOffset(
                        desired: next,
                        screenSize: screenSize,
                        padding: padding,
                      );
                    });
                  },
                  child: Material(
                    elevation: 6,
                    shape: const CircleBorder(),
                    color: Colors.transparent,
                    child: Container(
                      width: _bubbleSize,
                      height: _bubbleSize,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppTheme.primaryColor,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.18),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.map,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        selectedItemColor: AppTheme.primaryColor,
        unselectedItemColor: Colors.grey,
        selectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
        unselectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.normal,
          fontSize: 12,
        ),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Inicio',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.map_outlined),
            activeIcon: Icon(Icons.map),
            label: 'Recorridos',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.location_on_outlined),
            activeIcon: Icon(Icons.location_on),
            label: 'Mi Boleto',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }
}

// Pantalla del tab de inicio
class HomeTabScreen extends StatefulWidget {
  final Map user;

  const HomeTabScreen({super.key, required this.user});

  @override
  State<HomeTabScreen> createState() => _HomeTabScreenState();
}

class _HomeTabScreenState extends State<HomeTabScreen> {
  // ✅ tours: por ahora vacío (placeholder visual se mantiene)
  final List<Map<String, String>> _tours = [];

  String _userName = '';
  bool _loadingName = true;

  @override
  void initState() {
    super.initState();
    _initUserName();
  }

  Future<void> _initUserName() async {
    // 1) primero intenta con lo que viene por argumento (lo ideal)
    final nameFromArgs = (widget.user['name'] ?? '').toString().trim();
    if (nameFromArgs.isNotEmpty) {
      setState(() {
        _userName = nameFromArgs;
        _loadingName = false;
      });
      return;
    }

    // 2) si no hay name, lo pedimos al backend usando token
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      if (token == null || token.isEmpty) {
        setState(() {
          _userName = '';
          _loadingName = false;
        });
        return;
      }

      final response = await http.get(
        Uri.parse(Config.updateProfile), // /user/profile
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final nameFromApi = (data['name'] ?? '').toString().trim();

        if (!mounted) return;
        setState(() {
          _userName = nameFromApi;
          _loadingName = false;
        });
      } else {
        if (!mounted) return;
        setState(() {
          _userName = '';
          _loadingName = false;
        });
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _userName = '';
        _loadingName = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final displayName = _userName.isNotEmpty ? _userName : 'Usuario';

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Guayaquil Tours',
          style: TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.notifications_outlined,
              color: AppTheme.textPrimary,
            ),
            onPressed: () {
              // TODO: Mostrar notificaciones
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ✅ Saludo real (si aún está cargando, igual mantiene el diseño)
            Text(
              _loadingName ? '¡Hola!' : '¡Hola, $displayName!',
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),

            const SizedBox(height: 8),
            Text(
              'Descubre los mejores lugares de Guayaquil',
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),

            const SizedBox(height: 32),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Tours Populares',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    // TODO: Ver todos los tours
                  },
                  child: const Text(
                    'Ver todos',
                    style: TextStyle(
                      color: AppTheme.primaryColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            if (_tours.isEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  'No hay tours disponibles',
                  style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                ),
              ),

            const SizedBox(height: 8),

            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 0.72,
              ),
              itemCount: _tours.isEmpty ? 4 : _tours.length,
              itemBuilder: (context, index) {
                final bool isPlaceholder = _tours.isEmpty;

                final tour = isPlaceholder
                    ? {
                        'name': 'Sin tours',
                        'subtitle': 'Pronto aparecerán recorridos disponibles',
                        'image': '',
                      }
                    : _tours[index];

                return Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: InkWell(
                    onTap: () {
                      // TODO: Navegar a detalles del tour
                    },
                    borderRadius: BorderRadius.circular(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 3,
                          child: ClipRRect(
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(16),
                            ),
                            child: Container(
                              width: double.infinity,
                              color: AppTheme.primaryColor.withOpacity(0.2),
                              child: const Icon(
                                Icons.image,
                                size: 48,
                                color: AppTheme.primaryColor,
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  tour['name'] ?? '',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.textPrimary,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  tour['subtitle'] ?? '',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[600],
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
