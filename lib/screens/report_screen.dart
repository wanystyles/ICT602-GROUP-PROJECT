import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../config/api_config.dart';
import '../models/animal_case_model.dart';
import '../models/user_model.dart';
import '../services/case_service.dart';
import '../services/location_service.dart';
import '../theme/app_theme.dart';

class ReportScreen extends StatefulWidget {
  final UserModel user;
  final CaseRepository caseRepository;
  final LocationSnapshot userLocation;
  final Future<void> Function() onRefreshLocation;
  final VoidCallback onReportSubmitted;

  const ReportScreen({
    super.key,
    required this.user,
    required this.caseRepository,
    required this.userLocation,
    required this.onRefreshLocation,
    required this.onReportSubmitted,
  });

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  String _animalType = AnimalCase.animalTypes.first;
  String _caseCategory = AnimalCase.caseCategories.first;
  Uint8List? _photoBytes;
  String? _photoFileName;
  bool _isSubmitting = false;
  bool _isRefreshingGps = false;
  DateTime _currentTimestamp = DateTime.now();

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  String get _formattedDate {
    final d = _currentTimestamp.day.toString().padLeft(2, '0');
    final m = _currentTimestamp.month.toString().padLeft(2, '0');
    final y = _currentTimestamp.year.toString();
    return '$d/$m/$y';
  }

