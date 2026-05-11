class TourStop {
  final String id;
  final String name;
  final double latitude;
  final double longitude;
  final int order;

  TourStop({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.order,
  });

  factory TourStop.fromJson(Map<String, dynamic> json) {
    return TourStop(
      id: json['id'].toString(),
      name: (json['name'] ?? 'Parada').toString(),
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      order: (json['order'] as num).toInt(),
    );
  }
}

class TourRouteResponse {
  final String tourId;
  final List<TourStop> stops;
  final String encodedPolyline;

  TourRouteResponse({
    required this.tourId,
    required this.stops,
    required this.encodedPolyline,
  });

  factory TourRouteResponse.fromJson(Map<String, dynamic> json) {
    final stopsJson = (json['stops'] as List<dynamic>? ?? []);
    final stops =
        stopsJson
            .map((e) => TourStop.fromJson(e as Map<String, dynamic>))
            .toList()
          ..sort((a, b) => a.order.compareTo(b.order));

    return TourRouteResponse(
      tourId: json['tourId'].toString(),
      stops: stops,
      encodedPolyline: (json['encodedPolyline'] ?? '').toString(),
    );
  }
}
