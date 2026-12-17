import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../models/animal_case_model.dart';
import '../models/user_model.dart';
import '../services/case_service.dart';
import '../services/location_service.dart';
import '../theme/app_theme.dart';
import '../widgets/paw_rescue_logo.dart';
import 'about_screen.dart';
import 'case_details_screen.dart';

class HomeScreen extends StatelessWidget {
  final UserModel user;
  final CaseRepository caseRepository;
  final LocationSnapshot userLocation;
  final ValueChanged<int> onNavigateTab;
  final Future<void> Function() onRefreshAll;

  const HomeScreen({
    super.key,
    required this.user,
    required this.caseRepository,
    required this.userLocation,
    required this.onNavigateTab,
    required this.onRefreshAll,
  });

  @override
  Widget build(BuildContext context) {
    final userPoint = LatLng(userLocation.latitude, userLocation.longitude);

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            PawRescueLogo(size: 30, borderRadius: 8, showShadow: false),
            SizedBox(width: 10),
            Text('Paw Rescue'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh Location & Cases',
            onPressed: onRefreshAll,
          ),
          IconButton(
            icon: const Icon(Icons.info_outline),
            tooltip: 'About Paw Rescue',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AboutScreen()),
              );
            },
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: caseRepository,
        builder: (context, _) {
          final cases = caseRepository.cases;
          final recentCases = cases.take(3).toList();

          return ResponsiveBody(
            child: RefreshIndicator(
              onRefresh: onRefreshAll,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Real-name greeting banner
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [AppTheme.primaryTeal, AppTheme.darkTeal],
                        ),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 28,
                            backgroundColor:
                                Colors.white.withValues(alpha: 0.2),
                            child: Text(
                              user.initials,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Welcome, ${user.fullName}',
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Ready to help stray and distressed animals nearby?',
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    color: Colors.white.withValues(alpha: 0.9),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Quick stats row
                    Row(
                      children: [
                        Expanded(
                          child: _SummaryStatCard(
                            icon: Icons.assignment_outlined,
                            iconColor: AppTheme.primaryTeal,
                            label: 'Your Reports',
                            value: user.totalReports.toString(),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _SummaryStatCard(
                            icon: Icons.pets_outlined,
                            iconColor: AppTheme.accentAmber,
                            label: 'Open Cases',
                            value: caseRepository.openCasesCount.toString(),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Current Location & Live Mini Map Card
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.red.shade50,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(
                                    Icons.location_on,
                                    color: Colors.red.shade600,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Current Location',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      Text(
                                        'Lat: ${userLocation.latitude.toStringAsFixed(4)}  |  Long: ${userLocation.longitude.toStringAsFixed(4)}',
                                        style: const TextStyle(
                                          fontSize: 13,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (userLocation.isLiveGps)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.green.shade50,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      'LIVE GPS',
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.green.shade800,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(14),
                              child: SizedBox(
                                height: 185,
                                child: FlutterMap(
                                  options: MapOptions(
                                    initialCenter: userPoint,
                                    initialZoom: 13.8,
                                    interactionOptions:
                                        const InteractionOptions(
                                      flags: InteractiveFlag.none,
                                    ),
                                    onTap: (_, _) => onNavigateTab(1),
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
                                          point: userPoint,
                                          width: 30,
                                          height: 30,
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
                                              size: 13,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                        ...cases.map(
                                          (item) => Marker(
                                            point: LatLng(
                                              item.latitude,
                                              item.longitude,
                                            ),
                                            width: 32,
                                            height: 32,
                                            child: Container(
                                              decoration: BoxDecoration(
                                                color: AnimalCase
                                                    .colorForCategory(
                                                  item.caseCategory,
                                                ),
                                                shape: BoxShape.circle,
                                                border: Border.all(
                                                  color: Colors.white,
                                                  width: 2,
                                                ),
                                              ),
                                              child: Icon(
                                                AnimalCase.iconForCategory(
                                                  item.caseCategory,
                                                ),
                                                size: 15,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            const Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: [
                                _MapLegendPill(
                                  icon: Icons.my_location,
                                  color: Colors.blue,
                                  label: 'Your Location',
                                ),
                                _MapLegendPill(
                                  icon: Icons.pets,
                                  color: AppTheme.primaryTeal,
                                  label: 'Animal Cases Nearby',
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                onPressed: () => onNavigateTab(1),
                                icon: const Icon(Icons.open_in_full, size: 17),
                                label: const Text('Open Full Rescue Map'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Quick Actions
                    Row(
                      children: [
                        Expanded(
                          child: _QuickActionTile(
                            icon: Icons.add_alert_outlined,
                            title: 'Report Animal',
                            subtitle: 'Submit a new case',
                            color: AppTheme.accentAmber,
                            onTap: () => onNavigateTab(2),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _QuickActionTile(
                            icon: Icons.map_outlined,
                            title: 'Rescue Map',
                            subtitle: '${cases.length} cases plotted',
                            color: AppTheme.primaryTeal,
                            onTap: () => onNavigateTab(1),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // Recent Animal Cases Nearby
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Recent Animal Cases Nearby',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        TextButton(
                          onPressed: () => onNavigateTab(1),
                          child: const Text('See All'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    if (recentCases.isEmpty)
                      const Card(
                        child: Padding(
                          padding: EdgeInsets.all(20),
                          child: Text(
                            'No animal cases reported yet. Tap Report to submit the first case.',
                            textAlign: TextAlign.center,
                          ),
                        ),
                      )
                    else
                      ...recentCases.map((item) {
                        final statusColor =
                            AnimalCase.colorForStatus(item.status);
                        final categoryColor =
                            AnimalCase.colorForCategory(item.caseCategory);
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Card(
                            clipBehavior: Clip.antiAlias,
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor:
                                    categoryColor.withValues(alpha: 0.14),
                                child: Icon(
                                  AnimalCase.iconForCategory(item.caseCategory),
                                  color: categoryColor,
                                  size: 20,
                                ),
                              ),
                              title: Text(
                                '${item.animalType} • ${item.caseCategory}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14.5,
                                ),
                              ),
                              subtitle: Text(
                                '${item.description}\n${item.formattedDateTime}',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              isThreeLine: true,
                              trailing: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: statusColor.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  item.status,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: statusColor,
                                  ),
                                ),
                              ),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        CaseDetailsScreen(animalCase: item),
                                  ),
                                );
                              },
                            ),
                          ),
                        );
                      }),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SummaryStatCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;

  const _SummaryStatCard({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MapLegendPill extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;

  const _MapLegendPill({
    required this.icon,
    required this.color,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: AppTheme.surfaceBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.cardBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              style:
                  const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(height: 10),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
