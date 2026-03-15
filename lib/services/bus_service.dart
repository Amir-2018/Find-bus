import 'dart:async';
import 'dart:math';
import 'package:latlong2/latlong.dart';
import '../models/bus_model.dart';
import '../models/station_model.dart';

class BusService {
  static final BusService _instance = BusService._internal();
  factory BusService() => _instance;
  BusService._internal();

  // Simulate real-time data updates
  Timer? _updateTimer;
  final StreamController<List<Bus>> _busStreamController = StreamController<List<Bus>>.broadcast();
  final StreamController<List<BusStation>> _stationStreamController = StreamController<List<BusStation>>.broadcast();

  Stream<List<Bus>> get busStream => _busStreamController.stream;
  Stream<List<BusStation>> get stationStream => _stationStreamController.stream;

  List<Bus> _buses = [];
  List<BusStation> _stations = [];

  void startTracking() {
    _initializeData();
    _updateTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      _updateBusPositions();
    });
  }

  void stopTracking() {
    _updateTimer?.cancel();
  }

  void _initializeData() {
    // Initialize with sample data for Tunis
    _buses = [
      Bus(
        id: '001',
        routeNumber: '15',
        position: const LatLng(36.8065, 10.1815), // Tunis coordinates
        heading: 45.0,
        isActive: true,
        lastUpdate: DateTime.now(),
      ),
      Bus(
        id: '002',
        routeNumber: '23',
        position: const LatLng(36.8085, 10.1835),
        heading: 180.0,
        isActive: true,
        lastUpdate: DateTime.now(),
      ),
      Bus(
        id: '003',
        routeNumber: '7',
        position: const LatLng(36.8045, 10.1795),
        heading: 270.0,
        isActive: false,
        lastUpdate: DateTime.now(),
      ),
    ];

    _stations = [
      BusStation(
        id: '1',
        name: 'محطة الجمهورية', // Republic Station in Arabic
        position: const LatLng(36.8065, 10.1815),
        routes: ['15', '23', '7'],
        description: 'محطة الحافلات المركزية الرئيسية',
      ),
      BusStation(
        id: '2',
        name: 'محطة الجامعة', // University Station in Arabic
        position: const LatLng(36.8105, 10.1855),
        routes: ['15', '23'],
        description: 'بالقرب من الحرم الجامعي',
      ),
      BusStation(
        id: '3',
        name: 'محطة المركز التجاري', // Mall Station in Arabic
        position: const LatLng(36.8025, 10.1775),
        routes: ['7', '15'],
        description: 'منطقة المركز التجاري',
      ),
    ];

    _busStreamController.add(_buses);
    _stationStreamController.add(_stations);
  }

  void _updateBusPositions() {
    final random = Random();
    
    for (var bus in _buses) {
      if (bus.isActive) {
        // Simulate movement
        final latOffset = (random.nextDouble() - 0.5) * 0.001;
        final lngOffset = (random.nextDouble() - 0.5) * 0.001;
        
        bus.position = LatLng(
          bus.position.latitude + latOffset,
          bus.position.longitude + lngOffset,
        );
      }
    }

    _busStreamController.add(_buses);
  }

  List<Bus> getBuses() => _buses;
  List<BusStation> getStations() => _stations;

  void dispose() {
    _updateTimer?.cancel();
    _busStreamController.close();
    _stationStreamController.close();
  }
}