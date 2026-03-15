import 'package:latlong2/latlong.dart';
import 'station_model.dart';

class BusRoute {
  final String id;
  final String number;
  final String name;
  final List<BusStation> stations;
  final String color;
  final bool isActive;

  BusRoute({
    required this.id,
    required this.number,
    required this.name,
    required this.stations,
    this.color = '#E91E63',
    this.isActive = true,
  });

  BusStation? get startStation => stations.isNotEmpty ? stations.first : null;
  BusStation? get endStation => stations.isNotEmpty ? stations.last : null;

  List<LatLng> get routePath {
    return stations.map((station) => station.position).toList();
  }

  factory BusRoute.fromJson(Map<String, dynamic> json) {
    return BusRoute(
      id: json['id'],
      number: json['number'],
      name: json['name'],
      stations: (json['stations'] as List)
          .map((station) => BusStation.fromJson(station))
          .toList(),
      color: json['color'] ?? '#E91E63',
      isActive: json['isActive'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'number': number,
      'name': name,
      'stations': stations.map((station) => station.toJson()).toList(),
      'color': color,
      'isActive': isActive,
    };
  }
}