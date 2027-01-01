import 'enums.dart';

/// What we know about a file the tutor picked.
class UploadedFileInfo {
  const UploadedFileInfo({required this.fileName, required this.sizeBytes});

  final String fileName;
  final int sizeBytes;
}

/// Checks for the tutor application form. Every method returns an error
/// message, or null when the value is fine. This is the shape Flutter form
/// fields expect, so the screens can use these methods directly.
class TutorApplicationValidator {
  const TutorApplicationValidator._();

  static const int maxFileBytes = 5 * 1024 * 1024; // 5 MB
  static const List<String> _allowedExtensions = ['pdf', 'jpg', 'jpeg'];

  static String? fullName(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Enter your full name';
    if (text.length < 3) return 'Full name is too short';
    return null;
  }

  static String? hourlyRate(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Enter your price per hour';
    final rate = double.tryParse(text);
    if (rate == null) return 'Enter a number';
    if (rate <= 0) return 'Price must be more than 0';
    return null;
  }

  static String? yearsOfExperience(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Enter your years of experience';
    final years = int.tryParse(text);
    if (years == null) return 'Enter a whole number';
    if (years < 0) return 'Years cannot be negative';
    if (years > 60) return 'Check the number of years';
    return null;
  }

  static String? teachingMethod(TeachingMethod? method) {
    if (method == null) return 'Choose how you teach';
    return null;
  }

  /// A location is required only for in-person or "both" lessons.
  static String? location(String? value, TeachingMethod? method) {
    if (method == null || !method.needsLocation) return null;
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Enter your location for in-person lessons';
    return null;
  }

  /// [selectedLevelIds] are the ids of the levels the tutor ticked.
  static String? levels(Set<String> selectedLevelIds) {
    if (selectedLevelIds.isEmpty) return 'Choose at least one subject and level';
    return null;
  }

  /// Checks one uploaded document: it must exist, be a PDF or JPG,
  /// and be at most 5 MB.
  static String? document(UploadedFileInfo? file, DocumentType type) {
    if (file == null) return 'Upload your ${type.label}';
    final dot = file.fileName.lastIndexOf('.');
    final extension =
        dot == -1 ? '' : file.fileName.substring(dot + 1).toLowerCase();
    if (!_allowedExtensions.contains(extension)) {
      return 'Use a PDF or JPG file';
    }
    if (file.sizeBytes > maxFileBytes) return 'File must be 5 MB or smaller';
    return null;
  }
}
