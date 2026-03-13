import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../../../core/models/campus_location.dart';
import '../../../core/providers/location_provider.dart';
import '../../../core/providers/navigation_provider.dart';

/// Screen that shows route navigation between two points on the map.
class NavigationScreen extends StatefulWidget {
  final String locationId;

  const NavigationScreen({super.key, required this.locationId});

  @override
  State<NavigationScreen> createState() => _NavigationScreenState();
}

class _NavigationScreenState extends State<NavigationScreen> {
  final MapController _mapController = MapController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadRoute());
  }

  Future<void> _loadRoute() async {
    final locProvider = context.read<LocationProvider>();
    final navProvider = context.read<NavigationProvider>();

    // Try to use real GPS as origin
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (serviceEnabled) {
        LocationPermission perm = await Geolocator.checkPermission();
        if (perm == LocationPermission.denied) {
          perm = await Geolocator.requestPermission();
        }
        if (perm == LocationPermission.whileInUse || perm == LocationPermission.always) {
          final pos = await Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
          );
          navProvider.setOrigin(pos.latitude, pos.longitude);
        }
      }
    } catch (e) {
      debugPrint('Nav GPS error: $e');
    }

    CampusLocation? destination;
    try {
      destination =
          locProvider.locations.firstWhere((l) => l.id == widget.locationId);
    } catch (_) {
      destination = null;
    }

    if (destination != null) {
      navProvider.navigateTo(destination);
    }
  }

  List<Marker> _buildMarkers(NavigationProvider navProvider) {
    final markers = <Marker>[];

    // Origin marker (green)
    markers.add(
      Marker(
        point: LatLng(navProvider.originLat, navProvider.originLng),
        width: 40,
        height: 40,
        child: const _MapPin(color: Colors.green, icon: Icons.my_location),
      ),
    );

    // Destination marker (red)
    if (navProvider.destination != null) {
      markers.add(
        Marker(
          point: LatLng(
            navProvider.destination!.latitude,
            navProvider.destination!.longitude,
          ),
          width: 40,
          height: 40,
          child: const _MapPin(color: Colors.red, icon: Icons.location_on),
        ),
      );
    }

    return markers;
  }

  List<Polyline> _buildPolylines(NavigationProvider navProvider) {
    if (navProvider.directionInfo == null) return [];

    final points = <LatLng>[];

    if (navProvider.directionInfo!.polylinePoints != null) {
      for (final p in navProvider.directionInfo!.polylinePoints!) {
        points.add(LatLng(p['lat']!, p['lng']!));
      }
    } else {
      points.add(LatLng(navProvider.originLat, navProvider.originLng));
      if (navProvider.destination != null) {
        points.add(LatLng(
          navProvider.destination!.latitude,
          navProvider.destination!.longitude,
        ));
      }
    }

    return [
      Polyline(
        points: points,
        color: Colors.blue,
        strokeWidth: 5,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Navigation'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            context.read<NavigationProvider>().clearNavigation();
            Navigator.of(context).pop();
          },
        ),
      ),
      body: Consumer<NavigationProvider>(
        builder: (context, navProvider, _) {
          if (navProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (navProvider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text('Failed to load route',
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  Text(navProvider.error!),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _loadRoute,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final isWide = MediaQuery.of(context).size.width > 800;

          return isWide
              ? Row(
                  children: [
                    Expanded(child: _buildMap(navProvider)),
                    SizedBox(
                        width: 360,
                        child: _buildRouteInfoPanel(navProvider)),
                  ],
                )
              : Column(
                  children: [
                    Expanded(flex: 3, child: _buildMap(navProvider)),
                    Expanded(
                        flex: 2, child: _buildRouteInfoPanel(navProvider)),
                  ],
                );
        },
      ),
    );
  }

  Widget _buildMap(NavigationProvider navProvider) {
    final dest = navProvider.destination;
    final center = dest != null
        ? LatLng(
            (navProvider.originLat + dest.latitude) / 2,
            (navProvider.originLng + dest.longitude) / 2,
          )
        : LatLng(navProvider.originLat, navProvider.originLng);

    return FlutterMap(
      mapController: _mapController,
      options: MapOptions(initialCenter: center, initialZoom: 17),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.campusnav.app',
        ),
        PolylineLayer(polylines: _buildPolylines(navProvider)),
        MarkerLayer(markers: _buildMarkers(navProvider)),
      ],
    );
  }

  Widget _buildRouteInfoPanel(NavigationProvider navProvider) {
    final dest = navProvider.destination;
    final info = navProvider.directionInfo;

    return Container(
      color: Colors.white,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // From / To
            _buildLocationCard(
              icon: Icons.my_location,
              color: Colors.green,
              title: 'From',
              subtitle: 'Your Current Location',
            ),
            const Padding(
              padding: EdgeInsets.only(left: 20),
              child: Icon(Icons.more_vert, color: Colors.grey),
            ),
            _buildLocationCard(
              icon: Icons.location_on,
              color: Colors.red,
              title: 'To',
              subtitle: dest?.name ?? 'Unknown',
            ),

            const Divider(height: 32),

            // Route info
            if (info != null) ...[
              Row(
                children: [
                  _buildInfoChip(
                      Icons.directions_walk, info.distance, 'Distance'),
                  const SizedBox(width: 12),
                  _buildInfoChip(
                      Icons.access_time, info.duration, 'Est. Time'),
                ],
              ),

              if (info.isMock) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.amber.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.amber.shade200),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.info_outline, size: 16, color: Colors.amber),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Showing estimated straight-line route.',
                          style: TextStyle(fontSize: 12, color: Colors.black87),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 16),

              if (info.steps.isNotEmpty) ...[
                const Text('Directions',
                    style:
                        TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 8),
                ...info.steps.map(
                  (step) => ListTile(
                    leading: const CircleAvatar(
                      radius: 14,
                      child: Icon(Icons.directions, size: 16),
                    ),
                    title: Text(step.instruction,
                        style: const TextStyle(fontSize: 14)),
                    subtitle: Text('${step.distance} • ${step.duration}'),
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ],
            ],

            // Destination details
            if (dest != null) ...[
              const Divider(height: 32),
              Text(dest.name,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 18)),
              const SizedBox(height: 4),
              Text(dest.description,
                  style:
                      TextStyle(color: Colors.grey.shade600, fontSize: 13)),
              if (dest.operatingHours.isNotEmpty) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.access_time,
                        size: 16, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(dest.operatingHours,
                        style: const TextStyle(fontSize: 13)),
                  ],
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildLocationCard({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
  }) {
    return Row(
      children: [
        CircleAvatar(
          radius: 18,
          backgroundColor: color.withValues(alpha: 0.1),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
            Text(subtitle,
                style: const TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
      ],
    );
  }

  Widget _buildInfoChip(IconData icon, String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.blue.shade50,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.blue),
            const SizedBox(height: 4),
            Text(value,
                style: const TextStyle(
                    fontWeight: FontWeight.bold, fontSize: 16)),
            Text(label,
                style:
                    TextStyle(fontSize: 11, color: Colors.grey.shade600)),
          ],
        ),
      ),
    );
  }
}

/// Reusable circular map pin widget.
class _MapPin extends StatelessWidget {
  final Color color;
  final IconData icon;

  const _MapPin({required this.color, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Icon(icon, color: Colors.white, size: 20),
    );
  }
}
