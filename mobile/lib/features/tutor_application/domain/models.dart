import 'dart:typed_data';

import 'application_validator.dart';
import 'enums.dart';

/// One level of a subject, for example "Grade 10".
class CatalogLevel {
  const CatalogLevel({required this.id, required this.name});

  final String id;
  final String name;
}

/// A subject together with the levels it is taught at.
class CatalogSubject {
  const CatalogSubject({
    required this.id,
    required this.name,
    required this.levels,
  });

  final String id;
  final String name;
  final List<CatalogLevel> levels;
}

/// A file the tutor picked: what we know about it, plus its content.
class PickedDocument {
  const PickedDocument({required this.info, required this.bytes});

  final UploadedFileInfo info;
  final Uint8List bytes;
}

/// Everything the tutor has typed or picked so far. It is a snapshot: once
/// created it never changes.
class ApplicationForm {
  const ApplicationForm({
    required this.fullName,
    required this.hourlyRate,
    required this.yearsOfExperience,
    required this.teachingMethod,
    required this.location,
    required this.selectedLevelIds,
    required this.documents,
  });

  final String fullName;
  final String hourlyRate;
  final String yearsOfExperience;
  final TeachingMethod? teachingMethod;
  final String location;
  final Set<String> selectedLevelIds;
  final Map<DocumentType, PickedDocument> documents;
}
