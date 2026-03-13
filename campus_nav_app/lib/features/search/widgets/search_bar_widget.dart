import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/models/campus_location.dart';
import '../../../core/providers/location_provider.dart';
import '../../../core/utils/helpers.dart';

/// Search bar widget with auto-complete dropdown overlay.
class SearchBarWidget extends StatefulWidget {
  final Function(CampusLocation) onLocationSelected;

  const SearchBarWidget({super.key, required this.onLocationSelected});

  @override
  State<SearchBarWidget> createState() => _SearchBarWidgetState();
}

class _SearchBarWidgetState extends State<SearchBarWidget> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  bool _showResults = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      setState(() {
        _showResults = _focusNode.hasFocus && _controller.text.isNotEmpty;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Search input
        Material(
          elevation: 4,
          borderRadius: BorderRadius.circular(12),
          child: TextField(
            controller: _controller,
            focusNode: _focusNode,
            decoration: InputDecoration(
              hintText: 'Search buildings, facilities...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _controller.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _controller.clear();
                        context.read<LocationProvider>().clearSearch();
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
              context.read<LocationProvider>().search(value);
              setState(() => _showResults = value.isNotEmpty);
            },
          ),
        ),

        // Auto-complete results dropdown
        if (_showResults)
          Consumer<LocationProvider>(
            builder: (context, provider, _) {
              final results = provider.searchResults;
              if (results.isEmpty && _controller.text.isNotEmpty) {
                return _buildResultsContainer(
                  child: const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('No results found',
                        style: TextStyle(color: Colors.grey)),
                  ),
                );
              }

              return _buildResultsContainer(
                child: ListView.builder(
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  itemCount: results.length.clamp(0, 5),
                  itemBuilder: (context, index) {
                    final loc = results[index];
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor:
                            getCategoryColor(loc.category).withValues(alpha: 0.2),
                        child: Icon(getCategoryIcon(loc.category),
                            color: getCategoryColor(loc.category), size: 20),
                      ),
                      title: Text(loc.name,
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text(loc.category,
                          style: const TextStyle(fontSize: 12)),
                      dense: true,
                      onTap: () {
                        _controller.text = loc.name;
                        setState(() => _showResults = false);
                        _focusNode.unfocus();
                        widget.onLocationSelected(loc);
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

  Widget _buildResultsContainer({required Widget child}) {
    return Container(
      margin: const EdgeInsets.only(top: 4),
      constraints: const BoxConstraints(maxHeight: 280),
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
