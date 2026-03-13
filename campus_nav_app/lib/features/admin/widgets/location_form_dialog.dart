import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../../../core/models/campus.dart';
import '../../../core/models/campus_location.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/location_provider.dart';
import '../../../core/providers/campus_provider.dart';
import '../../../core/utils/constants.dart';

/// Dialog form for adding/editing a campus location.
/// Supports entering lat/lng manually or picking on a map.
class LocationFormDialog extends StatefulWidget {
  final CampusLocation? location;
  final String? campusId;

  const LocationFormDialog({super.key, this.location, this.campusId});

  @override
  State<LocationFormDialog> createState() => _LocationFormDialogState();
}

class _LocationFormDialogState extends State<LocationFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _descController;
  late TextEditingController _latController;
  late TextEditingController _lngController;
  late TextEditingController _imageUrlController;
  late TextEditingController _hoursController;
  late TextEditingController _floorController;
  late TextEditingController _facilitiesController;
  String _selectedCategory = 'academic';
  String? _selectedCampusId;
  bool _isSubmitting = false;
  bool _useMapPicker = false;
  LatLng? _pickedLocation;

  bool get isEditing => widget.location != null;

  @override
  void initState() {
    super.initState();
    final loc = widget.location;
    _nameController = TextEditingController(text: loc?.name ?? '');
    _descController = TextEditingController(text: loc?.description ?? '');
    _latController =
        TextEditingController(text: loc != null ? loc.latitude.toString() : '');
    _lngController =
        TextEditingController(text: loc != null ? loc.longitude.toString() : '');
    _imageUrlController = TextEditingController(text: loc?.imageUrl ?? '');
    _hoursController = TextEditingController(text: loc?.operatingHours ?? '');
    _floorController = TextEditingController(text: loc?.floor ?? '');
    _facilitiesController =
        TextEditingController(text: loc?.facilities.join(', ') ?? '');
    _selectedCategory = loc?.category ?? 'academic';
    _selectedCampusId = widget.campusId ?? loc?.campusId;

    if (loc != null) {
      _pickedLocation = LatLng(loc.latitude, loc.longitude);
    }

    if (widget.campusId == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.read<CampusProvider>().loadCampuses();
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    // If map picker mode, ensure a point was picked
    if (_useMapPicker && _pickedLocation == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Tap the map to pick a location'),
            backgroundColor: Colors.red),
      );
      return;
    }

    final campusId = widget.campusId ?? _selectedCampusId;
    if (campusId == null || campusId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Please select a campus'),
            backgroundColor: Colors.red),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    final double lat;
    final double lng;
    if (_useMapPicker && _pickedLocation != null) {
      lat = _pickedLocation!.latitude;
      lng = _pickedLocation!.longitude;
    } else {
      lat = double.tryParse(_latController.text) ?? 0.0;
      lng = double.tryParse(_lngController.text) ?? 0.0;
    }

    final data = {
      'name': _nameController.text.trim(),
      'category': _selectedCategory,
      'latitude': lat,
      'longitude': lng,
      'campusId': campusId,
      'description': _descController.text.trim(),
      'imageUrl': _imageUrlController.text.trim(),
      'operatingHours': _hoursController.text.trim(),
      'floor': _floorController.text.trim(),
      'facilities': _facilitiesController.text
          .split(',')
          .map((f) => f.trim())
          .where((f) => f.isNotEmpty)
          .toList(),
    };

    final token = context.read<AuthProvider>().token;
    final locProvider = context.read<LocationProvider>();

    try {
      if (isEditing) {
        await locProvider.updateLocation(widget.location!.id, data, token);
      } else {
        await locProvider.addLocation(data, token);
      }
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content:
                  Text(isEditing ? 'Location updated' : 'Location added')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  /// Resolve the campus center for the map picker.
  LatLng _getMapCenter() {
    // If editing, center on the existing location
    if (_pickedLocation != null) return _pickedLocation!;

    // Try to find the campus center
    final campuses = context.read<CampusProvider>().campuses;
    final targetId = widget.campusId ?? _selectedCampusId;
    if (targetId != null) {
      final match = campuses.where((c) => c.id == targetId);
      if (match.isNotEmpty) {
        return LatLng(match.first.latitude, match.first.longitude);
      }
    }

    return LatLng(AppConstants.defaultLat, AppConstants.defaultLng);
  }

  /// Get the campus object for drawing boundary circle on map.
  Campus? _getSelectedCampus() {
    final campuses = context.read<CampusProvider>().campuses;
    final targetId = widget.campusId ?? _selectedCampusId;
    if (targetId == null) return null;
    final match = campuses.where((c) => c.id == targetId);
    return match.isNotEmpty ? match.first : null;
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 550, maxHeight: 750),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title row
                Row(
                  children: [
                    Icon(isEditing ? Icons.edit : Icons.add_location,
                        color: Theme.of(context).primaryColor),
                    const SizedBox(width: 8),
                    Text(
                      isEditing ? 'Edit Location' : 'Add New Location',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const Divider(),

                // Scrollable form body
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Campus selector
                        if (widget.campusId != null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: TextFormField(
                              initialValue: widget.campusId,
                              enabled: false,
                              decoration: const InputDecoration(
                                  labelText: 'Campus (locked)'),
                            ),
                          )
                        else
                          Consumer<CampusProvider>(
                            builder: (context, cp, _) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: DropdownButtonFormField<String>(
                                  initialValue: _selectedCampusId,
                                  decoration: const InputDecoration(
                                      labelText: 'Campus *'),
                                  items: cp.campuses
                                      .map((c) => DropdownMenuItem(
                                            value: c.id,
                                            child: Text(c.name),
                                          ))
                                      .toList(),
                                  onChanged: (v) =>
                                      setState(() => _selectedCampusId = v),
                                  validator: (v) => v == null || v.isEmpty
                                      ? 'Required'
                                      : null,
                                ),
                              );
                            },
                          ),

                        TextFormField(
                          controller: _nameController,
                          decoration:
                              const InputDecoration(labelText: 'Name *'),
                          validator: (v) => v == null || v.isEmpty
                              ? 'Name is required'
                              : null,
                        ),
                        const SizedBox(height: 12),

                        DropdownButtonFormField<String>(
                          initialValue: _selectedCategory,
                          decoration:
                              const InputDecoration(labelText: 'Category *'),
                          items: AppConstants.categories
                              .map((c) => DropdownMenuItem(
                                    value: c,
                                    child: Text(
                                        AppConstants.categoryLabels[c] ?? c),
                                  ))
                              .toList(),
                          onChanged: (v) => setState(
                              () => _selectedCategory = v ?? 'academic'),
                        ),
                        const SizedBox(height: 16),

                        // ── Location input toggle ──────────────────────────
                        Text('Location Coordinates',
                            style: Theme.of(context).textTheme.titleSmall),
                        const SizedBox(height: 8),
                        SegmentedButton<bool>(
                          segments: const [
                            ButtonSegment(
                              value: false,
                              label: Text('Enter Lat/Lng'),
                              icon: Icon(Icons.edit_location_alt, size: 18),
                            ),
                            ButtonSegment(
                              value: true,
                              label: Text('Pick on Map'),
                              icon: Icon(Icons.map, size: 18),
                            ),
                          ],
                          selected: {_useMapPicker},
                          onSelectionChanged: (v) =>
                              setState(() => _useMapPicker = v.first),
                        ),
                        const SizedBox(height: 12),

                        // Option A: Manual lat/lng fields
                        if (!_useMapPicker)
                          Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: _latController,
                                  decoration: const InputDecoration(
                                      labelText: 'Latitude *'),
                                  keyboardType: TextInputType.number,
                                  validator: _useMapPicker
                                      ? null
                                      : (v) => v == null || v.isEmpty
                                          ? 'Required'
                                          : null,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextFormField(
                                  controller: _lngController,
                                  decoration: const InputDecoration(
                                      labelText: 'Longitude *'),
                                  keyboardType: TextInputType.number,
                                  validator: _useMapPicker
                                      ? null
                                      : (v) => v == null || v.isEmpty
                                          ? 'Required'
                                          : null,
                                ),
                              ),
                            ],
                          ),

                        // Option B: Map picker
                        if (_useMapPicker) _buildMapPicker(),

                        const SizedBox(height: 12),

                        TextFormField(
                          controller: _descController,
                          decoration:
                              const InputDecoration(labelText: 'Description'),
                          maxLines: 2,
                        ),
                        const SizedBox(height: 12),

                        TextFormField(
                          controller: _imageUrlController,
                          decoration:
                              const InputDecoration(labelText: 'Image URL'),
                        ),
                        const SizedBox(height: 12),

                        TextFormField(
                          controller: _hoursController,
                          decoration: const InputDecoration(
                              labelText: 'Operating Hours'),
                        ),
                        const SizedBox(height: 12),

                        TextFormField(
                          controller: _floorController,
                          decoration:
                              const InputDecoration(labelText: 'Floors'),
                        ),
                        const SizedBox(height: 12),

                        TextFormField(
                          controller: _facilitiesController,
                          decoration: const InputDecoration(
                            labelText: 'Facilities',
                            hintText: 'WiFi, Lab, Gym (comma separated)',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Action buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: _isSubmitting ? null : _submit,
                      child: _isSubmitting
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child:
                                  CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(isEditing ? 'Update' : 'Add Location'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  final MapController _pickerMapController = MapController();

  /// Embedded map for picking a location by tapping.
  /// Includes zoom in/out buttons, recenter, and scroll/pinch zoom.
  Widget _buildMapPicker() {
    final center = _getMapCenter();
    final campus = _getSelectedCampus();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Map container with controls overlay
        Container(
          height: 280,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(12),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              FlutterMap(
                mapController: _pickerMapController,
                options: MapOptions(
                  initialCenter: center,
                  initialZoom: 17.0,
                  minZoom: 3.0,
                  maxZoom: 19.0,
                  interactionOptions: const InteractionOptions(
                    flags: InteractiveFlag.all,
                  ),
                  onTap: (tapPosition, point) {
                    setState(() {
                      _pickedLocation = point;
                      _latController.text =
                          point.latitude.toStringAsFixed(6);
                      _lngController.text =
                          point.longitude.toStringAsFixed(6);
                    });
                  },
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.campusnav.app',
                  ),
                  // Campus boundary circle
                  if (campus != null)
                    CircleLayer(
                      circles: [
                        CircleMarker(
                          point: LatLng(
                              campus.latitude, campus.longitude),
                          radius: campus.radiusMeters,
                          useRadiusInMeter: true,
                          color: Colors.blue.withValues(alpha: 0.08),
                          borderColor:
                              Colors.blue.withValues(alpha: 0.5),
                          borderStrokeWidth: 2,
                        ),
                      ],
                    ),
                  // Picked point marker
                  if (_pickedLocation != null)
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: _pickedLocation!,
                          width: 40,
                          height: 40,
                          child: const Icon(Icons.location_pin,
                              color: Colors.red, size: 40),
                        ),
                      ],
                    ),
                ],
              ),

              // Zoom & control buttons (top-right)
              Positioned(
                top: 8,
                right: 8,
                child: Column(
                  children: [
                    _mapControlButton(
                      icon: Icons.add,
                      tooltip: 'Zoom in',
                      onPressed: () {
                        final z = _pickerMapController.camera.zoom;
                        _pickerMapController.move(
                            _pickerMapController.camera.center,
                            (z + 1).clamp(3.0, 19.0));
                      },
                    ),
                    const SizedBox(height: 4),
                    _mapControlButton(
                      icon: Icons.remove,
                      tooltip: 'Zoom out',
                      onPressed: () {
                        final z = _pickerMapController.camera.zoom;
                        _pickerMapController.move(
                            _pickerMapController.camera.center,
                            (z - 1).clamp(3.0, 19.0));
                      },
                    ),
                    const SizedBox(height: 8),
                    _mapControlButton(
                      icon: Icons.my_location,
                      tooltip: 'Re-center on campus',
                      onPressed: () {
                        _pickerMapController.move(center, 17.0);
                      },
                    ),
                    if (_pickedLocation != null) ...[
                      const SizedBox(height: 4),
                      _mapControlButton(
                        icon: Icons.center_focus_strong,
                        tooltip: 'Go to picked point',
                        onPressed: () {
                          _pickerMapController.move(
                              _pickedLocation!, 18.0);
                        },
                      ),
                      const SizedBox(height: 4),
                      _mapControlButton(
                        icon: Icons.clear,
                        tooltip: 'Clear pin',
                        onPressed: () {
                          setState(() {
                            _pickedLocation = null;
                            _latController.clear();
                            _lngController.clear();
                          });
                        },
                      ),
                    ],
                  ],
                ),
              ),

              // Hint overlay (bottom)
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      vertical: 6, horizontal: 12),
                  color: Colors.black54,
                  child: Text(
                    _pickedLocation != null
                        ? 'Tap to move pin · Scroll/pinch to zoom'
                        : 'Tap anywhere to drop a pin',
                    style: const TextStyle(
                        color: Colors.white, fontSize: 12),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        // Coordinate readout
        if (_pickedLocation != null)
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.green.shade200),
            ),
            child: Row(
              children: [
                const Icon(Icons.check_circle,
                    color: Colors.green, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Lat: ${_pickedLocation!.latitude.toStringAsFixed(6)}, '
                    'Lng: ${_pickedLocation!.longitude.toStringAsFixed(6)}',
                    style: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
          )
        else
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.orange.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.orange.shade200),
            ),
            child: const Row(
              children: [
                Icon(Icons.touch_app, color: Colors.orange, size: 18),
                SizedBox(width: 8),
                Text('Tap on the map to pick a location',
                    style: TextStyle(fontSize: 13)),
              ],
            ),
          ),
      ],
    );
  }

  Widget _mapControlButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onPressed,
  }) {
    return Material(
      elevation: 2,
      borderRadius: BorderRadius.circular(8),
      color: Colors.white,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(8),
        child: Tooltip(
          message: tooltip,
          child: SizedBox(
            width: 36,
            height: 36,
            child: Icon(icon, size: 20, color: Colors.grey.shade800),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _latController.dispose();
    _lngController.dispose();
    _imageUrlController.dispose();
    _hoursController.dispose();
    _floorController.dispose();
    _facilitiesController.dispose();
    super.dispose();
  }
}