  String get _formattedTime {
    final h = _currentTimestamp.hour.toString().padLeft(2, '0');
    final min = _currentTimestamp.minute.toString().padLeft(2, '0');
    return '$h:$min';
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(
        source: source,
        maxWidth: 1280,
        imageQuality: 80,
      );
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      if (!mounted) return;
      setState(() {
        _photoBytes = bytes;
        _photoFileName = picked.name;
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to access camera/gallery on this device.'),
        ),
      );
    }
  }

  Future<void> _refreshGpsAndClock() async {
    setState(() {
      _isRefreshingGps = true;
      _currentTimestamp = DateTime.now();
    });
    await widget.onRefreshLocation();
    if (!mounted) return;
    setState(() => _isRefreshingGps = false);
  }

  Future<void> _submitReport() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSubmitting = true;
      _currentTimestamp = DateTime.now();
    });

    final result = await widget.caseRepository.submitReport(
      user: widget.user,
      animalType: _animalType,
      caseCategory: _caseCategory,
      description: _descriptionController.text,
      latitude: widget.userLocation.latitude,
      longitude: widget.userLocation.longitude,
      reportedAt: _currentTimestamp,
      photoBytes: _photoBytes,
      photoFileName: _photoFileName,
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (result.success) {
      _descriptionController.clear();
      setState(() {
        _photoBytes = null;
        _photoFileName = null;
      });

      widget.onReportSubmitted();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.message),
          backgroundColor:
              result.syncedToServer ? Colors.green.shade700 : AppTheme.primaryTeal,
          duration: const Duration(seconds: 3),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.message),
          backgroundColor: AppTheme.dangerRed,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Report Animal'),
      ),
      body: ResponsiveBody(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Reporter Banner
                Card(
                  color: AppTheme.lightTeal.withValues(alpha: 0.55),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppTheme.primaryTeal,
                      child: Text(
                        widget.user.initials,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    title: Text(
                      'Reporting as ${widget.user.fullName}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text('@${widget.user.username}'),
                  ),
                ),
                const SizedBox(height: 16),

                // Animal Type Selection
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Animal Type',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: AnimalCase.animalTypes.map((type) {
                            final selected = _animalType == type;
                            return ChoiceChip(
                              label: Text(type),
                              selected: selected,
                              selectedColor: AppTheme.lightTeal,
                              labelStyle: TextStyle(
                                fontWeight: selected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: selected
                                    ? AppTheme.darkTeal
                                    : Colors.black87,
                              ),
                              onSelected: (_) =>
                                  setState(() => _animalType = type),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Case Category Selection
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Case Category',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: AnimalCase.caseCategories.map((cat) {
                            final selected = _caseCategory == cat;
                            final color = AnimalCase.colorForCategory(cat);
                            return ChoiceChip(
                              avatar: Icon(
                                AnimalCase.iconForCategory(cat),
                                size: 16,
                                color: selected ? color : Colors.grey.shade700,
                              ),
                              label: Text(cat),
                              selected: selected,
                              selectedColor: color.withValues(alpha: 0.14),
                              labelStyle: TextStyle(
                                fontWeight: selected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: selected ? color : Colors.black87,
                              ),
                              onSelected: (_) =>
                                  setState(() => _caseCategory = cat),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Description Input
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Description',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: _descriptionController,
                          maxLines: 4,
                          decoration: const InputDecoration(
                            hintText:
                                'Describe the animal\'s condition, landmarks, and urgency...',
                            alignLabelWithHint: true,
                          ),
                          validator: (val) => val == null || val.trim().isEmpty
                              ? 'Please enter a brief description of the animal case'
                              : null,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Supporting Photo Upload
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Photo Evidence',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 10),
                        if (_photoBytes != null) ...[
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Stack(
                              children: [
                                Image.memory(
                                  _photoBytes!,
                                  height: 190,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                ),
                                Positioned(
                                  top: 8,
                                  right: 8,
                                  child: IconButton.filled(
                                    style: IconButton.styleFrom(
                                      backgroundColor: Colors.black54,
                                    ),
                                    icon: const Icon(Icons.close,
                                        color: Colors.white),
                                    onPressed: () {
                                      setState(() {
                                        _photoBytes = null;
                                        _photoFileName = null;
                                      });
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                        ],
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () =>
                                    _pickImage(ImageSource.gallery),
                                icon: const Icon(Icons.photo_library_outlined),
                                label: const Text('Choose Image'),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => _pickImage(ImageSource.camera),
                                icon: const Icon(Icons.camera_alt_outlined),
                                label: const Text('Take Photo'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Automatic GPS, Date, Time & User-Agent Card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.gps_fixed,
                                color: AppTheme.primaryTeal, size: 20),
                            const SizedBox(width: 8),
                            const Expanded(
                              child: Text(
                                'Automatic GPS & Timestamp',
                                style: TextStyle(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            TextButton.icon(
                              onPressed:
                                  _isRefreshingGps ? null : _refreshGpsAndClock,
                              icon: _isRefreshingGps
                                  ? const SizedBox(
                                      width: 14,
                                      height: 14,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.refresh, size: 17),
                              label: const Text('Refresh'),
                            ),
                          ],
                        ),
                        const Divider(height: 16),
                        _AutoInfoRow(
                          label: 'Latitude',
                          value:
                              widget.userLocation.latitude.toStringAsFixed(5),
                        ),
                        const SizedBox(height: 6),
                        _AutoInfoRow(
                          label: 'Longitude',
                          value:
                              widget.userLocation.longitude.toStringAsFixed(5),
                        ),
                        const SizedBox(height: 6),
                        _AutoInfoRow(label: 'Date', value: _formattedDate),
                        const SizedBox(height: 6),
                        _AutoInfoRow(label: 'Time', value: _formattedTime),
                        const SizedBox(height: 6),
                        _AutoInfoRow(
                          label: 'Device Agent',
                          value: ApiConfig.clientUserAgent,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          widget.userLocation.statusMessage,
                          style: TextStyle(
                            fontSize: 12,
                            color: widget.userLocation.isLiveGps
                                ? Colors.green.shade700
                                : Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Submit Button
                ElevatedButton.icon(
                  onPressed: _isSubmitting ? null : _submitReport,
                  icon: _isSubmitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.send_rounded),
                  label: Text(_isSubmitting ? 'SUBMITTING...' : 'SUBMIT REPORT'),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AutoInfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _AutoInfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 105,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade700,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
