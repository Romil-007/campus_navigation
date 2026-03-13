import 'package:flutter/material.dart';

/// Map-based icon lookup so tree-shaker keeps all icons.
const Map<String, IconData> _categoryIcons = {
  'academic': Icons.school,
  'library': Icons.local_library,
  'cafeteria': Icons.restaurant,
  'sports': Icons.sports_soccer,
  'administrative': Icons.business,
  'health': Icons.local_hospital,
  'restroom': Icons.wc,
  'parking': Icons.local_parking,
  'hostel': Icons.hotel,
};

/// Map-based color lookup for categories.
final Map<String, Color> _categoryColors = {
  'academic': Colors.blue,
  'library': Colors.purple,
  'cafeteria': Colors.orange,
  'sports': Colors.green,
  'administrative': Colors.grey.shade700,
  'health': Colors.red,
  'restroom': Colors.teal,
  'parking': Colors.indigo,
  'hostel': Colors.brown,
};

/// Helper to get an icon for a location category.
IconData getCategoryIcon(String category) {
  return _categoryIcons[category.toLowerCase()] ?? Icons.place;
}

/// Helper to get a color for a location category.
Color getCategoryColor(String category) {
  return _categoryColors[category.toLowerCase()] ?? Colors.blueGrey;
}
