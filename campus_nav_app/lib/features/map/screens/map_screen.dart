import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../../../core/models/campus.dart';
import '../../../core/models/campus_location.dart';
import '../../../core/providers/campus_provider.dart';
import '../../../core/providers/location_provider.dart';
import '../../../core/providers/navigation_provider.dart';
import '../../../core/utils/constants.dart';
import '../../../core/utils/helpers.dart';
import '../../search/widgets/search_bar_widget.dart';
import '../../building_details/screens/building_details_sheet.dart';

/// Main map screen with campus search and location markers.
class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _mapController = MapController();
  LatLng? _currentPosition;
  StreamSubscription<Position>? _positionStream;
  bool _locationPermissionDenied = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CampusProvider>().loadCampuses();
      context.read<LocationProvider>().loadLocations();
      _initLocationTracking();
    });
  }

  Future<void> _initLocationTracking() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() => _locationPermissionDenied = true);
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() => _locationPermissionDenied = true);
          return;
        }
      }
      if (permission == LocationPermission.deniedForever) {
        setState(() => _locationPermissionDenied = true);
        return;
      }

      // Get initial position
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );
      if (mounted) {
        setState(() {
          _currentPosition = LatLng(pos.latitude, pos.longitude);
        });
        // Keep NavigationProvider in sync so "Navigate Here" uses real GPS
        context.read<NavigationProvider>().setOrigin(pos.latitude, pos.longitude);
      }

      // Start continuous tracking
      _positionStream = Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 5, // update every 5 meters
        ),
      ).listen((pos) {
        if (mounted) {
          setState(() {
            _currentPosition = LatLng(pos.latitude, pos.longitude);
          });
          // Keep NavigationProvider origin updated in real-time
          context.read<NavigationProvider>().setOrigin(pos.latitude, pos.longitude);
        }
      });
    } catch (e) {
      debugPrint('Location error: $e');
    }
  }

  void _goToCurrentLocation() {
    if (_currentPosition != null) {
      _mapController.move(_currentPosition!, 17.0);
    }
  }

  List<Marker> _buildMarkers(List<CampusLocation> locations) {
    return locations.map((loc) {
      final color = getCategoryColor(loc.category);
      final icon = getCategoryIcon(loc.category);
      return Marker(
        point: LatLng(loc.latitude, loc.longitude),
        width: 40,
        height: 40,
        child: GestureDetector(
          onTap: () => _onMarkerTapped(loc),
          child: Container(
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
          ),
        ),
      );
    }).toList();
  }

  void _onMarkerTapped(CampusLocation location) {
    context.read<LocationProvider>().selectLocation(location);
    _showBuildingDetails(location);
  }

  void _showBuildingDetails(CampusLocation location) {
    final isWide = MediaQuery.of(context).size.width > 800;
    if (isWide) {
      context.read<LocationProvider>().selectLocation(location);
    } else {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => BuildingDetailsSheet(location: location),
      );
    }
  }

  void _goToLocation(CampusLocation location) {
    _mapController.move(LatLng(location.latitude, location.longitude), 18.0);
  }

  void _goToCampus(Campus campus) {
    _mapController.move(
      LatLng(campus.latitude, campus.longitude),
      16.0,
    );
    // Load locations scoped to this campus
    context.read<LocationProvider>().loadLocations(campusId: campus.id);
  }

  void _goToDefaultView() {
    _mapController.move(
      LatLng(AppConstants.defaultLat, AppConstants.defaultLng),
      AppConstants.defaultZoom,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 800;

    return Scaffold(
      body: Consumer2<LocationProvider, CampusProvider>(
        builder: (context, locProvider, campusProvider, _) {
          final markers = _buildMarkers(locProvider.locations);
          final selectedCampus = campusProvider.selectedCampus;

          return Stack(
            children: [
              // Map + optional side panel
              Row(
                children: [
                  Expanded(
                    child: FlutterMap(
                      mapController: _mapController,
                      options: MapOptions(
                        initialCenter: LatLng(
                          AppConstants.defaultLat,
                          AppConstants.defaultLng,
                        ),
                        initialZoom: 5.5, // Start zoomed out to show India
                      ),
                      children: [
                        TileLayer(
                          urlTemplate:
                              'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                          userAgentPackageName: 'com.campusnav.app',
                        ),
                        // Show campus boundary circle when a campus is selected
                        if (selectedCampus != null)
                          CircleLayer(
                            circles: [
                              CircleMarker(
                                point: LatLng(selectedCampus.latitude,
                                    selectedCampus.longitude),
                                radius: selectedCampus.radiusMeters,
                                useRadiusInMeter: true,
                                color: Colors.blue.withValues(alpha: 0.1),
                                borderColor: Colors.blue,
                                borderStrokeWidth: 2,
                              ),
                            ],
                          ),
                        MarkerLayer(markers: markers),
                        // Current location blue dot
                        if (_currentPosition != null)
                          MarkerLayer(
                            markers: [
                              Marker(
                                point: _currentPosition!,
                                width: 24,
                                height: 24,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.blue,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: Colors.white, width: 3),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.blue.withValues(alpha: 0.4),
                                        blurRadius: 8,
                                        spreadRadius: 2,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                  if (isWide && locProvider.selectedLocation != null)
                    SizedBox(
                      width: 380,
                      child: BuildingDetailsSheet(
                        location: locProvider.selectedLocation!,
                        isSidePanel: true,
                      ),
                    ),
                ],
              ),

              // Campus search bar (shown when no campus selected)
              if (selectedCampus == null)
                Positioned(
                  top: MediaQuery.of(context).padding.top + 10,
                  left: 16,
                  right: isWide ? 400 : 16,
                  child: _CampusSearchBar(
                    onCampusSelected: (campus) {
                      campusProvider.selectCampus(campus);
                      _goToCampus(campus);
                    },
                  ),
                ),

              // Campus info bar + building search (shown when campus selected)
              if (selectedCampus != null) ...[
                Positioned(
                  top: MediaQuery.of(context).padding.top + 10,
                  left: 16,
                  right: isWide ? 400 : 16,
                  child: Column(
                    children: [
                      // Campus info chip
                      Material(
                        elevation: 4,
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.school,
                                  color: Colors.blue, size: 20),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(selectedCampus.name,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14)),
                                    Text(selectedCampus.address,
                                        style: TextStyle(
                                            fontSize: 11,
                                            color: Colors.grey.shade600),
                                        overflow: TextOverflow.ellipsis),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.close, size: 20),
                                tooltip: 'Change campus',
                                onPressed: () {
                                  campusProvider.clearCampus();
                                  locProvider.loadLocations();
                                  _goToDefaultView();
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Building search within campus
                      SearchBarWidget(
                        onLocationSelected: (loc) {
                          _goToLocation(loc);
                          _showBuildingDetails(loc);
                        },
                      ),
                    ],
                  ),
                ),

                // Category filter chips
                Positioned(
                  top: MediaQuery.of(context).padding.top + 130,
                  left: 16,
                  right: isWide ? 400 : 16,
                  child: _buildCategoryChips(locProvider),
                ),
              ],

              // FABs
              Positioned(
                bottom: 24,
                right: isWide ? 400 : 16,
                child: Column(
                  children: [
                    FloatingActionButton.small(
                      heroTag: 'admin',
                      onPressed: () => context.push('/admin/login'),
                      child: const Icon(Icons.admin_panel_settings),
                    ),
                    const SizedBox(height: 8),
                    if (selectedCampus != null)
                      FloatingActionButton.small(
                        heroTag: 'campus_center',
                        onPressed: () => _goToCampus(selectedCampus),
                        tooltip: 'Campus center',
                        child: const Icon(Icons.school),
                      ),
                    if (selectedCampus != null) const SizedBox(height: 8),
                    FloatingActionButton(
                      heroTag: 'my_location',
                      onPressed: _locationPermissionDenied
                          ? () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Location permission denied. Enable it in browser/device settings.'),
                                ),
                              );
                            }
                          : _currentPosition != null
                              ? _goToCurrentLocation
                              : null,
                      backgroundColor: _currentPosition != null ? null : Colors.grey,
                      child: _currentPosition != null
                          ? const Icon(Icons.my_location)
                          : const SizedBox(
                              width: 20, height: 20,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white)),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _positionStream?.cancel();
    super.dispose();
  }

  Widget _buildCategoryChips(LocationProvider provider) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _buildChip('All', Icons.map, null, provider),
          ...AppConstants.categories.take(6).map(
                (cat) => _buildChip(
                  AppConstants.categoryLabels[cat] ?? cat,
                  getCategoryIcon(cat),
                  cat,
                  provider,
                ),
              ),
        ],
      ),
    );
  }

  Widget _buildChip(
      String label, IconData icon, String? category, LocationProvider provider) {
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: FilterChip(
        avatar: Icon(icon, size: 16),
        label: Text(label, style: const TextStyle(fontSize: 12)),
        selected: false,
        backgroundColor: Colors.white,
        elevation: 2,
        onSelected: (_) {
          if (category == null) {
            provider.clearSearch();
          } else {
            provider.search(category);
          }
        },
      ),
    );
  }
}

/// Campus search bar — user types a school/university name and picks one.
class _CampusSearchBar extends StatefulWidget {
  final Function(Campus) onCampusSelected;

  const _CampusSearchBar({required this.onCampusSelected});

  @override
  State<_CampusSearchBar> createState() => _CampusSearchBarState();
}

class _CampusSearchBarState extends State<_CampusSearchBar> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  bool _showResults = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      setState(() =>
          _showResults = _focusNode.hasFocus && _controller.text.isNotEmpty);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Material(
          elevation: 4,
          borderRadius: BorderRadius.circular(12),
          child: TextField(
            controller: _controller,
            focusNode: _focusNode,
            decoration: InputDecoration(
              hintText: 'Search your school or campus...',
              prefixIcon: const Icon(Icons.school),
              suffixIcon: _controller.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _controller.clear();
                        setState(() => _showResults = false);
                      },
                    )
                  : null,
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
            onChanged: (value) {
              context.read<CampusProvider>().searchCampuses(value);
              setState(() => _showResults = value.isNotEmpty);
            },
          ),
        ),
        if (_showResults)
          Consumer<CampusProvider>(
            builder: (context, provider, _) {
              final results = provider.searchResults;
              if (results.isEmpty && _controller.text.isNotEmpty) {
                return _buildContainer(
                  child: const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('No campuses found',
                        style: TextStyle(color: Colors.grey)),
                  ),
                );
              }
              return _buildContainer(
                child: ListView.builder(
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  itemCount: results.length.clamp(0, 6),
                  itemBuilder: (context, index) {
                    final campus = results[index];
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Colors.blue.withValues(alpha: 0.1),
                        child: const Icon(Icons.school,
                            color: Colors.blue, size: 20),
                      ),
                      title: Text(campus.name,
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text(campus.address,
                          style: const TextStyle(fontSize: 12),
                          overflow: TextOverflow.ellipsis),
                      dense: true,
                      onTap: () {
                        _controller.clear();
                        _focusNode.unfocus();
                        setState(() => _showResults = false);
                        widget.onCampusSelected(campus);
                      },
                    );
                  },
                ),
              );
            },
          ),
      ],
    );
  }

  Widget _buildContainer({required Widget child}) {
    return Container(
      margin: const EdgeInsets.only(top: 4),
      constraints: const BoxConstraints(maxHeight: 300),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: child,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }
}
