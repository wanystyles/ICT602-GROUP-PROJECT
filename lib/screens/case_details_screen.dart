import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../models/animal_case_model.dart';
import '../theme/app_theme.dart';

class CaseDetailsScreen extends StatelessWidget {
  final AnimalCase animalCase;

  const CaseDetailsScreen({super.key, required this.animalCase});

  @override
  Widget build(BuildContext context) {
    final statusColor = AnimalCase.colorForStatus(animalCase.status);
    final categoryColor = AnimalCase.colorForCategory(animalCase.caseCategory);
    final categoryIcon = AnimalCase.iconForCategory(animalCase.caseCategory);
    final localBytes = animalCase.localPhotoBytes;
    final location = LatLng(animalCase.latitude, animalCase.longitude);

    return Scaffold(
      appBar: AppBar(
        title: Text('Case #${animalCase.caseId} Details'),
      ),
      body: ResponsiveBody(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Photo Evidence Card
              Card(
                clipBehavior: Clip.antiAlias,
                child: SizedBox(
                  height: 230,
                  width: double.infinity,
                  child: localBytes != null
                      ? Image.memory(localBytes, fit: BoxFit.cover)
                      : (animalCase.photoUrl != null
                          ? Image.network(
                              animalCase.photoUrl!,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => _NoPhotoBanner(
                                icon: categoryIcon,
                                color: categoryColor,
                              ),
                            )
                          : _NoPhotoBanner(
                              icon: categoryIcon,
                              color: categoryColor,
                            )),
                ),
              ),
              const SizedBox(height: 16),

              // Header with Category & Status Badges
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: categoryColor.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(categoryIcon,
                                    size: 16, color: categoryColor),
                                const SizedBox(width: 6),
                                Text(
                                  animalCase.caseCategory,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: categoryColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: statusColor.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              animalCase.status,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: statusColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        '${animalCase.animalType} — ${animalCase.caseCategory}',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Description',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        animalCase.description,
                        style: const TextStyle(fontSize: 15, height: 1.45),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Structured Metadata Card
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.pets, color: AppTheme.primaryTeal),
                      title: const Text('Animal Type'),
                      subtitle: Text(animalCase.animalType),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.category_outlined,
                          color: AppTheme.primaryTeal),
                      title: const Text('Category'),
                      subtitle: Text(animalCase.caseCategory),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.person_outline,
                          color: AppTheme.primaryTeal),
                      title: const Text('Reported By'),
                      subtitle: Text(
                        '${animalCase.reporterName} (@${animalCase.username})',
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.flag_outlined,
                          color: AppTheme.primaryTeal),
                      title: const Text('Status'),
                      subtitle: Text(
                        animalCase.status,
                        style: TextStyle(
                          color: statusColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.schedule,
                          color: AppTheme.primaryTeal),
                      title: const Text('Date & Time'),
                      subtitle: Text(animalCase.formattedDateTime),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.location_on_outlined,
                          color: Colors.red),
                      title: const Text('GPS Location'),
                      subtitle: Text(
                        '${animalCase.latitude.toStringAsFixed(5)}, '
                        '${animalCase.longitude.toStringAsFixed(5)}',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Location Pin Map Preview
              Card(
                clipBehavior: Clip.antiAlias,
                child: SizedBox(
                  height: 185,
                  child: FlutterMap(
                    options: MapOptions(
                      initialCenter: location,
                      initialZoom: 15.5,
                      interactionOptions: const InteractionOptions(
                        flags: InteractiveFlag.pinchZoom | InteractiveFlag.drag,
                      ),
                    ),
                    children: [
                      TileLayer(
                        urlTemplate:
                            'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.pawrescue.app',
                        tileProvider: NetworkTileProvider(
                          silenceExceptions: true,
                        ),
                      ),
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: location,
                            width: 44,
                            height: 44,
                            child: Container(
                              decoration: BoxDecoration(
                                color: categoryColor,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 3,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.25),
                                    blurRadius: 6,
                                  ),
                                ],
                              ),
                              child: Icon(
                                categoryIcon,
                                color: Colors.white,
                                size: 22,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NoPhotoBanner extends StatelessWidget {
  final IconData icon;
  final Color color;

  const _NoPhotoBanner({required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: color.withValues(alpha: 0.08),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 54, color: color.withValues(alpha: 0.65)),
          const SizedBox(height: 8),
          Text(
            'No supporting photo attached',
            style: TextStyle(
              color: Colors.grey.shade700,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
