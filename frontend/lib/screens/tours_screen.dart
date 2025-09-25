import 'package:flutter/material.dart';
import '../constants/app_theme.dart';
import '../models/tourModel.dart';
import '../widgets/tour_card.dart';

class ToursScreen extends StatefulWidget {
  const ToursScreen({super.key});

  @override
  State<ToursScreen> createState() => _ToursScreenState();
}

class _ToursScreenState extends State<ToursScreen> {
  List<TourModel> _tours = [];
  List<TourModel> _filteredTours = [];
  String _selectedCategory = 'Todos';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadTours();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _loadTours() {
    // TODO: Cargar tours desde el API
    // Por ahora usamos datos de ejemplo basados en el diseño
    _tours = [
      TourModel(
        id: '1',
        name: 'Guayaquil Histórico',
        description: 'Explora la historia y cultura de Guayaquil',
        imageUrl: 'https://via.placeholder.com/300x200',
        stops: [],
        rating: 4.8,
        reviews: 125,
        estimatedTime: const Duration(hours: 3),
        price: 25.0,
        highlights: ['Centro Histórico', 'Malecón 2000', 'Torre del Reloj'],
        category: TourCategory.historical,
      ),
      TourModel(
        id: '2',
        name: 'Guayaquil de Noche',
        description: 'Descubre la vida nocturna y gastronomía local',
        imageUrl: 'https://via.placeholder.com/300x200',
        stops: [],
        rating: 4.6,
        reviews: 89,
        estimatedTime: const Duration(hours: 4),
        price: 35.0,
        highlights: ['Bares locales', 'Restaurantes típicos', 'Vista nocturna'],
        category: TourCategory.nightlife,
      ),
      TourModel(
        id: '3',
        name: 'Guayaquil Verde',
        description: 'Visita los parques y espacios naturales de la ciudad',
        imageUrl: 'https://via.placeholder.com/300x200',
        stops: [],
        rating: 4.7,
        reviews: 156,
        estimatedTime: const Duration(hours: 2, minutes: 30),
        price: 20.0,
        highlights: [
          'Parque Seminario',
          'Malecón del Salado',
          'Cerro Santa Ana',
        ],
        category: TourCategory.natural,
      ),
      TourModel(
        id: '4',
        name: 'Guayaquil Costero',
        description: 'Disfruta de las playas y la costa de Guayaquil',
        imageUrl: 'https://via.placeholder.com/300x200',
        stops: [],
        rating: 4.5,
        reviews: 78,
        estimatedTime: const Duration(hours: 5),
        price: 40.0,
        highlights: [
          'Playas cercanas',
          'Mariscos frescos',
          'Atardecer costero',
        ],
        category: TourCategory.natural,
      ),
    ];
    _filteredTours = List.from(_tours);
  }

  void _filterTours() {
    setState(() {
      _filteredTours = _tours.where((tour) {
        final matchesSearch =
            tour.name.toLowerCase().contains(
              _searchController.text.toLowerCase(),
            ) ||
            tour.description.toLowerCase().contains(
              _searchController.text.toLowerCase(),
            );

        final matchesCategory =
            _selectedCategory == 'Todos' ||
            tour.category.displayName == _selectedCategory;

        return matchesSearch && matchesCategory;
      }).toList();
    });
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
          'Recorridos',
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
          // Header con título
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Recorridos disponibles',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Descubre los mejores lugares de Guayaquil',
                  style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                ),
              ],
            ),
          ),

          // Barra de búsqueda
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => _filterTours(),
              decoration: InputDecoration(
                hintText: 'Buscar recorridos...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _filterTours();
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                fillColor: Colors.grey[100],
                filled: true,
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Filtros de categoría
          SizedBox(
            height: 50,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 24),
              children:
                  [
                    'Todos',
                    ...TourCategory.values.map(
                      (category) => category.displayName,
                    ),
                  ].map((category) {
                    final isSelected = _selectedCategory == category;
                    return Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: FilterChip(
                        label: Text(category),
                        selected: isSelected,
                        onSelected: (selected) {
                          setState(() {
                            _selectedCategory = category;
                          });
                          _filterTours();
                        },
                        selectedColor: AppTheme.primaryColor,
                        backgroundColor: Colors.grey[100],
                        labelStyle: TextStyle(
                          color: isSelected
                              ? Colors.white
                              : AppTheme.textPrimary,
                          fontWeight: isSelected
                              ? FontWeight.w600
                              : FontWeight.normal,
                        ),
                      ),
                    );
                  }).toList(),
            ),
          ),

          const SizedBox(height: 24),

          // Lista de tours
          Expanded(
            child: _filteredTours.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_off, size: 64, color: Colors.grey),
                        SizedBox(height: 16),
                        Text(
                          'No se encontraron recorridos',
                          style: TextStyle(fontSize: 18, color: Colors.grey),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    itemCount: _filteredTours.length,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: TourCard(
                          tour: _filteredTours[index],
                          onTap: () {
                            // TODO: Navegar a los detalles del tour
                            Navigator.pushNamed(
                              context,
                              '/tour-details',
                              arguments: _filteredTours[index],
                            );
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
