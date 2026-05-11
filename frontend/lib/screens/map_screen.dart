import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;

import '../constants/app_theme.dart';
import '../services/config.dart';

// Pantalla principal del mapa: paradas + ruta por calles (Directions desde backend)
class MapScreen extends StatefulWidget {
  /// Si true: NO usa Scaffold/AppBar (ideal para DraggableScrollableSheet)
  final bool embedded;

  /// Si lo pasas, fuerza un tour específico.
  /// Si es null, intenta elegir automáticamente el primer tour activo.
  final String? tourId;

  const MapScreen({super.key, this.embedded = false, this.tourId});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  GoogleMapController? _mapController;

  final Set<Marker> _markers = {};
  final Set<Polyline> _polylines = {};

  static const LatLng _guayaquilCenter = LatLng(-2.1962, -79.8862);

  bool _loading = true;
  String? _error;

  // Stops cargadas desde backend
  List<Map<String, dynamic>> _stops = [];

  // Stop seleccionado para mostrar en la card superior
  int _selectedStopIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadTourData();
  }

  // ===== Utils URL =====
  String _baseUrlFromUpdateProfile() {
    // Config.updateProfile debe ser una URL completa tipo http://IP:3000/user/profile
    final uri = Uri.parse(Config.updateProfile);
    final portPart = (uri.hasPort) ? ':${uri.port}' : '';
    return '${uri.scheme}://${uri.host}$portPart';
  }

  Future<String?> _pickTourIdAutomatically(String baseUrl) async {
    final uri = Uri.parse('$baseUrl/tours'); // GET /tours (solo lectura)
    final res = await http.get(uri, headers: {'Accept': 'application/json'});

    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('Error ${res.statusCode} al listar tours: ${res.body}');
    }

    final List<dynamic> tours = jsonDecode(res.body);

    // Elegimos el primer tour que tenga 2+ stops si viene con stops incluidos.
    // Si tus tours no traen stops en /tours, igual elegimos el primero.
    for (final t in tours) {
      final stops = (t['stops'] as List<dynamic>? ?? []);
      if (stops.length >= 2) return t['id'].toString();
    }

    if (tours.isNotEmpty) return tours.first['id'].toString();
    return null;
  }

  Future<void> _loadTourData() async {
    try {
      setState(() {
        _loading = true;
        _error = null;
      });

      final baseUrl = _baseUrlFromUpdateProfile();

      final tourId = widget.tourId ?? await _pickTourIdAutomatically(baseUrl);
      if (tourId == null) {
        throw Exception('No hay tours disponibles para mostrar.');
      }

      // GET /tours/:id/route
      final routeUri = Uri.parse('$baseUrl/tours/$tourId/route');
      final routeRes = await http.get(
        routeUri,
        headers: {'Accept': 'application/json'},
      );

      if (routeRes.statusCode < 200 || routeRes.statusCode >= 300) {
        throw Exception(
          'Error ${routeRes.statusCode} al obtener ruta: ${routeRes.body}',
        );
      }

      final Map<String, dynamic> data = jsonDecode(routeRes.body);

      final List<dynamic> stopsJson = (data['stops'] as List<dynamic>? ?? []);
      if (stopsJson.length < 2) {
        throw Exception('El tour no tiene suficientes paradas (mínimo 2).');
      }

      // Normalizamos stops
      final stops = stopsJson.map((s) {
        return {
          'id': s['id'].toString(),
          'name': (s['name'] ?? 'Parada').toString(),
          'description': (s['description'] ?? '').toString(),
          'latitude': (s['latitude'] as num).toDouble(),
          'longitude': (s['longitude'] as num).toDouble(),
          'order': (s['order'] as num).toInt(),
          'type': (s['type'] ?? '').toString(),
          'imageUrl': (s['imageUrl'] ?? '').toString(),
        };
      }).toList();

      stops.sort((a, b) => (a['order'] as int).compareTo(b['order'] as int));

      final encodedPolyline = (data['encodedPolyline'] ?? '').toString();
      if (encodedPolyline.isEmpty) {
        throw Exception('La ruta no devolvió encodedPolyline.');
      }

      // Markers
      final markers = <Marker>{};
      for (final s in stops) {
        final order = s['order'] as int;
        markers.add(
          Marker(
            markerId: MarkerId('stop_${s['id']}'),
            position: LatLng(s['latitude'] as double, s['longitude'] as double),
            icon: BitmapDescriptor.defaultMarkerWithHue(
              BitmapDescriptor.hueRed,
            ),
            infoWindow: InfoWindow(
              title: '$order. ${s['name']}',
              snippet: (s['description'] as String).isNotEmpty
                  ? s['description'] as String
                  : null,
            ),
          ),
        );
      }

      // Polyline (ruta por calles)
      final points = _decodePolyline(encodedPolyline);
      final polyline = Polyline(
        polylineId: const PolylineId('tour_route'),
        points: points,
        width: 7,
        color: AppTheme.primaryColor, // estilo propio (base)
        startCap: Cap.roundCap,
        endCap: Cap.roundCap,
        jointType: JointType.round,
      );

      setState(() {
        _stops = stops;
        _selectedStopIndex = 0;
        _markers
          ..clear()
          ..addAll(markers);
        _polylines
          ..clear()
          ..add(polyline);
        _loading = false;
      });

      // Ajustar cámara a toda la ruta (cuando el mapa ya exista)
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _fitToPoints(
          points.isNotEmpty
              ? points
              : stops.map((s) {
                  return LatLng(
                    s['latitude'] as double,
                    s['longitude'] as double,
                  );
                }).toList(),
        );
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
  }

  void _selectStop(int index) {
    if (index < 0 || index >= _stops.length) return;
    setState(() => _selectedStopIndex = index);

    final s = _stops[index];
    _mapController?.animateCamera(
      CameraUpdate.newLatLngZoom(
        LatLng(s['latitude'] as double, s['longitude'] as double),
        16,
      ),
    );
  }

  Future<void> _fitToPoints(List<LatLng> pts) async {
    final controller = _mapController;
    if (controller == null || pts.isEmpty) return;

    double minLat = pts.first.latitude;
    double maxLat = pts.first.latitude;
    double minLng = pts.first.longitude;
    double maxLng = pts.first.longitude;

    for (final p in pts) {
      if (p.latitude < minLat) minLat = p.latitude;
      if (p.latitude > maxLat) maxLat = p.latitude;
      if (p.longitude < minLng) minLng = p.longitude;
      if (p.longitude > maxLng) maxLng = p.longitude;
    }

    final bounds = LatLngBounds(
      southwest: LatLng(minLat, minLng),
      northeast: LatLng(maxLat, maxLng),
    );

    await controller.animateCamera(CameraUpdate.newLatLngBounds(bounds, 60));
  }

  // Decoder polyline Google (sin paquetes extra)
  List<LatLng> _decodePolyline(String encoded) {
    final List<LatLng> points = [];
    int index = 0;
    int lat = 0;
    int lng = 0;

    while (index < encoded.length) {
      int b;
      int shift = 0;
      int result = 0;

      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);

      final int dlat = (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
      lat += dlat;

      shift = 0;
      result = 0;

      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);

      final int dlng = (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
      lng += dlng;

      points.add(LatLng(lat / 1e5, lng / 1e5));
    }

    return points;
  }

  Widget _buildContent() {
    final selectedStop = _stops.isNotEmpty ? _stops[_selectedStopIndex] : null;

    return Column(
      children: [
        // Barra de búsqueda y filtros (se mantiene)
        Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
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

              // Card superior (antes bus seleccionado, ahora parada seleccionada)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: AppTheme.primaryColor,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.place,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            selectedStop == null
                                ? 'Cargando paradas...'
                                : 'Parada ${selectedStop['order']}: ${selectedStop['name']}',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            selectedStop == null
                                ? ''
                                : ((selectedStop['type'] as String).isNotEmpty
                                      ? 'Tipo: ${selectedStop['type']}'
                                      : 'Parada del recorrido'),
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      _stops.isEmpty ? '' : 'Total: ${_stops.length}',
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

        // Mapa
        Expanded(
          child: GoogleMap(
            onMapCreated: _onMapCreated,
            initialCameraPosition: const CameraPosition(
              target: _guayaquilCenter,
              zoom: 14,
            ),
            markers: _markers,
            polylines: _polylines,
            mapType: MapType.normal,
            zoomControlsEnabled: true,
            myLocationEnabled: true,
            myLocationButtonEnabled: true,
          ),
        ),

        // Lista inferior (antes buses, ahora paradas)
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
                'Paradas del recorrido',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 16),

              if (_stops.isEmpty)
                Text(
                  _loading ? 'Cargando...' : 'No hay paradas para mostrar',
                  style: TextStyle(color: Colors.grey[600]),
                ),

              ..._stops.asMap().entries.map((entry) {
                final index = entry.key;
                final s = entry.value;
                final isSelected = index == _selectedStopIndex;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: InkWell(
                    onTap: () => _selectStop(index),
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
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppTheme.primaryColor
                                  : Colors.grey[400],
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.place,
                              color: Colors.white,
                              size: 16,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      'Parada ${s['order']}',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: isSelected
                                            ? AppTheme.primaryColor
                                            : AppTheme.textPrimary,
                                      ),
                                    ),
                                    const Spacer(),
                                    if ((s['type'] as String).isNotEmpty)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.blueGrey[50],
                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
                                        ),
                                        child: Text(
                                          (s['type'] as String),
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.blueGrey[700],
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  (s['name'] as String),
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[600],
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(Icons.chevron_right, color: Colors.grey),
                        ],
                      ),
                    ),
                  ),
                );
              }),

              const SizedBox(height: 8),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _loadTourData,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Recargar recorrido',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ),

              if (_error != null) ...[
                const SizedBox(height: 10),
                Text(
                  _error!,
                  style: const TextStyle(color: Colors.red, fontSize: 12),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final content = Stack(
      children: [
        _buildContent(),
        if (_loading)
          const Positioned.fill(
            child: ColoredBox(
              color: Color.fromARGB(60, 0, 0, 0),
              child: Center(child: CircularProgressIndicator()),
            ),
          ),
      ],
    );

    if (widget.embedded) {
      // Para bottom sheet: sin Scaffold/AppBar (evita doble barra)
      return content;
    }

    // Para pantalla normal (si algún día la navegas como screen)
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const Text(
          'Recorrido en tiempo real',
          style: TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: content,
    );
  }
}
