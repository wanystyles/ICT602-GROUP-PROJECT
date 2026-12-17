import 'package:material_ui/material_ui.dart';

import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/case_service.dart';
import '../services/location_service.dart';
import '../theme/app_theme.dart';
import 'home_screen.dart';
import 'map_screen.dart';
import 'profile_screen.dart';
import 'report_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  final UserModel user;

  const MainNavigationScreen({super.key, required this.user});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  final CaseRepository _caseRepository = CaseRepository();

  late UserModel _currentUser;
  LocationSnapshot _userLocation = LocationSnapshot.fallback;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _currentUser = widget.user;
    _loadInitialData();
  }

  @override
  void dispose() {
    _caseRepository.dispose();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    await Future.wait([
      _refreshLocation(),
      _caseRepository.refreshCases(),
      _refreshProfileStats(),
    ]);
  }

  Future<void> _refreshLocation() async {
    final loc = await LocationService.getCurrentLocation();
    if (!mounted) return;
    setState(() => _userLocation = loc);
  }

  Future<void> _refreshProfileStats() async {
    final refreshed = await AuthService.refreshUserProfile(_currentUser);
    if (!mounted) return;
    setState(() => _currentUser = refreshed);
  }

  Future<void> _handleReportSubmitted() async {
    if (_caseRepository.isConnectedToServer) {
      await _refreshProfileStats();
    } else {
      final updated = UserModel(
        userId: _currentUser.userId,
        fullName: _currentUser.fullName,
        username: _currentUser.username,
        email: _currentUser.email,
        role: _currentUser.role,
        memberSince: _currentUser.memberSince,
        totalReports: _currentUser.totalReports + 1,
        animalsRescued: _currentUser.animalsRescued,
      );
      await AuthService.saveSession(updated);
      if (!mounted) return;
      setState(() => _currentUser = updated);
    }

    if (!mounted) return;
    setState(() => _selectedIndex = 1);
  }

  void _selectTab(int index) {
    if (index == _selectedIndex) return;
    setState(() => _selectedIndex = index);
    if (index == 1) {
      _caseRepository.refreshCases();
    } else if (index == 3) {
      _refreshProfileStats();
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(
        user: _currentUser,
        caseRepository: _caseRepository,
        userLocation: _userLocation,
        onNavigateTab: _selectTab,
        onRefreshAll: _loadInitialData,
      ),
      MapScreen(
        caseRepository: _caseRepository,
        userLocation: _userLocation,
        onRefreshLocation: _refreshLocation,
      ),
      ReportScreen(
        user: _currentUser,
        caseRepository: _caseRepository,
        userLocation: _userLocation,
        onRefreshLocation: _refreshLocation,
        onReportSubmitted: _handleReportSubmitted,
      ),
      ProfileScreen(
        user: _currentUser,
        isServerConnected: _caseRepository.isConnectedToServer,
        onServerConfigChanged: _loadInitialData,
      ),
    ];

    final isWideScreen = MediaQuery.sizeOf(context).width >= 720;

    if (isWideScreen) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: _selectedIndex,
              onDestinationSelected: _selectTab,
              labelType: NavigationRailLabelType.all,
              backgroundColor: Colors.white,
              indicatorColor: AppTheme.lightTeal,
              selectedIconTheme: const IconThemeData(
                color: AppTheme.primaryTeal,
              ),
              selectedLabelTextStyle: const TextStyle(
                color: AppTheme.primaryTeal,
                fontWeight: FontWeight.w700,
              ),
              destinations: const [
                NavigationRailDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home),
                  label: Text('Home'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.map_outlined),
                  selectedIcon: Icon(Icons.map),
                  label: Text('Map'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.add_circle_outline),
                  selectedIcon: Icon(Icons.add_circle),
                  label: Text('Report'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.person_outline),
                  selectedIcon: Icon(Icons.person),
                  label: Text('Profile'),
                ),
              ],
            ),
            const VerticalDivider(width: 1, thickness: 1),
            Expanded(
              child: IndexedStack(index: _selectedIndex, children: pages),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _selectTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.map_outlined),
            selectedIcon: Icon(Icons.map),
            label: 'Map',
          ),
          NavigationDestination(
            icon: Icon(Icons.add_circle_outline),
            selectedIcon: Icon(Icons.add_circle),
            label: 'Report',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
