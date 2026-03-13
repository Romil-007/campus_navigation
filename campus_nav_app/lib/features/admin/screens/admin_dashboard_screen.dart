import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/location_provider.dart';
import '../../../core/providers/campus_provider.dart';
import '../../../core/providers/marker_request_provider.dart';
import '../../../core/models/campus_location.dart';
import '../../../core/models/marker_request.dart';
import '../../../core/utils/constants.dart';
import '../../../core/utils/helpers.dart';
import '../widgets/location_form_dialog.dart';

/// Dashboard — adapts based on role: admin, marker, or regular user.
class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _selectedNavIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      final campusId = auth.isMarker ? auth.campusId : null;
      context.read<LocationProvider>().loadLocations(campusId: campusId);
      context.read<CampusProvider>().loadCampuses();
      context
          .read<MarkerRequestProvider>()
          .loadRequests(auth.token);
    });
  }

  void _handleLogout() {
    context.read<AuthProvider>().logout();
    context.go('/admin/login');
  }

  List<NavigationRailDestination> _getNavDestinations(AuthProvider auth) {
    final destinations = <NavigationRailDestination>[
      const NavigationRailDestination(
          icon: Icon(Icons.dashboard), label: Text('Overview')),
    ];
    if (auth.isAdmin || auth.isMarker) {
      destinations.add(const NavigationRailDestination(
          icon: Icon(Icons.location_on), label: Text('Locations')));
    }
    if (auth.isAdmin) {
      destinations.add(const NavigationRailDestination(
          icon: Icon(Icons.how_to_reg), label: Text('Requests')));
    }
    if (auth.isUser) {
      destinations.add(const NavigationRailDestination(
          icon: Icon(Icons.add_location_alt), label: Text('Request Access')));
    }
    return destinations;
  }

  List<NavigationDestination> _getBottomNavDestinations(AuthProvider auth) {
    final destinations = <NavigationDestination>[
      const NavigationDestination(
          icon: Icon(Icons.dashboard), label: 'Overview'),
    ];
    if (auth.isAdmin || auth.isMarker) {
      destinations.add(const NavigationDestination(
          icon: Icon(Icons.location_on), label: 'Locations'));
    }
    if (auth.isAdmin) {
      destinations.add(const NavigationDestination(
          icon: Icon(Icons.how_to_reg), label: 'Requests'));
    }
    if (auth.isUser) {
      destinations.add(const NavigationDestination(
          icon: Icon(Icons.add_location_alt), label: 'Request Access'));
    }
    return destinations;
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 800;
    final auth = context.watch<AuthProvider>();
    final navDests = _getNavDestinations(auth);
    final bottomDests = _getBottomNavDestinations(auth);

    // Clamp index
    if (_selectedNavIndex >= navDests.length) {
      _selectedNavIndex = 0;
    }

    String title = 'Dashboard';
    if (auth.isAdmin) title = 'Admin Dashboard';
    if (auth.isMarker) title = 'Marker Dashboard';

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(auth.admin?.name ?? '',
                      style: const TextStyle(fontSize: 14)),
                  Text(auth.role.toUpperCase(),
                      style: TextStyle(
                          fontSize: 10, color: Colors.grey.shade400)),
                ],
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.map),
            tooltip: 'View Map',
            onPressed: () => context.go('/'),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: _handleLogout,
          ),
        ],
      ),
      body: isWide
          ? Row(
              children: [
                NavigationRail(
                  selectedIndex: _selectedNavIndex,
                  onDestinationSelected: (i) =>
                      setState(() => _selectedNavIndex = i),
                  labelType: NavigationRailLabelType.all,
                  destinations: navDests,
                ),
                const VerticalDivider(thickness: 1, width: 1),
                Expanded(child: _buildContent(auth)),
              ],
            )
          : _buildContent(auth),
      bottomNavigationBar: isWide
          ? null
          : NavigationBar(
              selectedIndex: _selectedNavIndex,
              onDestinationSelected: (i) =>
                  setState(() => _selectedNavIndex = i),
              destinations: bottomDests,
            ),
    );
  }

  Widget _buildContent(AuthProvider auth) {
    // Build ordered content list based on role
    final pages = <Widget>[_buildOverview()];
    if (auth.isAdmin || auth.isMarker) pages.add(_buildLocationsManager());
    if (auth.isAdmin) pages.add(_buildRequestsManager());
    if (auth.isUser) pages.add(_buildRequestMarkerAccess());

    final idx = _selectedNavIndex.clamp(0, pages.length - 1);
    return pages[idx];
  }

  // ── Overview ──────────────────────────────────────────────────────────────
  Widget _buildOverview() {
    final auth = context.watch<AuthProvider>();
    return Consumer<LocationProvider>(
      builder: (context, locProvider, _) {
        final locations = locProvider.locations;
        final categoryCounts = <String, int>{};
        for (final loc in locations) {
          categoryCounts[loc.category] =
              (categoryCounts[loc.category] ?? 0) + 1;
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome message for regular users
              if (auth.isUser) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  margin: const EdgeInsets.only(bottom: 24),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.blue.shade200),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Welcome, ${auth.admin?.name ?? "User"}!',
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      const Text(
                        'You are a regular user. To add/edit markers on a campus, '
                        'go to "Request Access" tab and request marker access for your campus. '
                        'An admin will review and approve your request.',
                      ),
                    ],
                  ),
                ),
              ],

              Text('Campus Overview',
                  style: Theme.of(context)
                      .textTheme
                      .headlineMedium
                      ?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 24),

              LayoutBuilder(
                builder: (context, constraints) {
                  final crossCount = constraints.maxWidth > 600 ? 4 : 2;
                  return GridView.count(
                    crossAxisCount: crossCount,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 1.5,
                    children: [
                      _buildStatCard('Total Locations', '${locations.length}',
                          Icons.place, Colors.blue),
                      _buildStatCard('Categories',
                          '${categoryCounts.length}', Icons.category, Colors.purple),
                      _buildStatCard('Academic',
                          '${categoryCounts['academic'] ?? 0}', Icons.school, Colors.orange),
                      _buildStatCard(
                          'Facilities',
                          '${categoryCounts.entries.where((e) => e.key != 'academic').fold(0, (sum, e) => sum + e.value)}',
                          Icons.business, Colors.green),
                    ],
                  );
                },
              ),

              const SizedBox(height: 32),
              Text('Locations by Category',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),
              ...categoryCounts.entries.map((entry) {
                final color = getCategoryColor(entry.key);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Icon(getCategoryIcon(entry.key), color: color, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          AppConstants.categoryLabels[entry.key] ?? entry.key,
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text('${entry.value}',
                            style: TextStyle(
                                fontWeight: FontWeight.bold, color: color)),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatCard(
      String label, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 28, color: color),
            const SizedBox(height: 8),
            Text(value,
                style: TextStyle(
                    fontSize: 24, fontWeight: FontWeight.bold, color: color)),
            Text(label,
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
          ],
        ),
      ),
    );
  }

  // ── Locations Manager (admin + marker) ────────────────────────────────────
  Widget _buildLocationsManager() {
    final auth = context.watch<AuthProvider>();
    return Consumer<LocationProvider>(
      builder: (context, locProvider, _) {
        if (locProvider.isLoading && locProvider.locations.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Text('Manage Locations (${locProvider.locations.length})',
                      style: Theme.of(context).textTheme.titleLarge),
                  const Spacer(),
                  ElevatedButton.icon(
                    onPressed: () => _showLocationForm(null),
                    icon: const Icon(Icons.add),
                    label: const Text('Add Location'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: locProvider.locations.isEmpty
                  ? const Center(child: Text('No locations yet.'))
                  : ListView.builder(
                      itemCount: locProvider.locations.length,
                      itemBuilder: (context, index) {
                        final loc = locProvider.locations[index];
                        return _buildLocationRow(
                            loc, auth.token, locProvider);
                      },
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildLocationRow(
      CampusLocation loc, String token, LocationProvider locProvider) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor:
              getCategoryColor(loc.category).withValues(alpha: 0.2),
          child: Icon(getCategoryIcon(loc.category),
              color: getCategoryColor(loc.category)),
        ),
        title: Text(loc.name,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(
          '${AppConstants.categoryLabels[loc.category] ?? loc.category} • '
          '${loc.latitude.toStringAsFixed(4)}, ${loc.longitude.toStringAsFixed(4)}',
          style: const TextStyle(fontSize: 12),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.blue),
              tooltip: 'Edit',
              onPressed: () => _showLocationForm(loc),
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              tooltip: 'Delete',
              onPressed: () => _confirmDelete(loc, locProvider),
            ),
          ],
        ),
      ),
    );
  }

  void _showLocationForm(CampusLocation? location) {
    final auth = context.read<AuthProvider>();
    showDialog(
      context: context,
      builder: (_) => LocationFormDialog(
        location: location,
        campusId: auth.isMarker ? auth.campusId : null,
      ),
    );
  }

  void _confirmDelete(CampusLocation loc, LocationProvider locProvider) {
    final token = context.read<AuthProvider>().token;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Location'),
        content: Text('Are you sure you want to delete "${loc.name}"?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              locProvider.deleteLocation(loc.id, token);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text('${loc.name} deleted')));
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  // ── Requests Manager (admin only) ─────────────────────────────────────────
  Widget _buildRequestsManager() {
    final auth = context.watch<AuthProvider>();
    return Consumer<MarkerRequestProvider>(
      builder: (context, reqProvider, _) {
        if (reqProvider.isLoading && reqProvider.requests.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        final pending = reqProvider.pendingRequests;
        final others = reqProvider.requests.where((r) => !r.isPending).toList();

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text('Marker Access Requests',
                      style: Theme.of(context).textTheme.titleLarge),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.refresh),
                    onPressed: () =>
                        reqProvider.loadRequests(auth.token),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              if (pending.isEmpty && others.isEmpty)
                const Center(
                    child: Padding(
                  padding: EdgeInsets.all(32),
                  child: Text('No marker requests yet.',
                      style: TextStyle(color: Colors.grey)),
                )),

              if (pending.isNotEmpty) ...[
                Text('Pending (${pending.length})',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 8),
                ...pending.map((r) => _buildRequestCard(r, auth.token, reqProvider)),
                const SizedBox(height: 24),
              ],

              if (others.isNotEmpty) ...[
                Text('History (${others.length})',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 8),
                ...others.map((r) => _buildRequestCard(r, auth.token, reqProvider)),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildRequestCard(
      MarkerRequest req, String token, MarkerRequestProvider provider) {
    final statusColor = req.isPending
        ? Colors.orange
        : req.isApproved
            ? Colors.green
            : Colors.red;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: statusColor.withValues(alpha: 0.15),
                  child: Icon(Icons.person, color: statusColor),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(req.userName.isNotEmpty ? req.userName : 'User',
                          style:
                              const TextStyle(fontWeight: FontWeight.bold)),
                      Text(req.userEmail,
                          style: TextStyle(
                              fontSize: 12, color: Colors.grey.shade600)),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: statusColor),
                  ),
                  child: Text(req.status.toUpperCase(),
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: statusColor)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.school, size: 16, color: Colors.blue),
                const SizedBox(width: 6),
                Text('Campus: ${req.campusName.isNotEmpty ? req.campusName : req.campusId}',
                    style: const TextStyle(fontSize: 13)),
              ],
            ),
            if (req.message.isNotEmpty) ...[
              const SizedBox(height: 6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.message, size: 16, color: Colors.grey),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text('"${req.message}"',
                        style: TextStyle(
                            fontSize: 13,
                            fontStyle: FontStyle.italic,
                            color: Colors.grey.shade700)),
                  ),
                ],
              ),
            ],
            if (req.isPending) ...[
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton.icon(
                    onPressed: () async {
                      final ok = await provider.rejectRequest(req.id, token);
                      if (ok && mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Request rejected')));
                      }
                    },
                    icon: const Icon(Icons.close, size: 18),
                    label: const Text('Reject'),
                    style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: () async {
                      final ok = await provider.approveRequest(req.id, token);
                      if (ok && mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text('Approved! User is now a marker.')));
                      }
                    },
                    icon: const Icon(Icons.check, size: 18),
                    label: const Text('Approve'),
                    style:
                        ElevatedButton.styleFrom(backgroundColor: Colors.green),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ── Request Marker Access (regular user) ──────────────────────────────────
  Widget _buildRequestMarkerAccess() {
    final auth = context.watch<AuthProvider>();
    return Consumer2<CampusProvider, MarkerRequestProvider>(
      builder: (context, campusProvider, reqProvider, _) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Request Marker Access',
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(
                'Select a campus and submit a request. An admin will review it. '
                'Once approved, you can add and edit markers on that campus.',
                style: TextStyle(color: Colors.grey.shade600),
              ),
              const SizedBox(height: 24),

              _MarkerRequestForm(
                campuses: campusProvider.campuses,
                token: auth.token,
                provider: reqProvider,
              ),

              const SizedBox(height: 32),

              // Show user's own requests
              Text('Your Requests',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              if (reqProvider.requests.isEmpty)
                const Text('No requests yet.',
                    style: TextStyle(color: Colors.grey))
              else
                ...reqProvider.requests.map((r) {
                  final statusColor = r.isPending
                      ? Colors.orange
                      : r.isApproved
                          ? Colors.green
                          : Colors.red;
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: statusColor.withValues(alpha: 0.15),
                        child: Icon(
                          r.isPending
                              ? Icons.hourglass_top
                              : r.isApproved
                                  ? Icons.check_circle
                                  : Icons.cancel,
                          color: statusColor,
                        ),
                      ),
                      title: Text(r.campusName.isNotEmpty
                          ? r.campusName
                          : 'Campus'),
                      subtitle: Text(r.status.toUpperCase(),
                          style: TextStyle(
                              color: statusColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 12)),
                      trailing: r.isApproved
                          ? const Icon(Icons.check, color: Colors.green)
                          : null,
                    ),
                  );
                }),
            ],
          ),
        );
      },
    );
  }
}

