import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../config/api_config.dart';
import '../models/animal_case_model.dart';
import '../models/user_model.dart';

class CaseSubmitResult {
  final bool success;
  final bool syncedToServer;
  final AnimalCase? createdCase;
  final String message;

  const CaseSubmitResult({
    required this.success,
    required this.syncedToServer,
    this.createdCase,
    required this.message,
  });
}

/// Manages fetching and submitting animal rescue cases against the PHP + MySQL API,
/// with automatic local fallback so the app remains fully usable offline.
class CaseRepository extends ChangeNotifier {
  static const String _localCasesKey = 'paw_rescue_offline_cases_v1';

  List<AnimalCase> _cases = [];
  bool _isLoading = false;
  bool _isConnectedToServer = false;
  String? _statusMessage;

  List<AnimalCase> get cases => List.unmodifiable(_cases);
  bool get isLoading => _isLoading;
  bool get isConnectedToServer => _isConnectedToServer;
  String? get statusMessage => _statusMessage;

  int get openCasesCount =>
      _cases.where((c) => c.status != 'Rescued').length;

  int get rescuedCasesCount =>
      _cases.where((c) => c.status == 'Rescued').length;

  Future<void> refreshCases() async {
    _isLoading = true;
    notifyListeners();

    try {
      final url = await ApiConfig.endpoint('get_cases.php');
      final response = await http
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 4));

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body) as Map<String, dynamic>;
        if (decoded['status'] == 'success' && decoded['cases'] is List) {
          final remoteList = (decoded['cases'] as List<dynamic>)
              .map((item) => AnimalCase.fromJson(item as Map<String, dynamic>))
              .toList();
          _cases = remoteList;
          _isConnectedToServer = true;
          _statusMessage = 'Synced with remote server';
          _isLoading = false;
          notifyListeners();
          return;
        }
      }
    } catch (_) {
      // Server unreachable; fall back to local cases cleanly.
    }

    _cases = await _loadLocalCases();
    _isConnectedToServer = false;
    _statusMessage = 'Offline demo mode (start PHP/XAMPP server to sync)';
    _isLoading = false;
    notifyListeners();
  }

  Future<CaseSubmitResult> submitReport({
    required UserModel user,
    required String animalType,
    required String caseCategory,
    required String description,
    required double latitude,
    required double longitude,
    required DateTime reportedAt,
    Uint8List? photoBytes,
    String? photoFileName,
  }) async {
    final userAgent = ApiConfig.clientUserAgent;
    final photoBase64 =
        photoBytes != null && photoBytes.isNotEmpty ? base64Encode(photoBytes) : null;

    // 1. Try submitting to the remote PHP + MySQL server first
    try {
      final url = await ApiConfig.endpoint('create_case.php');
      final payload = <String, dynamic>{
        'user_id': user.userId,
        'username': user.username,
        'reporter_name': user.fullName,
        'animal_type': animalType,
        'case_category': caseCategory,
        'description': description.trim(),
        'latitude': latitude,
        'longitude': longitude,
        'status': 'New',
        'user_agent': userAgent,
        'reported_at': reportedAt.toIso8601String(),
        'photo_base64': ?photoBase64,
        'photo_filename': ?photoFileName,
      };

      final response = await http
          .post(
            Uri.parse(url),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(payload),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200 || response.statusCode == 201) {
        final decoded = jsonDecode(response.body) as Map<String, dynamic>;
        if (decoded['status'] == 'success' && decoded['case'] != null) {
          final created =
              AnimalCase.fromJson(decoded['case'] as Map<String, dynamic>);
          _isConnectedToServer = true;
          await refreshCases();
          return CaseSubmitResult(
            success: true,
            syncedToServer: true,
            createdCase: created,
            message: 'Report submitted and saved to the remote server!',
          );
        }
      }
    } catch (_) {
      // Server unreachable; store locally so demo flow still works seamlessly.
    }

    // 2. Fallback: save locally in SharedPreferences
    final localCases = await _loadLocalCases();
    final nextId = localCases.isEmpty
        ? 201
        : (localCases.map((e) => e.caseId).reduce((a, b) => a > b ? a : b) + 1);

    final newCase = AnimalCase(
      caseId: nextId,
      userId: user.userId,
      username: user.username,
      reporterName: user.fullName,
      animalType: animalType,
      caseCategory: caseCategory,
      description: description.trim(),
      photoBase64: photoBase64,
      latitude: latitude,
      longitude: longitude,
      status: 'New',
      userAgent: userAgent,
      reportedAt: reportedAt,
    );

    final updatedList = [newCase, ...localCases];
    await _saveLocalCases(updatedList);
    _cases = updatedList;
    _isConnectedToServer = false;
    notifyListeners();

    return CaseSubmitResult(
      success: true,
      syncedToServer: false,
      createdCase: newCase,
      message:
          'Report saved locally (Offline Demo). Start the PHP server to sync to MySQL.',
    );
  }

  Future<List<AnimalCase>> _loadLocalCases() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_localCasesKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        final list = jsonDecode(raw) as List<dynamic>;
        return list
            .map((e) => AnimalCase.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {
        // Fall through to default seed data
      }
    }

    final seeded = _defaultSeedCases();
    await _saveLocalCases(seeded);
    return seeded;
  }

  Future<void> _saveLocalCases(List<AnimalCase> list) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _localCasesKey,
      jsonEncode(list.map((e) => e.toJson()).toList()),
    );
  }

  static List<AnimalCase> _defaultSeedCases() {
    return [
      AnimalCase(
        caseId: 101,
        userId: '101',
        username: 'idayati',
        reporterName: 'Idayati Mazlan',
        animalType: 'Dog',
        caseCategory: 'Injured Stray',
        description:
            'Stray brown dog with an injured front left leg resting near the main market entrance. Needs urgent veterinary attention.',
        latitude: 2.3115,
        longitude: 102.3218,
        status: 'Rescue in Progress',
        userAgent: 'Android 15 (Flutter)',
        reportedAt: DateTime(2026, 12, 14, 9, 30),
      ),
      AnimalCase(
        caseId: 102,
        userId: '102',
        username: 'ahmad',
        reporterName: 'Ahmad Faizal',
        animalType: 'Cat',
        caseCategory: 'Trapped Animal',
        description:
            'Small tabby kitten trapped inside a roadside storm drain behind the commercial shoplots.',
        latitude: 2.3148,
        longitude: 102.3254,
        status: 'New',
        userAgent: 'Android 14 (Flutter)',
        reportedAt: DateTime(2026, 12, 15, 14, 15),
      ),
      AnimalCase(
        caseId: 103,
        userId: '101',
        username: 'idayati',
        reporterName: 'Idayati Mazlan',
        animalType: 'Cat',
        caseCategory: 'Abandoned Pet',
        description:
            'Cardboard box containing three young domestic kittens left outside the community hall.',
        latitude: 2.3082,
        longitude: 102.3189,
        status: 'Rescued',
        userAgent: 'Android 15 (Flutter)',
        reportedAt: DateTime(2026, 12, 12, 18, 45),
      ),
      AnimalCase(
        caseId: 104,
        userId: '102',
        username: 'ahmad',
        reporterName: 'Ahmad Faizal',
        animalType: 'Bird',
        caseCategory: 'Wildlife in Distress',
        description:
            'Injured owl unable to fly near the park walking trail; wing appears bruised.',
        latitude: 2.3169,
        longitude: 102.3172,
        status: 'New',
        userAgent: 'Chrome Web (Flutter)',
        reportedAt: DateTime(2026, 12, 15, 11, 5),
      ),
      AnimalCase(
        caseId: 105,
        userId: '101',
        username: 'idayati',
        reporterName: 'Idayati Mazlan',
        animalType: 'Dog',
        caseCategory: 'Lost Pet',
        description:
            'Friendly golden mixed-breed dog wearing a red collar wandering near the campus bus stop.',
        latitude: 2.3095,
        longitude: 102.3265,
        status: 'Rescued',
        userAgent: 'Android 15 (Flutter)',
        reportedAt: DateTime(2026, 12, 11, 16, 20),
      ),
    ];
  }
}
