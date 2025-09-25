import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../constants/app_theme.dart';

// Pantalla principal del mapa con seguimiento en tiempo real de buses
class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  late GoogleMapController _mapController; // Controlador del mapa
  final Set<Marker> _markers = {}; // Conjunto de marcadores en el mapa

  // Coordenadas centrales de Guayaquil
  static const LatLng _guayaquilCenter = LatLng(-2.1962, -79.8862);

  // Identificador del bus seleccionado para seguimiento
  int _selectedBus = 1;

  // Lista de buses simulados con su información y posición
  final List<Map<String, dynamic>> _buses = [
    {
      'id': 1,
      'name': 'Bus 1',
      'status': 'En ruta',
      'currentStop': 'Parque Seminario',
      'nextStop': 'Malecón 2000',
      'eta': '5 min',
      'position': const LatLng(-2.1962, -79.8862),
    },
    {
      'id': 2,
      'name': 'Bus 2',
      'status': 'En parada',
      'currentStop': 'Cerro Santa Ana',
      'nextStop': 'Las Peñas',
      'eta': '3 min',
      'position': const LatLng(-2.1952, -79.8852),
    },
    {
      'id': 3,
      'name': 'Bus 3',
      'status': 'En ruta',
      'currentStop': 'Malecón del Salado',
      'nextStop': 'Centro Comercial',
      'eta': '8 min',
      'position': const LatLng(-2.1972, -79.8872),
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadMarkers(); // Cargar los marcadores al iniciar la pantalla
  }

  // Carga los marcadores de buses y puntos de interés en el mapa
  void _loadMarkers() {
    setState(() {
      _markers.clear();

      // Agregar marcadores de los buses
      for (var bus in _buses) {
        _markers.add(
          Marker(
            markerId: MarkerId('bus_${bus['id']}'),
            position: bus['position'] as LatLng,
            icon: BitmapDescriptor.defaultMarkerWithHue(
              bus['id'] == _selectedBus
                  ? BitmapDescriptor
                        .hueGreen // Bus seleccionado en verde
                  : BitmapDescriptor.hueBlue, // Otros buses en azul
            ),
            infoWindow: InfoWindow(
              title: bus['name'],
              snippet: '${bus['status']} - ${bus['currentStop']}',
            ),
          ),
        );
      }

      // Agregar marcadores de puntos de interés turísticos
      _markers.addAll([
        const Marker(
          markerId: MarkerId('parque_seminario'),
          position: LatLng(-2.1962, -79.8862),
          icon: BitmapDescriptor.defaultMarker,
          infoWindow: InfoWindow(
            title: 'Parque Seminario',
            snippet: 'Parque de las Iguanas',
          ),
        ),
        const Marker(
          markerId: MarkerId('malecon_2000'),
          position: LatLng(-2.1948, -79.8834),
          icon: BitmapDescriptor.defaultMarker,
          infoWindow: InfoWindow(
            title: 'Malecón 2000',
            snippet: 'Paseo costero',
          ),
        ),
        const Marker(
          markerId: MarkerId('cerro_santa_ana'),
          position: LatLng(-2.1952, -79.8852),
          icon: BitmapDescriptor.defaultMarker,
          infoWindow: InfoWindow(
            title: 'Cerro Santa Ana',
            snippet: 'Mirador de la ciudad',
          ),
        ),
      ]);
    });
  }

  // Se ejecuta cuando el mapa ha sido creado y obtiene el controlador
  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
  }

  // Selecciona un bus y centra el mapa en su posición
  void _selectBus(int busId) {
    setState(() {
      _selectedBus = busId;
    });
    _loadMarkers();

    // Centrar el mapa en el bus seleccionado
    final selectedBus = _buses.firstWhere((bus) => bus['id'] == busId);
    _mapController.animateCamera(
      CameraUpdate.newLatLngZoom(selectedBus['position'] as LatLng, 16),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const Text(
          'Seguimiento en tiempo real',
          style: TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Barra de búsqueda y filtros
          Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Campo de búsqueda (no implementado)
                TextField(
                  decoration: InputDecoration(
                    hintText: 'Buscar...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    fillColor: Colors.grey[100],
                    filled: true,
                  ),
                ),

                const SizedBox(height: 12),

                // Información del bus seleccionado
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      // Icono del bus
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(
                          color: AppTheme.primaryColor,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.directions_bus,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Información textual del bus
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Bus $_selectedBus',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                            Text(
                              _buses.firstWhere(
                                (bus) => bus['id'] == _selectedBus,
                              )['status'],
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Tiempo estimado de llegada (ETA)
                      Text(
                        'ETA: ${_buses.firstWhere((bus) => bus['id'] == _selectedBus)['eta']}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Mapa de Google con los marcadores
          Expanded(
            child: GoogleMap(
              onMapCreated: _onMapCreated,
              initialCameraPosition: const CameraPosition(
                target: _guayaquilCenter,
                zoom: 14,
              ),
              markers: _markers,
              mapType: MapType.normal,
              zoomControlsEnabled: true,
              myLocationEnabled: true,
              myLocationButtonEnabled: true,
            ),
          ),

          // Sección de buses en el circuito
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Buses en el circuito',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),

                const SizedBox(height: 16),

                // Lista de buses con opción de selección
                ..._buses.map((bus) {
                  final isSelected = bus['id'] == _selectedBus;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: InkWell(
                      onTap: () => _selectBus(bus['id']), // Selecciona el bus
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppTheme.primaryColor.withOpacity(0.1)
                              : Colors.grey[50],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? AppTheme.primaryColor
                                : Colors.grey[200]!,
                          ),
                        ),
                        child: Row(
                          children: [
                            // Icono del bus
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppTheme.primaryColor
                                    : Colors.grey[400],
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.directions_bus,
                                color: Colors.white,
                                size: 16,
                              ),
                            ),

                            const SizedBox(width: 12),

                            // Información textual del bus
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        'Circuito ${bus['id']}',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: isSelected
                                              ? AppTheme.primaryColor
                                              : AppTheme.textPrimary,
                                        ),
                                      ),
                                      const Spacer(),
                                      // Estado del bus (En ruta / En parada)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: bus['status'] == 'En ruta'
                                              ? Colors.green[100]
                                              : Colors.orange[100],
                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
                                        ),
                                        child: Text(
                                          bus['status'],
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w600,
                                            color: bus['status'] == 'En ruta'
                                                ? Colors.green[700]
                                                : Colors.orange[700],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 4),

                                  // Parada actual del bus
                                  Text(
                                    'Parada actual: ${bus['currentStop']}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(width: 8),

                            // Icono de flecha para indicar acción
                            const Icon(Icons.chevron_right, color: Colors.grey),
                          ],
                        ),
                      ),
                    ),
                  );
                }),

                const SizedBox(height: 16),

                // Botón para ver detalles del recorrido (no implementado)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      // TODO: Mostrar detalles del recorrido
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Ver detalles del recorrido',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
