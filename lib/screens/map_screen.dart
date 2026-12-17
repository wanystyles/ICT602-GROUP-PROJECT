import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../models/animal_case_model.dart';
import '../services/case_service.dart';
import '../services/location_service.dart';
import '../theme/app_theme.dart';
import 'case_details_screen.dart';

class MapScreen extends StatefulWidget {
  final CaseRepository caseRepository;
  final LocationSnapshot userLocation;
  final VoidCallback onRefreshLocation;

  const MapScreen({
    super.key,
    required this.caseRepository,
    required this.userLocation,
    required this.onRefreshLocation,
  });

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _mapController = MapController();

  String _selectedCategory = 'All';
  String _selectedStatus = 'All';
  AnimalCase? _selectedCase;

  List<AnimalCase> get _filteredCases {
    return widget.caseRepository.cases.where((item) {
      final matchesCategory = _selectedCategory == 'All' ||
          item.caseCategory == _selectedCategory;
      final matchesStatus =
          _selectedStatus == 'All' || item.status == _selectedStatus;
      return matchesCategory && matchesStatus;
    }).toList();
  }

  void _centerOnUser() {
    _mapController.move(
      LatLng(widget.userLocation.latitude, widget.userLocation.longitude),
      15.0,
    );
  }

  Future<void> _handleRefresh() async {
    widget.onRefreshLocation();
    await widget.caseRepository.refreshCases();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          widget.caseRepository.isConnectedToServer
              ? 'Rescue map synced with remote server.'
              : 'Map refreshed (${widget.caseRepository.cases.length} cases loaded).',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _openFilterSheet() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Filter Rescue Map',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Case Category',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: ['All', ...AnimalCase.caseCategories].map((cat) {
                      final selected = _selectedCategory == cat;
                      return ChoiceChip(
                        label: Text(cat),
                        selected: selected,
                        onSelected: (_) {
                          setSheetState(() => _selectedCategory = cat);
                          setState(() {
                            _selectedCategory = cat;
                            _selectedCase = null;
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Case Status',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: ['All', ...AnimalCase.caseStatuses].map((status) {
                      final selected = _selectedStatus == status;
                      return ChoiceChip(
                        label: Text(status),
                        selected: selected,
                        onSelected: (_) {
                          setSheetState(() => _selectedStatus = status);
                          setState(() {
                            _selectedStatus = status;
                            _selectedCase = null;
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            setSheetState(() {
                              _selectedCategory = 'All';
                              _selectedStatus = 'All';
                            });
                            setState(() {
                              _selectedCategory = 'All';
                              _selectedStatus = 'All';
                              _selectedCase = null;
                            });
                          },
                          child: const Text('Reset'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => Navigator.pop(sheetContext),
                          child: const Text('Apply'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _openLegendSheet() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Marker Legend',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              const Text(
                'Case Categories (Icon & Fill)',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
              ),
              const SizedBox(height: 8),
              ...AnimalCase.caseCategories.map((cat) {
                final color = AnimalCase.colorForCategory(cat);
                final icon = AnimalCase.iconForCategory(cat);
                return ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    radius: 16,
                    backgroundColor: color,
                    child: Icon(icon, color: Colors.white, size: 16),
                  ),
                  title: Text(cat),
                );
              }),
              const Divider(height: 20),
              const Text(
                'Case Status (Outer Ring)',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 12,
                runSpacing: 8,
                children: AnimalCase.caseStatuses.map((status) {
                  final color = AnimalCase.colorForStatus(status);
                  return Chip(
                    avatar: CircleAvatar(backgroundColor: color, radius: 7),
                    label: Text(status),
                  );
                }).toList(),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.caseRepository,
      builder: (context, _) {
        final filtered = _filteredCases;
        final userPoint = LatLng(
          widget.userLocation.latitude,
          widget.userLocation.longitude,
        );
        final hasActiveFilter =
            _selectedCategory != 'All' || _selectedStatus != 'All';

        return Scaffold(
          appBar: AppBar(
            title: const Text('Rescue Map'),
            actions: [
              IconButton(
                icon: const Icon(Icons.layers_outlined),
                tooltip: 'Marker Legend',
                onPressed: _openLegendSheet,
              ),
              IconButton(
                icon: Icon(
                  hasActiveFilter ? Icons.filter_alt : Icons.filter_alt_outlined,
                ),
                tooltip: 'Filter Cases',
                onPressed: _openFilterSheet,
              ),
              IconButton(
                icon: const Icon(Icons.refresh),
                tooltip: 'Refresh Map',
                onPressed: _handleRefresh,
              ),
            ],
          ),
          body: Stack(
            children: [
              // Interactive OpenStreetMap
              FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: userPoint,
                  initialZoom: 14.2,
                  onTap: (_, _) {
                    if (_selectedCase != null) {
                      setState(() => _selectedCase = null);
                    }
                  },
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.pawrescue.app',
                    tileProvider: NetworkTileProvider(silenceExceptions: true),
                  ),
                  MarkerLayer(
                    markers: [
                      // User's Current GPS Location Marker
                      Marker(
                        point: userPoint,
                        width: 44,
                        height: 44,
                        child: Tooltip(
                          message: 'Your Location',
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.blue.withValues(alpha: 0.22),
                              shape: BoxShape.circle,
                            ),
                            padding: const EdgeInsets.all(8),
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.blue.shade700,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 2.5,
                                ),
                              ),
                              child: const Icon(
                                Icons.my_location,
                                color: Colors.white,
                                size: 14,
                              ),
                            ),
                          ),
                        ),
                      ),

                      // Animal Case Markers (distinct icon per category + ring per status)
                      ...filtered.map((item) {
                        final isSelected = _selectedCase?.caseId == item.caseId;
                        final catColor =
                            AnimalCase.colorForCategory(item.caseCategory);
                        final statusColor =
                            AnimalCase.colorForStatus(item.status);
                        final icon =
                            AnimalCase.iconForCategory(item.caseCategory);

                        return Marker(
                          point: LatLng(item.latitude, item.longitude),
                          width: isSelected ? 52 : 44,
                          height: isSelected ? 52 : 44,
                          child: GestureDetector(
                            onTap: () {
                              setState(() => _selectedCase = item);
                              _mapController.move(
                                LatLng(item.latitude, item.longitude),
                                15.2,
                              );
                            },
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Container(
                                  width: isSelected ? 48 : 40,
                                  height: isSelected ? 48 : 40,
                                  decoration: BoxDecoration(
                                    color: catColor,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: statusColor,
                                      width: isSelected ? 4 : 3,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black
                                            .withValues(alpha: 0.28),
                                        blurRadius: 6,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Icon(
                                    icon,
                                    color: Colors.white,
                                    size: isSelected ? 22 : 18,
                                  ),
                                ),
                                Positioned(
                                  right: 0,
                                  top: 0,
                                  child: Container(
                                    width: 13,
                                    height: 13,
                                    decoration: BoxDecoration(
                                      color: statusColor,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.white,
                                        width: 1.8,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ],
              ),

              // Top Status & Count Banner
              Positioned(
                top: 12,
                left: 12,
                right: 12,
                child: Row(
                  children: [
                    Expanded(
                      child: Card(
                        elevation: 2,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 9,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                widget.caseRepository.isConnectedToServer
                                    ? Icons.cloud_done_outlined
                                    : Icons.cloud_off_outlined,
                                size: 18,
                                color: widget.caseRepository.isConnectedToServer
                                    ? Colors.green.shade700
                                    : Colors.orange.shade800,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  '${filtered.length} case(s) shown'
                                  '${hasActiveFilter ? ' (Filtered)' : ''}',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (widget.caseRepository.isLoading)
                                const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Recenter GPS FAB
              Positioned(
                right: 14,
                bottom: _selectedCase != null ? 190 : 78,
                child: FloatingActionButton.small(
                  heroTag: 'recenter_gps_fab',
                  backgroundColor: Colors.white,
                  foregroundColor: AppTheme.primaryTeal,
                  tooltip: 'Center on My Location',
                  onPressed: _centerOnUser,
                  child: const Icon(Icons.my_location),
                ),
              ),

              // Selected Case Preview Card OR Bottom Filter/Refresh Bar
              Positioned(
                left: 12,
                right: 12,
                bottom: 12,
                child: _selectedCase != null
                    ? _SelectedCaseCard(
                        animalCase: _selectedCase!,
                        onClose: () => setState(() => _selectedCase = null),
                        onViewDetails: () {
                          final selected = _selectedCase!;
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  CaseDetailsScreen(animalCase: selected),
                            ),
                          );
                        },
                      )
                    : Card(
                        elevation: 3,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: _openFilterSheet,
                                  icon: const Icon(Icons.filter_alt_outlined,
                                      size: 18),
                                  label: const Text('Filter'),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: _handleRefresh,
                                  icon: const Icon(Icons.refresh, size: 18),
                                  label: const Text('Refresh'),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SelectedCaseCard extends StatelessWidget {
  final AnimalCase animalCase;
  final VoidCallback onClose;
  final VoidCallback onViewDetails;

  const _SelectedCaseCard({
    required this.animalCase,
    required this.onClose,
    required this.onViewDetails,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = AnimalCase.colorForStatus(animalCase.status);
    final categoryColor = AnimalCase.colorForCategory(animalCase.caseCategory);

    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: categoryColor,
                  child: Icon(
                    AnimalCase.iconForCategory(animalCase.caseCategory),
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${animalCase.animalType} • ${animalCase.caseCategory}',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Reported by ${animalCase.reporterName} • ${animalCase.formattedDate}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, size: 20),
                  onPressed: onClose,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              animalCase.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13.5),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    animalCase.status,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: statusColor,
                    ),
                  ),
                ),
                const Spacer(),
                ElevatedButton.icon(
                  onPressed: onViewDetails,
                  icon: const Icon(Icons.visibility_outlined, size: 17),
                  label: const Text('View Details'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
