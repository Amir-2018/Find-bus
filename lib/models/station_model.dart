import 'package:latlong2/latlong.dart';

class BusStation {
  final String id;
  final String name;
  final LatLng position;
  final List<String> routes;
  final String? description;

  BusStation({
    required this.id,
    required this.name,
    required this.position,
    required this.routes,
    this.description,
  });

  factory BusStation.fromJson(Map<String, dynamic> json) {
    return BusStation(
      id: json['id'],
      name: json['name'],
      position: LatLng(json['latitude'], json['longitude']),
      routes: List<String>.from(json['routes']),
      description: json['description'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'latitude': position.latitude,
      'longitude': position.longitude,
      'routes': routes,
      'description': description,
    };
  }
}