import 'dart:convert';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

class AnimalCase {
  final int caseId;
  final String userId;
  final String username;
  final String reporterName;
  final String animalType;
  final String caseCategory;
  final String description;
  final String? photoUrl;
  final String? photoBase64;
  final double latitude;
  final double longitude;
  final String status;
  final String userAgent;
  final DateTime reportedAt;

  const AnimalCase({
    required this.caseId,
    required this.userId,
    required this.username,
    required this.reporterName,
    required this.animalType,
    required this.caseCategory,
    required this.description,
    this.photoUrl,
    this.photoBase64,
    required this.latitude,
    required this.longitude,
    required this.status,
    required this.userAgent,
    required this.reportedAt,
  });

  static const List<String> animalTypes = [
    'Dog',
    'Cat',
    'Bird',
    'Wildlife',
    'Other',
  ];

  static const List<String> caseCategories = [
    'Injured Stray',
    'Abandoned Pet',
    'Trapped Animal',
    'Lost Pet',
    'Suspected Cruelty',
    'Wildlife in Distress',
  ];

  static const List<String> caseStatuses = [
    'New',
    'Rescue in Progress',
    'Rescued',
  ];

  Uint8List? get localPhotoBytes {
    if (photoBase64 == null || photoBase64!.isEmpty) return null;
    try {
      return base64Decode(photoBase64!);
    } catch (_) {
      return null;
    }
  }

  String get formattedDate {
    final d = reportedAt.day.toString().padLeft(2, '0');
    final m = reportedAt.month.toString().padLeft(2, '0');
    final y = reportedAt.year.toString();
    return '$d/$m/$y';
  }

  String get formattedTime {
    final h = reportedAt.hour.toString().padLeft(2, '0');
    final min = reportedAt.minute.toString().padLeft(2, '0');
    return '$h:$min';
  }

  String get formattedDateTime => '$formattedDate  $formattedTime';

  static IconData iconForCategory(String category) {
    final normalized = category.toLowerCase();
    if (normalized.contains('injured')) return Icons.medical_services_rounded;
    if (normalized.contains('abandoned')) return Icons.pets_rounded;
    if (normalized.contains('trapped')) return Icons.warning_amber_rounded;
    if (normalized.contains('lost')) return Icons.search_rounded;
    if (normalized.contains('cruelty')) return Icons.gavel_rounded;
    if (normalized.contains('wildlife')) return Icons.forest_rounded;
    return Icons.pets_rounded;
  }

  static Color colorForCategory(String category) {
    final normalized = category.toLowerCase();
    if (normalized.contains('injured')) return const Color(0xFFD32F2F);
    if (normalized.contains('abandoned')) return const Color(0xFFEF6C00);
    if (normalized.contains('trapped')) return const Color(0xFF7B1FA2);
    if (normalized.contains('lost')) return const Color(0xFF1976D2);
    if (normalized.contains('cruelty')) return const Color(0xFFB71C1C);
    if (normalized.contains('wildlife')) return const Color(0xFF2E7D32);
    return const Color(0xFF00796B);
  }

  static Color colorForStatus(String status) {
    switch (status) {
      case 'New':
        return const Color(0xFFD32F2F);
      case 'Rescue in Progress':
        return const Color(0xFFEF6C00);
      case 'Rescued':
        return const Color(0xFF2E7D32);
      default:
        return Colors.blueGrey;
    }
  }

  factory AnimalCase.fromJson(Map<String, dynamic> json) {
    final rawDate = (json['reported_at'] ?? '').toString();
    final parsedDate = DateTime.tryParse(rawDate.replaceFirst(' ', 'T')) ??
        DateTime.now();

    return AnimalCase(
      caseId: int.tryParse((json['case_id'] ?? 0).toString()) ?? 0,
      userId: (json['user_id'] ?? '').toString(),
      username: (json['username'] ?? '').toString(),
      reporterName:
          (json['reporter_name'] ?? json['username'] ?? 'Community Member')
              .toString(),
      animalType: (json['animal_type'] ?? 'Other').toString(),
      caseCategory: (json['case_category'] ?? 'Injured Stray').toString(),
      description: (json['description'] ?? '').toString(),
      photoUrl: json['photo_url'] != null &&
              json['photo_url'].toString().trim().isNotEmpty
          ? json['photo_url'].toString()
          : null,
      photoBase64: json['photo_base64'] != null &&
              json['photo_base64'].toString().trim().isNotEmpty
          ? json['photo_base64'].toString()
          : null,
      latitude: double.tryParse((json['latitude'] ?? 2.3115).toString()) ??
          2.3115,
      longitude: double.tryParse((json['longitude'] ?? 102.3218).toString()) ??
          102.3218,
      status: (json['status'] ?? 'New').toString(),
      userAgent: (json['user_agent'] ?? 'Unknown').toString(),
      reportedAt: parsedDate,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'case_id': caseId,
      'user_id': userId,
      'username': username,
      'reporter_name': reporterName,
      'animal_type': animalType,
      'case_category': caseCategory,
      'description': description,
      'photo_url': photoUrl,
      'photo_base64': photoBase64,
      'latitude': latitude,
      'longitude': longitude,
      'status': status,
      'user_agent': userAgent,
      'reported_at': reportedAt.toIso8601String(),
    };
  }
}
