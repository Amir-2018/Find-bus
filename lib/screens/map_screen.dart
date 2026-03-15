import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import '../models/bus_model.dart';
import '../models/station_model.dart';
import '../models/route_model.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _mapController = MapController();
  String? _selectedBusId;
  int _currentIndex = 0;
  LatLng? _userPosition;
  bool _isSatelliteView = false;
  
  // Données d'exemple - à remplacer par de vraies données d'API
  List<BusStation> stations = [
    BusStation(
      id: '1',
      name: 'Station République',
      position: const LatLng(36.8065, 10.1815),
      routes: ['15', '23', '7'],
    ),
    BusStation(
      id: '2',
      name: 'Station Université',
      position: const LatLng(36.8105, 10.1855),
      routes: ['15', '23'],
    ),
    BusStation(
      id: '3',
      name: 'Station Centre Commercial',
      position: const LatLng(36.8025, 10.1775),
      routes: ['7', '15'],
    ),
    BusStation(
      id: '4',
      name: 'Station Gare Centrale',
      position: const LatLng(36.8085, 10.1795),
      routes: ['15'],
    ),
    BusStation(
      id: '5',
      name: 'Station Hôpital',
      position: const LatLng(36.8045, 10.1835),
      routes: ['23'],
    ),
  ];

  List<BusRoute> routes = [];
  List<Bus> buses = [];

  @override
  void initState() {
    super.initState();
    _initializeData();
    _getUserLocation();
  }

  void _initializeData() {
    // Créer les trajets
    routes = [
      BusRoute(
        id: 'route_15',
        number: '15',
        name: 'République - Gare Centrale',
        stations: [
          stations[0], // République
          stations[1], // Université
          stations[2], // Centre Commercial
          stations[3], // Gare Centrale
        ],
        color: '#E91E63',
      ),
      BusRoute(
        id: 'route_23',
        number: '23',
        name: 'Université - Hôpital',
        stations: [
          stations[1], // Université
          stations[0], // République
          stations[4], // Hôpital
        ],
        color: '#2196F3',
      ),
      BusRoute(
        id: 'route_7',
        number: '7',
        name: 'République - Centre Commercial',
        stations: [
          stations[0], // République
          stations[2], // Centre Commercial
        ],
        color: '#4CAF50',
      ),
    ];

    // Créer les bus
    buses = [
      Bus(
        id: '001',
        routeNumber: '15',
        position: const LatLng(36.8065, 10.1815),
        heading: 45.0,
        isActive: true,
        state: BusState.drive,
        routeId: 'route_15',
      ),
      Bus(
        id: '002',
        routeNumber: '23',
        position: const LatLng(36.8085, 10.1835),
        heading: 180.0,
        isActive: true,
        state: BusState.idle,
        routeId: 'route_23',
      ),
      Bus(
        id: '003',
        routeNumber: '7',
        position: const LatLng(36.8045, 10.1795),
        heading: 270.0,
        isActive: false,
        state: BusState.stop,
        routeId: 'route_7',
      ),
    ];
  }

  Future<void> _getUserLocation() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return;
      }

      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      setState(() {
        _userPosition = LatLng(position.latitude, position.longitude);
      });
    } catch (e) {
      // Handle error
    }
  }

  BusRoute? _getBusRoute(String? routeId) {
    if (routeId == null) return null;
    return routes.firstWhere(
      (route) => route.id == routeId,
      orElse: () => routes.first,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.directions_bus,
              color: const Color(0xFFC0B87A), // Beige doré
              size: 28,
            ),
            const SizedBox(width: 8),
            const Text(
              'Suivi des Bus',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
          ],
        ),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        elevation: 4,
        actions: [
          IconButton(
            icon: const Icon(Icons.my_location),
            onPressed: () {
              if (_userPosition != null) {
                _mapController.move(_userPosition!, 15.0);
              } else {
                _getUserLocation().then((_) {
                  if (_userPosition != null) {
                    _mapController.move(_userPosition!, 15.0);
                  }
                });
              }
            },
          ),
        ],
      ),
      body: _buildCurrentScreen(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        backgroundColor: const Color(0xFF427A43), // Vert moyen
        selectedItemColor: const Color(0xFFF2E3BB), // Beige clair
        unselectedItemColor: const Color(0xFFC0B87A), // Beige doré
        elevation: 8,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.map),
            label: 'Carte',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.directions_bus),
            label: 'Bus',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.location_on),
            label: 'Stations',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Paramètres',
          ),
        ],
      ),
      floatingActionButton: _currentIndex == 0 ? _buildFloatingButtons() : null,
    );
  }

  Widget _buildCurrentScreen() {
    switch (_currentIndex) {
      case 0:
        return _buildMapView();
      case 1:
        return _buildBusListView();
      case 2:
        return _buildStationListView();
      case 3:
        return _buildSettingsView();
      default:
        return _buildMapView();
    }
  }

  Widget _buildMapView() {
    return FlutterMap(
      mapController: _mapController,
      options: const MapOptions(
        initialCenter: LatLng(36.8065, 10.1815),
        initialZoom: 13.0,
        minZoom: 10.0,
        maxZoom: 18.0,
      ),
      children: [
        // Couche de tuiles
        TileLayer(
          urlTemplate: _isSatelliteView
              ? 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}'
              : 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.example.find_bus',
        ),
        
        // Affichage du trajet du bus sélectionné
        if (_selectedBusId != null) _buildRoutePolyline(),
        
        // Marqueurs des stations de bus
        MarkerLayer(
          markers: stations.map((station) => Marker(
            point: station.position,
            width: 50,
            height: 50,
            child: GestureDetector(
              onTap: () => _showStationInfo(station),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.3),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.asset(
                    'lib/images/station.png',
                    width: 50,
                    height: 50,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFF427A43), // Vert moyen
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3),
                        ),
                        child: const Icon(
                          Icons.location_on,
                          color: Colors.white,
                          size: 28,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          )).toList(),
        ),
        
        // Marqueurs des bus avec images 3D personnalisées
        MarkerLayer(
          markers: buses.map((bus) => Marker(
            point: bus.position,
            width: 60,
            height: 60,
            child: GestureDetector(
              onTap: () => _showBusInfo(bus),
              child: Transform.rotate(
                angle: bus.heading * (3.14159 / 180),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Image 3D du bus
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.3),
                            blurRadius: 6,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.asset(
                          bus.busImagePath,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              decoration: BoxDecoration(
                                color: bus.isActive 
                                    ? const Color(0xFFC0B87A) // Beige doré
                                    : Colors.grey.shade400,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: bus.isActive 
                                      ? const Color(0xFF005F02) // Vert foncé
                                      : Colors.grey.shade600, 
                                  width: 2
                                ),
                              ),
                              child: Icon(
                                Icons.directions_bus,
                                color: bus.isActive ? const Color(0xFF005F02) : Colors.white,
                                size: 24,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    // Numéro de ligne en superposition
                    Positioned(
                      bottom: 0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: bus.isActive 
                              ? const Color(0xFF005F02) // Vert foncé
                              : Colors.grey.shade600,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.white, width: 1),
                        ),
                        child: Text(
                          bus.routeNumber,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    // Indicateur de sélection
                    if (_selectedBusId == bus.id)
                      Positioned(
                        top: -5,
                        right: -5,
                        child: Container(
                          width: 20,
                          height: 20,
                          decoration: const BoxDecoration(
                            color: Color(0xFFC0B87A), // Beige doré
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.track_changes,
                            color: Color(0xFF005F02), // Vert foncé
                            size: 12,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          )).toList(),
        ),

        // Marqueur de la position utilisateur
        if (_userPosition != null)
          MarkerLayer(
            markers: [
              Marker(
                point: _userPosition!,
                width: 40,
                height: 40,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.blue.withValues(alpha: 0.8),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: const Icon(
                    Icons.my_location,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildBusListView() {
    return Container(
      color: const Color(0xFFF2E3BB), // Beige clair
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: buses.length,
        itemBuilder: (context, index) {
          final bus = buses[index];
          final route = _getBusRoute(bus.routeId);
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFF005F02), width: 2),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: Image.asset(
                    bus.busImagePath,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return Icon(
                        Icons.directions_bus,
                        color: const Color(0xFF005F02),
                        size: 30,
                      );
                    },
                  ),
                ),
              ),
              title: Text(
                'Ligne ${bus.routeNumber}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF005F02),
                ),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (route != null) Text(route.name),
                  Text(
                    bus.stateText,
                    style: TextStyle(
                      color: bus.isActive ? const Color(0xFF427A43) : Colors.grey,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              trailing: IconButton(
                icon: Icon(
                  _selectedBusId == bus.id ? Icons.stop : Icons.track_changes,
                  color: const Color(0xFF005F02),
                ),
                onPressed: () {
                  if (_selectedBusId == bus.id) {
                    _stopTracking();
                  } else {
                    _trackBus(bus.id);
                  }
                  setState(() {
                    _currentIndex = 0; // Retourner à la carte
                  });
                },
              ),
              onTap: () => _showBusInfo(bus),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStationListView() {
    return Container(
      color: const Color(0xFFF2E3BB), // Beige clair
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: stations.length,
        itemBuilder: (context, index) {
          final station = stations[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFF005F02), width: 2),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: Image.asset(
                    'lib/images/station.png',
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(
                        Icons.location_on,
                        color: Color(0xFF427A43),
                        size: 30,
                      );
                    },
                  ),
                ),
              ),
              title: Text(
                station.name,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF005F02),
                ),
              ),
              subtitle: Wrap(
                spacing: 4,
                children: station.routes.map((route) => Chip(
                  label: Text(
                    'L$route',
                    style: const TextStyle(fontSize: 12),
                  ),
                  backgroundColor: const Color(0xFFC0B87A).withValues(alpha: 0.3),
                )).toList(),
              ),
              trailing: IconButton(
                icon: const Icon(
                  Icons.center_focus_strong,
                  color: Color(0xFF005F02),
                ),
                onPressed: () {
                  _mapController.move(station.position, 16.0);
                  setState(() {
                    _currentIndex = 0; // Retourner à la carte
                  });
                },
              ),
              onTap: () => _showStationInfo(station),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSettingsView() {
    return Container(
      color: const Color(0xFFF2E3BB), // Beige clair
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.palette, color: Color(0xFF005F02)),
                  title: const Text('Thème de l\'application'),
                  subtitle: const Text('Vert naturel'),
                  trailing: Container(
                    width: 24,
                    height: 24,
                    decoration: const BoxDecoration(
                      color: Color(0xFF005F02),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.notifications, color: Color(0xFF005F02)),
                  title: const Text('Notifications'),
                  subtitle: const Text('Alertes de bus en temps réel'),
                  trailing: Switch(
                    value: true,
                    onChanged: (value) {},
                    activeColor: const Color(0xFF427A43),
                  ),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.location_on, color: Color(0xFF005F02)),
                  title: const Text('Localisation'),
                  subtitle: const Text('Autoriser l\'accès à la position'),
                  trailing: Switch(
                    value: true,
                    onChanged: (value) {},
                    activeColor: const Color(0xFF427A43),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.info, color: Color(0xFF005F02)),
                  title: const Text('À propos'),
                  subtitle: const Text('Version 1.0.0'),
                  onTap: () {},
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.help, color: Color(0xFF005F02)),
                  title: const Text('Aide'),
                  subtitle: const Text('Guide d\'utilisation'),
                  onTap: () {},
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.feedback, color: Color(0xFF005F02)),
                  title: const Text('Commentaires'),
                  subtitle: const Text('Envoyer vos suggestions'),
                  onTap: () {},
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFloatingButtons() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        FloatingActionButton(
          heroTag: "satellite",
          onPressed: () {
            setState(() {
              _isSatelliteView = !_isSatelliteView;
            });
          },
          backgroundColor: _isSatelliteView ? const Color(0xFF005F02) : const Color(0xFFC0B87A),
          foregroundColor: _isSatelliteView ? Colors.white : const Color(0xFF005F02),
          elevation: 6,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          tooltip: 'Vue satellite',
          child: const Icon(Icons.satellite),
        ),
        const SizedBox(height: 12),
        FloatingActionButton(
          heroTag: "distance",
          onPressed: _calculateDistance,
          backgroundColor: const Color(0xFF427A43),
          foregroundColor: Colors.white,
          elevation: 6,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          tooltip: 'Calculer distance',
          child: const Icon(Icons.straighten),
        ),
        const SizedBox(height: 12),
        FloatingActionButton(
          heroTag: "refresh",
          onPressed: _refreshData,
          backgroundColor: const Color(0xFFC0B87A), // Beige doré
          foregroundColor: const Color(0xFF005F02), // Vert foncé
          elevation: 6,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          tooltip: 'Actualiser',
          child: const Icon(Icons.refresh),
        ),
        const SizedBox(height: 12),
        FloatingActionButton(
          heroTag: "filter",
          onPressed: _showFilterDialog,
          backgroundColor: const Color(0xFF427A43), // Vert moyen
          foregroundColor: Colors.white,
          elevation: 6,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          tooltip: 'Filtrer',
          child: const Icon(Icons.filter_list),
        ),
        if (_selectedBusId != null) ...[
          const SizedBox(height: 12),
          FloatingActionButton(
            heroTag: "stop_tracking",
            onPressed: _stopTracking,
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
            elevation: 6,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            tooltip: 'Arrêter suivi',
            child: const Icon(Icons.stop),
          ),
        ],
      ],
    );
  }

  void _calculateDistance() {
    if (_userPosition == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Position utilisateur non disponible')),
      );
      return;
    }

    LatLng targetPosition;
    String message;

    if (_selectedBusId != null) {
      final bus = buses.firstWhere((b) => b.id == _selectedBusId);
      targetPosition = bus.position;
      message = 'Distance au bus ${bus.routeNumber}: ';
    } else {
      // Trouver le bus le plus proche
      Bus closestBus = buses.first;
      double minDistance = double.infinity;

      for (final bus in buses) {
        final distance = const Distance().as(
          LengthUnit.Meter,
          _userPosition!,
          bus.position,
        );
        if (distance < minDistance) {
          minDistance = distance;
          closestBus = bus;
        }
      }

      targetPosition = closestBus.position;
      message = 'Distance au bus le plus proche (ligne ${closestBus.routeNumber}): ';
    }

    final distance = const Distance().as(
      LengthUnit.Meter,
      _userPosition!,
      targetPosition,
    );

    String distanceText;
    if (distance < 1000) {
      distanceText = '${distance.toStringAsFixed(0)} m';
    } else {
      distanceText = '${(distance / 1000).toStringAsFixed(1)} km';
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message + distanceText)),
    );
  }

  Widget _buildRoutePolyline() {
    final bus = buses.firstWhere((b) => b.id == _selectedBusId);
    final route = _getBusRoute(bus.routeId);
    
    if (route == null) return const SizedBox.shrink();

    return PolylineLayer(
      polylines: [
        Polyline(
          points: route.routePath,
          strokeWidth: 4.0,
          color: Colors.blue.withValues(alpha: 0.8),
        ),
      ],
    );
  }

  void _showBusInfo(Bus bus) {
    final route = _getBusRoute(bus.routeId);
    
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.3,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) => Container(
          padding: const EdgeInsets.all(24),
          child: SingleChildScrollView(
            controller: scrollController,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFFE91E63),
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Image.asset(
                        bus.busImagePath,
                        width: 40,
                        height: 40,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) {
                          return Icon(
                            Icons.directions_bus,
                            color: bus.isActive ? const Color(0xFF005F02) : Colors.grey, // Vert foncé
                            size: 30,
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Ligne ${bus.routeNumber}',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFE91E63),
                            ),
                          ),
                          if (route != null)
                            Text(
                              route.name,
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey.shade600,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                _buildInfoRow('ID du Bus:', bus.id),
                _buildInfoRow('Statut:', bus.isActive ? 'Actif' : 'Inactif'),
                _buildInfoRow('État du Bus:', bus.stateText),
                _buildInfoRow('Direction:', '${bus.heading.toStringAsFixed(0)}°'),
                if (route != null) ...[
                  const SizedBox(height: 16),
                  const Text(
                    'Trajet:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _buildRouteInfo(route),
                ],
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pop(context);
                          _mapController.move(bus.position, 16.0);
                        },
                        icon: const Icon(Icons.center_focus_strong),
                        label: const Text('Centrer'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2E7D32),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pop(context);
                          _trackBus(bus.id);
                        },
                        icon: const Icon(Icons.track_changes),
                        label: const Text('Suivre Bus'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFE91E63),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20), // Espace supplémentaire en bas
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRouteInfo(BusRoute route) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.location_on, color: Colors.green, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Départ: ${route.startStation?.name ?? 'Non défini'}',
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.flag, color: Colors.red, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Arrivée: ${route.endStation?.name ?? 'Non défini'}',
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Stations (${route.stations.length}):',
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: route.stations.asMap().entries.map((entry) {
              final index = entry.key;
              final station = entry.value;
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFC107).withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: const Color(0xFFFFC107),
                    width: 1,
                  ),
                ),
                child: Text(
                  '${index + 1}. ${station.name}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: Colors.grey.shade700,
            ),
          ),
        ],
      ),
    );
  }

  void _showStationInfo(BusStation station) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.5,
        minChildSize: 0.3,
        maxChildSize: 0.8,
        expand: false,
        builder: (context, scrollController) => Container(
          padding: const EdgeInsets.all(24),
          child: SingleChildScrollView(
            controller: scrollController,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFFE91E63),
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Image.asset(
                        'lib/images/station.png',
                        width: 40,
                        height: 40,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(
                            Icons.location_on,
                            color: Color(0xFF2E7D32),
                            size: 30,
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            station.name,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFE91E63),
                            ),
                          ),
                          const Text(
                            'Station de Bus',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const Text(
                  'Lignes disponibles:',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: station.routes.map((route) => Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFC107).withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: const Color(0xFFFFC107),
                        width: 1.5,
                      ),
                    ),
                    child: Text(
                      'Ligne $route',
                      style: const TextStyle(
                        color: Colors.black87,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  )).toList(),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      _mapController.move(station.position, 16.0);
                    },
                    icon: const Icon(Icons.center_focus_strong),
                    label: const Text('Localiser la Station'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2E7D32),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20), // Espace supplémentaire en bas
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _trackBus(String busId) {
    setState(() {
      _selectedBusId = busId;
    });
    
    final bus = buses.firstWhere((b) => b.id == busId);
    final route = _getBusRoute(bus.routeId);
    
    if (route != null && route.stations.isNotEmpty) {
      // Ajuster la vue pour montrer tout le trajet
      final bounds = _calculateBounds(route.routePath);
      _mapController.fitCamera(CameraFit.bounds(bounds: bounds, padding: const EdgeInsets.all(50)));
    }
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Suivi du bus ${bus.routeNumber} activé'),
        backgroundColor: const Color(0xFF005F02), // Vert foncé
        action: SnackBarAction(
          label: 'Arrêter',
          textColor: Colors.white,
          onPressed: _stopTracking,
        ),
      ),
    );
  }

  void _stopTracking() {
    setState(() {
      _selectedBusId = null;
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Suivi du bus arrêté'),
        backgroundColor: Colors.grey,
      ),
    );
  }

  LatLngBounds _calculateBounds(List<LatLng> points) {
    if (points.isEmpty) {
      return LatLngBounds(
        const LatLng(36.8065, 10.1815),
        const LatLng(36.8065, 10.1815),
      );
    }
    
    double minLat = points.first.latitude;
    double maxLat = points.first.latitude;
    double minLng = points.first.longitude;
    double maxLng = points.first.longitude;
    
    for (final point in points) {
      minLat = minLat < point.latitude ? minLat : point.latitude;
      maxLat = maxLat > point.latitude ? maxLat : point.latitude;
      minLng = minLng < point.longitude ? minLng : point.longitude;
      maxLng = maxLng > point.longitude ? maxLng : point.longitude;
    }
    
    return LatLngBounds(
      LatLng(minLat, minLng),
      LatLng(maxLat, maxLng),
    );
  }

  void _refreshData() {
    // Simuler l'actualisation des données
    setState(() {
      // Dans une vraie app, vous récupéreriez de nouvelles données depuis une API
      for (var bus in buses) {
        // Simuler un léger mouvement
        bus.position = LatLng(
          bus.position.latitude + (0.001 * (0.5 - (buses.indexOf(bus) * 0.1))),
          bus.position.longitude + (0.001 * (0.5 - (buses.indexOf(bus) * 0.1))),
        );
      }
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Données actualisées')),
    );
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text(
          'Options de Filtrage',
          style: TextStyle(
            color: Color(0xFF005F02), // Vert foncé
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CheckboxListTile(
              title: const Text('Afficher les bus actifs'),
              value: true,
              activeColor: const Color(0xFFC0B87A), // Beige doré
              checkColor: const Color(0xFF005F02), // Vert foncé
              onChanged: (value) {},
            ),
            CheckboxListTile(
              title: const Text('Afficher les bus inactifs'),
              value: true,
              activeColor: const Color(0xFFC0B87A), // Beige doré
              checkColor: const Color(0xFF005F02), // Vert foncé
              onChanged: (value) {},
            ),
            CheckboxListTile(
              title: const Text('Afficher les stations'),
              value: true,
              activeColor: const Color(0xFF427A43), // Vert moyen
              onChanged: (value) {},
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Annuler',
              style: TextStyle(color: Colors.grey),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF005F02), // Vert foncé
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text('Appliquer'),
          ),
        ],
      ),
    );
  }
}