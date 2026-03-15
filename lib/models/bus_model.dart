import 'package:latlong2/latlong.dart';

enum BusState { drive, idle, stop }

class Bus {
  final String id;
  final String routeNumber;
  LatLng position;
  final double heading;
  final bool isActive;
  final BusState state;
  final String? routeId;
  final DateTime? lastUpdate;

  Bus({
    required this.id,
    required this.routeNumber,
    required this.position,
    required this.heading,
    required this.isActive,
    this.state = BusState.drive,
    this.routeId,
    this.lastUpdate,
  });

  String get busImagePath {
    switch (state) {
      case BusState.drive:
        return 'lib/images/drive_3d.png';
      case BusState.idle:
        return 'lib/images/idle_3d.png';
      case BusState.stop:
        return 'lib/images/stop_3d.png';
    }
  }

  String get stateText {
    switch (state) {
      case BusState.drive:
        return 'En route';
      case BusState.idle:
        return 'En attente';
      case BusState.stop:
        return 'Arrêté';
    }
  }

  factory Bus.fromJson(Map<String, dynamic> json) {
    return Bus(
      id: json['id'],
      routeNumber: json['routeNumber'],
      position: LatLng(json['latitude'], json['longitude']),
      heading: json['heading'].toDouble(),
      isActive: json['isActive'],
      state: BusState.values.firstWhere(
        (e) => e.toString() == 'BusState.${json['state']}',
        orElse: () => BusState.drive,
      ),
      routeId: json['routeId'],
      lastUpdate: json['lastUpdate'] != null 
          ? DateTime.parse(json['lastUpdate'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'routeNumber': routeNumber,
      'latitude': position.latitude,
      'longitude': position.longitude,
      'heading': heading,
      'isActive': isActive,
      'state': state.toString().split('.').last,
      'routeId': routeId,
      'lastUpdate': lastUpdate?.toIso8601String(),
    };
  }
}