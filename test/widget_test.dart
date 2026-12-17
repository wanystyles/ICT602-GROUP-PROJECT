import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:paw_rescue/main.dart';
import 'package:paw_rescue/screens/about_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
      'End-to-end flow: Login, Home, Case Details, Map, Report submission, Profile, About, and Logout',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const PawRescueApp());
    await tester.pumpAndSettle();

    // 1. Login Screen renders in English
    expect(find.text('PAW RESCUE'), findsOneWidget);
    expect(find.text('LOGIN'), findsOneWidget);

    final demoChip = find.text('Idayati Mazlan (@idayati)');
    await tester.ensureVisible(demoChip);
    await tester.tap(demoChip);
    await tester.pump();

    final loginButton = find.text('LOGIN');
    await tester.ensureVisible(loginButton);
    await tester.tap(loginButton);
    await tester.pumpAndSettle();

    // 2. Home Screen greets user by real name and displays live location + cases
    expect(find.text('Welcome, Idayati Mazlan'), findsOneWidget);
    expect(find.text('Current Location'), findsOneWidget);
    expect(find.text('Recent Animal Cases Nearby'), findsOneWidget);

    // 3. Navigate to Map tab
    await tester.tap(find.text('Map'));
    await tester.pumpAndSettle();
    expect(find.text('Rescue Map'), findsOneWidget);
    expect(find.textContaining('case(s) shown'), findsOneWidget);

    // 4. Navigate to Report tab and submit a new animal case
    await tester.tap(find.text('Report'));
    await tester.pumpAndSettle();
    expect(find.text('Report Animal'), findsOneWidget);
    expect(find.text('Reporting as Idayati Mazlan'), findsOneWidget);
    expect(find.text('Automatic GPS & Timestamp'), findsOneWidget);

    await tester.enterText(
      find.byType(TextFormField),
      'Injured stray cat found near the bus terminal needing medical help.',
    );
    final submitButton = find.text('SUBMIT REPORT');
    await tester.ensureVisible(submitButton);
    await tester.tap(submitButton);
    await tester.pumpAndSettle();

    // After submission, automatically navigates to Rescue Map with new case added
    expect(find.text('Rescue Map'), findsOneWidget);
    expect(find.text('6 case(s) shown'), findsOneWidget);

    // 5. Navigate to Profile tab (Total Reports incremented from 15 -> 16)
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Idayati Mazlan'), findsWidgets);
    expect(find.text('@idayati'), findsOneWidget);
    expect(find.text('16'), findsWidgets);
    expect(find.text('12'), findsWidgets);

    // 6. Open About Screen and verify copyright & GitHub URL
    final aboutTile = find.text('About Paw Rescue');
    await tester.ensureVisible(aboutTile);
    await tester.tap(aboutTile);
    await tester.pumpAndSettle();
    expect(find.text(AboutScreen.githubUrl), findsOneWidget);
    expect(find.text('Copyright Notice'), findsOneWidget);

    // Return to Profile, wait for earlier SnackBar to dismiss, and log out
    await tester.pageBack();
    await tester.pumpAndSettle(const Duration(seconds: 4));

    final logoutButton = find.text('LOGOUT');
    await tester.ensureVisible(logoutButton);
    await tester.tap(logoutButton);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Log Out').last);
    await tester.pumpAndSettle();

    // Returned to Login Screen
    expect(find.text('LOGIN'), findsOneWidget);
  });

  testWidgets('Maintains login session across app restarts',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const PawRescueApp());
    await tester.pumpAndSettle();

    final demoChip = find.text('Ahmad Faizal (@ahmad)');
    await tester.ensureVisible(demoChip);
    await tester.tap(demoChip);
    await tester.pump();

    final loginButton = find.text('LOGIN');
    await tester.ensureVisible(loginButton);
    await tester.tap(loginButton);
    await tester.pumpAndSettle();
    expect(find.text('Welcome, Ahmad Faizal'), findsOneWidget);

    // Restart widget tree
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(const PawRescueApp());
    await tester.pumpAndSettle();

    expect(find.text('Welcome, Ahmad Faizal'), findsOneWidget);
  });
}
