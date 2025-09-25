class TourModel {
  final String id;
  final String name;
  final String description;
  final String imageUrl;
  final List<TourStop> stops;
  final double rating;
  final int reviews;
  final Duration estimatedTime;
  final double price;
  final List<String> highlights;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final TourCategory category;

  TourModel({
    required this.id,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.stops,
    required this.rating,
    required this.reviews,
    required this.estimatedTime,
    required this.price,
    required this.highlights,
    this.isActive = true,
    this.createdAt,
    this.updatedAt,
    required this.category,
  });

  /// Crea una instancia de [TourModel] a partir de un mapa JSON.
  ///
  /// Los campos esperados en el JSON son:
  /// - `id`: Identificador único del tour.
  /// - `name`: Nombre del tour.
  /// - `description`: Descripción del tour.
  /// - `imageUrl`: URL de la imagen representativa.
  /// - `stops`: Lista de paradas del tour, cada una como un objeto JSON.
  /// - `rating`: Calificación promedio del tour.
  /// - `reviews`: Número de reseñas recibidas.
  /// - `estimatedTimeMinutes`: Tiempo estimado en minutos.
  /// - `price`: Precio del tour.
  /// - `highlights`: Lista de puntos destacados.
  /// - `isActive`: Indica si el tour está activo (por defecto `true`).
  /// - `createdAt`: Fecha de creación en formato ISO8601.
  /// - `updatedAt`: Fecha de última actualización en formato ISO8601.
  /// - `category`: Categoría del tour, debe coincidir con un valor de [TourCategory].
  ///
  /// Si algún campo opcional no está presente, se asigna un valor por defecto.
  factory TourModel.fromJson(Map<String, dynamic> json) {
    return TourModel(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      imageUrl: json['imageUrl'] as String,
      stops: (json['stops'] as List<dynamic>)
          .map((stop) => TourStop.fromJson(stop as Map<String, dynamic>))
          .toList(),
      rating: (json['rating'] as num).toDouble(),
      reviews: json['reviews'] as int,
      estimatedTime: Duration(minutes: json['estimatedTimeMinutes'] as int),
      price: (json['price'] as num).toDouble(),
      highlights: List<String>.from(json['highlights'] ?? []),
      isActive: json['isActive'] ?? true,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : null,
      category: TourCategory.values.firstWhere(
        (e) => e.name == json['category'],
        orElse: () => TourCategory.cultural,
      ),
    );
  }

  /// Convierte la instancia de [TourModel] a un mapa JSON.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'imageUrl': imageUrl,
      'stops': stops.map((stop) => stop.toJson()).toList(),
      'rating': rating,
      'reviews': reviews,
      'estimatedTimeMinutes': estimatedTime.inMinutes,
      'price': price,
      'highlights': highlights,
      'isActive': isActive,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'category': category.name,
    };
  }

  TourModel copyWith({
    String? id,
    String? name,
    String? description,
    String? imageUrl,
    List<TourStop>? stops,
    double? rating,
    int? reviews,
    Duration? estimatedTime,
    double? price,
    List<String>? highlights,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
    TourCategory? category,
  }) {
    return TourModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      stops: stops ?? this.stops,
      rating: rating ?? this.rating,
      reviews: reviews ?? this.reviews,
      estimatedTime: estimatedTime ?? this.estimatedTime,
      price: price ?? this.price,
      highlights: highlights ?? this.highlights,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      category: category ?? this.category,
    );
  }

  /// Devuelve el precio formateado en dólares, con dos decimales.
  String get formattedPrice => '\$${price.toStringAsFixed(2)}';

  /// Devuelve el tiempo estimado formateado como "Xh Ymin".
  String get formattedDuration =>
      '${estimatedTime.inHours}h ${estimatedTime.inMinutes % 60}min';

  /// Devuelve el texto de la calificación y el número de reseñas.
  String get ratingText => '${rating.toStringAsFixed(1)} ($reviews reseñas)';

  /// Indica si el tour tiene una calificación alta (mayor o igual a 4.0).
  bool get hasHighRating => rating >= 4.0;

  /// Indica si el tour es popular (más de 50 reseñas).
  bool get isPopular => reviews >= 50;

  /// Devuelve el número total de paradas del tour.
  int get totalStops => stops.length;

  /// Representación en texto del objeto TourModel.
  @override
  String toString() {
    return 'TourModel{id: $id, name: $name, rating: $rating}';
  }

  /// Compara dos instancias de TourModel por su id.
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TourModel && runtimeType == other.runtimeType && id == other.id;

  /// Devuelve el hashCode basado en el id.
  @override
  int get hashCode => id.hashCode;
}

