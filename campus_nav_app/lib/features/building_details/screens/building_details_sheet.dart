import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/models/campus_location.dart';
import '../../../core/utils/constants.dart';
import '../../../core/utils/helpers.dart';

/// Building details shown as bottom sheet (mobile) or side panel (web).
class BuildingDetailsSheet extends StatelessWidget {
  final CampusLocation location;
  final bool isSidePanel;

  const BuildingDetailsSheet({
    super.key,
    required this.location,
    this.isSidePanel = false,
  });

  @override
  Widget build(BuildContext context) {
    if (isSidePanel) {
      return _buildContent(context);
    }

    // Bottom sheet wrapper for mobile
    return DraggableScrollableSheet(
      initialChildSize: 0.45,
      minChildSize: 0.25,
      maxChildSize: 0.85,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: SingleChildScrollView(
            controller: scrollController,
            child: _buildContent(context),
          ),
        );
      },
    );
  }

  Widget _buildContent(BuildContext context) {
    final categoryColor = getCategoryColor(location.category);

    return Container(
      color: isSidePanel ? Colors.white : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle (mobile only)
          if (!isSidePanel)
            Center(
              child: Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

          // Image placeholder
          Container(
            height: 180,
            width: double.infinity,
            margin: EdgeInsets.only(top: isSidePanel ? 0 : 12),
            decoration: BoxDecoration(
              color: categoryColor.withValues(alpha: 0.1),
              image: location.imageUrl.isNotEmpty
                  ? DecorationImage(
                      image: NetworkImage(location.imageUrl),
                      fit: BoxFit.cover,
                      onError: (e, s) {},
                    )
                  : null,
            ),
            child: location.imageUrl.isEmpty
                ? Center(
                    child: Icon(getCategoryIcon(location.category),
                        size: 64, color: categoryColor),
                  )
                : null,
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Category chip
                Chip(
                  avatar: Icon(getCategoryIcon(location.category),
                      size: 16, color: categoryColor),
                  label: Text(
                    AppConstants.categoryLabels[location.category] ??
                        location.category,
                    style: TextStyle(fontSize: 12, color: categoryColor),
                  ),
                  backgroundColor: categoryColor.withValues(alpha: 0.1),
                  side: BorderSide.none,
                  padding: EdgeInsets.zero,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),

                const SizedBox(height: 8),

                // Building name
                Text(
                  location.name,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),

                const SizedBox(height: 8),

                // Description
                if (location.description.isNotEmpty)
                  Text(
                    location.description,
                    style: TextStyle(
                        color: Colors.grey.shade600, fontSize: 14, height: 1.4),
                  ),

                const SizedBox(height: 16),

                // Info rows
                _buildInfoRow(Icons.access_time, 'Hours',
                    location.operatingHours),
                _buildInfoRow(Icons.layers, 'Floors', location.floor),
                _buildInfoRow(
                  Icons.location_on,
                  'Coordinates',
                  '${location.latitude.toStringAsFixed(4)}, ${location.longitude.toStringAsFixed(4)}',
                ),

                // Facilities
                if (location.facilities.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  const Text('Facilities',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: location.facilities
                        .map((f) => Chip(
                              label: Text(f, style: const TextStyle(fontSize: 11)),
                              materialTapTargetSize:
                                  MaterialTapTargetSize.shrinkWrap,
                              padding: EdgeInsets.zero,
                            ))
                        .toList(),
                  ),
                ],

                const SizedBox(height: 20),

                // Navigate button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      if (!isSidePanel) Navigator.of(context).pop();
                      context.push('/navigate/${location.id}');
                    },
                    icon: const Icon(Icons.directions_walk),
                    label: const Text('Navigate Here'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    if (value.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.grey.shade600),
          const SizedBox(width: 8),
          Text('$label: ', style: const TextStyle(fontWeight: FontWeight.w600)),
          Expanded(
            child: Text(value,
                style: TextStyle(color: Colors.grey.shade700),
                overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
  }
}