/// Form widget for submitting a marker request.
class _MarkerRequestForm extends StatefulWidget {
  final List campuses;
  final String token;
  final MarkerRequestProvider provider;

  const _MarkerRequestForm({
    required this.campuses,
    required this.token,
    required this.provider,
  });

  @override
  State<_MarkerRequestForm> createState() => _MarkerRequestFormState();
}

class _MarkerRequestFormState extends State<_MarkerRequestForm> {
  String? _selectedCampusId;
  final _messageController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Success / Error messages
            if (widget.provider.successMessage != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.green.shade200),
                ),
                child: Text(widget.provider.successMessage!,
                    style: TextStyle(color: Colors.green.shade700)),
              ),
            if (widget.provider.error != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: Text(widget.provider.error!,
                    style: TextStyle(color: Colors.red.shade700)),
              ),

            DropdownButtonFormField<String>(
              initialValue: _selectedCampusId,
              decoration: const InputDecoration(
                labelText: 'Select Campus',
                prefixIcon: Icon(Icons.school),
              ),
              items: widget.campuses
                  .map((c) => DropdownMenuItem<String>(
                        value: c.id,
                        child: Text(c.name),
                      ))
                  .toList(),
              onChanged: (v) => setState(() => _selectedCampusId = v),
            ),
            const SizedBox(height: 16),

            TextField(
              controller: _messageController,
              decoration: const InputDecoration(
                labelText: 'Why do you need access? (optional)',
                hintText: 'e.g. I am a student at this campus...',
                prefixIcon: Icon(Icons.message),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: widget.provider.isLoading || _selectedCampusId == null
                    ? null
                    : () async {
                        widget.provider.clearMessages();
                        await widget.provider.submitRequest(
                          _selectedCampusId!,
                          _messageController.text.trim(),
                          widget.token,
                        );
                        if (widget.provider.successMessage != null) {
                          _messageController.clear();
                          setState(() => _selectedCampusId = null);
                          // Reload requests to show the new one
                          widget.provider.loadRequests(widget.token);
                        }
                      },
                icon: widget.provider.isLoading
                    ? const SizedBox(
                        width: 18, height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.send),
                label: const Text('Submit Request'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }
}