class TourStop {
  final String id;
  final String name;
  final String description;
  final double latitude;
  final double longitude;
  final Duration estimatedTime;
  final String? imageUrl;
  final List<String> attractions;
  final StopType type;
  final int order;

  TourStop({
    required this.id,
    required this.name,
    required this.description,
    required this.latitude,
    required this.longitude,
    required this.estimatedTime,
    this.imageUrl,
    required this.attractions,
    required this.type,
    required this.order,
  });

  /// Constructor factory que crea una instancia de [TourStop] a partir de un mapa JSON.
  ///
  /// Los campos esperados en el JSON son:
  /// - `id`: Identificador único de la parada.
  /// - `name`: Nombre de la parada.
  /// - `description`: Descripción de la parada.
  /// - `latitude`: Latitud geográfica.
  /// - `longitude`: Longitud geográfica.
  /// - `estimatedTimeMinutes`: Tiempo estimado en minutos para recorrer la parada.
  /// - `imageUrl`: URL de la imagen asociada (opcional).
  /// - `attractions`: Lista de atracciones relacionadas (opcional).
  /// - `type`: Tipo de parada, debe coincidir con un valor de [StopType].
  /// - `order`: Orden de la parada dentro del tour.
  ///
  /// Si el tipo no coincide con ningún valor de [StopType], se asigna por defecto [StopType.attraction].
  factory TourStop.fromJson(Map<String, dynamic> json) {
    return TourStop(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      estimatedTime: Duration(minutes: json['estimatedTimeMinutes'] as int),
      imageUrl: json['imageUrl'] as String?,
      attractions: List<String>.from(json['attractions'] ?? []),
      type: StopType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => StopType.attraction,
      ),
      order: json['order'] as int,
    );
  }

  /// Convierte la instancia de [TourStop] a un mapa JSON.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'latitude': latitude,
      'longitude': longitude,
      'estimatedTimeMinutes': estimatedTime.inMinutes,
      'imageUrl': imageUrl,
      'attractions': attractions,
      'type': type.name,
      'order': order,
    };
  }

  TourStop copyWith({
    String? id,
    String? name,
    String? description,
    double? latitude,
    double? longitude,
    Duration? estimatedTime,
    String? imageUrl,
    List<String>? attractions,
    StopType? type,
    int? order,
  }) {
    return TourStop(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      estimatedTime: estimatedTime ?? this.estimatedTime,
      imageUrl: imageUrl ?? this.imageUrl,
      attractions: attractions ?? this.attractions,
      type: type ?? this.type,
      order: order ?? this.order,
    );
  }

  String get formattedDuration => '${estimatedTime.inMinutes} min';
  bool get hasImage => imageUrl != null && imageUrl!.isNotEmpty;
  bool get hasAttractions => attractions.isNotEmpty;

  @override
  String toString() {
    return 'TourStop{id: $id, name: $name, type: $type}';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TourStop && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}

/// Categorías de tours disponibles.
enum TourCategory {
  cultural('Cultural'),
  historical('Histórico'),
  natural('Natural'),
  gastronomic('Gastronómico'),
  adventure('Aventura'),
  nightlife('Vida Nocturna'),
  shopping('Compras'),
  religious('Religioso');

  const TourCategory(this.displayName);
  final String displayName;
}

/// Tipos de paradas dentro de un tour.
enum StopType {
  attraction('Atracción'),
  restaurant('Restaurante'),
  viewpoint('Mirador'),
  museum('Museo'),
  park('Parque'),
  monument('Monumento'),
  market('Mercado'),
  church('Iglesia');

  const StopType(this.displayName);
  final String displayName;
}
